package android.content;

/** Passive receiver contract; Context delivers broadcasts on the registered Handler. */
public abstract class BroadcastReceiver {
    public abstract void onReceive(Context context, Intent intent);
}
