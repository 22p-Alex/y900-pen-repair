package harness.nativebridge;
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
   env.seedFile("penfix-native-state.enable","1\n");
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
