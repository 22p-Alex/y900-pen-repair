package penfix.boot;

/** Main-thread event scheduling. There is no periodic tick. */
public final class EventGate {
    public static final long COALESCE_MS = 250;
    private final long deadline;
    private long eventAt = -1;
    private long deferredAt = -1;
    private boolean running;
    private boolean closed;

    public EventGate(long started, long duration) {
        if (started < 0 || duration <= 0) throw new IllegalArgumentException("time");
        deadline = started + duration;
    }

    public void event(long now) {
        if (closed || now >= deadline) return;
        long due = now + COALESCE_MS;
        if (eventAt < 0 || due < eventAt) eventAt = due;
    }

    public long nextDue() {
        if (closed) return -1;
        long due = deadline;
        if (!running && eventAt >= 0) due = Math.min(due, eventAt);
        if (!running && deferredAt >= 0) due = Math.min(due, deferredAt);
        return due;
    }

    public boolean begin(long now) {
        if (closed || running || now >= deadline || now < nextDue()) return false;
        running = true;
        eventAt = -1;
        if (deferredAt >= 0 && deferredAt <= now) deferredAt = -1;
        return true;
    }

    public void complete(long now, RecoveryResult result) {
        if (!running) throw new IllegalStateException("no check");
        running = false;
        if (closed) return;
        if (now >= deadline || result.terminal()) {
            close();
            return;
        }
        if (result.delayMs > 0) {
            long due = Math.min(deadline, now + result.delayMs);
            if (deferredAt < 0 || due < deferredAt) deferredAt = due;
        }
        // An event received while the worker was busy is retained, not lost.
        // A wait-without-delay never invents a timer or cancels a proven guard.
    }

    public long deadline() { return deadline; }
    public boolean running() { return running; }
    public boolean closed() { return closed; }
    public void close() { closed = true; eventAt = deferredAt = -1; }
}
