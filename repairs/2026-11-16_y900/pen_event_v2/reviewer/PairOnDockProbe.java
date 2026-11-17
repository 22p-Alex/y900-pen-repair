package penfix.review;

import android.os.FileObserver;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import java.io.ByteArrayOutputStream;
import java.io.FileInputStream;
import java.io.InputStream;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Bounded diagnostic: send one existing PenAutoPair request on a new dock edge. */
public final class PairOnDockProbe {
    private static final String MODULE = "/data/adb/modules/pen_controller";
    private static final String MAC = "DC:EB:4D:06:AC:79";
    private static final Pattern DOCK = Pattern.compile("(?:^| )dock=(DOCKED|UNDOCKED)(?: |$)");
    private Handler handler;
    private FileObserver observer;
    private boolean sawUndocked, sent, finished;

    public static void main(String[] args) throws Exception {
        if (args.length != 0) throw new IllegalArgumentException("no arguments");
        Looper.prepareMainLooper();
        new PairOnDockProbe().start();
        Looper.loop();
    }

    private void start() throws Exception {
        handler = new Handler(Looper.myLooper());
        observer = new FileObserver(MODULE, FileObserver.CLOSE_WRITE | FileObserver.MOVED_TO) {
            @Override public void onEvent(int event, String name) {
                if ("status.txt".equals(name)) handler.post(() -> snapshot("status_event"));
            }
        };
        observer.startWatching();
        // Subscribe before reading; initial docking alone must not trigger this diagnostic.
        snapshot("initial_snapshot");
        log("ARMED max_wait_ms=90000 waiting_for_new_undock_then_dock");
        handler.postDelayed(() -> finish("deadline_no_new_dock"), 90000);
    }

    private void snapshot(String source) {
        if (sent || finished) return;
        try {
            String state;
            try (InputStream in = new FileInputStream(MODULE + "/status.txt")) { state = read(in); }
            Matcher match = DOCK.matcher(state.trim());
            if (!match.find()) { log("INCOMPLETE_STATE source=" + source); return; }
            String dock = match.group(1);
            log("SNAPSHOT source=" + source + " dock=" + dock);
            if ("UNDOCKED".equals(dock)) { sawUndocked = true; return; }
            if (!sawUndocked) return;
            // app_process is not a registered application: use the existing shell API.
            if (!"1".equals(command("/system/bin/settings", "get", "global", "bluetooth_on").trim())) {
                finish("bluetooth_off"); return;
            }
            sent = true;
            String output = command("/system/bin/am", "broadcast", "--user", "0", "-f", "0x20", "--async",
                    "-n", "com.futureharmony.penautopair/.PairReceiver",
                    "-a", "com.futureharmony.penautopair.CMD", "--es", "op", "attach", "--es", "mac", MAC);
            log("ATTACH_COMMAND mac=" + MAC + " at_new_dock=true output=" + output.replace('\n', ' '));
            finish("sent_once");
        } catch (Throwable problem) { finish("error:" + problem); }
    }

    private static String command(String... args) throws Exception {
        Process process = new ProcessBuilder(args).redirectErrorStream(true).start();
        String output;
        try (InputStream in = process.getInputStream()) { output = read(in); }
        int code = process.waitFor();
        if (code != 0) throw new IllegalStateException("command_exit=" + code + " " + output);
        return output;
    }

    private static String read(InputStream in) throws Exception {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buffer = new byte[1024]; int count;
        while ((count = in.read(buffer)) >= 0) {
            if (out.size() + count > 8192) throw new IllegalStateException("output_too_large");
            out.write(buffer, 0, count);
        }
        return out.toString("UTF-8");
    }

    private void finish(String reason) {
        if (finished) return;
        finished = true;
        observer.stopWatching();
        log("FINISHED reason=" + reason);
        System.exit(0);
    }

    private static void log(String text) {
        System.out.println(SystemClock.elapsedRealtime() + " PAIR_ON_DOCK " + text);
        System.out.flush();
    }
}
