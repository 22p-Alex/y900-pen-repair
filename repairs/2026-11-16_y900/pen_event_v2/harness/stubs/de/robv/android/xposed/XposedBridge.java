package de.robv.android.xposed;
import java.lang.reflect.*;
import java.util.*;
import harness.runtime.HostRuntime;
public final class XposedBridge {
    @FunctionalInterface public interface Original { Object call(Object[] args) throws Throwable; }
    private static final Map<Member,List<XC_MethodHook>> hooks=new LinkedHashMap<>();
    private static final Set<Member> bypass=new HashSet<>();
    public static XC_MethodHook.Unhook hookMethod(Member member,XC_MethodHook callback) {
        hooks.computeIfAbsent(member,k -> new ArrayList<>()).add(callback);HostRuntime.note("HOOK "+member);return callback.new Unhook(member);
    }
    public static void unhookMethod(Member member,XC_MethodHook callback) { List<XC_MethodHook> list=hooks.get(member);if(list!=null) { list.remove(callback);if(list.isEmpty())hooks.remove(member); } }
    public static Set<XC_MethodHook.Unhook> hookAllMethods(Class<?> type,String name,XC_MethodHook callback) { Set<XC_MethodHook.Unhook> out=new LinkedHashSet<>();for(Method m:type.getDeclaredMethods())if(m.getName().equals(name))out.add(hookMethod(m,callback));return out; }
    public static Set<XC_MethodHook.Unhook> hookAllConstructors(Class<?> type,XC_MethodHook callback) { Set<XC_MethodHook.Unhook> out=new LinkedHashSet<>();for(Constructor<?> c:type.getDeclaredConstructors())out.add(hookMethod(c,callback));return out; }
    public static int hookCountForTest() { return hooks.values().stream().mapToInt(List::size).sum(); }
    public static void resetForTest() { hooks.clear();bypass.clear();XposedHelpers.resetForTest(); }
    /** Only cooperative fixtures call this. This JVM stub DOES NOT rewrite arbitrary bytecode. */
    public static Object dispatch(Member member,Object receiver,Object[] args,Original original) throws Throwable {
        if(bypass.contains(member))return original.call(args);
        List<XC_MethodHook> list=new ArrayList<>(hooks.getOrDefault(member,Collections.emptyList()));
        list.sort((a,b) -> Integer.compare(b.priority,a.priority));
        XC_MethodHook.MethodHookParam p=new XC_MethodHook.MethodHookParam();p.method=member;p.thisObject=receiver;p.args=args;
        int ran=0;
        for(XC_MethodHook h:list) { h.beforeHookedMethod(p);ran++;if(p.returnEarly)break; }
        if(!p.returnEarly) { try { p.setResult(original.call(p.args)); }catch(Throwable t) { p.setThrowable(t); } }
        for(int i=ran-1;i>=0;i--)list.get(i).afterHookedMethod(p);
        return p.getResultOrThrowable();
    }
    public static Object invokeOriginalMethod(Member member,Object receiver,Object[] args) throws Throwable {
        bypass.add(member);try { if(member instanceof Method) { ((Method)member).setAccessible(true);return ((Method)member).invoke(receiver,args); }return ((Constructor<?>)member).newInstance(args); }
        catch(InvocationTargetException e) { throw e.getCause(); }finally { bypass.remove(member); }
    }
    public static void log(String value) { android.util.Log.i("Xposed",value); }
    public static void log(Throwable value) { log(android.util.Log.getStackTraceString(value)); }
}
