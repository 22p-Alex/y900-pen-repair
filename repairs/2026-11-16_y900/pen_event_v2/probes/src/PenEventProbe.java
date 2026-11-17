import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Handler;
import android.os.Looper;
import android.os.PowerManager;
import android.os.SystemClock;
import android.system.ErrnoException;
import android.system.Os;
import android.system.OsConstants;
import android.system.StructPollfd;

import java.io.ByteArrayOutputStream;
import java.io.FileDescriptor;
import java.lang.reflect.Method;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;

/** Read-only app_process probe; no connect/bond/enable/service/settings APIs. */
public final class PenEventProbe {
    private static final String BL = "/sys/class/backlight/panel0-backlight/bl_power";
    private static final String TX = "/sys/bus/i2c/devices/11-0041/tx_status";
    private static volatile boolean finished;

    private static String safe(Object value) {
        return String.valueOf(value).replace("\\", "\\\\")
            .replace("\r", "\\r").replace("\n", "\\n");
    }

    private static synchronized void log(String message) {
        System.out.println("boot_ns=" + SystemClock.elapsedRealtimeNanos()
            + " uptime_ms=" + SystemClock.uptimeMillis()
            + " wall_ms=" + System.currentTimeMillis() + " " + message);
        System.out.flush();
    }

    private static String readFd(FileDescriptor fd) throws Exception {
        Os.lseek(fd, 0, OsConstants.SEEK_SET);
        ByteArrayOutputStream bytes = new ByteArrayOutputStream();
        byte[] buffer = new byte[1024];
        int count;
        while ((count = Os.read(fd, buffer, 0, buffer.length)) > 0) {
            bytes.write(buffer, 0, count);
            if (bytes.size() > 32768) throw new IllegalStateException("sysfs read exceeded 32 KiB");
        }
        return new String(bytes.toByteArray(), StandardCharsets.UTF_8).trim();
    }

    private static String readPath(String path) {
        FileDescriptor fd = null;
        try {
            fd = Os.open(path, OsConstants.O_RDONLY | OsConstants.O_CLOEXEC, 0);
            return readFd(fd);
        } catch (Exception e) {
            return "UNREADABLE:" + e.getClass().getSimpleName() + ":" + safe(e.getMessage());
        } finally {
            if (fd != null) try { Os.close(fd); } catch (Exception ignored) { }
        }
    }

    private static void pollSysfs(int seconds, String[] paths) throws Exception {
        List<StructPollfd> descriptors = new ArrayList<>();
        List<String> names = new ArrayList<>();
        List<String> previous = new ArrayList<>();
        List<Integer> counts = new ArrayList<>();
        try {
            for (String path : paths) {
                FileDescriptor fd = null;
                try {
                    fd = Os.open(path, OsConstants.O_RDONLY | OsConstants.O_CLOEXEC, 0);
                    // Prime/ack the kernfs event state BEFORE poll. POLLIN is deliberately absent.
                    String initial = readFd(fd);
                    StructPollfd p = new StructPollfd();
                    p.fd = fd;
                    p.events = (short)(OsConstants.POLLPRI | OsConstants.POLLERR);
                    descriptors.add(p);
                    names.add(path);
                    previous.add(initial);
                    counts.add(0);
                    log("POLL_PRIMED path=" + path + " value=" + safe(initial));
                } catch (Exception e) {
                    if (fd != null) try { Os.close(fd); } catch (Exception ignored) { }
                    log("POLL_OPEN_OR_PRIME_FAILED path=" + path + " error=" + safe(e));
                }
            }
            if (descriptors.isEmpty()) {
                log("POLL_INCONCLUSIVE no readable descriptors");
                return;
            }
            StructPollfd[] fds = descriptors.toArray(new StructPollfd[0]);
            long deadline = SystemClock.elapsedRealtime() + seconds * 1000L;
            int immediateSame = 0;
            log("POLL_ARMED flags=POLLPRI|POLLERR seconds=" + seconds
                + " MANUAL: pickup once; dock once; record BOTH directions and actual node changes");
            while (true) {
                long remaining = deadline - SystemClock.elapsedRealtime();
                if (remaining <= 0) break;
                for (StructPollfd p : fds) p.revents = 0;
                long begin = SystemClock.elapsedRealtimeNanos();
                int ready;
                try {
                    ready = Os.poll(fds, (int)Math.min(remaining, Integer.MAX_VALUE));
                } catch (ErrnoException e) {
                    if (e.errno == OsConstants.EINTR) continue;
                    throw e;
                }
                long end = SystemClock.elapsedRealtimeNanos();
                if (ready == 0) {
                    log("POLL_TIMEOUT: no notification in this wait; NOT proof that no physical transition occurred");
                    break;
                }
                boolean changed = false;
                for (int i = 0; i < fds.length; i++) {
                    int mask = fds[i].revents & 0xffff;
                    if (mask == 0) continue;
                    if ((mask & (OsConstants.POLLNVAL | OsConstants.POLLHUP)) != 0) {
                        log("POLL_INVALID_OR_REMOVED path=" + names.get(i) + " revents=" + mask);
                        return;
                    }
                    if ((mask & (OsConstants.POLLPRI | OsConstants.POLLERR)) == 0) {
                        log("POLL_UNEXPECTED_MASK path=" + names.get(i) + " revents=" + mask);
                        return;
                    }
                    String value;
                    try {
                        // Rewind/read to EOF to acknowledge the notification, then re-arm.
                        value = readFd(fds[i].fd);
                    } catch (Exception e) {
                        log("POLL_REREAD_FAILED path=" + names.get(i) + " error=" + safe(e));
                        return;
                    }
                    boolean thisChanged = !value.equals(previous.get(i));
                    changed |= thisChanged;
                    counts.set(i, counts.get(i) + 1);
                    log("POLL_EVENT path=" + names.get(i) + " revents=" + mask
                        + " wait_begin_ns=" + begin + " wait_end_ns=" + end
                        + " before=" + safe(previous.get(i)) + " after=" + safe(value)
                        + " value_changed=" + thisChanged + " global_seq="
                        + safe(readPath("/sys/kernel/uevent_seqnum")));
                    previous.set(i, value);
                }
                immediateSame = (!changed && end - begin < 2000000L) ? immediateSame + 1 : 0;
                if (immediateSame >= 8) {
                    log("POLL_SPIN_INCONCLUSIVE: repeated immediate flags without changed value; do not accept as working notifications");
                    break;
                }
            }
        } finally {
            for (int i = 0; i < descriptors.size(); i++) {
                log("POLL_FINAL path=" + names.get(i) + " observed_events=" + counts.get(i)
                    + " final_value=" + safe(readPath(names.get(i))));
                try { Os.close(descriptors.get(i).fd); } catch (Exception ignored) { }
            }
        }
    }

    private static Context systemContext() throws Exception {
        // Only obtaining a Context uses reflection. Broadcast delivery uses ordinary registerReceiver.
        Class<?> activityThread = Class.forName("android.app.ActivityThread");
        Method systemMain = activityThread.getDeclaredMethod("systemMain");
        systemMain.setAccessible(true);
        Object thread = systemMain.invoke(null);
        Method getSystemContext = activityThread.getDeclaredMethod("getSystemContext");
        getSystemContext.setAccessible(true);
        return (Context)getSystemContext.invoke(thread);
    }

    private static void timedRead(String prefix, String path) {
        long begin = SystemClock.elapsedRealtimeNanos();
        String value = readPath(path);
        long end = SystemClock.elapsedRealtimeNanos();
        log(prefix + " path=" + path + " read_begin_ns=" + begin + " read_end_ns=" + end
            + " value=" + safe(value));
    }

    private static void snapshot(Context context, String target) {
        log("SNAPSHOT_BEGIN after ALL registration attempts");
        try {
            PowerManager power = (PowerManager)context.getSystemService(Context.POWER_SERVICE);
            log("POWER_SNAPSHOT isInteractive=" + power.isInteractive());
        } catch (Exception e) { log("POWER_SNAPSHOT_FAILED " + safe(e)); }
        try {
            BluetoothManager manager = (BluetoothManager)context.getSystemService(Context.BLUETOOTH_SERVICE);
            BluetoothAdapter adapter = manager == null ? null : manager.getAdapter();
            if (adapter == null) {
                log("BT_SNAPSHOT_NO_ADAPTER");
            } else {
                log("BT_ADAPTER_SNAPSHOT state=" + adapter.getState());
                boolean found = false;
                for (BluetoothDevice device : adapter.getBondedDevices()) {
                    if (target.equalsIgnoreCase(device.getAddress())) {
                        found = true;
                        log("BT_TARGET_SNAPSHOT address=" + device.getAddress()
                            + " name=" + safe(device.getName()) + " bond=" + device.getBondState());
                    }
                }
                log("BT_TARGET_IN_BONDED_SNAPSHOT=" + found
                    + " ACL_snapshot=not_available_from_this_public_snapshot; check dumpsys");
            }
        } catch (Exception e) { log("BT_SNAPSHOT_FAILED " + safe(e)); }
        timedRead("BL_SNAPSHOT", BL);
        timedRead("TX_SNAPSHOT", TX);
        log("SNAPSHOT_END; broadcasts may have queued during snapshot; re-read current state on delivery");
    }

    private static void events(final int seconds, final String target) throws Exception {
        Looper.prepareMainLooper();
        final Context context = systemContext();
        final Handler handler = new Handler(Looper.getMainLooper());
        final BroadcastReceiver receiver = new BroadcastReceiver() {
            @Override public void onReceive(Context c, Intent intent) {
                long received = SystemClock.elapsedRealtimeNanos();
                String action = intent.getAction();
                log("BROADCAST_RECEIVED action=" + action + " receipt_ns=" + received);
                try {
                    BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                    if (device != null) {
                        String address = device.getAddress();
                        log("BT_EVENT_DEVICE action=" + action + " address=" + address
                            + " target=" + target.equalsIgnoreCase(address)
                            + " name_extra=" + safe(intent.getStringExtra(BluetoothDevice.EXTRA_NAME))
                            + " bond=" + intent.getIntExtra(BluetoothDevice.EXTRA_BOND_STATE, -1)
                            + " previous_bond=" + intent.getIntExtra(BluetoothDevice.EXTRA_PREVIOUS_BOND_STATE, -1));
                    }
                    if (BluetoothAdapter.ACTION_STATE_CHANGED.equals(action)) {
                        log("BT_ADAPTER_EVENT state=" + intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, -1)
                            + " previous=" + intent.getIntExtra(BluetoothAdapter.EXTRA_PREVIOUS_STATE, -1));
                    }
                } catch (Exception e) { log("BT_EXTRA_READ_FAILED " + safe(e)); }
                if (Intent.ACTION_SCREEN_ON.equals(action) || Intent.ACTION_SCREEN_OFF.equals(action)) {
                    timedRead("BL_AT_SCREEN_EVENT receipt_ns=" + received, BL);
                }
                // Baseline-to-event races are resolved by an authoritative current snapshot,
                // rather than assuming queued broadcast extras are the newest state.
                snapshot(c, target);
            }
        };
        String[] actions = {
            BluetoothDevice.ACTION_BOND_STATE_CHANGED,
            BluetoothDevice.ACTION_NAME_CHANGED,
            BluetoothDevice.ACTION_ACL_CONNECTED,
            BluetoothDevice.ACTION_ACL_DISCONNECTED,
            BluetoothAdapter.ACTION_STATE_CHANGED,
            Intent.ACTION_SCREEN_ON,
            Intent.ACTION_SCREEN_OFF
        };
        int successful = 0;
        for (String action : actions) {
            try {
                // Compile against android-28: the flag overload and RECEIVER_EXPORTED are API 33.
                // Same approach as penfix/boot/NativeBootEvents.java: reflect, flag value 2.
                java.lang.reflect.Method register = Context.class.getMethod("registerReceiver",
                        BroadcastReceiver.class, IntentFilter.class, int.class);
                Intent sticky = (Intent) register.invoke(context, receiver, new IntentFilter(action), 2);
                successful++;
                log("REGISTERED action=" + action + " returned_sticky="
                    + (sticky == null ? "null" : sticky.getAction()));
            } catch (Exception e) {
                log("REGISTER_FAILED action=" + action + " error=" + safe(e));
            }
        }
        final boolean registered = successful > 0;
        snapshot(context, target); // In particular: STATE_CHANGED is NOT sticky.
        finished = false;
        Thread sampler = new Thread(new Runnable() {
            @Override public void run() {
                String[] paths = { BL, TX };
                String[] last = { null, null };
                long[] lastBegin = { 0, 0 };
                while (!finished) {
                    for (int i = 0; i < paths.length; i++) {
                        long begin = SystemClock.elapsedRealtimeNanos();
                        String value = readPath(paths[i]);
                        long end = SystemClock.elapsedRealtimeNanos();
                        if (!value.equals(last[i])) {
                            log("SAMPLE_CHANGE path=" + paths[i] + " previous=" + safe(last[i])
                                + " value=" + safe(value) + " change_lower_ns=" + lastBegin[i]
                                + " change_upper_ns=" + end + " read_begin_ns=" + begin
                                + " read_end_ns=" + end);
                        }
                        last[i] = value;
                        lastBegin[i] = begin;
                    }
                    try { Thread.sleep(100); } catch (InterruptedException e) { return; }
                }
            }
        }, "bounded-read-only-timing-sampler");
        sampler.setDaemon(true);
        sampler.start();
        log("EVENTS_ARMED seconds_active_uptime=" + seconds
            + " sampler_nominal_ms=100; sampler is measurement ONLY; no wakelock; no settings changes");
        handler.postDelayed(new Runnable() {
            @Override public void run() {
                finished = true;
                if (registered) try { context.unregisterReceiver(receiver); }
                    catch (Exception e) { log("UNREGISTER_FAILED " + safe(e)); }
                log("EVENTS_FINISHED; NOT_OBSERVED actions are inconclusive, not unavailable");
                // prepareMainLooper creates a non-quittable Looper. This is a
                // standalone diagnostic process: unregister, then exit only us.
                System.exit(0);
            }
        }, seconds * 1000L);
        Looper.loop();
        sampler.interrupt();
        sampler.join(1000);
    }

    public static void main(String[] args) {
        try {
            if (args.length == 1 && "clocks".equals(args[0])) {
                log("CLOCK_SNAPSHOT sleep_total_ms_approx="
                    + (SystemClock.elapsedRealtime() - SystemClock.uptimeMillis()));
                return;
            }
            if (args.length < 2) throw new IllegalArgumentException("sysfs SECONDS PATH... | events SECONDS [MAC] | clocks");
            int seconds = Integer.parseInt(args[1]);
            if (seconds < 1 || seconds > 3600) throw new IllegalArgumentException("seconds must be 1..3600");
            if ("sysfs".equals(args[0]) && args.length >= 3) {
                String[] paths = new String[args.length - 2];
                System.arraycopy(args, 2, paths, 0, paths.length);
                pollSysfs(seconds, paths);
            } else if ("events".equals(args[0])) {
                events(seconds, args.length > 2 ? args[2] : "DC:EB:4D:06:AC:79");
            } else {
                throw new IllegalArgumentException("unknown mode or missing paths");
            }
        } catch (Throwable e) {
            log("PROBE_FAILED " + safe(e));
            e.printStackTrace(System.out);
            System.exit(2);
        }
    }
}
