package de.robv.android.xposed;
import java.lang.reflect.Member;
public abstract class XC_MethodHook {
    public static final int PRIORITY_DEFAULT=50,PRIORITY_HIGHEST=10000,PRIORITY_LOWEST=-10000;
    public final int priority;
    public XC_MethodHook() { this(PRIORITY_DEFAULT); } public XC_MethodHook(int priority) { this.priority=priority; }
    protected void beforeHookedMethod(MethodHookParam param) throws Throwable {}
    protected void afterHookedMethod(MethodHookParam param) throws Throwable {}
    public static class MethodHookParam {
        public Member method;public Object thisObject;public Object[] args;
        private Object result;private Throwable throwable;boolean returnEarly;
        public Object getResult() { return result; }
        public void setResult(Object value) { result=value;throwable=null;returnEarly=true; }
        public Throwable getThrowable() { return throwable; }
        public boolean hasThrowable() { return throwable!=null; }
        public void setThrowable(Throwable value) { throwable=value;result=null;returnEarly=true; }
        public Object getResultOrThrowable() throws Throwable { if(throwable!=null)throw throwable;return result; }
    }
    public final class Unhook {
        private final Member method;Unhook(Member method) { this.method=method; }
        public Member getHookedMethod() { return method; }
        public XC_MethodHook getCallback() { return XC_MethodHook.this; }
        public void unhook() { XposedBridge.unhookMethod(method,XC_MethodHook.this); }
    }
}
