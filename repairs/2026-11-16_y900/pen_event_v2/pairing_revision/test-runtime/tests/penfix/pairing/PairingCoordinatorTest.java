package penfix.pairing;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.content.Context;
import android.content.Intent;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.Looper;
import android.os.SystemClock;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.nio.file.StandardOpenOption;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;
import java.util.concurrent.locks.LockSupport;

/** Host-side contracts for the actual penfix.pairing.PairingCoordinator source. */
public final class PairingCoordinatorTest {
    private static final String KNOWN_PEN = "DC:EB:4D:06:AC:79";
    private static final String PEN_NAME = "Lenovo Tab Pen Pro 2";
    private static final String OTHER_PEN = "11:22:33:44:55:66";
    private static final long BASE_TIME = 1_000_000L;
    private static final Path RUNTIME_ROOT = Paths.get("runtime").toAbsolutePath().normalize();

    private PairingCoordinatorTest() { }

    public static void main(String[] args) throws Exception {
        List<Case> cases = Arrays.asList(
                new Case("registration-and-running-looper", PairingCoordinatorTest::registrationAndRunningLooper),
                new Case("stable-dock-is-query-and-task-free", PairingCoordinatorTest::stableDockIsQueryAndTaskFree),
                new Case("rapid-undock-dock-keeps-both-edges", PairingCoordinatorTest::rapidUndockDockKeepsBothEdges),
                new Case("bonded-never-runs-pairing-command", PairingCoordinatorTest::bondedNeverRunsPairingCommand),
                new Case("bluetooth-off-on-preserves-docked-request", PairingCoordinatorTest::bluetoothOffOnPreservesDockedRequest),
                new Case("stop-unregisters-and-removes-timers", PairingCoordinatorTest::stopUnregistersAndRemovesTimers),
                new Case("bond-snapshot-bonding-none-stops-resend", PairingCoordinatorTest::bondSnapshotBondingNoneStopsResend),
                new Case("bonding-deadline-then-bonded-is-success", PairingCoordinatorTest::bondingDeadlineThenBondedIsSuccess),
                new Case("bonding-deadline-then-none-remains-failure", PairingCoordinatorTest::bondingDeadlineThenNoneRemainsFailure),
                new Case("bonding-deadline-query-loss-then-bonded-is-success", PairingCoordinatorTest::bondingDeadlineQueryLossThenBondedIsSuccess),
                new Case("dispatch-revocation-lists-live-conditions", PairingCoordinatorTest::dispatchRevocationListsLiveConditions),
                new Case("controller-log-rotation-shares-owner-monitor", PairingCoordinatorTest::controllerLogRotationSharesOwnerMonitor),
                new Case("subscription-requires-real-callback", PairingCoordinatorTest::subscriptionRequiresRealCallback),
                new Case("diagnostic-no-bond-progress", PairingCoordinatorTest::diagnosticNoBondProgress),
                new Case("unknown-bond-at-deadline-clears-timers", PairingCoordinatorTest::unknownBondAtDeadlineClearsTimers),
                new Case("diagnostic-peer-event-failure", PairingCoordinatorTest::diagnosticPeerEventFailure),
                new Case("diagnostic-prompt-failure", PairingCoordinatorTest::diagnosticPromptFailure),
                new Case("diagnostic-auth-rejected", PairingCoordinatorTest::diagnosticAuthRejected),
                new Case("identity-mismatch-is-diagnostic-only", PairingCoordinatorTest::identityMismatchIsDiagnosticOnly));

        int passed = 0;
        int failed = 0;
        int assertions = 0;
        long started = System.nanoTime();
        for (Case testCase : cases) {
            Checks checks = new Checks();
            System.out.println("TEST " + testCase.name);
            try {
                testCase.body.run(checks);
                System.out.println("PASS " + testCase.name + " assertions=" + checks.count);
                passed++;
            } catch (Throwable problem) {
                failed++;
                System.out.println("FAIL " + testCase.name + " assertions=" + checks.count);
                problem.printStackTrace(System.out);
            } finally {
                assertions += checks.count;
            }
        }
        long elapsedMs = TimeUnit.NANOSECONDS.toMillis(System.nanoTime() - started);
        System.out.println("SUMMARY tests=" + cases.size() + " passed=" + passed
                + " failed=" + failed + " assertions=" + assertions + " elapsed_ms=" + elapsedMs);
        if (failed != 0) System.exit(1);
    }

    private static void registrationAndRunningLooper(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("registration")) {
            Context.Registration registration = fixture.registration();
            List<String> actions = registration.filter.actionsForTest();
            checks.equal(4, actions.size(), "exact subscription count");
            checks.isTrue(actions.contains(BluetoothAdapter.ACTION_STATE_CHANGED), "adapter state subscribed");
            checks.isTrue(actions.contains(BluetoothDevice.ACTION_BOND_STATE_CHANGED), "bond state subscribed");
            checks.isTrue(actions.contains(BluetoothDevice.ACTION_PAIRING_REQUEST), "pairing request subscribed");
            checks.isTrue(actions.contains(BluetoothDevice.ACTION_ACL_CONNECTED), "ACL connected subscribed");
            checks.equal(Context.RECEIVER_EXPORTED, registration.flags, "exported receiver flag");
            checks.equal(1, fixture.context.registerCallCountForTest(), "registered once");

            Handler handler = registration.handler;
            Looper looper = handler.getLooper();
            CountDownLatch ran = new CountDownLatch(1);
            AtomicReference<Thread> callbackThread = new AtomicReference<>();
            AtomicReference<String> callbackName = new AtomicReference<>();
            boolean posted = handler.post(() -> {
                callbackThread.set(Thread.currentThread());
                callbackName.set(Thread.currentThread().getName());
                ran.countDown();
            });
            checks.isTrue(posted, "probe accepted by looper");
            checks.isTrue(ran.await(2, TimeUnit.SECONDS), "probe ran on the registered looper");
            checks.isTrue(callbackThread.get() != Thread.currentThread(), "looper uses a worker thread");
            checks.equal("pen-pair-events", callbackName.get(), "HandlerThread name");
            checks.isTrue(looper.getThread().isAlive(), "looper thread remains alive");
        }
    }

    private static void subscriptionRequiresRealCallback(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("subscription-callback-proof")) {
            checks.equal(0, fixture.log.countContaining("reason=SUBSCRIBED "),
                    "a returned registration call cannot claim successful subscription");
            fixture.sendAdapterEvent(BluetoothAdapter.STATE_ON);
            String subscribed = fixture.log.awaitEvent("SUBSCRIBED", "BLUETOOTH_EVENT");
            checks.isTrue(subscribed.contains("evidence=first_callback"),
                    "subscription evidence names its actual callback");
            fixture.log.awaitEvent("DOCK_UNKNOWN", "ADAPTER_EVENT");
            fixture.sendAdapterEvent(BluetoothAdapter.STATE_ON);
            settle(20);
            checks.equal(1, fixture.log.countContaining("reason=SUBSCRIBED "),
                    "the first real callback is recorded only once");
        }
    }

    private static void stableDockIsQueryAndTaskFree(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("stable-dock")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            fixture.log.awaitEvent("DELEGATE_DISPATCHING", "COMMAND");

            Handler handler = fixture.registration().handler;
            int enabledQueries = fixture.adapter.enabledQueryCountForTest();
            int remoteQueries = fixture.adapter.remoteDeviceQueryCountForTest();
            int bondedSetQueries = fixture.adapter.bondedSetQueryCountForTest();
            int posts = handler.totalPostCountForTest();
            int pending = handler.pendingCountForTest();
            int delayed = handler.delayedPostCountForTest();
            int logLines = fixture.log.lineCount();

            for (int i = 0; i < 20; i++) PairingCoordinator.observe("DOCKED");

            checks.equal(enabledQueries, fixture.adapter.enabledQueryCountForTest(), "stable dock adds no adapter query");
            checks.equal(remoteQueries, fixture.adapter.remoteDeviceQueryCountForTest(), "stable dock adds no device query");
            checks.equal(bondedSetQueries, fixture.adapter.bondedSetQueryCountForTest(), "stable dock adds no bonded-set query");
            checks.equal(posts, handler.totalPostCountForTest(), "stable dock adds no handler task");
            checks.equal(pending, handler.pendingCountForTest(), "stable dock adds no pending task");
            checks.equal(delayed, handler.delayedPostCountForTest(), "stable dock adds no timer");
            checks.equal(logLines, fixture.log.lineCount(), "stable dock adds no log line");
        }
    }

    private static void rapidUndockDockKeepsBothEdges(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("rapid-edges")) {
            Handler handler = fixture.registration().handler;
            Looper looper = handler.getLooper();
            looper.pauseForTest();
            try {
                PairingCoordinator.observe("UNDOCKED");
                PairingCoordinator.observe("DOCKED");
                checks.equal(2, handler.pendingCountForTest(), "both physical edges queued before execution");
            } finally {
                looper.resumeForTest();
            }

            fixture.log.awaitSourceCount("PHYSICAL_EDGE", 2);
            List<String> physical = fixture.log.sourceLines("PHYSICAL_EDGE");
            checks.equal(2, physical.size(), "both event snapshots retained");
            checks.equal("UNDOCKED", logField(physical.get(0), "reason"), "first queued edge is undock");
            checks.equal("REQUEST_KNOWN", logField(physical.get(1), "reason"), "second queued edge is dock");
            checks.isTrue(physical.get(0).contains(" query_ms="), "event log includes query_ms");
            checks.isTrue(physical.get(1).contains(" query_ms="), "dock event log includes query_ms");
            fixture.log.awaitEvent("DELEGATE_DISPATCHING", "COMMAND");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            checks.equal(1, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "one command after two snapshots");
        }
    }

    private static void bondedNeverRunsPairingCommand(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("already-bonded")) {
            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDED);
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("ALREADY_BONDED", "PHYSICAL_EDGE");

            fixture.sendAdapterEvent(BluetoothAdapter.STATE_ON);
            fixture.log.awaitEventCount("ALREADY_BONDED", "ADAPTER_EVENT", 1);

            fixture.sendBondEvent(BluetoothDevice.BOND_BONDED);
            fixture.log.awaitEventCount("ALREADY_BONDED", "BOND_EVENT", 1);

            PairingCoordinator.observe("UNDOCKED");
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEventCount("ALREADY_BONDED", "PHYSICAL_EDGE", 2);

            settle(30);
            checks.equal(0, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "no pairing dispatch");
            checks.equal(0, fixture.log.countContaining("reason=DELEGATE_COMMAND_FAILED "), "no command failure path");
            checks.equal(0, fixture.log.countContaining("reason=REQUEST_KNOWN "), "bonded never requests");
            checks.equal(0, fixture.registration().handler.pendingCountForTest(), "bonded leaves no timers");
            checks.isTrue(fixture.adapter.remoteDeviceQueryCountForTest() > 0, "bond state was queried");
        }
    }

    private static void bluetoothOffOnPreservesDockedRequest(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("bt-off-on")) {
            fixture.adapter.setEnabledForTest(false);
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("BLUETOOTH_OFF", "PHYSICAL_EDGE");
            checks.equal(0, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "no dispatch while off");

            fixture.adapter.setEnabledForTest(true);
            fixture.sendAdapterEvent(BluetoothAdapter.STATE_OFF);
            fixture.log.awaitEventCount("BLUETOOTH_OFF", "ADAPTER_EVENT", 1);
            checks.equal(0, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "),
                    "OFF snapshot wins over a later true binder value");

            fixture.sendAdapterEvent(BluetoothAdapter.STATE_ON);
            fixture.log.awaitEvent("REQUEST_KNOWN", "ADAPTER_EVENT");
            String dispatching = fixture.log.awaitEvent("DELEGATE_DISPATCHING", "COMMAND");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            checks.isTrue(dispatching.contains(" dock_to_dispatch_ms=0"), "dispatch timing recorded");
            checks.equal(1, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "one real dispatch attempt");
            checks.isTrue(fixture.log.contains("reason=DELEGATE_COMMAND_FAILED source=COMMAND error=IOException"),
                    "absent host /system/bin/am failed before request execution");
            checks.isTrue(!Files.exists(Paths.get("/system/bin/am")), "host Android am path is absent");
        }
    }

    private static void stopUnregistersAndRemovesTimers(Checks checks) throws Exception {
        Fixture fixture = new Fixture("stop-cleanup");
        Context.Registration registration = fixture.registration();
        Handler handler = registration.handler;
        HandlerThread thread = (HandlerThread) handler.getLooper().getThread();
        try {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            checks.isTrue(handler.pendingCountForTest() >= 1, "round deadline timer is pending");
            checks.isTrue(handler.delayedPostCountForTest() >= 1, "delayed timer was posted");

            PairingCoordinator.stop();
            checks.isTrue(fixture.context.registrationForTest() == null, "receiver registration removed");
            checks.equal(1, fixture.context.unregisterCallCountForTest(), "receiver unregistered once");
            checks.equal(0, handler.pendingCountForTest(), "all coordinator timers removed");
            checks.isTrue(thread.awaitTerminationForTest(2000), "looper thread exited");
            checks.isTrue(fixture.log.contains("reason=CLOSED source=CONTROLLER_EXIT"), "close is logged");

            int postsAfterStop = handler.totalPostCountForTest();
            int linesAfterStop = fixture.log.lineCount();
            PairingCoordinator.observe("UNDOCKED");
            SystemClock.advanceForTest(100_000);
            settle(30);
            checks.equal(postsAfterStop, handler.totalPostCountForTest(), "stopped coordinator accepts no tasks");
            checks.equal(linesAfterStop, fixture.log.lineCount(), "stopped coordinator emits no timer callback");
        } finally {
            fixture.close();
        }
    }

    private static void bondSnapshotBondingNoneStopsResend(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("bond-snapshot")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            int dispatches = fixture.log.countContaining("reason=DELEGATE_DISPATCHING ");
            int remoteQueries = fixture.adapter.remoteDeviceQueryCountForTest();
            int bondQueries = fixture.device.bondStateQueryCountForTest();

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_NONE);
            fixture.sendBondEvent(BluetoothDevice.BOND_BONDING);
            fixture.log.awaitEvent("BONDING_NO_RETRY", "BOND_EVENT");
            checks.equal(BluetoothDevice.BOND_NONE, fixture.device.peekBondStateForTest(), "query remains NONE");
            checks.equal(remoteQueries, fixture.adapter.remoteDeviceQueryCountForTest(), "BONDING event uses snapshot");
            checks.equal(bondQueries, fixture.device.bondStateQueryCountForTest(), "BONDING avoids later binder read");
            checks.equal(1, fixture.registration().handler.pendingCountForTest(),
                    "BONDING keeps only the one-shot round deadline");
            checks.equal(dispatches, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "),
                    "BONDING itself sends nothing");

            fixture.sendBondEvent(BluetoothDevice.BOND_NONE);
            String failure = fixture.log.awaitEvent("PAIRING_FAILED_NO_PEER_EVENT", "BOND_EVENT");
            checks.isTrue(failure.contains(" unbond_reason=-1"), "missing reason logs -1");
            checks.equal(BluetoothDevice.BOND_NONE, fixture.device.peekBondStateForTest(), "NONE query also remains NONE");
            checks.equal(remoteQueries, fixture.adapter.remoteDeviceQueryCountForTest(), "NONE event uses snapshot");
            checks.equal(bondQueries, fixture.device.bondStateQueryCountForTest(), "NONE avoids later binder read");
            checks.equal(dispatches, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "no resend after pair failure");
            checks.equal(0, fixture.registration().handler.pendingCountForTest(), "failure leaves no retry timer");

            SystemClock.advanceForTest(60_000);
            settle(30);
            checks.equal(dispatches, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "clock advance causes no resend");
            checks.equal(0, fixture.log.countContaining(" source=RETRY_DEADLINE "), "no retry callback");
            checks.equal(0, fixture.log.countContaining(" source=ROUND_DEADLINE "), "no round-deadline callback");
        }
    }

    private static void bondingDeadlineThenBondedIsSuccess(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("bonding-deadline-bonded")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            int dispatches = fixture.log.countContaining("reason=DELEGATE_DISPATCHING ");

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDING);
            fixture.sendBondEvent(BluetoothDevice.BOND_BONDING);
            fixture.log.awaitEvent("BONDING_NO_RETRY", "BOND_EVENT");
            SystemClock.advanceForTest(PairingPolicy.ROUND_TIMEOUT_MS);

            String expired = fixture.log.awaitEvent("ROUND_DEADLINE_WHILE_BONDING", "ROUND_DEADLINE");
            checks.isTrue(expired.contains(" query_ms="), "bonding deadline remains a concrete observation");
            checks.equal(0, fixture.registration().handler.pendingCountForTest(),
                    "expired BONDING clears the one-shot deadline");

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDED);
            fixture.sendBondEvent(BluetoothDevice.BOND_BONDED);
            fixture.log.awaitEvent("PAIRING_SUCCEEDED", "BOND_EVENT");
            checks.equal(0, fixture.log.countContaining("reason=ALREADY_BONDED "),
                    "late BONDED is credited to this attachment");
            checks.equal(dispatches, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "),
                    "expired BONDING does not resend");
            checks.equal(0, fixture.registration().handler.pendingCountForTest(),
                    "successful late BONDED leaves no timer");
        }
    }

    private static void bondingDeadlineThenNoneRemainsFailure(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("bonding-deadline-none")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            int dispatches = fixture.log.countContaining("reason=DELEGATE_DISPATCHING ");

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDING);
            fixture.sendBondEvent(BluetoothDevice.BOND_BONDING);
            fixture.log.awaitEvent("BONDING_NO_RETRY", "BOND_EVENT");
            SystemClock.advanceForTest(PairingPolicy.ROUND_TIMEOUT_MS);
            fixture.log.awaitEvent("ROUND_DEADLINE_WHILE_BONDING", "ROUND_DEADLINE");
            int deadlineCallbacks = fixture.log.countContaining(" source=ROUND_DEADLINE ");

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_NONE);
            fixture.sendBondEvent(BluetoothDevice.BOND_NONE);
            String failure = fixture.log.awaitEvent("PAIRING_FAILED_NO_PEER_EVENT", "BOND_EVENT");
            checks.isTrue(failure.contains(" unbond_reason=-1"), "NONE failure keeps existing diagnostics");
            checks.equal(0, fixture.registration().handler.pendingCountForTest(),
                    "late NONE leaves no retry timer");
            checks.equal(dispatches, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "),
                    "late NONE does not resend");
            SystemClock.advanceForTest(60_000);
            settle(30);
            checks.equal(deadlineCallbacks, fixture.log.countContaining(" source=ROUND_DEADLINE "),
                    "expired round produces no second deadline callback");
        }
    }

    private static void bondingDeadlineQueryLossThenBondedIsSuccess(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("bonding-deadline-query-loss")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            int dispatches = fixture.log.countContaining("reason=DELEGATE_DISPATCHING ");

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDING);
            fixture.sendBondEvent(BluetoothDevice.BOND_BONDING);
            fixture.log.awaitEvent("BONDING_NO_RETRY", "BOND_EVENT");
            fixture.device.setBondStateForTest(-1);
            SystemClock.advanceForTest(PairingPolicy.ROUND_TIMEOUT_MS);

            fixture.log.awaitEvent("ROUND_DEADLINE_WHILE_BONDING", "ROUND_DEADLINE");
            checks.equal(0, fixture.registration().handler.pendingCountForTest(),
                    "unknown bond during expired BONDING leaves no callback loop");
            int queries = fixture.device.bondStateQueryCountForTest();
            SystemClock.advanceForTest(5_000);
            settle(30);
            checks.equal(queries, fixture.device.bondStateQueryCountForTest(),
                    "query loss after the deadline does not trigger more binder reads");
            checks.equal(1, fixture.log.countContaining(" source=ROUND_DEADLINE "),
                    "BONDING deadline callback executes exactly once");
            checks.equal(0, fixture.log.countContaining("reason=ALREADY_BONDED "),
                    "success is not preclassified while only binder is lost");

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDED);
            fixture.sendBondEvent(BluetoothDevice.BOND_BONDED);
            fixture.log.awaitEvent("PAIRING_SUCCEEDED", "BOND_EVENT");
            checks.equal(0, fixture.log.countContaining("reason=ALREADY_BONDED "),
                    "event BONDED after query loss is this round's success");
            checks.equal(dispatches, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "),
                    "query loss then BONDED sends nothing");
        }
    }

    private static void dispatchRevocationListsLiveConditions(Checks checks) throws Exception {
        CountDownLatch releaseDispatch = new CountDownLatch(1);
        try (Fixture fixture = new Fixture("dispatch-revoked-conditions")) {
            try {
                CountDownLatch dispatchEntered = new CountDownLatch(1);
                fixture.adapter.gateEnabledQueryForTest(2, dispatchEntered, releaseDispatch);
                PairingCoordinator.observe("DOCKED");
                fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
                checks.isTrue(dispatchEntered.await(2, TimeUnit.SECONDS), "dispatch preflight reached the gate");

                PairingCoordinator.observe("UNDOCKED");
                fixture.log.awaitEvent("UNDOCKED", "PHYSICAL_EDGE");
                fixture.device.setBondStateForTest(-1);
                releaseDispatch.countDown();

                String revoked = fixture.log.awaitEvent("DISPATCH_REVOKED", "COMMAND");
                checks.isTrue(revoked.contains(" conditions="), "revocation names its conditions");
                checks.isTrue(revoked.contains("dock=UNDOCKED"), "physical revocation is explicit");
                checks.isTrue(revoked.contains("policy=generation_mismatch"), "policy revocation is explicit");
                checks.isTrue(revoked.contains("bond_state=UNKNOWN(-1)"), "unknown bond query is explicit");
                checks.equal(0, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "),
                        "revoked dispatch remains unsent");
            } finally {
                releaseDispatch.countDown();
            }
        }
    }

    private static void controllerLogRotationSharesOwnerMonitor(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("controller-log-rotation")) {
            synchronized (fixture.logOwner) {
                Files.write(fixture.root.resolve("controller.log"), new byte[262145]);
                PairingCoordinator.observe("DOCKED");
                settle(20);
                checks.equal(262145L, Files.size(fixture.root.resolve("controller.log")),
                        "coordinator cannot bypass the existing owner lock");
                checks.isTrue(!Files.exists(fixture.root.resolve("controller.log.1")),
                        "coordinator cannot rotate while the owner monitor is held");
                fixture.logOwner.log("STATE generation=1 controller_rotation=1");
            }
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            checks.equal(262145L, Files.size(fixture.root.resolve("controller.log.1")),
                    "the closed old file receives no coordinator writes");
            String current = Files.readString(fixture.root.resolve("controller.log"));
            checks.isTrue(current.contains("STATE generation=1 controller_rotation=1"),
                    "existing controller line is retained in the current file");
            checks.isTrue(current.contains("PAIR_COORD reason=REQUEST_KNOWN"),
                    "coordinator line follows the same rotation into the current file");
        }
    }

    private static void unknownBondAtDeadlineClearsTimers(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("unknown-bond-deadline")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            fixture.device.setBondStateForTest(-1);
            SystemClock.advanceForTest(45000);
            fixture.log.awaitEvent("DELEGATE_NO_BOND_PROGRESS_OBSERVED", "ROUND_DEADLINE");
            checks.equal(0, fixture.registration().handler.pendingCountForTest(), "expired unknown bond leaves no timers");
            int queries = fixture.device.bondStateQueryCountForTest();
            SystemClock.advanceForTest(2000);
            settle(30);
            checks.equal(queries, fixture.device.bondStateQueryCountForTest(), "no immediate query loop after deadline");
            checks.equal(1, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "no new attempt after query loss");
            checks.equal(1, fixture.log.countContaining(" source=ROUND_DEADLINE "), "deadline callback executes once");
        }
    }

    private static void diagnosticNoBondProgress(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("diag-no-progress")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            int dispatches = fixture.log.countContaining("reason=DELEGATE_DISPATCHING ");
            SystemClock.advanceForTest(PairingPolicy.ROUND_TIMEOUT_MS);
            String line = fixture.log.awaitEvent("DELEGATE_NO_BOND_PROGRESS_OBSERVED", "ROUND_DEADLINE");
            checks.isTrue(line.contains(" query_ms="), "timeout diagnostic records query_ms");
            checks.equal(dispatches, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "timeout does not resend");
        }
    }

    private static void diagnosticPeerEventFailure(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("diag-peer")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");

            fixture.sendPeerEvent(BluetoothDevice.ACTION_ACL_CONNECTED);
            String observed = fixture.log.awaitEvent("PEER_EVENT_OBSERVED", "BLUETOOTH_EVENT");
            checks.isTrue(observed.contains(" pairing_request=false"), "ACL event classified as peer");

            fixture.sendBondEvent(BluetoothDevice.BOND_BONDING);
            fixture.log.awaitEvent("BONDING_NO_RETRY", "BOND_EVENT");
            fixture.sendBondEvent(BluetoothDevice.BOND_NONE);
            fixture.log.awaitEvent("PAIRING_FAILED_AFTER_PEER_EVENT", "BOND_EVENT");
            checks.equal(1, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "peer failure does not resend");
        }
    }

    private static void diagnosticPromptFailure(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("diag-prompt")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");

            fixture.sendPeerEvent(BluetoothDevice.ACTION_PAIRING_REQUEST);
            String observed = fixture.log.awaitEvent("PEER_EVENT_OBSERVED", "BLUETOOTH_EVENT");
            checks.isTrue(observed.contains(" pairing_request=true"), "pairing request is separately recorded");

            fixture.sendBondEvent(BluetoothDevice.BOND_BONDING);
            fixture.log.awaitEvent("BONDING_NO_RETRY", "BOND_EVENT");
            fixture.sendBondEvent(BluetoothDevice.BOND_NONE);
            fixture.log.awaitEvent("PAIRING_FAILED_AFTER_PROMPT", "BOND_EVENT");
            checks.equal(1, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "prompt failure does not resend");
        }
    }

    private static void diagnosticAuthRejected(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("diag-auth")) {
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");

            fixture.sendBondEvent(BluetoothDevice.BOND_BONDING);
            fixture.log.awaitEvent("BONDING_NO_RETRY", "BOND_EVENT");
            fixture.sendBondEventWithReason(BluetoothDevice.BOND_NONE, 2);
            String rejected = fixture.log.awaitEvent("PAIRING_AUTH_REJECTED", "BOND_EVENT");
            checks.isTrue(rejected.contains(" unbond_reason=2"), "authentication reason is preserved");
            checks.equal(1, fixture.log.countContaining("reason=DELEGATE_DISPATCHING "), "auth rejection does not resend");
        }
    }

    private static void identityMismatchIsDiagnosticOnly(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("identity-diagnostic")) {
            PairingCoordinator.identity(OTHER_PEN);
            String mismatch = fixture.log.awaitEvent("IDENTITY_MISMATCH_FIXED_TARGET", "COIL_IDENTITY");
            checks.isTrue(mismatch.contains("known=" + KNOWN_PEN), "fixed target is logged");
            checks.isTrue(mismatch.contains("coil=" + OTHER_PEN), "mismatching coil identity is logged");

            PairingCoordinator.observe("DOCKED");
            String request = fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            checks.isTrue(request.contains("mac=" + KNOWN_PEN), "diagnostic does not replace production target");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
        }
    }

    private static void settle(long millis) {
        LockSupport.parkNanos(TimeUnit.MILLISECONDS.toNanos(millis));
        Thread.yield();
    }

    private static String logField(String line, String name) {
        String marker = " " + name + "=";
        int start = line.indexOf(marker);
        if (start < 0) return "";
        start += marker.length();
        int end = line.indexOf(' ', start);
        return end < 0 ? line.substring(start) : line.substring(start, end);
    }

    @FunctionalInterface
    private interface TestBody {
        void run(Checks checks) throws Exception;
    }

    private static final class Case {
        final String name;
        final TestBody body;

        Case(String name, TestBody body) {
            this.name = name;
            this.body = body;
        }
    }

    private static final class Checks {
        int count;

        void isTrue(boolean condition, String message) {
            count++;
            if (!condition) throw new AssertionError(message);
        }

        void equal(Object expected, Object actual, String message) {
            count++;
            if (!expected.equals(actual))
                throw new AssertionError(message + ": expected=" + expected + " actual=" + actual);
        }
    }

    /** The existing ROM controller's log contract: one monitor owns rotation and append. */
    private static final class ControllerLogFixture {
        final Path root;
        ControllerLogFixture(Path root) { this.root = root; }
        private synchronized void log(String text) throws IOException {
            Path file = root.resolve("controller.log");
            if (Files.exists(file) && Files.size(file) > 262144)
                Files.move(file, root.resolve("controller.log.1"), StandardCopyOption.REPLACE_EXISTING);
            Files.write(file, (SystemClock.elapsedRealtime() + " " + text + "\n").getBytes(StandardCharsets.UTF_8),
                    StandardOpenOption.CREATE, StandardOpenOption.APPEND);
        }
    }

    private static final class Fixture implements AutoCloseable {
        final Path root;
        final Context context;
        final BluetoothAdapter adapter;
        final BluetoothDevice device;
        final LogProbe log;
        final ControllerLogFixture logOwner;
        private final HandlerThread pairingThread;

        Fixture(String name) throws Exception {
            PairingCoordinator.stop();
            SystemClock.setForTest(BASE_TIME);
            Files.createDirectories(RUNTIME_ROOT);
            root = RUNTIME_ROOT.resolve(name + "-" + System.nanoTime());
            Files.createDirectories(root);
            context = new Context();
            adapter = new BluetoothAdapter(true);
            device = adapter.addDeviceForTest(KNOWN_PEN, PEN_NAME, BluetoothDevice.BOND_NONE);
            logOwner = new ControllerLogFixture(root);
            PairingCoordinator.start(context, adapter, root, true, logOwner);
            Context.Registration registration = context.registrationForTest();
            if (registration == null) throw new AssertionError("PairingCoordinator.start did not register");
            pairingThread = (HandlerThread) registration.handler.getLooper().getThread();
            log = new LogProbe(root.resolve("controller.log"));
            log.awaitContains("reason=REGISTRATION_CALL_RETURNED source=BOOTSTRAP");
        }

        Context.Registration registration() {
            Context.Registration current = context.registrationForTest();
            if (current == null) throw new AssertionError("receiver is not registered");
            return current;
        }

        void sendAdapterEvent(int state) {
            Intent intent = new Intent(BluetoothAdapter.ACTION_STATE_CHANGED);
            intent.putExtra(BluetoothAdapter.EXTRA_STATE, state);
            context.sendBroadcastForTest(intent);
        }

        void sendBondEvent(int state) {
            Intent intent = new Intent(BluetoothDevice.ACTION_BOND_STATE_CHANGED);
            intent.putExtra(BluetoothDevice.EXTRA_DEVICE, device);
            intent.putExtra(BluetoothDevice.EXTRA_BOND_STATE, state);
            context.sendBroadcastForTest(intent);
        }

        void sendBondEventWithReason(int state, int reason) {
            Intent intent = new Intent(BluetoothDevice.ACTION_BOND_STATE_CHANGED);
            intent.putExtra(BluetoothDevice.EXTRA_DEVICE, device);
            intent.putExtra(BluetoothDevice.EXTRA_BOND_STATE, state);
            intent.putExtra(BluetoothDevice.EXTRA_REASON, reason);
            context.sendBroadcastForTest(intent);
        }

        void sendPeerEvent(String action) {
            Intent intent = new Intent(action);
            intent.putExtra(BluetoothDevice.EXTRA_DEVICE, device);
            context.sendBroadcastForTest(intent);
        }

        @Override
        public void close() {
            PairingCoordinator.stop();
            if (pairingThread.isAlive()) {
                try {
                    pairingThread.awaitTerminationForTest(2000);
                } catch (InterruptedException interrupted) {
                    Thread.currentThread().interrupt();
                    throw new RuntimeException("interrupted while closing fixture", interrupted);
                }
            }
            SystemClock.setForTest(BASE_TIME);
        }
    }

    private static final class LogProbe {
        private static final long TIMEOUT_MS = 3_000;
        private final Path file;

        LogProbe(Path file) {
            this.file = file;
        }

        List<String> lines() {
            try {
                return Files.exists(file) ? Files.readAllLines(file) : new ArrayList<>();
            } catch (IOException problem) {
                throw new RuntimeException("cannot read " + file, problem);
            }
        }

        int lineCount() {
            return lines().size();
        }

        boolean contains(String fragment) {
            for (String line : lines()) if (line.contains(fragment)) return true;
            return false;
        }

        int countContaining(String fragment) {
            int count = 0;
            for (String line : lines()) if (line.contains(fragment)) count++;
            return count;
        }

        List<String> sourceLines(String source) {
            List<String> result = new ArrayList<>();
            for (String line : lines()) if (source.equals(logField(line, "source"))) result.add(line);
            return result;
        }

        String awaitContains(String fragment) {
            long deadline = System.nanoTime() + TimeUnit.MILLISECONDS.toNanos(TIMEOUT_MS);
            while (System.nanoTime() < deadline) {
                for (String line : lines()) if (line.contains(fragment)) return line;
                settle(5);
            }
            throw new AssertionError("timed out waiting for log fragment: " + fragment + "\n" + dump());
        }

        String awaitEvent(String reason, String source) {
            return awaitEventCount(reason, source, 1);
        }

        String awaitEventCount(String reason, String source, int expectedCount) {
            long deadline = System.nanoTime() + TimeUnit.MILLISECONDS.toNanos(TIMEOUT_MS);
            while (System.nanoTime() < deadline) {
                String match = null;
                int count = 0;
                for (String line : lines()) {
                    if (reason.equals(logField(line, "reason")) && source.equals(logField(line, "source"))) {
                        match = line;
                        count++;
                    }
                }
                if (count >= expectedCount) return match;
                settle(5);
            }
            throw new AssertionError("timed out waiting for " + reason + " source=" + source
                    + " count>=" + expectedCount + "\n" + dump());
        }

        void awaitSourceCount(String source, int expectedCount) {
            long deadline = System.nanoTime() + TimeUnit.MILLISECONDS.toNanos(TIMEOUT_MS);
            while (System.nanoTime() < deadline) {
                if (sourceLines(source).size() >= expectedCount) return;
                settle(5);
            }
            throw new AssertionError("timed out waiting for source=" + source + " count>="
                    + expectedCount + "\n" + dump());
        }

        private String dump() {
            return String.join("\n", lines());
        }
    }
}
