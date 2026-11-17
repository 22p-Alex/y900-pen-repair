package penfix.pairing;

import java.util.Locale;

/** Production policy, driven only by dock/bond/adapter events and finite deadlines. */
public final class PairingPolicy {
    public static final long ROUND_TIMEOUT_MS = 45000;
    public static final long UNKNOWN_RETRY_INTERVAL_MS = 10000;
    public static final int MAX_KNOWN_ATTEMPTS = 1;
    public static final int MAX_UNKNOWN_ATTEMPTS = 5;
    public static final int NONE = 10, BONDING = 11, BONDED = 12, UNKNOWN_BOND = -1;
    public enum Reason {
        UNDOCKED, DOCK_UNKNOWN, BLUETOOTH_OFF, BOND_UNKNOWN, ALREADY_BONDED,
        BONDING_NO_RETRY, ROUND_DEADLINE_WHILE_BONDING, PAIRING_SUCCEEDED,
        PAIRING_FAILED, ROUND_CONSUMED, REQUEST_KNOWN, REQUEST_SCAN, WAITING,
        ROUND_TIMEOUT, CLOSED
    }
    public static final class Decision {
        public final Reason reason;
        public final boolean send;
        public final String mac;
        public final long generation, deadline, retryAt;
        Decision(Reason reason, boolean send, String mac, long generation, long deadline, long retryAt) {
            this.reason = reason; this.send = send; this.mac = mac;
            this.generation = generation; this.deadline = deadline; this.retryAt = retryAt;
        }
    }

    private boolean dockSession, consumed, active, bonding, bondResultPending, closed;
    private int attempts;
    private long generation, deadline = -1, retryAt = -1;
    private String lastStable = "UNDOCKED";

    public static String normalize(String raw) {
        if (raw == null) return "";
        String value = raw.trim().toUpperCase(Locale.ROOT);
        if (value.matches("[0-9A-F]{12}"))
            value = value.replaceAll("(..)(?!$)", "$1:");
        if (!value.matches("(?:[0-9A-F]{2}:){5}[0-9A-F]{2}") ||
                value.equals("00:00:00:00:00:00") || value.equals("FF:FF:FF:FF:FF:FF")) return "";
        return value;
    }
    public static String address(String known, String coil) {
        String first = normalize(known);
        return first.isEmpty() ? normalize(coil) : first;
    }

    public synchronized Decision update(String dock, boolean enabled, int bond,
                                        String known, String coil, long now) {
        String mac = address(known, coil);
        if (closed) return decision(Reason.CLOSED, false, mac);
        if ("UNDOCKED".equals(dock)) {
            if (dockSession) generation++;
            dockSession = false; consumed = false; bonding = false; bondResultPending = false; attempts = 0;
            lastStable = "UNDOCKED"; stop();
            return decision(Reason.UNDOCKED, false, mac);
        }
        if (!"DOCKED".equals(dock)) {
            // Uncertain samples do not create a second edge when docking becomes known again.
            if (active) { consumed = true; stop(); }
            return decision(Reason.DOCK_UNKNOWN, false, mac);
        }
        if (!dockSession && "UNDOCKED".equals(lastStable)) {
            dockSession = true; generation++; consumed = false; bonding = false; bondResultPending = false; attempts = 0;
        }
        lastStable = "DOCKED";
        if (!enabled) {
            consumed = true; bonding = false; bondResultPending = false;
            stop(); return decision(Reason.BLUETOOTH_OFF, false, mac);
        }
        if (bond == BONDED) {
            boolean succeeded = active || bondResultPending;
            consumed = true; bonding = false; bondResultPending = false; stop();
            return decision(succeeded ? Reason.PAIRING_SUCCEEDED : Reason.ALREADY_BONDED, false, mac);
        }
        if (bond == BONDING) {
            if (active) bondResultPending = true;
            bonding = true; consumed = true; retryAt = -1;
            if (active && now >= deadline) {
                stop(); return decision(Reason.ROUND_DEADLINE_WHILE_BONDING, false, mac);
            }
            return decision(Reason.BONDING_NO_RETRY, false, mac);
        }
        if (bond == NONE && bonding) {
            // The delegated attempt reached a terminal failure; do not let a later BONDED
            // event retroactively claim success for this attachment.
            bonding = false; bondResultPending = false;
            stop(); return decision(Reason.PAIRING_FAILED, false, mac);
        }
        // A failed binder query must not retain an expired timer and re-arm it at zero delay.
        if (active && now >= deadline) {
            if (bonding) {
                stop(); return decision(Reason.ROUND_DEADLINE_WHILE_BONDING, false, mac);
            }
            stop(); return decision(Reason.ROUND_TIMEOUT, false, mac);
        }
        if (bond != NONE) {
            retryAt = -1; // No re-dispatch on a failed binder query.
            return decision(Reason.BOND_UNKNOWN, false, mac);
        }
        if (active) {
            if (retryAt < 0 || now < retryAt) return decision(Reason.WAITING, false, mac);
        } else {
            if (consumed) return decision(Reason.ROUND_CONSUMED, false, mac);
            active = true; consumed = true; deadline = now + ROUND_TIMEOUT_MS;
        }
        int limit = mac.isEmpty() ? MAX_UNKNOWN_ATTEMPTS : MAX_KNOWN_ATTEMPTS;
        if (attempts >= limit) { retryAt = -1; return decision(Reason.WAITING, false, mac); }
        attempts++;
        retryAt = mac.isEmpty() && attempts < limit ? now + UNKNOWN_RETRY_INTERVAL_MS : -1;
        if (retryAt >= deadline) retryAt = -1;
        return decision(mac.isEmpty() ? Reason.REQUEST_SCAN : Reason.REQUEST_KNOWN, true, mac);
    }

    public synchronized String dispatchBlock(long token) {
        if (closed) return "closed";
        if (generation != token) return "generation_mismatch";
        if (bonding) return "bonding";
        if (!active) return "round_inactive";
        return "";
    }
    public synchronized boolean permits(long token) { return dispatchBlock(token).isEmpty(); }
    public synchronized boolean awaitingBondResult() { return bondResultPending; }
    public synchronized void close() { closed = true; generation++; stop(); }
    private void stop() { active = false; deadline = -1; retryAt = -1; }
    private Decision decision(Reason reason, boolean send, String mac) {
        return new Decision(reason, send, mac, generation, deadline, retryAt);
    }
}
