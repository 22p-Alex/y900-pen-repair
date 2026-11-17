package android.os;

import java.util.Comparator;
import java.util.PriorityQueue;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

/** FIFO-immediate, virtual-time-delayed looper backed by one real host thread. */
public final class Looper {
    private static final Set<Looper> RUNNING = ConcurrentHashMap.newKeySet();
    private static final AtomicLong SEQUENCE = new AtomicLong();

    private final Object monitor = new Object();
    private final PriorityQueue<Task> tasks = new PriorityQueue<>(Comparator
            .comparingLong((Task task) -> task.dueAt)
            .thenComparingLong(task -> task.sequence));
    private Thread thread;
    private boolean accepting = true;
    private boolean terminated;
    private int pauses;

    Looper() { }

    void bind(Thread owner) {
        this.thread = owner;
        RUNNING.add(this);
    }

    public Thread getThread() {
        return thread;
    }

    public boolean isAlive() {
        return thread != null && thread.isAlive();
    }

    public void pauseForTest() {
        synchronized (monitor) {
            pauses++;
        }
    }

    public void resumeForTest() {
        synchronized (monitor) {
            if (pauses == 0) throw new IllegalStateException("looper is not paused");
            pauses--;
            monitor.notifyAll();
        }
    }

    public int pendingCountForTest(Handler owner) {
        synchronized (monitor) {
            int count = 0;
            for (Task task : tasks) {
                if (task.owner == owner && !task.cancelled) count++;
            }
            return count;
        }
    }

    boolean enqueue(Handler owner, Runnable runnable, long delayMs) {
        if (runnable == null) throw new NullPointerException("runnable");
        long now = SystemClock.elapsedRealtime();
        long due = saturatedAdd(now, Math.max(0, delayMs));
        synchronized (monitor) {
            if (!accepting) return false;
            tasks.add(new Task(owner, runnable, due, SEQUENCE.getAndIncrement()));
            monitor.notifyAll();
            return true;
        }
    }

    int removeCallbacks(Handler owner, Runnable callback, boolean all) {
        int removed = 0;
        synchronized (monitor) {
            for (Task task : tasks) {
                if (task.owner == owner && !task.cancelled && (all || task.runnable == callback)) {
                    task.cancelled = true;
                    removed++;
                }
            }
            monitor.notifyAll();
        }
        return removed;
    }

    void quitSafely() {
        long now = SystemClock.elapsedRealtime();
        synchronized (monitor) {
            accepting = false;
            for (Task task : tasks) {
                if (task.dueAt > now) task.cancelled = true;
            }
            monitor.notifyAll();
        }
    }

    /** Runs until quitSafely and all messages due at the virtual quit instant are consumed. */
    public void run() {
        try {
            while (true) {
                Task next;
                synchronized (monitor) {
                    while (true) {
                        if (!accepting && tasks.isEmpty()) return;
                        Task head = tasks.peek();
                        if (head == null) {
                            if (!accepting) return;
                            monitor.wait(100);
                            continue;
                        }
                        if (head.cancelled) {
                            tasks.poll();
                            continue;
                        }
                        if (pauses > 0) {
                            monitor.wait(100);
                            continue;
                        }
                        long now = SystemClock.elapsedRealtime();
                        if (head.dueAt <= now) {
                            next = tasks.poll();
                            break;
                        }
                        monitor.wait(Math.min(100, head.dueAt - now));
                    }
                }
                try {
                    next.runnable.run();
                } catch (Throwable problem) {
                    problem.printStackTrace(System.err);
                }
            }
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
        } finally {
            RUNNING.remove(this);
            synchronized (monitor) {
                terminated = true;
                monitor.notifyAll();
            }
        }
    }

    static void wakeAllSchedulers() {
        for (Looper looper : RUNNING) {
            synchronized (looper.monitor) {
                looper.monitor.notifyAll();
            }
        }
    }

    private static long saturatedAdd(long left, long right) {
        if (right > 0 && left > Long.MAX_VALUE - right) return Long.MAX_VALUE;
        return left + right;
    }

    private static final class Task {
        final Handler owner;
        final Runnable runnable;
        final long dueAt;
        final long sequence;
        boolean cancelled;

        Task(Handler owner, Runnable runnable, long dueAt, long sequence) {
            this.owner = owner;
            this.runnable = runnable;
            this.dueAt = dueAt;
            this.sequence = sequence;
        }
    }
}
