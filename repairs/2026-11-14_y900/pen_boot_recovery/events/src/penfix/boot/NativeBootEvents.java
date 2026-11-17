package penfix.boot;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.FileObserver;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.InputStream;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.List;

/** A bounded startup observer. Never opens GATT, toggles Bluetooth or polls. */
public final class NativeBootEvents {
    private static final String MODULE = "/data/adb/modules/pen_controller";
    private static final String NATIVE = "/data/user/0/com.oplus.ipemanager/files";
    private static final String AUDIT_STAGE = "/data/local/tmp/pen-boot-recovery-20261114";
    private static final String BB = "/data/adb/ksu/bin/busybox";
    private static final int RECEIVER_EXPORTED = 2;
    private static final int WATCH = FileObserver.MODIFY | FileObserver.CLOSE_WRITE |
            FileObserver.CREATE | FileObserver.MOVED_TO | FileObserver.DELETE |
            FileObserver.DELETE_SELF | FileObserver.MOVE_SELF;
    private final String owner;
    private final boolean audit;
    private final Handler handler;
    private final EventGate gate;
    private final List<FileObserver> observers = new ArrayList<FileObserver>();
    private final List<String> pendingReasons = new ArrayList<String>();
    private Context context;
    private BroadcastReceiver receiver;
    private boolean registered;
    private boolean disposed;
    private boolean workerActive;
    private volatile java.lang.Process checker;
    private String address;
    private int checks;
    private int received;
    private int fileEvents;

    private NativeBootEvents(String owner, boolean audit, long duration) {
        this.owner = owner;
        this.audit = audit;
        this.handler = new Handler(Looper.myLooper());
        this.gate = new EventGate(SystemClock.elapsedRealtime(), duration);
    }

    public static void main(String[] args) {
        try {
            boolean audit = args.length > 0 && "--audit".equals(args[0]);
            int offset = audit ? 1 : 0;
            if (args.length < offset + 2 || args.length > offset + (audit ? 3 : 2) ||
                    !MODULE.equals(args[offset]) || !args[offset + 1].matches("[0-9]{1,9}") ||
                    Long.parseLong(args[offset + 1]) <= 1)
                throw new IllegalArgumentException("arguments");
            long duration = audit && args.length == 4 ? Long.parseLong(args[3]) : (audit ? 5000 : 180000);
            if (duration < 1000 || duration > (audit ? 60000 : 180000))
                throw new IllegalArgumentException("duration");
            if (Looper.myLooper() == null) Looper.prepareMainLooper();
            new NativeBootEvents(args[offset + 1], audit, duration).start();
            Looper.loop();
        } catch (Throwable problem) {
            System.out.println("NATIVE_BOOT_EVENTS fatal=" + describe(problem));
            System.exit(2);
        }
    }

    private void start() throws Exception {
        Class<?> json = Class.forName("org.json.JSONObject");
        Object info = json.getConstructor(String.class).newInstance(readFile(MODULE + "/device-information.json", 65536));
        address = ((String) json.getMethod("getString", String.class).invoke(info, "address")).toUpperCase(java.util.Locale.ROOT);
        if (!address.matches("(?:[0-9A-F]{2}:){5}[0-9A-F]{2}"))
            throw new IllegalArgumentException("pen address");
        Class<?> activityThread = Class.forName("android.app.ActivityThread");
        Method systemMain = activityThread.getDeclaredMethod("systemMain");
        systemMain.setAccessible(true);
        Object thread = systemMain.invoke(null);
        Method getContext = activityThread.getDeclaredMethod("getSystemContext");
        getContext.setAccessible(true);
        context = (Context) getContext.invoke(thread);
        // app_process enters systemMain rather than ActivityThread.main. On
        // newer Android, initialize the process-local mainline service APIs.
        try {
            Method initialize = activityThread.getDeclaredMethod("initializeMainlineModules");
            initialize.setAccessible(true);
            initialize.invoke(null);
            log("framework mainline_initialized=true");
        } catch (ReflectiveOperationException problem) {
            log("framework mainline_init=" + describe(problem));
        }
        receiver = new BroadcastReceiver() {
            @Override public void onReceive(Context ignored, Intent intent) {
                if (disposed || intent == null) return;
                String action = intent.getAction();
                if (BluetoothAdapter.ACTION_STATE_CHANGED.equals(action)) {
                    int state = intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, -1);
                    request("bluetooth:adapter:" + state);
                    received++;
                    return;
                }
                BluetoothDevice device = (BluetoothDevice) intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                if (device == null || !address.equalsIgnoreCase(device.getAddress())) return;
                received++;
                request("bluetooth:" + action.substring(action.lastIndexOf('.') + 1));
            }
        };
        IntentFilter filter = new IntentFilter();
        filter.addAction(BluetoothAdapter.ACTION_STATE_CHANGED);
        filter.addAction(BluetoothDevice.ACTION_BOND_STATE_CHANGED);
        filter.addAction(BluetoothDevice.ACTION_ACL_CONNECTED);
        filter.addAction(BluetoothDevice.ACTION_ACL_DISCONNECTED);
        filter.addAction(BluetoothDevice.ACTION_NAME_CHANGED);
        // New Android requires flags. Bluetooth's privileged UID is external
        // to this root observer, so RECEIVER_EXPORTED is intentional.
        Method register = Context.class.getMethod("registerReceiver", BroadcastReceiver.class, IntentFilter.class, int.class);
        register.invoke(context, receiver, filter, RECEIVER_EXPORTED);
        registered = true;
        log("listening receiver=exported actions=5 pen=" + address + " audit=" + audit);
        observe(MODULE, false, false);
        observe(NATIVE, true, false);
        if (audit && new File(AUDIT_STAGE).isDirectory()) observe(AUDIT_STAGE, false, true);
        // Register first, then inspect: an early connection cannot be lost.
        snapshot();
        request("initial_snapshot");
    }

    private void snapshot() {
        try {
            log("snapshot controller=" + readFile(MODULE + "/status.txt", 4096).trim() +
                    " native_pid=" + readFile(NATIVE + "/penfix-native-state.pid", 64).trim());
        } catch (Throwable problem) { log("snapshot files=" + describe(problem)); }
        try {
            Object manager = context.getSystemService("bluetooth");
            BluetoothAdapter adapter = manager == null ? BluetoothAdapter.getDefaultAdapter() :
                    (BluetoothAdapter) manager.getClass().getMethod("getAdapter").invoke(manager);
            if (adapter == null) { log("snapshot adapter=absent"); return; }
            int state = adapter.getState();
            if (state != BluetoothAdapter.STATE_ON) { log("snapshot adapter=" + state); return; }
            BluetoothDevice device = adapter.getRemoteDevice(address);
            String connected = "unknown";
            try { connected = String.valueOf(BluetoothDevice.class.getMethod("isConnected").invoke(device)); }
            catch (ReflectiveOperationException ignored) { }
            log("snapshot adapter=" + state + " bond=" + device.getBondState() +
                    " connected=" + connected + " name=" + device.getName());
        } catch (Throwable problem) {
            // Snapshot detail is diagnostic; the shell still checks current
            // native/controller evidence, even if a hidden API changes.
            log("snapshot error=" + describe(problem));
        }
    }

    private void observe(final String path, final boolean nativeFiles, final boolean auditFiles) {
        if (!new File(path).isDirectory()) { log("watch_missing path=" + path); return; }
        FileObserver observer = new FileObserver(path, WATCH) {
            @Override public void onEvent(final int event, final String name) {
                final int type = event & FileObserver.ALL_EVENTS;
                boolean directoryEvent = (type & (FileObserver.DELETE_SELF | FileObserver.MOVE_SELF)) != 0;
                boolean match = auditFiles ? "audit.trigger".equals(name) : nativeFiles ?
                        "penfix-native-state.txt".equals(name) || "penfix-native-state.pid".equals(name) ||
                        "penfix-native-state.enable".equals(name) :
                        "controller.log".equals(name) || "status.txt".equals(name) ||
                        "controller.pid".equals(name) || "native-boot-context".equals(name) ||
                        "disable".equals(name) || "stop".equals(name);
                if (!directoryEvent && !match) return;
                handler.post(new Runnable() { @Override public void run() {
                    if (disposed) return;
                    fileEvents++;
                    if ((type & (FileObserver.DELETE_SELF | FileObserver.MOVE_SELF)) != 0)
                        log("watch_invalidated path=" + path);
                    request("file:" + (name == null ? "directory" : name));
                }});
            }
        };
        observer.startWatching();
        observers.add(observer);
        log("watching path=" + path);
    }

    private void request(String reason) {
        if (disposed) return;
        if (pendingReasons.size() < 12 && !pendingReasons.contains(reason)) pendingReasons.add(reason);
        gate.event(SystemClock.elapsedRealtime());
        arm();
    }

    private final Runnable wake = new Runnable() { @Override public void run() {
        long now = SystemClock.elapsedRealtime();
        if (disposed) return;
        if (now >= gate.deadline()) { finish(audit ? "audit_complete" : "startup_timeout"); return; }
        if (!gate.begin(now)) { arm(); return; }
        final String causes = pendingReasons.isEmpty() ? "guard_or_recovery_snapshot" : pendingReasons.toString();
        pendingReasons.clear();
        if (audit) {
            log("audit_event causes=" + causes);
            // Read-only audit never invokes the recovery helper or writes files.
            gate.complete(now, RecoveryResult.parse("NATIVE_BOOT_RESULT state=wait delay_ms=0 reason=audit mode=event owner=" + owner, owner, false));
            arm();
            return;
        }
        checks++;
        workerActive = true;
        log("check=" + checks + " causes=" + causes);
        arm(); // Only the overall deadline can wake while a worker is busy.
        Thread worker = new Thread(new Runnable() { @Override public void run() {
            RecoveryResult result = null;
            Throwable failure = null;
            try {
                java.lang.Process process = new ProcessBuilder(BB, "timeout", "-s", "TERM", "-k", "1", "12",
                        BB, "sh", MODULE + "/recover-native-boot.sh", "--event", owner)
                        .redirectErrorStream(true).start();
                checker = process;
                String output = readStream(process.getInputStream(), 65536);
                int exit = process.waitFor();
                checker = null;
                if (exit != 0) throw new IllegalStateException("helper exit=" + exit);
                result = RecoveryResult.parse(output, owner, false);
            } catch (Throwable problem) { failure = problem; }
            final RecoveryResult answer = result;
            final Throwable error = failure;
            handler.post(new Runnable() { @Override public void run() {
                workerActive = false;
                if (disposed) { System.exit(0); return; }
                if (error != null) { finish("helper_error:" + describe(error)); return; }
                log(answer.line);
                gate.complete(SystemClock.elapsedRealtime(), answer);
                if (gate.closed()) finish(answer.reason);
                else arm();
            }});
        }}, "pen-native-boot-check");
        worker.setDaemon(true);
        worker.start();
    }};

    private void arm() {
        handler.removeCallbacks(wake);
        long due = gate.nextDue();
        if (disposed || due < 0) return;
        handler.postDelayed(wake, Math.max(0, due - SystemClock.elapsedRealtime()));
    }

    private void finish(String reason) {
        if (disposed) return;
        disposed = true;
        gate.close();
        handler.removeCallbacks(wake);
        for (FileObserver observer : observers) observer.stopWatching();
        if (registered) {
            try { context.unregisterReceiver(receiver); }
            catch (Throwable problem) { log("unregister_error=" + describe(problem)); }
        }
        log("exit reason=" + reason + " checks=" + checks + " bluetooth_events=" + received + " file_events=" + fileEvents);
        java.lang.Process process = checker;
        if (process != null) process.destroy();
        // The worker/timeout owns its bounded helper cleanup. Do not keep any
        // listener alive while that short cleanup completes.
        if (!workerActive) System.exit(0);
        handler.postDelayed(new Runnable() { @Override public void run() { System.exit(0); }}, 14000);
    }

    private void log(String message) { System.out.println(SystemClock.elapsedRealtime() + " NATIVE_BOOT_EVENTS " + message); }

    private static String readFile(String path, int cap) throws Exception {
        FileInputStream input = new FileInputStream(path);
        try { return readStream(input, cap); }
        finally { input.close(); }
    }

    private static String readStream(InputStream input, int cap) throws Exception {
        ByteArrayOutputStream output = new ByteArrayOutputStream();
        byte[] buffer = new byte[4096];
        int count;
        while ((count = input.read(buffer)) >= 0) {
            if (output.size() + count > cap) throw new IllegalArgumentException("output too large");
            output.write(buffer, 0, count);
        }
        return new String(output.toByteArray(), "UTF-8");
    }

    private static String describe(Throwable problem) {
        if (problem instanceof InvocationTargetException && ((InvocationTargetException) problem).getCause() != null)
            problem = ((InvocationTargetException) problem).getCause();
        return problem.getClass().getSimpleName() + ":" + String.valueOf(problem.getMessage()).replace('\n', ' ').replace('\r', ' ');
    }
}
