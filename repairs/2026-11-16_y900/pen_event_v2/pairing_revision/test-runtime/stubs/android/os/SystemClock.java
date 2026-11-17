package android.os;

/** Virtual monotonic clock used only by the host-side pairing tests. */
public final class SystemClock {
    private static long now;

    private SystemClock() { }

    public static synchronized long elapsedRealtime() {
        return now;
    }

    public static void setForTest(long value) {
        synchronized (SystemClock.class) {
            now = value;
        }
        Looper.wakeAllSchedulers();
    }

    public static void advanceForTest(long deltaMs) {
        if (deltaMs < 0) throw new IllegalArgumentException("negative advance");
        synchronized (SystemClock.class) {
            now = Math.addExact(now, deltaMs);
        }
        Looper.wakeAllSchedulers();
    }
}
