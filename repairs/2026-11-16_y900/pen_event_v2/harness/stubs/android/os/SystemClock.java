package android.os;
import harness.runtime.HostRuntime;
public final class SystemClock {
    public static long elapsedRealtime() { return HostRuntime.clock.now(); }
    public static long uptimeMillis() { return HostRuntime.clock.now(); }
    public static long elapsedRealtimeNanos() { return elapsedRealtime()*1000000L; }
    public static void sleep(long millis) { throw new AssertionError("real sleeping is forbidden; advance VirtualClock"); }
}
