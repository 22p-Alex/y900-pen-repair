package de.robv.android.xposed;
public abstract class XC_MethodReplacement extends XC_MethodHook {
    public XC_MethodReplacement() {} public XC_MethodReplacement(int priority) { super(priority); }
    protected abstract Object replaceHookedMethod(MethodHookParam param) throws Throwable;
    protected final void beforeHookedMethod(MethodHookParam param) throws Throwable { param.setResult(replaceHookedMethod(param)); }
    public static XC_MethodReplacement returnConstant(Object value) { return new XC_MethodReplacement() { protected Object replaceHookedMethod(MethodHookParam param) { return value; } }; }
    public static final XC_MethodReplacement DO_NOTHING=returnConstant(null);
}
