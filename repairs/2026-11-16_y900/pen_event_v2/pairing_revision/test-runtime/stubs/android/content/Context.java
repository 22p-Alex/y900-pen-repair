package android.content;

import android.os.Handler;
import java.util.Objects;

/** Host context that records the real receiver registration and delivers queued broadcasts. */
public class Context {
    public static final int RECEIVER_EXPORTED = 0x0002;

    private Registration registration;
    private int registerCalls;
    private int unregisterCalls;

    public synchronized Intent registerReceiver(BroadcastReceiver receiver, IntentFilter filter,
                                                String broadcastPermission, Handler scheduler,
                                                int flags) {
        Objects.requireNonNull(receiver, "receiver");
        Objects.requireNonNull(filter, "filter");
        Objects.requireNonNull(scheduler, "scheduler");
        if (registration != null) throw new IllegalStateException("receiver already registered");
        registration = new Registration(receiver, filter, broadcastPermission, scheduler, flags);
        registerCalls++;
        return null;
    }

    public synchronized void unregisterReceiver(BroadcastReceiver receiver) {
        if (registration == null || registration.receiver != receiver)
            throw new IllegalArgumentException("receiver is not registered");
        registration = null;
        unregisterCalls++;
    }

    public synchronized Registration registrationForTest() {
        return registration;
    }

    public synchronized int registerCallCountForTest() {
        return registerCalls;
    }

    public synchronized int unregisterCallCountForTest() {
        return unregisterCalls;
    }

    public void sendBroadcastForTest(Intent intent) {
        Registration current;
        synchronized (this) {
            current = registration;
        }
        if (current == null) throw new IllegalStateException("no registered receiver");
        if (!current.handler.post(() -> current.receiver.onReceive(this, intent)))
            throw new IllegalStateException("looper rejected broadcast delivery");
    }

    public static final class Registration {
        public final BroadcastReceiver receiver;
        public final IntentFilter filter;
        public final String permission;
        public final Handler handler;
        public final int flags;

        Registration(BroadcastReceiver receiver, IntentFilter filter, String permission,
                     Handler handler, int flags) {
            this.receiver = receiver;
            this.filter = filter;
            this.permission = permission;
            this.handler = handler;
            this.flags = flags;
        }
    }
}
