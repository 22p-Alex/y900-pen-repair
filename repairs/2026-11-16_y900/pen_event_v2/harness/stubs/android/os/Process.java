package android.os;
import harness.runtime.HostRuntime;
public final class Process {
    public static int myPid() { return HostRuntime.pid; }
    public static int myUid() { return 1000; }
    public static void killProcess(int pid) { throw new AssertionError("no process control in offline harness"); }
}
