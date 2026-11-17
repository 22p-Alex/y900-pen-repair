package harness.runtime;

import java.util.*;

/** Single-threaded, stable FIFO for equal deadlines. No wall clock or worker threads. */
public final class VirtualClock {
    private static final class Task implements Comparable<Task> {
        final long due, sequence; final Object owner, token; final Runnable callback;
        Task(long due, long sequence, Object owner, Object token, Runnable callback) {
            this.due=due; this.sequence=sequence; this.owner=owner; this.token=token; this.callback=callback;
        }
        public int compareTo(Task other) {
            int order=Long.compare(due,other.due);
            return order!=0 ? order : Long.compare(sequence,other.sequence);
        }
    }
    private final PriorityQueue<Task> tasks=new PriorityQueue<>();
    private long now, sequence;
    private boolean advancing;
    public long now() { return now; }
    public void post(Object owner, Object token, Runnable callback, long due) {
        if(callback==null) throw new NullPointerException("callback");
        tasks.add(new Task(Math.max(now,due),sequence++,owner,token,callback));
    }
    public void remove(Object owner, Runnable callback, Object token, boolean all) {
        tasks.removeIf(t -> t.owner==owner && (all ? token==null || t.token==token : t.callback==callback));
    }
    public int pendingCount() { return tasks.size(); }
    public void runCurrent() { advanceTo(now); }
    public void advanceBy(long delta) {
        if(delta<0) throw new IllegalArgumentException("negative advance");
        advanceTo(Math.addExact(now,delta));
    }
    public void advanceTo(long target) {
        if(target<now) throw new IllegalArgumentException("clock cannot move backwards");
        if(advancing) throw new IllegalStateException("nested clock advancement");
        advancing=true;
        int executions=0;
        try {
            while(!tasks.isEmpty() && tasks.peek().due<=target) {
                if(++executions>100000) throw new AssertionError("runaway task loop");
                Task task=tasks.remove(); now=task.due; task.callback.run();
            }
            now=target;
        } finally { advancing=false; }
    }
}
