package penfix.pairing;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.content.Context;
import android.os.Handler;
import android.os.HandlerThread;
import android.os.Looper;
import android.os.SystemClock;
import java.io.IOException;
import java.lang.reflect.Field;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.nio.file.StandardOpenOption;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicReference;
import java.util.concurrent.locks.LockSupport;

/** Host-side contracts for the actual no-broadcast penfix.pairing.PairingCoordinator. */
public final class PairingCoordinatorTest {
    private static final String KNOWN_PEN = "DC:EB:4D:06:AC:79";
    private static final String OTHER_PEN = "11:22:33:44:55:66";
    private static final long BASE_TIME = 1_000_000L;
    private static final Path RUNTIME_ROOT = Paths.get("runtime").toAbsolutePath().normalize();

    private PairingCoordinatorTest() { }

    public static void main(String[] args) throws Exception {
        List<Case> cases = Arrays.asList(
                new Case("no-broadcast-ready-and-real-thread", PairingCoordinatorTest::noBroadcastReadyAndRealThread),
                new Case("stable-dock-is-query-task-and-log-free", PairingCoordinatorTest::stableDockIsQueryTaskAndLogFree),
                new Case("rapid-undock-dock-keeps-both-edges", PairingCoordinatorTest::rapidUndockDockKeepsBothEdges),
                new Case("bonded-never-runs-pairing-command", PairingCoordinatorTest::bondedNeverRunsPairingCommand),
                new Case("bluetooth-off-consumes-attachment-qualification", PairingCoordinatorTest::bluetoothOffConsumesAttachmentQualification),
                new Case("stop-clears-single-timer-and-thread", PairingCoordinatorTest::stopClearsSingleTimerAndThread),
                new Case("physical-revision-revokes-stale-dispatch", PairingCoordinatorTest::physicalRevisionRevokesStaleDispatch),
                new Case("dispatch-revocation-lists-live-conditions", PairingCoordinatorTest::dispatchRevocationListsLiveConditions),
                new Case("result-checkpoints-are-exactly-bounded", PairingCoordinatorTest::resultCheckpointsAreExactlyBounded),
                new Case("unknown-bond-at-deadline-does-not-spin", PairingCoordinatorTest::unknownBondAtDeadlineDoesNotSpin),
                new Case("rapid-bonding-none-unobserved-is-no-progress", PairingCoordinatorTest::rapidBondingNoneUnobservedIsNoProgress),
                new Case("late-bonded-after-deadline-succeeds", PairingCoordinatorTest::lateBondedAfterDeadlineSucceeds),
                new Case("late-none-after-deadline-is-explicit-failure", PairingCoordinatorTest::lateNoneAfterDeadlineIsExplicitFailure),
                new Case("late-query-loss-does-not-spin-then-bonded-succeeds", PairingCoordinatorTest::lateQueryLossDoesNotSpinThenBondedSucceeds),
                new Case("controller-log-rotation-shares-owner-monitor", PairingCoordinatorTest::controllerLogRotationSharesOwnerMonitor),
                new Case("identity-mismatch-keeps-fixed-target", PairingCoordinatorTest::identityMismatchKeepsFixedTarget));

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

    private static void noBroadcastReadyAndRealThread(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("no-broadcast-ready")) {
            Object coordinator = currentCoordinatorForTest();
            Handler handler = privateField(coordinator, "handler", Handler.class);
            HandlerThread thread = privateField(coordinator, "thread", HandlerThread.class);
            Object checkpoint = privateField(coordinator, "checkpoint", Object.class);

            checks.isTrue(checkpoint instanceof Runnable, "single checkpoint Runnable exists");
            checks.equal(handler, fixture.handler, "fixture reads the production Handler");
            checks.equal(thread, fixture.thread, "fixture reads the production HandlerThread");
            checks.equal(0, fixture.context.registerCallCountForTest(), "Context registration is not called");
            checks.isTrue(fixture.context.registrationForTest() == null, "no receiver registration exists");
            checks.equal(0, fixture.context.unregisterCallCountForTest(), "no receiver is unregistered");
            String ready = fixture.log.awaitEvent("COORDINATOR_READY", "BOOTSTRAP");
            checks.isTrue(ready.contains(" bluetooth_broadcasts=unused"), "ready log states broadcasts are unused");
            checks.isTrue(ready.contains(" result_checkpoints=4"), "ready log names four finite checkpoints");
            checks.equal(0, fixture.log.countReason("SUBSCRIBED"), "no subscription truth claim");
            checks.equal(0, fixture.log.countReason("DOCK_EVENT"), "no broadcast dock event path");
            checks.equal(0, fixture.log.countReason("BOND_EVENT"), "no broadcast bond event path");
            checks.equal(0, fixture.log.countReason("PEER_EVENT_OBSERVED"), "no peer broadcast diagnostic");

            CountDownLatch ran = new CountDownLatch(1);
            AtomicReference<Thread> callbackThread = new AtomicReference<>();
            AtomicReference<String> callbackName = new AtomicReference<>();
            boolean posted = handler.post(() -> {
                callbackThread.set(Thread.currentThread());
                callbackName.set(Thread.currentThread().getName());
                ran.countDown();
            });
            checks.isTrue(posted, "probe accepted by production handler");
            checks.isTrue(ran.await(2, TimeUnit.SECONDS), "probe ran on the production looper");
            checks.isTrue(callbackThread.get() != Thread.currentThread(), "looper uses a worker thread");
            checks.equal("pen-pair-events", callbackName.get(), "HandlerThread name remains stable");
            checks.isTrue(thread.isAlive(), "HandlerThread remains alive");
        }
    }

    private static void stableDockIsQueryTaskAndLogFree(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("stable-dock")) {
            fixture.seedKnownIdentity();
            fixture.startRound();

            int enabledQueries = fixture.adapter.enabledQueryCountForTest();
            int remoteQueries = fixture.adapter.remoteDeviceQueryCountForTest();
            int bondedSetQueries = fixture.adapter.bondedSetQueryCountForTest();
            int posts = fixture.handler.totalPostCountForTest();
            int pending = fixture.handler.pendingCountForTest();
            int delayed = fixture.handler.delayedPostCountForTest();
            int logLines = fixture.log.lineCount();

            for (int i = 0; i < 20; i++) {
                PairingCoordinator.observe("DOCKED");
                PairingCoordinator.identity(KNOWN_PEN);
            }
            settle(20);

            checks.equal(enabledQueries, fixture.adapter.enabledQueryCountForTest(), "stable dock adds no adapter query");
            checks.equal(remoteQueries, fixture.adapter.remoteDeviceQueryCountForTest(), "stable dock adds no device query");
            checks.equal(bondedSetQueries, fixture.adapter.bondedSetQueryCountForTest(), "stable dock adds no bonded-set query");
            checks.equal(posts, fixture.handler.totalPostCountForTest(), "stable dock/coil adds no handler task");
            checks.equal(pending, fixture.handler.pendingCountForTest(), "stable dock/coil keeps the existing timer count");
            checks.equal(delayed, fixture.handler.delayedPostCountForTest(), "stable dock/coil adds no timer");
            checks.equal(logLines, fixture.log.lineCount(), "stable dock/coil adds no log line");
        }
    }

    private static void rapidUndockDockKeepsBothEdges(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("rapid-edges")) {
            Handler handler = fixture.handler;
            Looper looper = handler.getLooper();
            looper.pauseForTest();
            try {
                PairingCoordinator.observe("UNDOCKED");
                PairingCoordinator.observe("DOCKED");
                checks.equal(2, handler.pendingCountForTest(), "both physical edges queue before execution");
            } finally {
                looper.resumeForTest();
            }

            fixture.log.awaitSourceCount("PHYSICAL_EDGE", 2);
            List<String> physical = fixture.log.sourceLines("PHYSICAL_EDGE");
            checks.equal(2, physical.size(), "both physical snapshots retained");
            checks.equal("UNDOCKED", logField(physical.get(0), "reason"), "first edge is undock");
            checks.equal("REQUEST_KNOWN", logField(physical.get(1), "reason"), "second edge starts the new round");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            checks.equal(1, fixture.log.countReason("DELEGATE_DISPATCHING"), "one command after two snapshots");
            checks.equal(0, fixture.log.countReason("DISPATCH_REVOKED"), "current revision is not mistaken for stale work");
        }
    }

    private static void bondedNeverRunsPairingCommand(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("already-bonded")) {
            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDED);
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("ALREADY_BONDED", "PHYSICAL_EDGE");
            int queries = fixture.adapter.remoteDeviceQueryCountForTest();

            fixture.seedKnownIdentity();
            PairingCoordinator.observe("DOCKED");
            settle(20);
            checks.equal(queries, fixture.adapter.remoteDeviceQueryCountForTest(), "stable bonded dock is deduplicated");

            PairingCoordinator.observe("UNDOCKED");
            fixture.log.awaitEvent("UNDOCKED", "PHYSICAL_EDGE");
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEventCount("ALREADY_BONDED", "PHYSICAL_EDGE", 2);

            settle(20);
            checks.equal(0, fixture.log.countReason("DELEGATE_DISPATCHING"), "bonded never dispatches");
            checks.equal(0, fixture.log.countReason("DELEGATE_COMMAND_FAILED"), "bonded never enters command path");
            checks.equal(0, fixture.log.countReason("REQUEST_KNOWN"), "bonded never requests pairing");
            checks.equal(0, fixture.handler.pendingCountForTest(), "bonded leaves no timer");
        }
    }

    private static void bluetoothOffConsumesAttachmentQualification(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("bt-off-on")) {
            fixture.adapter.setEnabledForTest(false);
            PairingCoordinator.observe("DOCKED");
            String off = fixture.log.awaitEvent("BLUETOOTH_OFF", "PHYSICAL_EDGE");
            checks.isTrue(off.contains(" adapter_enabled=false"), "off snapshot records adapter state");
            checks.isTrue(off.contains(" bond_state=UNKNOWN(-1)"), "off snapshot does not invent a bond state");
            checks.isTrue(off.contains(" awaiting_bond_result=false"), "off round has no late-result qualification");
            checks.equal(0, fixture.log.countReason("DELEGATE_DISPATCHING"), "off round does not dispatch");

            fixture.adapter.setEnabledForTest(true);
            int enabledQueries = fixture.adapter.enabledQueryCountForTest();
            int remoteQueries = fixture.adapter.remoteDeviceQueryCountForTest();
            int posts = fixture.handler.totalPostCountForTest();
            PairingCoordinator.identity(KNOWN_PEN);
            PairingCoordinator.observe("DOCKED");
            settle(20);
            checks.equal(enabledQueries, fixture.adapter.enabledQueryCountForTest(), "ON plus identity does not query the consumed round");
            checks.equal(remoteQueries, fixture.adapter.remoteDeviceQueryCountForTest(), "ON plus identity does not query bond state");
            checks.equal(posts, fixture.handler.totalPostCountForTest(), "stable DOCK and first coil identity add no task");
            checks.equal(0, fixture.log.countReason("DELEGATE_DISPATCHING"), "ON or identity cannot reopen the off round");

            PairingCoordinator.observe("UNDOCKED");
            PairingCoordinator.observe("DOCKED");
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            checks.equal(1, fixture.log.countReason("DELEGATE_DISPATCHING"), "fresh UND->DOCK starts one new round");
        }
    }

    private static void stopClearsSingleTimerAndThread(Checks checks) throws Exception {
        Fixture fixture = new Fixture("stop-cleanup");
        Handler handler = fixture.handler;
        HandlerThread thread = fixture.thread;
        try {
            fixture.startRound();
            checks.isTrue(handler.pendingCountForTest() == 1, "one checkpoint/deadline timer is pending");

            PairingCoordinator.stop();
            checks.isTrue(currentCoordinatorForTest() == null, "instance is cleared");
            checks.equal(0, handler.pendingCountForTest(), "all coordinator timers/tasks removed");
            checks.isTrue(thread.awaitTerminationForTest(2000), "looper thread exited");
            checks.isTrue(fixture.log.contains("reason=CLOSED source=SHUTDOWN"), "close is logged from shutdown path");
            checks.equal(0, fixture.context.registerCallCountForTest(), "stop has no receiver registration path");
            checks.equal(0, fixture.context.unregisterCallCountForTest(), "stop has no receiver unregister path");

            int postsAfterStop = handler.totalPostCountForTest();
            int linesAfterStop = fixture.log.lineCount();
            PairingCoordinator.observe("UNDOCKED");
            PairingCoordinator.identity(KNOWN_PEN);
            SystemClock.advanceForTest(100_000);
            settle(30);
            checks.equal(postsAfterStop, handler.totalPostCountForTest(), "stopped coordinator accepts no tasks");
            checks.equal(linesAfterStop, fixture.log.lineCount(), "stopped coordinator emits no callback log");
        } finally {
            fixture.close();
        }
    }

    private static void physicalRevisionRevokesStaleDispatch(Checks checks) throws Exception {
        CountDownLatch releaseDispatch = new CountDownLatch(1);
        try (Fixture fixture = new Fixture("physical-revision-revoke")) {
            boolean paused = false;
            try {
                CountDownLatch dispatchEntered = new CountDownLatch(1);
                fixture.adapter.gateEnabledQueryForTest(2, dispatchEntered, releaseDispatch);
                PairingCoordinator.observe("DOCKED");
                fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
                checks.isTrue(dispatchEntered.await(2, TimeUnit.SECONDS), "dispatch preflight reached the gate");
                awaitPending(fixture.handler, 1);

                fixture.handler.getLooper().pauseForTest();
                paused = true;
                // The final physical value is DOCKED again. Only the immediate revision token can
                // distinguish this stale worker from the newly queued physical snapshot.
                PairingCoordinator.observe("UNDOCKED");
                PairingCoordinator.observe("DOCKED");
                releaseDispatch.countDown();

                String revoked = fixture.log.awaitEvent("DISPATCH_REVOKED", "COMMAND");
                checks.isTrue(revoked.contains("conditions=physical_revision_changed"),
                        "stale dispatch names the changed physical revision");
                checks.isTrue(!revoked.contains("dock=UNDOCKED"), "final sampled dock is not misreported");
                checks.equal(0, fixture.log.countReason("DELEGATE_DISPATCHING"),
                        "stale physical snapshot never executes the command");

                PairingCoordinator.stop();
                checks.equal(0, fixture.handler.pendingCountForTest(), "stop removes queued physical snapshots");
            } finally {
                releaseDispatch.countDown();
                if (paused) fixture.handler.getLooper().resumeForTest();
            }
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
                checks.isTrue(revoked.contains(" conditions="), "revocation names conditions");
                checks.isTrue(revoked.contains("dock=UNDOCKED"), "physical revocation is explicit");
                checks.isTrue(revoked.contains("physical_revision_changed"), "revision revocation is explicit");
                checks.isTrue(revoked.contains("policy=generation_mismatch"), "policy revocation is explicit");
                checks.isTrue(revoked.contains("bond_state=UNKNOWN(-1)"), "unknown bond query is explicit");
                checks.equal(0, fixture.log.countReason("DELEGATE_DISPATCHING"), "revoked dispatch remains unsent");
            } finally {
                releaseDispatch.countDown();
            }
        }
    }

    private static void resultCheckpointsAreExactlyBounded(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("checkpoint-bounds")) {
            checks.equal("[2000, 8000, 16000, 32000]",
                    Arrays.toString(checkpointOffsetsForTest()), "checkpoint offsets are the fixed contract");
            fixture.seedKnownIdentity();
            fixture.startRound();
            int enabledBase = fixture.adapter.enabledQueryCountForTest();
            int bondBase = fixture.device.bondStateQueryCountForTest();
            int postsBase = fixture.handler.totalPostCountForTest();

            SystemClock.advanceForTest(1_999);
            settle(20);
            checks.equal(enabledBase, fixture.adapter.enabledQueryCountForTest(), "no query before 2 seconds");
            checks.equal(bondBase, fixture.device.bondStateQueryCountForTest(), "no bond query before 2 seconds");

            SystemClock.advanceForTest(1);
            String first = fixture.log.awaitEvent("WAITING", "ROUND_CHECKPOINT");
            checks.isTrue(first.contains(" awaiting_bond_result=false"), "plain no-progress checkpoint is bounded");
            checks.equal(enabledBase + 1, fixture.adapter.enabledQueryCountForTest(), "2-second checkpoint queries adapter once");
            checks.equal(bondBase + 1, fixture.device.bondStateQueryCountForTest(), "2-second checkpoint queries bond once");

            int identityPosts = fixture.handler.totalPostCountForTest();
            int identityBondQueries = fixture.device.bondStateQueryCountForTest();
            PairingCoordinator.identity(KNOWN_PEN);
            settle(20);
            checks.equal(identityPosts, fixture.handler.totalPostCountForTest(), "same active coil identity adds no task");
            checks.equal(identityBondQueries, fixture.device.bondStateQueryCountForTest(), "same active coil identity adds no query");

            SystemClock.advanceForTest(6_000);
            fixture.log.awaitEventCount("WAITING", "ROUND_CHECKPOINT", 2);
            checks.equal(bondBase + 2, fixture.device.bondStateQueryCountForTest(), "8-second checkpoint queries once");

            SystemClock.advanceForTest(8_000);
            fixture.log.awaitEventCount("WAITING", "ROUND_CHECKPOINT", 3);
            checks.equal(bondBase + 3, fixture.device.bondStateQueryCountForTest(), "16-second checkpoint queries once");

            SystemClock.advanceForTest(16_000);
            fixture.log.awaitEventCount("WAITING", "ROUND_CHECKPOINT", 4);
            checks.equal(bondBase + 4, fixture.device.bondStateQueryCountForTest(), "32-second checkpoint queries once");

            SystemClock.advanceForTest(13_000);
            String deadline = fixture.log.awaitEvent("QUERY_NO_BOND_PROGRESS_OBSERVED", "ROUND_DEADLINE");
            checks.isTrue(deadline.contains(" bond_state=NONE"), "deadline reports the queried NONE fact");
            checks.equal(bondBase + 5, fixture.device.bondStateQueryCountForTest(), "deadline queries exactly once");
            checks.equal(0, fixture.handler.pendingCountForTest(), "expired round leaves no pending task");
            checks.equal(5, fixture.handler.delayedPostCountForTest(), "initial timer plus four later timer posts");
            checks.isTrue(fixture.handler.totalPostCountForTest() >= postsBase + 4,
                    "the four checkpoint callbacks consumed the timer schedule");
            checks.equal(1, fixture.log.countReason("DELEGATE_DISPATCHING"), "known address dispatches once");

            int finalBondQueries = fixture.device.bondStateQueryCountForTest();
            int finalLogLines = fixture.log.lineCount();
            SystemClock.advanceForTest(30_000);
            for (int i = 0; i < 20; i++) PairingCoordinator.observe("DOCKED");
            settle(30);
            checks.equal(finalBondQueries, fixture.device.bondStateQueryCountForTest(), "no query after 45 seconds");
            checks.equal(finalLogLines, fixture.log.lineCount(), "stable readings after deadline add no log");
            checks.equal(0, fixture.handler.pendingCountForTest(), "no timer remains after 45 seconds");
        }
    }

    private static void unknownBondAtDeadlineDoesNotSpin(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("unknown-bond-deadline")) {
            fixture.startRound();
            fixture.device.setBondStateForTest(-1);
            int dispatches = fixture.log.countReason("DELEGATE_DISPATCHING");
            SystemClock.advanceForTest(PairingPolicy.ROUND_TIMEOUT_MS);
            String line = fixture.log.awaitEvent("QUERY_NO_BOND_PROGRESS_OBSERVED", "ROUND_DEADLINE");
            checks.isTrue(line.contains(" bond_state=UNKNOWN(-1)"), "deadline records the failed query as unknown");
            checks.isTrue(line.contains(" awaiting_bond_result=false"), "failed query without observed BONDING is not late-result qualified");
            checks.equal(0, fixture.handler.pendingCountForTest(), "expired unknown bond leaves no timer");

            int queries = fixture.device.bondStateQueryCountForTest();
            SystemClock.advanceForTest(5_000);
            settle(30);
            checks.equal(queries, fixture.device.bondStateQueryCountForTest(), "deadline query failure does not spin");
            checks.equal(dispatches, fixture.log.countReason("DELEGATE_DISPATCHING"), "deadline query failure does not resend");
        }
    }

    private static void rapidBondingNoneUnobservedIsNoProgress(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("rapid-bonding-none")) {
            fixture.startRound();
            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDING);
            fixture.device.setBondStateForTest(BluetoothDevice.BOND_NONE);

            SystemClock.advanceForTest(2_000);
            String checkpoint = fixture.log.awaitEvent("WAITING", "ROUND_CHECKPOINT");
            checks.isTrue(checkpoint.contains(" bond_state=NONE"), "query checkpoint sees only terminal NONE");
            checks.isTrue(checkpoint.contains(" awaiting_bond_result=false"), "unseen BONDING is not fabricated");
            checks.equal(0, fixture.log.countReason("BONDING_NO_RETRY"), "rapid BONDING was not sampled");

            SystemClock.advanceForTest(PairingPolicy.ROUND_TIMEOUT_MS - 2_000);
            String deadline = fixture.log.awaitEvent("QUERY_NO_BOND_PROGRESS_OBSERVED", "ROUND_DEADLINE");
            checks.isTrue(deadline.contains(" bond_state=NONE"), "deadline records the observable NONE fact");
            checks.equal(0, fixture.log.countReason("QUERY_BONDING_RETURNED_NONE"),
                    "unobserved BONDING is not claimed as an observed return to NONE");
            checks.equal(0, fixture.log.countReason("BONDING_NO_RETRY"), "no unseen BONDING event log appears");
            checks.equal(1, fixture.log.countReason("DELEGATE_DISPATCHING"), "unobserved transition does not resend");
            checks.equal(0, fixture.handler.pendingCountForTest(), "unobserved transition leaves no timer");
        }
    }

    private static void lateBondedAfterDeadlineSucceeds(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("bonding-deadline-bonded")) {
            fixture.seedKnownIdentity();
            fixture.startRound();
            int dispatches = fixture.log.countReason("DELEGATE_DISPATCHING");
            observeBondingAtFirstCheckpoint(fixture, checks);
            advanceFromFirstCheckpointToDeadline(fixture);

            String expired = fixture.log.awaitEvent("ROUND_DEADLINE_WHILE_BONDING", "ROUND_DEADLINE");
            checks.isTrue(expired.contains(" bond_state=BONDING"), "deadline records observed BONDING");
            checks.isTrue(expired.contains(" awaiting_bond_result=true"), "deadline retains late-result qualification");
            checks.equal(0, fixture.handler.pendingCountForTest(), "deadline clears all timers");

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDED);
            int queries = fixture.device.bondStateQueryCountForTest();
            PairingCoordinator.identity(KNOWN_PEN);
            String success = fixture.log.awaitEvent("PAIRING_SUCCEEDED", "COIL_IDENTITY_EVENT");
            checks.isTrue(success.contains(" bond_state=BONDED"), "same-MAC coil callback queries BONDED");
            checks.equal(queries + 1, fixture.device.bondStateQueryCountForTest(), "late callback performs one query");
            checks.equal(0, fixture.log.countReason("ALREADY_BONDED"), "late BONDED belongs to this attachment");
            checks.equal(dispatches, fixture.log.countReason("DELEGATE_DISPATCHING"), "late BONDED does not resend");
            checks.equal(0, fixture.handler.pendingCountForTest(), "late success leaves no timer");
        }
    }

    private static void lateNoneAfterDeadlineIsExplicitFailure(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("bonding-deadline-none")) {
            fixture.seedKnownIdentity();
            fixture.startRound();
            int dispatches = fixture.log.countReason("DELEGATE_DISPATCHING");
            observeBondingAtFirstCheckpoint(fixture, checks);
            advanceFromFirstCheckpointToDeadline(fixture);
            fixture.log.awaitEvent("ROUND_DEADLINE_WHILE_BONDING", "ROUND_DEADLINE");

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_NONE);
            PairingCoordinator.identity(KNOWN_PEN);
            String failure = fixture.log.awaitEvent("QUERY_BONDING_RETURNED_NONE", "COIL_IDENTITY_EVENT");
            checks.isTrue(failure.contains(" bond_state=NONE"), "late failure records queried NONE");
            checks.isTrue(failure.contains(" awaiting_bond_result=false"), "terminal NONE closes late-result qualification");
            checks.equal(dispatches, fixture.log.countReason("DELEGATE_DISPATCHING"), "late NONE does not resend");
            checks.equal(0, fixture.handler.pendingCountForTest(), "late NONE leaves no timer");

            int queries = fixture.device.bondStateQueryCountForTest();
            PairingCoordinator.identity(KNOWN_PEN);
            SystemClock.advanceForTest(60_000);
            settle(30);
            checks.equal(queries, fixture.device.bondStateQueryCountForTest(), "terminal round does not keep querying");
        }
    }

    private static void lateQueryLossDoesNotSpinThenBondedSucceeds(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("bonding-deadline-query-loss")) {
            fixture.seedKnownIdentity();
            fixture.startRound();
            int dispatches = fixture.log.countReason("DELEGATE_DISPATCHING");
            observeBondingAtFirstCheckpoint(fixture, checks);
            fixture.device.setBondStateForTest(-1);
            advanceFromFirstCheckpointToDeadline(fixture);

            String expired = fixture.log.awaitEvent("ROUND_DEADLINE_WHILE_BONDING", "ROUND_DEADLINE");
            checks.isTrue(expired.contains(" bond_state=UNKNOWN(-1)"), "deadline records the invalid query");
            checks.isTrue(expired.contains(" awaiting_bond_result=true"), "observed BONDING survives a failed deadline query");
            checks.equal(0, fixture.handler.pendingCountForTest(), "failed deadline query leaves no immediate task");
            int queries = fixture.device.bondStateQueryCountForTest();
            SystemClock.advanceForTest(5_000);
            settle(30);
            checks.equal(queries, fixture.device.bondStateQueryCountForTest(), "failed deadline query does not spin");

            fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDED);
            PairingCoordinator.identity(KNOWN_PEN);
            String success = fixture.log.awaitEvent("PAIRING_SUCCEEDED", "COIL_IDENTITY_EVENT");
            checks.isTrue(success.contains(" bond_state=BONDED"), "late callback recovers the real BONDED state");
            checks.equal(queries + 1, fixture.device.bondStateQueryCountForTest(), "late callback queries exactly once");
            checks.equal(dispatches, fixture.log.countReason("DELEGATE_DISPATCHING"), "late recovery does not resend");
            checks.equal(0, fixture.handler.pendingCountForTest(), "late recovery leaves no timer");
        }
    }

    private static void controllerLogRotationSharesOwnerMonitor(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("controller-log-rotation")) {
            synchronized (fixture.logOwner) {
                Files.write(fixture.root.resolve("controller.log"), new byte[262145]);
                PairingCoordinator.observe("DOCKED");
                settle(50);
                checks.equal(262145L, Files.size(fixture.root.resolve("controller.log")),
                        "coordinator cannot bypass the owner monitor");
                checks.isTrue(!Files.exists(fixture.root.resolve("controller.log.1")),
                        "coordinator cannot rotate while the owner monitor is held");
                fixture.logOwner.log("STATE generation=1 controller_rotation=1");
            }
            fixture.log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            fixture.log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            checks.equal(262145L, Files.size(fixture.root.resolve("controller.log.1")),
                    "closed old file receives no coordinator writes");
            String current = Files.readString(fixture.root.resolve("controller.log"));
            checks.isTrue(current.contains("STATE generation=1 controller_rotation=1"),
                    "existing controller line is retained");
            checks.isTrue(current.contains("PAIR_COORD reason=REQUEST_KNOWN"),
                    "coordinator follows the owner's rotation into the current file");
        }
    }

    private static void identityMismatchKeepsFixedTarget(Checks checks) throws Exception {
        try (Fixture fixture = new Fixture("identity-mismatch")) {
            int queries = fixture.adapter.remoteDeviceQueryCountForTest();
            PairingCoordinator.identity(OTHER_PEN);
            String mismatch = fixture.log.awaitEvent("IDENTITY_MISMATCH_FIXED_TARGET", "COIL_IDENTITY_EVENT");
            checks.isTrue(mismatch.contains(" coil=" + OTHER_PEN), "mismatching coil identity is logged");
            checks.equal(queries, fixture.adapter.remoteDeviceQueryCountForTest(),
                    "first valid coil identity is stored without an extra query");

            fixture.startRound();
            String request = fixture.log.sourceLines("PHYSICAL_EDGE").get(0);
            checks.isTrue(request.contains(" mac=" + KNOWN_PEN), "fixed target remains the request address");
            checks.equal(0, fixture.log.countReason("PAIRING_FAILED"), "identity mismatch is not a policy implementation");
        }
    }

    private static void observeBondingAtFirstCheckpoint(Fixture fixture, Checks checks) throws Exception {
        fixture.device.setBondStateForTest(BluetoothDevice.BOND_BONDING);
        SystemClock.advanceForTest(2_000);
        String bonding = fixture.log.awaitEvent("BONDING_NO_RETRY", "ROUND_CHECKPOINT");
        checks.isTrue(bonding.contains(" bond_state=BONDING"), "first fixed checkpoint observes BONDING");
        checks.isTrue(bonding.contains(" awaiting_bond_result=true"), "BONDING marks the round as awaiting a terminal result");
        checks.equal(fixture.log.countReason("DELEGATE_DISPATCHING"), 1,
                "known target is delegated only once before BONDING");
    }

    private static void advanceFromFirstCheckpointToDeadline(Fixture fixture) throws Exception {
        SystemClock.advanceForTest(PairingPolicy.ROUND_TIMEOUT_MS - 2_000);
        fixture.log.awaitEvent("ROUND_DEADLINE_WHILE_BONDING", "ROUND_DEADLINE");
    }

    private static Object currentCoordinatorForTest() throws ReflectiveOperationException {
        Field instance = PairingCoordinator.class.getDeclaredField("instance");
        instance.setAccessible(true);
        return instance.get(null);
    }

    private static long[] checkpointOffsetsForTest() throws ReflectiveOperationException {
        Field field = PairingCoordinator.class.getDeclaredField("RESULT_CHECKPOINT_OFFSETS_MS");
        field.setAccessible(true);
        return ((long[]) field.get(null)).clone();
    }

    private static <T> T privateField(Object target, String name, Class<T> type)
            throws ReflectiveOperationException {
        Field field = target.getClass().getDeclaredField(name);
        field.setAccessible(true);
        return type.cast(field.get(target));
    }

    private static void awaitPending(Handler handler, int expected) {
        long deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(2);
        while (System.nanoTime() < deadline) {
            if (handler.pendingCountForTest() >= expected) return;
            settle(5);
        }
        throw new AssertionError("timed out waiting for " + expected + " pending handler task(s)");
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
        final Handler handler;
        final HandlerThread thread;

        Fixture(String name) throws Exception {
            PairingCoordinator.stop();
            SystemClock.setForTest(BASE_TIME);
            Files.createDirectories(RUNTIME_ROOT);
            root = RUNTIME_ROOT.resolve(name + "-" + System.nanoTime());
            Files.createDirectories(root);
            context = new Context();
            adapter = new BluetoothAdapter(true);
            device = adapter.addDeviceForTest(KNOWN_PEN, "Lenovo Tab Pen Pro 2", BluetoothDevice.BOND_NONE);
            logOwner = new ControllerLogFixture(root);
            PairingCoordinator.start(context, adapter, root, true, logOwner);

            Object coordinator = currentCoordinatorForTest();
            if (coordinator == null) throw new AssertionError("PairingCoordinator.start did not create an instance");
            handler = privateField(coordinator, "handler", Handler.class);
            thread = privateField(coordinator, "thread", HandlerThread.class);
            log = new LogProbe(root.resolve("controller.log"));
            log.awaitEvent("COORDINATOR_READY", "BOOTSTRAP");
        }

        void seedKnownIdentity() {
            PairingCoordinator.identity(KNOWN_PEN);
        }

        void startRound() throws Exception {
            PairingCoordinator.observe("DOCKED");
            log.awaitEvent("REQUEST_KNOWN", "PHYSICAL_EDGE");
            log.awaitEvent("DELEGATE_COMMAND_FAILED", "COMMAND");
            awaitPending(handler, 1);
        }

        @Override
        public void close() {
            PairingCoordinator.stop();
            if (thread.isAlive()) {
                try {
                    thread.awaitTerminationForTest(2000);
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

        int countReason(String reason) {
            int count = 0;
            for (String line : lines()) if (reason.equals(logField(line, "reason"))) count++;
            return count;
        }

        List<String> sourceLines(String source) {
            List<String> result = new ArrayList<>();
            for (String line : lines()) if (source.equals(logField(line, "source"))) result.add(line);
            return result;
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
