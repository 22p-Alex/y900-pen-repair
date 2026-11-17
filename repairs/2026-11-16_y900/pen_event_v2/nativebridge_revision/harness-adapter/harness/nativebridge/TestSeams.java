package harness.nativebridge;
import harness.runtime.*;import java.nio.file.*;import android.content.Context;
/** Platform-only seams. No bridge decisions, synthetic JSON, transitions or show counts here. */
public final class TestSeams {
 public static TestEnvironment env;
 public static long version=17040000;
 public static int battery=73;
 public static int sender=2000;
 public static Boolean nativeLink;
 public static String fingerprint="9c3a563d8cd917505b86c32b0c11b3875d910f6a99a6f6c1a73a1f6327bfa1c8";
 public static boolean debounceCollapsed=true;
 public static int hideCount,shownPercent;
 public static boolean connected(){return nativeLink!=null?nativeLink:env!=null && "1".equals(env.resolver.getGlobalForTest("lenovo_pen_link_connected"));}
 public static long debounce(){return debounceCollapsed?0:100;}
 public static void transition(String p,String r,long e){env.observeTransition(p,r,e);}
 public static void wrote(java.io.File file)throws Exception{env.recordStateWrite(file,Files.readAllBytes(file.toPath()));}
}
