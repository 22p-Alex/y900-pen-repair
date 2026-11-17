package harness.nativebridge;

import android.bluetooth.BluetoothDevice;
import android.os.Handler;
import android.os.IBinder;
import android.os.IInterface;
import com.oplus.ipemanager.btadsorb.CoreService;
import harness.api.Contract;
import harness.api.Snapshot;
import harness.runtime.TestEnvironment;
import java.lang.reflect.Field;
import java.util.Map;
import java.util.Set;

/** Review-only regressions: production source and the supplied oracle are unchanged. */
public final class ReviewRegressions {
    private static final boolean BEFORE = Boolean.getBoolean("review.before");
    private static int failed;
    private interface Check { void run() throws Exception; }
    private static void test(String name, Check c) throws Exception {
        try { c.run(); System.out.println("PASS REVIEW." + name); }
        catch (AssertionError e) { failed++; System.out.println("FAIL REVIEW." + name + ": " + e.getMessage()); }
    }
    private static void require(boolean b, String message) { if (!b) throw new AssertionError(message); }
    private static Object field(NativeAdapter a, String name) throws Exception {
        Field f = a.type.getDeclaredField(name); f.setAccessible(true); return f.get(a.bridge);
    }
    private static final class Pair implements AutoCloseable {
        final TestEnvironment e;
        final NativeAdapter a;
        Pair(String name, boolean tx) throws Exception {
            e = new TestEnvironment("review-" + name);
            e.identityAvailable(); e.setting(Contract.LINK, 1); e.setting(Contract.DOCK, 0); e.setting(Contract.TX, tx ? 1 : 0);
            a = new NativeAdapter() {
                protected String className() { return BEFORE ? "local.penfix.compat.NativeBridge" : super.className(); }
                protected void configure() {
                    TestSeams.debounceCollapsed = false; TestSeams.hideCount = 0; TestSeams.sender = 2000;
                }
                public Snapshot snapshot() {
                    if (!BEFORE) return super.snapshot();
                    return new Snapshot((Boolean)field("verified") ? "READY" : "WAIT_IDENTITY", 0, number("revision"), number("state") == 2, false, (Boolean)field("verified"), (Boolean)field("primed"));
                }
            };
            e.boot(a); e.clock.advanceBy(100);
        }
        void dock(int d) { e.setting(Contract.DOCK, d); e.clock.advanceBy(100); }
        void tx(boolean t) { e.setting(Contract.TX, t ? 1 : 0); e.clock.advanceBy(100); }
        public void close() throws Exception { a.close(); }
    }
    private static final class MortalBinder implements IBinder {
        DeathRecipient recipient;
        boolean alive = true;
        public void linkToDeath(DeathRecipient r, int flags) { recipient = r; }
        public boolean unlinkToDeath(DeathRecipient r, int flags) { if (recipient == r) recipient = null; return true; }
        public boolean isBinderAlive() { return alive; }
        void kill() { alive = false; recipient.binderDied(); }
    }
    public static final class MortalPanel implements IInterface {
        final MortalBinder binder = new MortalBinder();
        public IBinder asBinder() { return binder; }
        public void onConnectState(int state) {}
        public void onBatteryLevel(int percent) {}
        public void onChargingState(boolean charging) {}
    }
    private static int callbackCount(NativeAdapter a) throws Exception { return ((Set<?>) field(a, "callbacks")).size(); }
    private static int deathCount(NativeAdapter a) throws Exception { return ((Map<?, ?>) field(a, "deaths")).size(); }

    public static void main(String[] args) throws Exception {
        test("full_battery_tx_off_must_allow_display", () -> {
            try (Pair p = new Pair("txoff", false)) {
                TestSeams.battery = 100; p.dock(1);
                require(p.e.snapshot().phase.equals("READY") && p.e.snapshot().linked, "preconditions");
                require(p.e.showCount == 1, "D,A,C,R,U and known battery hold, TX=0; actual shows=" + p.e.showCount);
            }
        });
        test("tx_change_must_not_orphan_dismiss_timer", () -> {
            try (Pair p = new Pair("txdismiss", true)) {
                p.dock(1); require(p.e.showCount == 1, "precondition: card displayed");
                p.tx(false); p.e.clock.advanceBy(4500);
                require(TestSeams.hideCount == 1, "TX change orphaned current card; hides=" + TestSeams.hideCount + ", revision=" + field(p.a, "revision") + ", ownedRevision=" + field(p.a, "ownedRevision"));
            }
        });
        test("undock_after_tx_change_must_dismiss_card", () -> {
            try (Pair p = new Pair("txundock", true)) {
                p.dock(1); p.tx(false); p.dock(0);
                require(TestSeams.hideCount == 1, "undock did not call native hide after TX change; hides=" + TestSeams.hideCount);
            }
        });
        test("new_service_instance_must_replace_old_manager", () -> {
            try (Pair p = new Pair("newservice", true)) {
                CoreService replacement = new CoreService(p.e.context); replacement.onCreate();
                p.e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED); p.e.clock.advanceBy(100);
                require(field(p.a, "manager") == replacement.b && field(p.a, "context") == replacement,
                    "onCreate + identity event still resolve destroyed service's context and manager");
            }
        });
        test("same_service_oncreate_must_detect_new_manager", () -> {
            try (Pair p = new Pair("newmanager", true)) {
                com.oplus.ipemanager.btadsorb.ble.k0 replacement = new com.oplus.ipemanager.btadsorb.ble.k0();
                p.a.service.b = replacement; p.a.service.onCreate(); p.e.clock.advanceBy(100);
                require(field(p.a, "manager") == replacement, "verified=true skips current CoreService.b on re-entry");
            }
        });
        test("unregister_cleanup_must_survive_card_revision", () -> {
            try (Pair p = new Pair("unregister", true)) {
                Panel panel = new Panel(); p.a.service.b.d.registerPencilPanelCallback(panel); p.e.clock.runCurrent();
                require(callbackCount(p.a) == 1, "precondition: registered");
                Runnable[] held = {null}; Handler.capture = r -> held[0] = r;
                try { p.a.service.b.d.unregisterPencilPanelCallback(panel); } finally { Handler.capture = null; }
                require(held[0] != null, "precondition: actual unregister runnable captured");
                p.tx(false); held[0].run();
                require(callbackCount(p.a) == 0 && deathCount(p.a) == 0,
                    "valid unregister rejected by UI revision; callbacks=" + callbackCount(p.a) + ", deaths=" + deathCount(p.a));
            }
        });
        test("binder_death_cleanup_must_survive_card_revision", () -> {
            try (Pair p = new Pair("death", true)) {
                MortalPanel panel = new MortalPanel(); p.a.service.b.d.registerPencilPanelCallback(panel); p.e.clock.runCurrent();
                require(callbackCount(p.a) == 1 && panel.binder.recipient != null, "precondition: linked death notification");
                p.tx(false); panel.binder.kill(); p.e.clock.runCurrent();
                require(callbackCount(p.a) == 0 && deathCount(p.a) == 0,
                    "dead binder retained after revision change; callbacks=" + callbackCount(p.a) + ", deaths=" + deathCount(p.a));
            }
        });
        System.out.println("SUMMARY REVIEW version=" + (BEFORE ? "before" : "after") + " failed=" + failed + " cases=7 exact_100ms_debounce=true");
        if (failed > 0) System.exit(1);
    }
}
