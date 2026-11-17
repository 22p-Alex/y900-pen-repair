package android.util;
import harness.runtime.HostRuntime;
import java.io.*;
public final class Log {
    private static int out(String level,String tag,String message) { HostRuntime.logs.add(level+"/"+tag+": "+message);HostRuntime.note("LOG "+tag+" "+message);return 0; }
    public static int i(String tag,String msg) { return out("I",tag,msg); }
    public static int d(String tag,String msg) { return out("D",tag,msg); }
    public static int w(String tag,String msg) { return out("W",tag,msg); }
    public static int e(String tag,String msg) { return out("E",tag,msg); }
    public static int v(String tag,String msg) { return out("V",tag,msg); }
    public static int w(String tag,String msg,Throwable t) { return w(tag,msg+" "+getStackTraceString(t)); }
    public static int e(String tag,String msg,Throwable t) { return e(tag,msg+" "+getStackTraceString(t)); }
    public static String getStackTraceString(Throwable t) { StringWriter sw=new StringWriter();t.printStackTrace(new PrintWriter(sw));return sw.toString(); }
}
