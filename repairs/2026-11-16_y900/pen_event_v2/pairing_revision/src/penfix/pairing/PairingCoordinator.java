package penfix.pairing;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.SystemClock;
import java.io.File;
import java.nio.file.Path;
import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.TimeUnit;

/** Root controller companion. Delegates pairing; owns no GATT and no bond mutation API. */
public final class PairingCoordinator {
    // This identity is already fixed in the current production controller/FactoryChargeState.
    private static final String KNOWN_PEN = "DC:EB:4D:06:AC:79";
    private static final String PEN_NAME = "Lenovo Tab Pen Pro 2";
    private static final long COMMAND_TIMEOUT_MS = 3000;
    private static volatile PairingCoordinator instance;
    private final Context context;
    private final BluetoothAdapter adapter;
    private final Object logOwner;
    private final Method logMethod;
    private final PairingPolicy policy = new PairingPolicy();
    private final HandlerThread thread = new HandlerThread("pen-pair-events");
    private final Handler handler;
    private volatile String dock = "UNKNOWN", coil = "";
    private volatile long dockEdgeElapsed = -1;
    private volatile boolean closed;
    private volatile Process command;
    private long diagnosticGeneration = -1;
    private boolean sawBonding, sawPeer, sawPairingRequest;
    private boolean subscriptionObserved;
    private int unbondReason = -1;
    private final Runnable retry = () -> reconcile("RETRY_DEADLINE");
    private final Runnable deadline = () -> reconcile("ROUND_DEADLINE");
    private final BroadcastReceiver receiver = new BroadcastReceiver() {
        @Override public void onReceive(Context unused, Intent intent) {
            if (closed || intent == null) return;
            if (BluetoothAdapter.ACTION_STATE_CHANGED.equals(intent.getAction())) {
                subscriptionObserved();
                // Turning off immediately revokes queued work, before another handler callback.
                int state = intent.getIntExtra(BluetoothAdapter.EXTRA_STATE, -1);
                if (state != BluetoothAdapter.STATE_ON)
                    abortCommand();
                reconcile("ADAPTER_EVENT", dock, null, state == BluetoothAdapter.STATE_ON);
            } else if (BluetoothDevice.ACTION_BOND_STATE_CHANGED.equals(intent.getAction())) {
                BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                if (!isTarget(device)) return;
                subscriptionObserved();
                // Preserve BONDING->NONE even if the binder already returns the later state.
                int state = intent.getIntExtra(BluetoothDevice.EXTRA_BOND_STATE, PairingPolicy.UNKNOWN_BOND);
                if (state == BluetoothDevice.BOND_BONDING) sawBonding = true;
                if (state == BluetoothDevice.BOND_NONE)
                    unbondReason = intent.getIntExtra("android.bluetooth.device.extra.REASON", -1);
                reconcile("BOND_EVENT", dock, state, null);
            } else if (BluetoothDevice.ACTION_PAIRING_REQUEST.equals(intent.getAction()) ||
                    BluetoothDevice.ACTION_ACL_CONNECTED.equals(intent.getAction())) {
                BluetoothDevice device = intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                if (!isTarget(device)) return;
                subscriptionObserved();
                sawPeer = true;
                if (BluetoothDevice.ACTION_PAIRING_REQUEST.equals(intent.getAction())) sawPairingRequest = true;
                log("PEER_EVENT_OBSERVED", "BLUETOOTH_EVENT", "pairing_request=" + sawPairingRequest);
            }
        }
    };

    private PairingCoordinator(Context context, BluetoothAdapter adapter, Path root, Object owner) throws Exception {
        this.context = context; this.adapter = adapter;
        // Every writer uses the controller's existing synchronized rotate-and-append path.
        logOwner = owner; logMethod = owner.getClass().getDeclaredMethod("log", String.class);
        logMethod.setAccessible(true);
        thread.start(); handler = new Handler(thread.getLooper());
        IntentFilter filter = new IntentFilter(BluetoothAdapter.ACTION_STATE_CHANGED);
        filter.addAction(BluetoothDevice.ACTION_BOND_STATE_CHANGED);
        filter.addAction(BluetoothDevice.ACTION_PAIRING_REQUEST);
        filter.addAction(BluetoothDevice.ACTION_ACL_CONNECTED);
        try {
            // System broadcasts must be exported; delivery goes to a running looper.
            context.registerReceiver(receiver, filter, null, handler, Context.RECEIVER_EXPORTED);
        } catch (Throwable problem) {
            closed = true; thread.quitSafely();
            throw problem;
        }
        // SDK37 can silently refuse root registrations. An API return proves no delivery.
        log("REGISTRATION_CALL_RETURNED", "BOOTSTRAP", "subscription_verified=false");
    }
    public static synchronized void start(Context context, BluetoothAdapter adapter, Path root, boolean active, Object owner) {
        if (!active || instance != null) return;
        try { instance = new PairingCoordinator(context, adapter, root, owner); }
        catch (Throwable problem) {
            // Optional companion failure cannot kill existing writing/feedback behavior.
            System.out.println(SystemClock.elapsedRealtime() + " PAIR_COORD reason=START_FAILED error=" + problem.getClass().getSimpleName());
        }
    }
    public static void observe(Object reading) {
        PairingCoordinator current = instance;
        if (current == null || current.closed) return;
        String next = reading == null ? "UNKNOWN" : reading.toString();
        synchronized (current) {
            if (next.equals(current.dock)) return; // Existing tick adds no queries, tasks, or logs.
            current.dock = next;
            if ("DOCKED".equals(next)) current.dockEdgeElapsed = SystemClock.elapsedRealtime();
            if (!"DOCKED".equals(next)) current.abortCommand();
            // Capture the event, rather than coalescing rapid undock/dock into the final value.
            current.handler.post(() -> current.reconcile("PHYSICAL_EDGE", next, null, null));
        }
    }
    public static void identity(String raw) {
        PairingCoordinator current = instance;
        if (current == null || current.closed) return;
        String next = PairingPolicy.normalize(raw);
        if (next.isEmpty() || next.equals(current.coil)) return;
        current.coil = next;
        if (!KNOWN_PEN.equals(next))
            current.log("IDENTITY_MISMATCH_FIXED_TARGET", "COIL_IDENTITY", "known=" + KNOWN_PEN + " coil=" + next);
        current.handler.post(() -> current.reconcile("COIL_IDENTITY"));
    }
    public static synchronized void stop() {
        PairingCoordinator current = instance;
        if (current == null) return;
        instance = null;
        synchronized (current) {
            current.closed = true; current.policy.close(); current.abortCommand();
        }
        current.handler.removeCallbacksAndMessages(null);
        try { current.context.unregisterReceiver(current.receiver); } catch (Throwable ignored) { }
        current.thread.quitSafely(); current.log("CLOSED", "CONTROLLER_EXIT", "");
    }

    private String address() { return PairingPolicy.address(KNOWN_PEN, coil); }
    private int bond(String mac) {
        try {
            if (!mac.isEmpty()) return adapter.getRemoteDevice(mac).getBondState();
            for (BluetoothDevice device : adapter.getBondedDevices())
                if (PEN_NAME.equals(device.getName()) && device.getBondState() == BluetoothDevice.BOND_BONDED)
                    return BluetoothDevice.BOND_BONDED;
            return BluetoothDevice.BOND_NONE;
        } catch (Throwable problem) { return PairingPolicy.UNKNOWN_BOND; }
    }
    private void subscriptionObserved() {
        if (subscriptionObserved) return;
        subscriptionObserved = true;
        log("SUBSCRIBED", "BLUETOOTH_EVENT", "evidence=first_callback");
    }
    private boolean isTarget(BluetoothDevice device) {
        if (device == null) return false;
        try {
            String mac = address();
            return mac.isEmpty() ? PEN_NAME.equals(device.getName()) : mac.equalsIgnoreCase(device.getAddress());
        } catch (Throwable problem) { return false; }
    }
    private void reconcile(String source) {
        reconcile(source, dock, null, null);
    }
    private void reconcile(String source, String sampledDock, Integer sampledBond, Boolean sampledEnabled) {
        if (closed) return;
        long queryStarted = SystemClock.elapsedRealtime();
        boolean enabled;
        try { enabled = sampledEnabled == null ? adapter.isEnabled() : sampledEnabled; }
        catch (Throwable problem) { log("ADAPTER_QUERY_FAILED", source, ""); return; }
        PairingPolicy.Decision decision = policy.update(sampledDock, enabled,
                                                        sampledBond == null ? bond(address()) : sampledBond, KNOWN_PEN, coil,
                                                        SystemClock.elapsedRealtime());
        if (diagnosticGeneration != decision.generation) {
            diagnosticGeneration = decision.generation;
            sawBonding = false; sawPeer = false; sawPairingRequest = false; unbondReason = -1;
        }
        if (decision.reason == PairingPolicy.Reason.BONDING_NO_RETRY ||
                decision.reason == PairingPolicy.Reason.ROUND_DEADLINE_WHILE_BONDING)
            sawBonding = true;
        String reason = decision.reason.name();
        if (decision.reason == PairingPolicy.Reason.PAIRING_FAILED ||
                decision.reason == PairingPolicy.Reason.ROUND_TIMEOUT) {
            // Log observations, rather than guessing that a missing event proves a hardware fault.
            if (unbondReason == 2) reason = "PAIRING_AUTH_REJECTED";
            else if (sawPairingRequest) reason = "PAIRING_FAILED_AFTER_PROMPT";
            else if (sawPeer) reason = "PAIRING_FAILED_AFTER_PEER_EVENT";
            else if (sawBonding) reason = "PAIRING_FAILED_NO_PEER_EVENT";
            else reason = "DELEGATE_NO_BOND_PROGRESS_OBSERVED";
        }
        log(reason, source, "generation=" + decision.generation + " mac=" + decision.mac +
                " query_ms=" + (SystemClock.elapsedRealtime() - queryStarted) + " unbond_reason=" + unbondReason);
        handler.removeCallbacks(retry); handler.removeCallbacks(deadline);
        if (decision.retryAt >= 0)
            handler.postDelayed(retry, Math.max(0, decision.retryAt - SystemClock.elapsedRealtime()));
        if (decision.deadline >= 0)
            handler.postDelayed(deadline, Math.max(0, decision.deadline - SystemClock.elapsedRealtime()));
        if (!decision.send) {
            if (!policy.permits(decision.generation)) abortCommand();
            return;
        }
        new Thread(() -> dispatch(decision), "pen-pair-command").start();
    }
    private void dispatch(PairingPolicy.Decision decision) {
        Process running = null;
        try {
            // Read physical/adapter/bond again at the last possible point before spawning am.
            boolean enabled = adapter.isEnabled();
            int currentBond = bond(decision.mac);
            synchronized (this) {
                List<String> revocations = new ArrayList<>();
                if (closed) revocations.add("coordinator_closed");
                String currentDock = dock;
                if (!"DOCKED".equals(currentDock)) revocations.add("dock=" + currentDock);
                String policyBlock = policy.dispatchBlock(decision.generation);
                if (!policyBlock.isEmpty()) revocations.add("policy=" + policyBlock);
                long dispatchNow = SystemClock.elapsedRealtime();
                if (dispatchNow >= decision.deadline)
                    revocations.add("deadline_elapsed_ms=" + (dispatchNow - decision.deadline));
                if (!enabled) revocations.add("adapter_disabled");
                if (currentBond != BluetoothDevice.BOND_NONE)
                    revocations.add("bond_state=" + bondStateName(currentBond));
                if (!revocations.isEmpty()) {
                    log("DISPATCH_REVOKED", "COMMAND", "generation=" + decision.generation +
                            " conditions=" + String.join(";", revocations) +
                            " mac=" + decision.mac + " dock=" + currentDock +
                            " adapter_enabled=" + enabled + " bond_state=" + bondStateName(currentBond));
                    return;
                }
                long sentAt = dispatchNow;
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
    private void abortCommand() {
        Process running = command;
        if (running != null) running.destroy();
    }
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
            // Launcher stdout is the error path; never race a second file writer with rotation.
            System.out.println(SystemClock.elapsedRealtime() + " PAIR_COORD reason=LOG_WRITE_FAILED error=" +
                    problem.getClass().getSimpleName() + " original=" + line);
        }
    }
}
