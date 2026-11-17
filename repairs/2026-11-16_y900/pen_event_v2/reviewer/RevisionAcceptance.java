package harness.nativebridge;

import android.content.Intent;
import android.os.Handler;
import android.os.IBinder;
import android.os.IInterface;
import com.oplus.ipemanager.btadsorb.CoreService;
import harness.api.Contract;
import harness.runtime.TestEnvironment;
import java.lang.reflect.Field;
import java.util.Map;
import java.util.Set;

/** Independent acceptance of resource lifetime and service cutover, using real queued hooks. */
public final class RevisionAcceptance {
    private static int passed, failed;
    private interface Body { void run() throws Exception; }
    private static void test(String name, Body body) throws Exception {
        try { body.run(); passed++; System.out.println("PASS ACCEPT." + name); }
        catch (AssertionError e) { failed++; System.out.println("FAIL ACCEPT." + name + ": " + e.getMessage()); }
    }
    private static void check(boolean b, String m) { if (!b) throw new AssertionError(m); }
    private static Object field(NativeAdapter a, String name) throws Exception {
        Field f = a.type.getDeclaredField(name); f.setAccessible(true); return f.get(a.bridge);
    }
    private static int callbacks(NativeAdapter a) throws Exception { return ((Set<?>)field(a, "callbacks")).size(); }
    private static int deaths(NativeAdapter a) throws Exception { return ((Map<?,?>)field(a, "deaths")).size(); }
    private static Runnable hold(Runnable action) {
        Runnable[] task = {null}; Handler.capture = r -> { check(task[0] == null, "only one actual hook task expected"); task[0] = r; };
        try { action.run(); } finally { Handler.capture = null; }
        check(task[0] != null, "hook must queue a real task"); return task[0];
    }
    private static final class Pair implements AutoCloseable {
        final TestEnvironment e;
        final NativeAdapter a;
        Pair(String name) throws Exception {
            e = new TestEnvironment("accept-" + name); e.identityAvailable(); e.setting(Contract.LINK, 1); e.setting(Contract.DOCK, 0);
            a = new NativeAdapter() { protected void configure() { TestSeams.debounceCollapsed = false; TestSeams.hideCount = 0; TestSeams.sender = 2000; }};
            e.boot(a); e.clock.advanceBy(100);
        }
        void dock(int d) { e.setting(Contract.DOCK, d); e.clock.advanceBy(100); }
        void register(IInterface panel) { a.service.b.d.registerPencilPanelCallback(panel); e.clock.runCurrent(); }
        public void close() throws Exception { a.close(); }
    }
    public static final class MortalPanel implements IInterface {
        final MortalBinder binder = new MortalBinder();
        public IBinder asBinder() { return binder; }
        public void onConnectState(int s) {}
        public void onBatteryLevel(int s) {}
        public void onChargingState(boolean s) {}
    }
    private static final class MortalBinder implements IBinder {
        DeathRecipient recipient;
        boolean alive = true;
        public void linkToDeath(DeathRecipient r, int flags) { recipient = r; }
        public boolean unlinkToDeath(DeathRecipient r, int flags) { if (recipient == r) recipient = null; return true; }
        public boolean isBinderAlive() { return alive; }
        void kill() { alive = false; check(recipient != null, "actual death subscription required"); recipient.binderDied(); }
    }
    public static void main(String[] args) throws Exception {
        test("unregister_survives_actual_card_revision", () -> {
            try (Pair p = new Pair("unregister-card")) {
                Panel cb = new Panel(); p.register(cb); check(callbacks(p.a) == 1, "registered precondition");
                long rev = ((Number)field(p.a,"revision")).longValue();
                Runnable old = hold(() -> p.a.service.b.d.unregisterPencilPanelCallback(cb)); p.dock(1);
                check(((Number)field(p.a,"revision")).longValue() > rev, "real display must advance card revision");
                old.run(); check(callbacks(p.a) == 0 && deaths(p.a) == 0, "UI revision must not reject valid unregister");
            }
        });
        test("death_cleanup_survives_actual_card_revision", () -> {
            try (Pair p = new Pair("death-card")) {
                MortalPanel cb = new MortalPanel(); p.register(cb); p.dock(1); cb.binder.kill(); p.e.clock.runCurrent();
                check(callbacks(p.a) == 0 && deaths(p.a) == 0, "UI revision must not reject dead binder cleanup");
            }
        });
        test("late_unregister_does_not_delete_new_registration", () -> {
            try (Pair p = new Pair("reregister")) {
                Panel cb = new Panel(); p.register(cb);
                Runnable old = hold(() -> p.a.service.b.d.unregisterPencilPanelCallback(cb));
                p.register(cb); old.run();
                check(callbacks(p.a) == 1 && deaths(p.a) == 1, "old cleanup must not delete later registration of same binder");
                p.a.service.b.d.unregisterPencilPanelCallback(cb); p.e.clock.runCurrent();
                check(callbacks(p.a) == 0 && deaths(p.a) == 0, "current unregister must still work");
            }
        });
        test("old_owner_registration_cannot_resurrect", () -> {
            try (Pair p = new Pair("owner-register")) {
                Panel cb = new Panel(); Runnable old = hold(() -> p.a.service.b.d.registerPencilPanelCallback(cb));
                CoreService replacement = new CoreService(p.e.context); replacement.onCreate(); p.e.clock.advanceBy(100); old.run();
                check(field(p.a, "manager") == replacement.b, "active manager must be replacement");
                check(callbacks(p.a) == 0 && deaths(p.a) == 0, "old owner registration must stay invalid");
            }
        });
        test("old_owner_cleanup_does_not_delete_new_registration", () -> {
            try (Pair p = new Pair("owner-cleanup")) {
                Panel cb = new Panel(); p.register(cb); Runnable old = hold(() -> p.a.service.b.d.unregisterPencilPanelCallback(cb));
                CoreService replacement = new CoreService(p.e.context); replacement.onCreate(); p.e.clock.advanceBy(100);
                replacement.b.d.registerPencilPanelCallback(cb); p.e.clock.runCurrent(); old.run();
                check(callbacks(p.a) == 1 && deaths(p.a) == 1, "cleanup tied to old owner cannot remove new owner's resource");
            }
        });
        test("service_cutover_keeps_one_subscription_set", () -> {
            try (Pair p = new Pair("subscriptions")) {
                int observers = p.e.resolver.observerCountForTest(), receivers = p.e.context.receiverCountForTest();
                for (int i = 0; i < 4; i++) { new CoreService(p.e.context).onCreate(); p.e.clock.advanceBy(100); }
                check(p.e.resolver.observerCountForTest() == observers && p.e.context.receiverCountForTest() == receivers, "cutover duplicated listeners");
                check(p.e.snapshot().identityReady, "replacement must complete identity handshake");
            }
        });
        test("screen_off_after_tx_change_dismisses_card", () -> {
            try (Pair p = new Pair("screen-dismiss")) {
                p.dock(1); check(p.e.showCount == 1, "shown precondition"); p.e.setting(Contract.TX, 0); p.e.clock.advanceBy(100);
                p.e.power.setInteractiveForTest(false); p.e.broadcast(Intent.ACTION_SCREEN_OFF); p.e.clock.advanceBy(100);
                check(TestSeams.hideCount == 1, "screen off must hide currently owned card");
            }
        });
        System.out.println("SUMMARY ACCEPT passed=" + passed + " failed=" + failed + " cases=7 exact_100ms_debounce=true");
        if (failed > 0) System.exit(1);
    }
}
