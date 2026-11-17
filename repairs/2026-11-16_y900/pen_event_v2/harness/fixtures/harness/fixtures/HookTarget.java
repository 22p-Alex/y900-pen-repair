package harness.fixtures;
import de.robv.android.xposed.XposedBridge;
public final class HookTarget {
    public int call(int input) throws Throwable { return (Integer)XposedBridge.dispatch(HookTarget.class.getDeclaredMethod("call",int.class),this,new Object[]{input},args -> (Integer)args[0]+1); }
}
