package x3;
import android.content.Context;import de.robv.android.xposed.XposedBridge;
public class c {
 public static void i(Context c){harness.nativebridge.TestSeams.hideCount++;}
 public static void g(Context c){try{XposedBridge.dispatch(x3.c.class.getDeclaredMethod("g",Context.class),null,new Object[]{c},a->null);}catch(Throwable t){throw new IllegalStateException(t);}}
}
