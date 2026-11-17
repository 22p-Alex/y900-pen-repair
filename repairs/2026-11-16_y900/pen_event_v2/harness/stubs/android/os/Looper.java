package android.os;
public final class Looper {
    private static Looper main=new Looper();
    public static void resetForTest() { main=new Looper(); }
    public static Looper getMainLooper() { return main; }
    public static Looper myLooper() { return main; }
    public static void prepare() {}
    public static void prepareMainLooper() {}
    public static void loop() { throw new AssertionError("test must drive VirtualClock explicitly"); }
    public void quit() {}
    public void quitSafely() {}
}
