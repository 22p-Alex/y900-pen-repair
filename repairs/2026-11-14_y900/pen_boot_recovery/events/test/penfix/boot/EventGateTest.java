package penfix.boot;

public final class EventGateTest {
    private static int assertions;
    private static void expect(boolean value, String message) {
        assertions++;
        if (!value) throw new AssertionError(message);
    }
    private static RecoveryResult result(String state, long delay, String reason) {
        return RecoveryResult.parse("NATIVE_BOOT_RESULT state=" + state + " delay_ms=" + delay +
                " reason=" + reason + " mode=event owner=8279", "8279", false);
    }
    private static void reject(String output, boolean probe) {
        boolean rejected = false;
        try { RecoveryResult.parse(output, "8279", probe); }
        catch (IllegalArgumentException expected) { rejected = true; }
        expect(rejected, "rejected malformed or unauthorized protocol");
    }
    public static void main(String[] args) {
        EventGate initial = new EventGate(0, 180000);
        expect(initial.nextDue() == 180000, "idle only has final timeout");
        initial.event(0);
        for (int i = 1; i < 200; i++) initial.event(i);
        expect(initial.nextDue() == 250, "storm coalesces without pushing initial snapshot away");
        expect(!initial.begin(249), "not early");
        expect(initial.begin(250), "initial snapshot runs even when no broadcast arrives");
        expect(!initial.begin(250), "only one worker");
        initial.complete(270, result("wait", 0, "awaiting_evidence"));
        expect(initial.nextDue() == 180000, "no periodic recheck after wait without delay");

        EventGate busy = new EventGate(0, 180000);
        busy.event(0);
        expect(busy.begin(250), "worker starts");
        busy.event(300);
        busy.event(320);
        expect(busy.nextDue() == 180000, "events cannot launch concurrent worker");
        busy.complete(800, result("wait", 0, "awaiting_evidence"));
        expect(busy.nextDue() == 550, "event received during check is retained");
        expect(busy.begin(800), "retained event checked immediately after slow worker");
        busy.complete(900, result("wait", 0, "awaiting_evidence"));
        expect(busy.nextDue() == 180000, "retained event consumed once");

        EventGate guard = new EventGate(0, 180000);
        guard.event(0);
        expect(guard.begin(250), "guard evidence checked");
        guard.complete(400, result("wait", 10000, "identity_settle"));
        expect(guard.nextDue() == 10400, "proven guard schedules one deferred check");
        guard.event(1000);
        expect(guard.begin(1250), "new real event can check before guard");
        guard.complete(1400, result("wait", 0, "awaiting_evidence"));
        expect(guard.nextDue() == 10400, "wait zero does not lose previously proven deadline");
        expect(guard.begin(10400), "deadline check runs");
        guard.complete(10500, result("signalled", 1000, "term_sent"));
        expect(guard.nextDue() == 11500, "one snapshot after recovery action");
        expect(guard.begin(11500), "post-action snapshot runs");
        guard.complete(11600, result("wait", 0, "awaiting_restart"));
        expect(guard.nextDue() == 180000, "no continued post-action polling");
        guard.event(12000);
        expect(guard.begin(12250), "READY file event checked");
        guard.complete(12300, result("ready", 0, "handoff_complete"));
        expect(guard.closed() && guard.nextDue() == -1, "READY stops observer");
        guard.event(12400);
        expect(guard.nextDue() == -1, "events after exit ignored");

        EventGate timeout = new EventGate(1000, 2000);
        timeout.event(2700);
        expect(timeout.begin(2950), "late valid event starts");
        timeout.complete(2990, result("wait", 45000, "controller_warmup"));
        expect(timeout.nextDue() == 3000, "guard cannot extend overall timeout");
        expect(!timeout.begin(3000), "no action at timeout");
        timeout.close();
        expect(timeout.nextDue() == -1, "all callbacks removed at timeout");

        String base = "NATIVE_BOOT_RESULT state=wait delay_ms=0 reason=awaiting_evidence mode=event owner=8279";
        reject(base.replace("owner=8279", "owner=8280"), false);
        reject(base.replace("mode=event", "mode=probe"), false);
        reject(base.replace("delay_ms=0", "delay_ms=2000"), false);
        reject(base.replace("state=wait", "state=ready").replace("delay_ms=0", "delay_ms=1000"), false);
        reject(base + "\n" + base, false);
        reject(base + " state=ready", false);
        reject(base.replace("delay_ms=0", "delay_ms=-1"), false);
        reject(base.replace("state=wait", "state=unknown"), false);
        reject(base.replace("delay_ms=0", "delay_ms=45001").replace("reason=awaiting_evidence", "reason=controller_warmup"), false);
        reject(base.replace("delay_ms=0", "delay_ms=15001").replace("reason=awaiting_evidence", "reason=identity_settle"), false);
        reject(base.replace("delay_ms=0", "delay_ms=20001").replace("reason=awaiting_evidence", "reason=restart_cooldown"), false);
        expect(result("wait", 45000, "controller_warmup").delayMs == 45000, "warmup maximum");
        expect(result("wait", 15000, "identity_settle").delayMs == 15000, "identity maximum");
        expect(result("wait", 20000, "restart_cooldown").delayMs == 20000, "cooldown maximum");
        reject("NATIVE_BOOT_RESULT state=signalled delay_ms=1000 reason=term_sent mode=probe owner=8279", true);
        System.out.println("PASS EventGate/RecoveryResult: " + assertions + " assertions");
    }
}
