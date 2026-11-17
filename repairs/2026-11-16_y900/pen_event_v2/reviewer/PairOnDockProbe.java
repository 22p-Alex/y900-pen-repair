package penfix.review;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.database.ContentObserver;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.provider.Settings;
import java.lang.reflect.Method;

/** Bounded diagnostic: send one existing PenAutoPair request on a new dock edge. */
public final class PairOnDockProbe {
    private static final String DOCK = "lenovo_pen_physical_docked";
    private static final String MAC = "DC:EB:4D:06:AC:79";
    private Context context;
    private Handler handler;
    private ContentObserver observer;
    private boolean sawUndocked, sent;

    public static void main(String[] args) throws Exception {
        if (args.length != 0) throw new IllegalArgumentException("no arguments");
        Looper.prepareMainLooper();
        new PairOnDockProbe().start();
        Looper.loop();
    }

    private void start() throws Exception {
        handler = new Handler(Looper.myLooper());
        Class<?> activity = Class.forName("android.app.ActivityThread");
        Method systemMain = activity.getDeclaredMethod("systemMain");
        systemMain.setAccessible(true);
        Object thread = systemMain.invoke(null);
        Method getContext = activity.getDeclaredMethod("getSystemContext");
        getContext.setAccessible(true);
        context = (Context) getContext.invoke(thread);
        observer = new ContentObserver(handler) {
            @Override public void onChange(boolean selfChange) { snapshot("setting_event"); }
        };
        context.getContentResolver().registerContentObserver(Settings.Global.getUriFor(DOCK), false, observer);
        // Subscribe before reading; initial docking alone must not trigger this diagnostic.
        snapshot("initial_snapshot");
        log("ARMED max_wait_ms=90000 waiting_for_new_undock_then_dock");
        handler.postDelayed(() -> finish("deadline_no_new_dock"), 90000);
    }

    private void snapshot(String source) {
        if (sent) return;
        int dock = Settings.Global.getInt(context.getContentResolver(), DOCK, -1);
        log("SNAPSHOT source=" + source + " dock=" + dock);
        if (dock == 0) { sawUndocked = true; return; }
        if (dock != 1 || !sawUndocked) return;
        if (Settings.Global.getInt(context.getContentResolver(), "bluetooth_on", 0) != 1) {
            finish("bluetooth_off"); return;
        }
        // Delegate pairing to the installed component. This probe creates no GATT client.
        sent = true;
        Intent request = new Intent("com.futureharmony.penautopair.CMD");
        request.setClassName("com.futureharmony.penautopair", "com.futureharmony.penautopair.PairReceiver");
        request.addFlags(Intent.FLAG_INCLUDE_STOPPED_PACKAGES);
        request.putExtra("op", "attach");
        request.putExtra("mac", MAC);
        try {
            context.sendBroadcast(request);
            log("ATTACH_SENT mac=" + MAC + " at_new_dock=true");
            finish("sent_once");
        } catch (Throwable problem) { finish("send_error:" + problem); }
    }

    private void finish(String reason) {
        try { context.getContentResolver().unregisterContentObserver(observer); }
        catch (Throwable problem) { log("UNREGISTER_ERROR " + problem); }
        log("FINISHED reason=" + reason);
        System.exit(0);
    }

    private static void log(String text) {
        System.out.println(SystemClock.elapsedRealtime() + " PAIR_ON_DOCK " + text);
        System.out.flush();
    }
}
