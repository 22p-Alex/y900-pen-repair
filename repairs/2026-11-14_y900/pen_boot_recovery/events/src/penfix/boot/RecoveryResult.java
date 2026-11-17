package penfix.boot;

import java.util.HashMap;
import java.util.Map;

/** Only the shell's documented evidence guards may request deferred work. */
public final class RecoveryResult {
    public final String state;
    public final String reason;
    public final long delayMs;
    public final String line;

    private RecoveryResult(String state, String reason, long delay, String line) {
        this.state = state;
        this.reason = reason;
        this.delayMs = delay;
        this.line = line;
    }

    public boolean terminal() { return "ready".equals(state) || "stop".equals(state); }

    public static RecoveryResult parse(String output, String owner, boolean probe) {
        String found = null;
        for (String line : output.split("\\r?\\n")) {
            if (line.startsWith("NATIVE_BOOT_RESULT ")) {
                if (found != null) throw new IllegalArgumentException("multiple results");
                found = line;
            }
        }
        if (found == null) throw new IllegalArgumentException("missing result");
        Map<String, String> fields = new HashMap<String, String>();
        for (String field : found.substring("NATIVE_BOOT_RESULT ".length()).split(" ")) {
            int eq = field.indexOf('=');
            if (eq <= 0 || eq == field.length() - 1) throw new IllegalArgumentException("field");
            if (fields.put(field.substring(0, eq), field.substring(eq + 1)) != null)
                throw new IllegalArgumentException("duplicate field");
        }
        String state = fields.get("state");
        String reason = fields.get("reason");
        String delayText = fields.get("delay_ms");
        if (!owner.equals(fields.get("owner")) ||
                !(probe ? "probe" : "event").equals(fields.get("mode")))
            throw new IllegalArgumentException("owner or mode");
        if (reason == null || !reason.matches("[a-z_]{1,64}") ||
                delayText == null || !delayText.matches("[0-9]{1,6}"))
            throw new IllegalArgumentException("reason or delay");
        long delay = Long.parseLong(delayText);
        if ("ready".equals(state) || "stop".equals(state)) {
            if (delay != 0) throw new IllegalArgumentException("terminal delay");
        } else if ("wait".equals(state)) {
            if (delay > 0) {
                long limit = "controller_warmup".equals(reason) ? 45000 :
                        "identity_settle".equals(reason) ? 15000 :
                        "restart_cooldown".equals(reason) ? 20000 : 0;
                if (delay > limit) throw new IllegalArgumentException("unproven delay");
            }
        } else if ("signalled".equals(state)) {
            if (probe || delay != 1000 || !"term_sent".equals(reason))
                throw new IllegalArgumentException("signal result");
        } else {
            throw new IllegalArgumentException("state");
        }
        return new RecoveryResult(state, reason, delay, found);
    }
}
