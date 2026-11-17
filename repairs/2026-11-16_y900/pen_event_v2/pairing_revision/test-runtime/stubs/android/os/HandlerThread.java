package android.os;

/** HandlerThread whose looper actually runs on its named host thread. */
public class HandlerThread extends Thread {
    private Looper looper;

    public HandlerThread(String name) {
        super(name);
        setDaemon(true);
    }

    @Override
    public synchronized void start() {
        if (looper != null) throw new IllegalStateException("thread already started");
        looper = new Looper();
        looper.bind(this);
        super.start();
    }

    @Override
    public void run() {
        Looper current = looper;
        if (current == null) throw new IllegalStateException("thread not started");
        current.run();
    }

    public Looper getLooper() {
        return looper;
    }

    public boolean quitSafely() {
        Looper current = looper;
        if (current == null) return false;
        current.quitSafely();
        return true;
    }

    public boolean awaitTerminationForTest(long timeoutMs) throws InterruptedException {
        if (!isAlive()) return true;
        join(timeoutMs);
        return !isAlive();
    }
}
