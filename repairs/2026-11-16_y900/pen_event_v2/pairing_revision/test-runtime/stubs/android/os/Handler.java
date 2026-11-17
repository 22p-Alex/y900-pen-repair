package android.os;

import java.util.concurrent.atomic.AtomicInteger;

/** Minimal Handler with observable posts and virtual-time scheduling. */
public class Handler {
    private final Looper looper;
    private final AtomicInteger posts = new AtomicInteger();
    private final AtomicInteger delayedPosts = new AtomicInteger();
    private final AtomicInteger removeCalls = new AtomicInteger();

    public Handler(Looper looper) {
        if (looper == null) throw new NullPointerException("looper");
        this.looper = looper;
    }

    public final Looper getLooper() {
        return looper;
    }

    public final boolean post(Runnable runnable) {
        boolean accepted = looper.enqueue(this, runnable, 0);
        if (accepted) posts.incrementAndGet();
        return accepted;
    }

    public final boolean postDelayed(Runnable runnable, long delayMillis) {
        boolean accepted = looper.enqueue(this, runnable, delayMillis);
        if (accepted) {
            posts.incrementAndGet();
            delayedPosts.incrementAndGet();
        }
        return accepted;
    }

    public final void removeCallbacks(Runnable runnable) {
        removeCalls.incrementAndGet();
        looper.removeCallbacks(this, runnable, false);
    }

    public final void removeCallbacksAndMessages(Object token) {
        removeCalls.incrementAndGet();
        looper.removeCallbacks(this, null, true);
    }

    public int totalPostCountForTest() {
        return posts.get();
    }

    public int delayedPostCountForTest() {
        return delayedPosts.get();
    }

    public int removeCallCountForTest() {
        return removeCalls.get();
    }

    public int pendingCountForTest() {
        return looper.pendingCountForTest(this);
    }
}
