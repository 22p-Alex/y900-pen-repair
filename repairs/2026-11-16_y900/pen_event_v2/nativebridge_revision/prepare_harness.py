from pathlib import Path
import shutil
R=Path(__file__).resolve().parent
H=R/'harness-runtime'
A=R/'harness-adapter'
for name in ('stubs','fixtures'):
    shutil.rmtree(H/name)
    shutil.copytree(R.parent/'harness'/name,H/name)
def put(path,text):
    path.parent.mkdir(parents=True,exist_ok=True);path.write_text(text)
# Only copied runtime stubs are extended. Original harness files/oracles remain byte identical.
p=H/'stubs/android/content/Context.java'
s=p.read_text().replace('    public Context getApplicationContext()', '''    public android.content.pm.PackageManager getPackageManager(){return new android.content.pm.PackageManager();}
    public android.content.pm.ApplicationInfo getApplicationInfo(){return new android.content.pm.ApplicationInfo();}
    public Context getApplicationContext()''');p.write_text(s)
put(A/'android/content/pm/PackageManager.java','''package android.content.pm;
public class PackageManager { public PackageInfo getPackageInfo(String p,int f){return new PackageInfo();} }
''')
put(A/'android/content/pm/PackageInfo.java','''package android.content.pm;
public class PackageInfo { public long getLongVersionCode(){return harness.nativebridge.TestSeams.version;} }
''')
put(A/'android/content/pm/ApplicationInfo.java','''package android.content.pm;
public class ApplicationInfo { public String sourceDir="offline-ROM-fixture"; }
''')
put(A/'android/os/IInterface.java','''package android.os;public interface IInterface { IBinder asBinder(); }
''')
put(H/'stubs/android/os/IBinder.java','''package android.os;
public interface IBinder {
 interface DeathRecipient { void binderDied(); }
 default void linkToDeath(DeathRecipient r,int flags){}
 default boolean unlinkToDeath(DeathRecipient r,int flags){return true;}
 default boolean isBinderAlive(){return true;}
 default String getInterfaceDescriptor(){return "offline.IPencilPanelCallback";}
}
''')
p=H/'stubs/de/robv/android/xposed/XC_MethodHook.java'
s=p.read_text().replace('        private Object result;', '        private final java.util.Map<String,Object> extras=new java.util.HashMap<>();\n        public void setObjectExtra(String k,Object v){extras.put(k,v);}\n        public Object getObjectExtra(String k){return extras.get(k); }\n        private Object result;');p.write_text(s)
p=H/'stubs/android/content/BroadcastReceiver.java'
s=p.read_text().replace('public abstract void onReceive', 'public int getSentFromUid(){return harness.nativebridge.TestSeams.sender;}\n public abstract void onReceive');p.write_text(s)
p=H/'stubs/android/bluetooth/BluetoothDevice.java'
s=p.read_text().replace('    public String getAlias()', '''    public int getBatteryLevel(){return harness.nativebridge.TestSeams.battery;}
    public boolean isConnected(){return harness.nativebridge.TestSeams.connected();}
    public String getAlias()''');p.write_text(s)
p=H/'stubs/android/content/ContentResolver.java'
s=p.read_text().replace('public boolean putGlobalForTest(String key,String value) {', 'public boolean putGlobalForTest(String key,String value) { if(key.equals("lenovo_pen_link_connected"))harness.nativebridge.TestSeams.nativeLink=null;');p.write_text(s)
p=H/'stubs/android/os/Handler.java'
s=p.read_text().replace('    public boolean post(Runnable r) { return postDelayed(r,0); }','''    public static java.util.function.Consumer<Runnable> capture;
    public boolean post(Runnable r) { if(capture!=null){capture.accept(r);return true;}return postDelayed(r,0); }''');p.write_text(s)
p=H/'fixtures/com/oplus/ipemanager/btadsorb/CoreService.java'
s=p.read_text().replace('    public CoreService(Context context)', '    public com.oplus.ipemanager.btadsorb.ble.k0 b=new com.oplus.ipemanager.btadsorb.ble.k0();\n    public CoreService(Context context)');s=s.replace('public class CoreService extends Service', 'public final class CoreService extends Service')
s=s.replace('public void onCreate()', 'public final void onCreate()')
s=s.replace('    @Override public IBinder onBind', '''    @Override public final void onDestroy(){try{XposedBridge.dispatch(CoreService.class.getDeclaredMethod("onDestroy"),this,new Object[0],args->null);}catch(Throwable t){throw new IllegalStateException(t);}}
    @Override public IBinder onBind''')
p.write_text(s)
put(A/'harness/nativebridge/TestSeams.java','''package harness.nativebridge;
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
''')
for name in ('d0','e0','h0','i0','f0'):
    put(A/f'com/oplus/ipemanager/btadsorb/ble/{name}.java',f'''package com.oplus.ipemanager.btadsorb.ble;
import android.os.IInterface;import de.robv.android.xposed.XposedBridge;
public class {name} {{
 public final k0 owner;
 public {name}(k0 owner){{this.owner=owner;}}
 private Object dispatch(String n,Class<?>[] types,Object...args){{try{{return XposedBridge.dispatch({name}.class.getDeclaredMethod(n,types),this,args,a->n.equals("getChargingState")?false:0);}}catch(Throwable e){{throw new IllegalStateException(e);}}}}
 public int getBatteryLevel(){{return (Integer)dispatch("getBatteryLevel",new Class<?>[0]);}}
 public int getConnectState(){{return (Integer)dispatch("getConnectState",new Class<?>[0]);}}
 public boolean getChargingState(){{return (Boolean)dispatch("getChargingState",new Class<?>[0]);}}
 public int getPencilConnectState(String mac){{return (Integer)dispatch("getPencilConnectState",new Class<?>[]{{String.class}},mac);}}
 public void registerPencilPanelCallback(IInterface cb){{dispatch("registerPencilPanelCallback",new Class<?>[]{{IInterface.class}},cb);}}
 public void setIUIPageCbBinder(IInterface cb){{dispatch("setIUIPageCbBinder",new Class<?>[]{{IInterface.class}},cb);}}
 public void setISdkAidlCallback(IInterface cb){{dispatch("setISdkAidlCallback",new Class<?>[]{{IInterface.class}},cb);}}
 public void unregisterPencilPanelCallback(IInterface cb){{dispatch("unregisterPencilPanelCallback",new Class<?>[]{{IInterface.class}},cb);}}
 public void unsetISdkAidlCallback(IInterface cb){{dispatch("unsetISdkAidlCallback",new Class<?>[]{{IInterface.class}},cb);}}
 public void clearIUIPageCbBinder(IInterface cb){{dispatch("clearIUIPageCbBinder",new Class<?>[]{{IInterface.class}},cb);}}
}}
''')
put(A/'com/oplus/ipemanager/btadsorb/ble/k0.java','''package com.oplus.ipemanager.btadsorb.ble;
import android.content.Context;import harness.nativebridge.TestSeams;import de.robv.android.xposed.XposedBridge;
public class k0 {
 public int L=-1;
 public d0 d=new d0(this);public e0 e=new e0(this);public h0 h=new h0(this);public i0 i=new i0(this);public f0 f=new f0(this);
 public void B0(int percent){try{XposedBridge.dispatch(k0.class.getDeclaredMethod("B0",int.class),this,new Object[]{percent},args->{
  if((Integer)args[0]<0)throw new AssertionError("unknown battery must not display");
  TestSeams.shownPercent=(Integer)args[0];x3.c.g(TestSeams.env.context);TestSeams.env.note("SHOW");return null;
 });}catch(Throwable t){throw new IllegalStateException(t);}}
}
''')
put(A/'x3/c.java','''package x3;
import android.content.Context;import de.robv.android.xposed.XposedBridge;
public class c {
 public static void i(Context c){harness.nativebridge.TestSeams.hideCount++;}
 public static void g(Context c){try{XposedBridge.dispatch(x3.c.class.getDeclaredMethod("g",Context.class),null,new Object[]{c},a->null);}catch(Throwable t){throw new IllegalStateException(t);}}
}
''')
put(A/'c2/b.java','''package c2;import android.content.Context;
public class b { public static void g(Context c,int v,String k){} public static void i(Context c,String k,String v){} }
''')
put(A/'harness/nativebridge/Panel.java','''package harness.nativebridge;import android.os.*;
public class Panel implements IInterface {
 private final IBinder binder=new Binder();public IBinder asBinder(){return binder;}
 public void onConnectState(int s){}public void onBatteryLevel(int s){}public void onChargingState(boolean c){}
}
''')
put(A/'harness/nativebridge/NativeAdapter.java','''package harness.nativebridge;
import harness.api.*;import harness.runtime.*;import java.lang.reflect.*;import java.nio.file.*;import android.os.*;
import de.robv.android.xposed.callbacks.XC_LoadPackage;
public class NativeAdapter implements BridgeAdapter,AutoCloseable {
 protected Object bridge;protected Class<?> type;protected TestEnvironment env;
 protected com.oplus.ipemanager.btadsorb.CoreService service;
 private IsolatedProductionLoader loader;
 protected String className(){return "local.penfix.compat.NativeBridgeV2";}
 protected void configure(){}
 public void boot(TestEnvironment environment)throws Exception{
  env=environment;TestSeams.env=env;
  if(bridge==null){
   TestSeams.nativeLink=null;TestSeams.version=17040000;TestSeams.battery=73;TestSeams.debounceCollapsed=true;
   TestSeams.fingerprint="9c3a563d8cd917505b86c32b0c11b3875d910f6a99a6f6c1a73a1f6327bfa1c8";
   env.seedFile("penfix-native-state.enable","1\\n");
   loader=new IsolatedProductionLoader("local.penfix.compat.");type=Class.forName(className(),true,loader);bridge=type.getDeclaredConstructor().newInstance();
   service=new com.oplus.ipemanager.btadsorb.CoreService(env.context);configure();
   XC_LoadPackage.LoadPackageParam p=new XC_LoadPackage.LoadPackageParam();p.packageName="com.oplus.ipemanager";p.processName=p.packageName+":ble";p.classLoader=loader;
   type.getDeclaredMethod("handleLoadPackage",XC_LoadPackage.LoadPackageParam.class).invoke(bridge,p);
  }
  service.onCreate();
 }
 protected Object field(String n){try{Field f=type.getDeclaredField(n);f.setAccessible(true);return f.get(bridge);}catch(Exception e){throw new IllegalStateException(e);}}
 protected long number(String n){return ((Number)field(n)).longValue();}
 public Snapshot snapshot(){return new Snapshot((String)field("phase"),number("epoch"),number("revision"),number("state")==2,field("pending")!=null,(Boolean)field("verified"),(Boolean)field("primed"));}
 public AsyncTaskKind asyncTaskKind(){return AsyncTaskKind.RESOURCE_REGISTRATION;}
 public int registeredCallbackCount(){return ((java.util.Set<?>)field("callbacks")).size();}
 public Runnable captureLinkCallback(boolean linked){return captureAsyncTask(linked);}
 public Runnable captureAsyncTask(boolean linked){
  final Runnable[] captured={null};
  Handler.capture=r->{if(captured[0]!=null)throw new AssertionError("multiple captured tasks");captured[0]=r;};
  try{service.b.d.registerPencilPanelCallback(new Panel());}finally{Handler.capture=null;}
  if(captured[0]==null)throw new AssertionError("actual native registration hook did not queue callback");
  return captured[0]; // Resource registration: never forge a LINK_STATE event.
 }
 public long requestTtlMillis(){try{Field f=type.getDeclaredField("requestTtl");f.setAccessible(true);return f.getLong(bridge);}catch(Exception e){throw new IllegalStateException(e);}}
 public void close()throws Exception{Handler.capture=null;if(loader!=null)loader.close();}
}
''')
put(A/'harness/nativebridge/BeforeAdapter.java','''package harness.nativebridge;import harness.api.Snapshot;
public final class BeforeAdapter extends NativeAdapter {
 protected String className(){return "local.penfix.compat.NativeBridge";}
 public long requestTtlMillis(){return 5000;} // Legacy has no TTL: prospective V2 deadline used to expose absent latch.
 public Snapshot snapshot(){return new Snapshot((Boolean)field("verified")?"READY":"WAIT_IDENTITY",0,number("revision"),number("state")==2,false,(Boolean)field("verified"),(Boolean)field("primed"));}
}
''')
# Test source copies: only platform identity/hash I/O, deterministic debounce and observation seams.
s=(R/'src/local/penfix/compat/NativeBridgeV2.java').read_text()
a=s.index('        MessageDigest md=');b=s.index('    private void initProcessIdentity()',a)
s=s[:a]+'''        return harness.nativebridge.TestSeams.fingerprint;
    }
'''+s[b:]
a=s.index('        bootId=new String(');b=s.index('    private void hookOnce(',a)
s=s[:a]+'''        bootId=harness.nativebridge.TestSeams.env.bootId;
        starttime=harness.nativebridge.TestSeams.env.processStarttime;
    }
'''+s[b:]
s=s.replace('phase=next;reason=why;', 'phase=next;reason=why;harness.nativebridge.TestSeams.transition(phase,reason,epoch);')
s=s.replace('throw new java.io.IOException("atomic state rename failed");','throw new java.io.IOException("atomic state rename failed");\n        harness.nativebridge.TestSeams.wrote(target);')
s=s.replace('main.postDelayed(refreshTask,100);','main.postDelayed(refreshTask,harness.nativebridge.TestSeams.debounce());')
s=s.replace('}},100);}', '}},harness.nativebridge.TestSeams.debounce());}')
put(R/'test-src/after/local/penfix/compat/NativeBridgeV2.java',s)
s=(R/'original/local/penfix/compat/NativeBridge.java').read_text()
a=s.index('        MessageDigest md=');b=s.index('        if(!HASH.equals(',a)
s=s[:a]+'''        StringBuilder digest=new StringBuilder(harness.nativebridge.TestSeams.fingerprint);
'''+s[b:]
s=s.replace('}},100);}', '}},harness.nativebridge.TestSeams.debounce());}')
put(R/'test-src/before/local/penfix/compat/NativeBridge.java',s)
