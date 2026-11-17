package harness.fixtures;
import de.robv.android.xposed.XposedBridge;
public final class NativeCallbacks {
    public static void onLinkState(boolean linked) { try { XposedBridge.dispatch(NativeCallbacks.class.getDeclaredMethod("onLinkState",boolean.class),null,new Object[]{linked},args -> null); }catch(Throwable t) { throw new IllegalStateException(t); } }
}
