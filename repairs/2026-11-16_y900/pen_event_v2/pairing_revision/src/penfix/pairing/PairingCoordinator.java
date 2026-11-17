package penfix.pairing;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.content.Context;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.SystemClock;
import java.io.File;
import java.lang.reflect.Method;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.TimeUnit;

/** Root companion: physical/coil events and finite checks; delegates all pairing. */
public final class PairingCoordinator {
    private static final String KNOWN_PEN = "DC:EB:4D:06:AC:79";
    private static final String PEN_NAME = "Lenovo Tab Pen Pro 2";
    private static final long COMMAND_TIMEOUT_MS = 3000;
    // Fixed, nonperiodic query points within the ODM 45-second window. See README.
    private static final long[] RESULT_CHECKPOINT_OFFSETS_MS = {2000, 8000, 16000, 32000};
    private static volatile PairingCoordinator instance;
    private final BluetoothAdapter adapter;
    private final Object logOwner;
    private final Method logMethod;
    private final PairingPolicy policy = new PairingPolicy();
    private final HandlerThread thread = new HandlerThread("pen-pair-events");
    private final Handler handler;
    private volatile String dock = "UNKNOWN", coil = "";
    private volatile long physicalRevision, dockEdgeElapsed = -1;
    private volatile boolean closed, observationNeeded, lateResultNeeded;
    private volatile Process command;
    private long scheduledDeadline = -1;
    private String scheduledSource = "ROUND_CHECKPOINT";
    private final Runnable checkpoint = () -> reconcile(
            scheduledDeadline >= 0 && SystemClock.elapsedRealtime() >= scheduledDeadline
                    ? "ROUND_DEADLINE" : scheduledSource, dock, physicalRevision);

    private PairingCoordinator(BluetoothAdapter adapter, Object owner) throws Exception {
        this.adapter = adapter;
        logOwner = owner;
        logMethod = owner.getClass().getDeclaredMethod("log", String.class);
        logMethod.setAccessible(true);
        thread.start(); handler = new Handler(thread.getLooper());
        log("COORDINATOR_READY", "BOOTSTRAP", "bluetooth_broadcasts=unused result_checkpoints=4");
    }
    public static synchronized void start(Context context, BluetoothAdapter adapter, Path root,
                                          boolean active, Object owner) {
        if (!active || instance != null) return;
        try { instance = new PairingCoordinator(adapter, owner); }
        catch (Throwable problem) {
            System.out.println(SystemClock.elapsedRealtime() + " PAIR_COORD reason=START_FAILED error=" +
                    problem.getClass().getSimpleName());
        }
    }
    public static void observe(Object reading) {
        PairingCoordinator current = instance;
        if (current == null || current.closed) return;
        String next = reading == null ? "UNKNOWN" : reading.toString();
        synchronized (current) {
            if (next.equals(current.dock)) return; // Stable tick creates no work or query.
            current.dock = next;
            long revision = ++current.physicalRevision;
            if ("DOCKED".equals(next)) current.dockEdgeElapsed = SystemClock.elapsedRealtime();
            if (!"DOCKED".equals(next)) current.abortCommand();
            // Capture every physical edge, including fast undock/redock, with a revocation token.
            current.handler.post(() -> current.reconcile("PHYSICAL_EDGE", next, revision));
        }
    }
    public static void identity(String raw) {
        PairingCoordinator current = instance;
        if (current == null || current.closed) return;
        String next = PairingPolicy.normalize(raw);
        if (next.isEmpty()) return;
        synchronized (current) {
            boolean changed = !next.equals(current.coil);
            if (!changed && !current.lateResultNeeded) return;
            current.coil = next;
            if (changed && !KNOWN_PEN.equals(next))
                current.log("IDENTITY_MISMATCH_FIXED_TARGET", "COIL_IDENTITY_EVENT", "coil=" + next);
            // Late results are queried only on an actual coil callback, never an idle tick.
            if ("DOCKED".equals(current.dock) && current.observationNeeded)
                current.handler.post(() -> current.reconcile("COIL_IDENTITY_EVENT", current.dock,
                                                             current.physicalRevision));
        }
    }
    public static synchronized void stop() {
        PairingCoordinator current = instance;
        instance = null;
        if (current == null) return;
        current.closed = true; current.observationNeeded = false; current.lateResultNeeded = false; current.policy.close();
        current.abortCommand(); current.handler.removeCallbacksAndMessages(null);
        current.log("CLOSED", "SHUTDOWN", ""); current.thread.quitSafely();
    }
    private String address() { return PairingPolicy.address(KNOWN_PEN, coil); }
    private int bond(String mac) {
        try {
            if (!mac.isEmpty()) return adapter.getRemoteDevice(mac).getBondState();
            for (BluetoothDevice device : adapter.getBondedDevices())
                if (PEN_NAME.equals(device.getName())) return BluetoothDevice.BOND_BONDED;
            return BluetoothDevice.BOND_NONE;
        } catch (Throwable problem) { return PairingPolicy.UNKNOWN_BOND; }
    }
    private void reconcile(String source, String sampledDock, long observedRevision) {
        if (closed) return;
        long queryStarted = SystemClock.elapsedRealtime();
        Boolean enabled = null;
        try { enabled = adapter.isEnabled(); } catch (Throwable ignored) { }
        int sampledBond = enabled == null || !enabled ? PairingPolicy.UNKNOWN_BOND : bond(address());
        // UNKNOWN_BOND prohibits sending. Treat an adapter query error as an unknown
        // observation so an existing round can still expire; never invent Bluetooth OFF.
        PairingPolicy.Decision decision = policy.update(sampledDock, enabled == null || enabled,
                sampledBond, KNOWN_PEN, coil, SystemClock.elapsedRealtime());
        lateResultNeeded = decision.deadline < 0 && policy.awaitingBondResult();
        observationNeeded = decision.deadline >= 0 || lateResultNeeded;
        String reason = decision.reason.name();
        if (decision.reason == PairingPolicy.Reason.ROUND_TIMEOUT)
            reason = "QUERY_NO_BOND_PROGRESS_OBSERVED";
        else if (decision.reason == PairingPolicy.Reason.PAIRING_FAILED)
            reason = "QUERY_BONDING_RETURNED_NONE";
        else if (enabled == null && (decision.deadline >= 0 ||
                                    decision.reason == PairingPolicy.Reason.BOND_UNKNOWN))
            reason = "ADAPTER_QUERY_FAILED";
        log(reason, source, "generation=" + decision.generation + " mac=" + decision.mac +
                " query_ms=" + (SystemClock.elapsedRealtime() - queryStarted) +
                " adapter_enabled=" + (enabled == null ? "UNKNOWN" : enabled.toString()) +
                " bond_state=" + bondStateName(sampledBond) +
                " awaiting_bond_result=" + policy.awaitingBondResult());
        arm(decision);
        if (!decision.send) {
            if (!policy.permits(decision.generation)) abortCommand();
            return;
        }
        new Thread(() -> dispatch(decision, observedRevision), "pen-pair-command").start();
    }
    private void arm(PairingPolicy.Decision decision) {
        handler.removeCallbacks(checkpoint);
        scheduledDeadline = decision.deadline;
        if (closed || decision.deadline < 0) return;
        long now = SystemClock.elapsedRealtime();
        long due = decision.deadline;
        String source = "ROUND_DEADLINE";
        long started = decision.deadline - PairingPolicy.ROUND_TIMEOUT_MS;
        for (long offset : RESULT_CHECKPOINT_OFFSETS_MS) {
            long point = started + offset;
            if (point > now && point < due) { due = point; source = "ROUND_CHECKPOINT"; }
        }
        if (decision.retryAt >= 0 && decision.retryAt < due) {
            due = decision.retryAt; source = "RETRY_DEADLINE";
        }
        scheduledSource = source;
        handler.postDelayed(checkpoint, Math.max(0, due - now));
    }
    private void dispatch(PairingPolicy.Decision decision, long observedRevision) {
        Process running = null;
        try {
            Boolean enabled = null;
            try { enabled = adapter.isEnabled(); } catch (Throwable ignored) { }
            int currentBond = enabled == null || !enabled ? PairingPolicy.UNKNOWN_BOND : bond(decision.mac);
            synchronized (this) {
                List<String> revocations = new ArrayList<>();
                if (closed) revocations.add("coordinator_closed");
                String currentDock = dock;
                if (!"DOCKED".equals(currentDock)) revocations.add("dock=" + currentDock);
                if (physicalRevision != observedRevision) revocations.add("physical_revision_changed");
                String policyBlock = policy.dispatchBlock(decision.generation);
                if (!policyBlock.isEmpty()) revocations.add("policy=" + policyBlock);
                long sentAt = SystemClock.elapsedRealtime();
                if (sentAt >= decision.deadline)
                    revocations.add("deadline_elapsed_ms=" + (sentAt - decision.deadline));
                if (enabled == null) revocations.add("adapter_query_failed");
                else if (!enabled) revocations.add("adapter_disabled");
                if (currentBond != BluetoothDevice.BOND_NONE)
                    revocations.add("bond_state=" + bondStateName(currentBond));
                if (!revocations.isEmpty()) {
                    log("DISPATCH_REVOKED", "COMMAND", "generation=" + decision.generation +
                            " conditions=" + String.join(";", revocations) + " mac=" + decision.mac);
                    return;
                }
                log("DELEGATE_DISPATCHING", "COMMAND", "generation=" + decision.generation +
                        " dock_to_dispatch_ms=" + (dockEdgeElapsed < 0 ? -1 : sentAt - dockEdgeElapsed));
                running = new ProcessBuilder("/system/bin/am", "broadcast", "--user", "0", "-f", "0x20", "--async",
                        "-n", "com.futureharmony.penautopair/.PairReceiver", "-a", "com.futureharmony.penautopair.CMD",
                        "--es", "op", "attach", "--es", "mac", decision.mac)
                        .redirectErrorStream(true).redirectOutput(new File("/dev/null")).start();
                command = running;
            }
            boolean finished = running.waitFor(COMMAND_TIMEOUT_MS, TimeUnit.MILLISECONDS);
            if (!finished) running.destroy();
            log(finished && running.exitValue() == 0 ? "DELEGATE_ACCEPTED" : "DELEGATE_COMMAND_FAILED",
                    "COMMAND", "generation=" + decision.generation + " timeout=" + !finished);
        } catch (Throwable problem) {
            log("DELEGATE_COMMAND_FAILED", "COMMAND", "error=" + problem.getClass().getSimpleName());
        } finally {
            synchronized (this) { if (command == running) command = null; }
        }
    }
    private void abortCommand() { Process running = command; if (running != null) running.destroy(); }
    private static String bondStateName(int state) {
        if (state == BluetoothDevice.BOND_NONE) return "NONE";
        if (state == BluetoothDevice.BOND_BONDING) return "BONDING";
        if (state == BluetoothDevice.BOND_BONDED) return "BONDED";
        return state < 0 ? "UNKNOWN(" + state + ")" : "STATE_" + state;
    }
    private void log(String reason, String source, String extra) {
        String line = "PAIR_COORD reason=" + reason + " source=" + source + " " + extra;
        try { logMethod.invoke(logOwner, line); }
        catch (Throwable problem) {
            System.out.println(SystemClock.elapsedRealtime() + " PAIR_COORD reason=LOG_WRITE_FAILED error=" +
                    problem.getClass().getSimpleName() + " original=" + line);
        }
    }
}
