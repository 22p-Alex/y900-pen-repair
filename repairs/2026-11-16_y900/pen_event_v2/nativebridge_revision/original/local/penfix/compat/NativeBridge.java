package local.penfix.compat;

import android.bluetooth.BluetoothAdapter;
import android.bluetooth.BluetoothDevice;
import android.bluetooth.BluetoothManager;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.database.ContentObserver;
import android.os.Handler;
import android.os.IBinder;
import android.os.IInterface;
import android.os.Looper;
import android.os.PowerManager;
import android.os.SystemClock;
import android.provider.Settings;
import android.util.Log;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.security.MessageDigest;
import java.util.Collections;
import java.util.IdentityHashMap;
import java.util.Map;
import java.util.Set;
import de.robv.android.xposed.IXposedHookLoadPackage;
import de.robv.android.xposed.XC_MethodHook;
import de.robv.android.xposed.XposedBridge;
import de.robv.android.xposed.callbacks.XC_LoadPackage;

/** Native display/state adapter for the verified installed ROM. No hardware commands. */
public final class NativeBridge implements IXposedHookLoadPackage {
    private static final String PKG="com.oplus.ipemanager", MAC="DC:EB:4D:06:AC:79", NAME="Lenovo Tab Pen Pro 2";
    private static final String HASH="9c3a563d8cd917505b86c32b0c11b3875d910f6a99a6f6c1a73a1f6327bfa1c8";
    private Handler main;
    private final Set<Object> callbacks=Collections.newSetFromMap(new IdentityHashMap<Object,Boolean>());
    private final Map<IBinder,IBinder.DeathRecipient> deaths=new java.util.HashMap<>();
    private Context context;
    private ClassLoader loader;
    private Object manager;
    private BluetoothAdapter adapter;
    private BluetoothDevice device;
    private File enabled,logfile;
    private Method battery,connected,show,hide;
    private Field level;
    private int dock=-1,percent=-1,charging=-1,state=-1,lastDock=-1;
    private boolean verified,internal,queued,primed;
    private long lastShow=-10000,revision,ownedRevision=-1;
    private int lines;

    @Override public void handleLoadPackage(XC_LoadPackage.LoadPackageParam p) throws Throwable {
        if(!PKG.equals(p.packageName)||!(PKG+":ble").equals(p.processName))return;
        loader=p.classLoader;
        Class<?> service=Class.forName(PKG+".btadsorb.CoreService",false,loader);
        XposedBridge.hookMethod(service.getDeclaredMethod("onCreate"),new XC_MethodHook(){
            @Override protected void afterHookedMethod(MethodHookParam h){
                try{boot((Context)h.thisObject);}catch(Throwable e){report("BOOT",e);}
            }
        });
    }
    private void boot(Context c) throws Exception {
        if(context!=null)return;
        context=c; main=new Handler(Looper.getMainLooper()); enabled=new File(c.getFilesDir(),"penfix-native-state.enable");
        logfile=new File(c.getFilesDir(),"penfix-native-state.txt");
        if(!enabled.isFile())return;
        if(android.os.Build.VERSION.SDK_INT!=37||c.getPackageManager().getPackageInfo(PKG,0).getLongVersionCode()!=17040000)
            throw new IllegalStateException("ROM version mismatch");
        MessageDigest md=MessageDigest.getInstance("SHA-256");
        try(FileInputStream in=new FileInputStream(c.getApplicationInfo().sourceDir)){
            byte[] b=new byte[32768];int n;while((n=in.read(b))>=0)if(n>0)md.update(b,0,n);
        }
        StringBuilder digest=new StringBuilder();for(byte b:md.digest())digest.append(String.format("%02x",b&255));
        if(!HASH.equals(digest.toString()))throw new IllegalStateException("ROM fingerprint mismatch");
        Field owner=c.getClass().getDeclaredField("b");owner.setAccessible(true);manager=owner.get(c);
        if(manager==null||!manager.getClass().getName().equals(PKG+".btadsorb.ble.k0"))throw new IllegalStateException("Manager contract mismatch");
        adapter=c.getSystemService(BluetoothManager.class).getAdapter();device=adapter.getRemoteDevice(MAC);
        if(device.getBondState()!=BluetoothDevice.BOND_BONDED||!NAME.equals(device.getName()))throw new IllegalStateException("Pen identity mismatch");
        battery=BluetoothDevice.class.getMethod("getBatteryLevel");connected=BluetoothDevice.class.getMethod("isConnected");
        show=manager.getClass().getDeclaredMethod("B0",int.class);show.setAccessible(true);
        level=manager.getClass().getDeclaredField("L");level.setAccessible(true);
        Class<?> fluid=Class.forName("x3.c",false,loader);hide=fluid.getDeclaredMethod("i",Context.class);hide.setAccessible(true);
        Method render=fluid.getDeclaredMethod("g",Context.class);
        XposedBridge.hookMethod(render,new XC_MethodHook(){@Override protected void beforeHookedMethod(MethodHookParam h){revision++;}});
        verified=true;
        installQueries();installCallbacks();
        XposedBridge.hookMethod(show,new XC_MethodHook(){
            @Override protected void beforeHookedMethod(MethodHookParam h){
                if(!active()||h.thisObject!=manager||internal)return;
                try{
                    read();
                    if(!interactive()||state!=2||SystemClock.elapsedRealtime()-lastShow<1800){h.setResult(null);return;}
                    h.args[0]=percent;lastShow=SystemClock.elapsedRealtime();
                    writeCache();
                }catch(Throwable e){report("STOCK_SHOW",e);}
            }
        });
        ContentObserver observer=new ContentObserver(main){@Override public void onChange(boolean self){schedule();}};
        for(String key:new String[]{"lenovo_pen_physical_docked","lenovo_pen_link_connected","lenovo_pen_tx_enabled"})
            c.getContentResolver().registerContentObserver(Settings.Global.getUriFor(key),false,observer);
        IntentFilter events=new IntentFilter();
        for(String a:new String[]{BluetoothDevice.ACTION_ACL_CONNECTED,BluetoothDevice.ACTION_ACL_DISCONNECTED,
                "android.bluetooth.device.action.BATTERY_LEVEL_CHANGED",BluetoothAdapter.ACTION_STATE_CHANGED,
                Intent.ACTION_SCREEN_ON,Intent.ACTION_SCREEN_OFF,"local.penfix.nativeui.PROBE","local.penfix.nativeui.SHOW"})events.addAction(a);
        c.registerReceiver(new BroadcastReceiver(){@Override public void onReceive(Context c,Intent i){
            String action=i.getAction();
            if(action!=null&&action.startsWith("local.penfix.nativeui.")){
                int sender=getSentFromUid();if(sender!=0&&sender!=2000&&sender!=android.os.Process.myUid())return;
                main.post(()->{try{refresh(false);probeQueries();if(action.endsWith(".SHOW"))showNative();}catch(Throwable e){report("PROBE",e);}});return;
            }
            if(action!=null&&action.startsWith("android.bluetooth.device.")){
                BluetoothDevice d=i.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);if(d==null||!MAC.equals(d.getAddress()))return;
            }
            schedule();
        }},events,Context.RECEIVER_EXPORTED);
        refresh(false); probeQueries();
        try(FileOutputStream out=new FileOutputStream(new File(c.getFilesDir(),"penfix-native-state.pid"),false)) {
            out.write((android.os.Process.myPid()+"\n").getBytes("UTF-8"));
        }
        log("READY version=1.0 unified pid="+android.os.Process.myPid()+" mode=native_state no_gatt_client=true");
    }
    private boolean active(){return verified&&enabled.isFile();}
    private boolean interactive(){PowerManager p=context.getSystemService(PowerManager.class);return p!=null&&p.isInteractive();}
    private void schedule(){if(queued)return;queued=true;main.postDelayed(()->{queued=false;try{refresh(true);}catch(Throwable e){report("REFRESH",e);}},100);}
    private void read() throws Exception {
        dock=Settings.Global.getInt(context.getContentResolver(),"lenovo_pen_physical_docked",-1);
        state=adapter.isEnabled()&&(Boolean)connected.invoke(device)?2:0;
        int raw=state==2?((Number)battery.invoke(device)).intValue():-1;
        percent=raw>=0&&raw<=100?raw:-1;
        int tx=Settings.Global.getInt(context.getContentResolver(),"lenovo_pen_tx_enabled",-1);
        charging=dock==0?0:dock==1&&(tx==0||tx==1)?tx:-1;
    }
    private void refresh(boolean edge) throws Exception {
        if(!active())return;
        int oldState=state,oldPercent=percent,oldCharging=charging;read();
        boolean arrived=primed&&lastDock==0&&dock==1;
        lastDock=dock;primed=true;
        writeCache();
        if(oldState!=state||oldPercent!=percent||oldCharging!=charging)notifyClients();
        log("STATE connected="+state+" dock="+dock+" battery="+percent+" source=bluetooth_cache charging="+charging+" screen="+interactive());
        if(edge&&arrived)showNative();
        else if(edge&&(!interactive()||dock==0)&&ownedRevision>=0)dismissOwned();
    }
    private void writeCache() throws Exception {
        if(percent>=0){level.setInt(manager,percent);putInt("pencil_sp_battery_level",percent);putString("sp_key_unic_battery_level",String.valueOf(percent));}
        else level.setInt(manager,-1);
        putString("sp_key_pencil_bluetooth_name",NAME);putString("sp_key_pencil_device_name",NAME);
        if(charging>=0)putInt("pencil_sp_charging_state",charging);
    }
    private void putInt(String key,int value) throws Exception {Class<?> c=Class.forName("c2.b",false,loader);c.getMethod("g",Context.class,int.class,String.class).invoke(null,context,value,key);}
    private void putString(String key,String value) throws Exception {Class<?> c=Class.forName("c2.b",false,loader);c.getMethod("i",Context.class,String.class,String.class).invoke(null,context,key,value);}
    private void showNative() throws Exception {
        if(!active())return;read();
        if(!interactive()||state!=2||dock!=1){log("SHOW_SKIPPED dock_or_screen_or_link");return;}
        if(SystemClock.elapsedRealtime()-lastShow<1800)return;
        writeCache();lastShow=SystemClock.elapsedRealtime();internal=true;
        try{show.invoke(manager,percent);}finally{internal=false;}
        ownedRevision=revision;
        log("NATIVE_REQUEST battery="+percent+" revision="+revision);
        long token=ownedRevision;main.postDelayed(()->{if(active()&&ownedRevision==token)try{dismissOwned();}catch(Throwable e){report("DISMISS",e);}},4500);
    }
    private void dismissOwned() throws Exception {
        if(ownedRevision>=0&&ownedRevision==revision){hide.invoke(null,context);log("NATIVE_DISMISSED");}
        ownedRevision=-1;
    }
    private void installQueries() throws Exception {
        for(String suffix:new String[]{"d0","e0","h0","i0","f0"}){
            Class<?> cls=Class.forName(PKG+".btadsorb.ble."+suffix,false,loader);
            for(Method m:cls.getDeclaredMethods()){
                String n=m.getName();if(!(n.equals("getBatteryLevel")||n.equals("getConnectState")||n.equals("getChargingState")||n.equals("getPencilConnectState")))continue;
                if(m.getParameterTypes().length>1)throw new IllegalStateException("Query contract mismatch");
                XposedBridge.hookMethod(m,new XC_MethodHook(){@Override protected void beforeHookedMethod(MethodHookParam h){
                    if(!active())return;
                    if(h.args.length==1&&h.args[0] instanceof String&&!MAC.replace(":","").equalsIgnoreCase(((String)h.args[0]).replace(":","")))return;
                    try{
                        Object owner=getOwner(h.thisObject);if(owner!=manager)return;
                        read();
                        if(n.equals("getBatteryLevel"))h.setResult(percent);
                        else if(n.equals("getChargingState")){if(charging>=0)h.setResult(charging==1);}
                        else h.setResult(state);
                    }catch(Throwable e){report("QUERY",e);}
                }});
            }
        }
    }
    private Object getOwner(Object binder) throws Exception {
        for(Field f:binder.getClass().getDeclaredFields())if(f.getType()==manager.getClass()){f.setAccessible(true);return f.get(binder);}return null;
    }
    private void installCallbacks() throws Exception {
        for(String suffix:new String[]{"d0","e0","h0","i0","f0"}){
            Class<?> cls=Class.forName(PKG+".btadsorb.ble."+suffix,false,loader);
            for(Method m:cls.getDeclaredMethods())if(m.getName().equals("registerPencilPanelCallback")||m.getName().equals("setIUIPageCbBinder")||m.getName().equals("setISdkAidlCallback")){
                XposedBridge.hookMethod(m,new XC_MethodHook(){@Override protected void afterHookedMethod(MethodHookParam h){
                    if(!active()||h.hasThrowable())return;
                    Object[] arguments=h.args.clone();
                    main.post(()->{
                        if(!active())return;
                        for(Object value:arguments)try{
                            Object cb=resolveCallback(value);if(cb==null)continue;
                            java.util.Iterator<Object> dead=callbacks.iterator();
                            while(dead.hasNext()){Object old=dead.next();if(!((IInterface)old).asBinder().isBinderAlive()){deaths.remove(((IInterface)old).asBinder());dead.remove();}}
                            IBinder binder=((IInterface)cb).asBinder();if(deaths.containsKey(binder)||callbacks.size()>=16)continue;
                            IBinder.DeathRecipient recipient=()->main.post(()->removeCallback(binder));
                            binder.linkToDeath(recipient,0);deaths.put(binder,recipient);callbacks.add(cb);read();notifyOne(cb);
                        }catch(Throwable e){report("CALLBACK_REGISTER",e);}
                    });
                }});
            }
            for(Method m:cls.getDeclaredMethods())if(m.getName().equals("unregisterPencilPanelCallback")||m.getName().equals("unsetISdkAidlCallback")||m.getName().equals("clearIUIPageCbBinder")){
                XposedBridge.hookMethod(m,new XC_MethodHook(){@Override protected void afterHookedMethod(MethodHookParam h){
                    if(h.hasThrowable())return;
                    for(Object value:h.args){IBinder binder=value instanceof IInterface?((IInterface)value).asBinder():value instanceof IBinder?(IBinder)value:null;
                        if(binder!=null)main.post(()->removeCallback(binder));}
                }});
            }
        }
    }
    private Object resolveCallback(Object value) throws Exception {
        if(value instanceof IInterface)return value;
        if(!(value instanceof IBinder))return null;
        for(Field f:manager.getClass().getDeclaredFields()){
            f.setAccessible(true);Object item=f.get(manager);
            if(item instanceof IInterface&&((IInterface)item).asBinder().equals(value))return item;
            if(item instanceof java.util.Collection)for(Object entry:(java.util.Collection<?>)item)
                if(entry instanceof IInterface&&((IInterface)entry).asBinder().equals(value))return entry;
        }
        return null;
    }
    private void removeCallback(IBinder binder){
        callbacks.removeIf(cb->((IInterface)cb).asBinder().equals(binder));
        IBinder.DeathRecipient recipient=deaths.remove(binder);if(recipient!=null)try{binder.unlinkToDeath(recipient,0);}catch(Exception ignored){}
    }
    private void probeQueries() throws Exception {
        for(Field field:manager.getClass().getDeclaredFields()){
            if(!field.getType().getName().matches("com\\.oplus\\.ipemanager\\.btadsorb\\.ble\\.[defhi]0"))continue;
            field.setAccessible(true);Object binder=field.get(manager);if(binder==null)continue;
            for(Method method:binder.getClass().getDeclaredMethods()){
                if(!(method.getName().equals("getBatteryLevel")||method.getName().equals("getConnectState")||method.getName().equals("getChargingState")||method.getName().equals("getPencilConnectState")))continue;
                Object result=method.invoke(binder,method.getParameterTypes().length==0?new Object[0]:new Object[]{MAC.replace(":","")});
                log("QUERY_CHECK implementation="+binder.getClass().getSimpleName()+" method="+method.getName()+" result="+result);
            }
        }
    }
    private void notifyClients() {
        java.util.Iterator<Object> it=callbacks.iterator();
        while(it.hasNext()){Object cb=it.next();try{if(!((IInterface)cb).asBinder().isBinderAlive()){it.remove();continue;}notifyOne(cb);}catch(Throwable e){it.remove();report("CALLBACK",e);}}
    }
    private void notifyOne(Object cb) throws Exception {
        String descriptor=((IInterface)cb).asBinder().getInterfaceDescriptor();
        if(descriptor.endsWith("ISDKAidlCallback")){invoke(cb,"onConnectionChanged",new Class<?>[]{int.class},state);return;}
        if(descriptor.endsWith("IPencilPanelCallback")){
            invoke(cb,"onConnectState",new Class<?>[]{int.class},state);
            if(percent>=0)invoke(cb,"onBatteryLevel",new Class<?>[]{int.class},percent);
            if(charging>=0)invoke(cb,"onChargingState",new Class<?>[]{boolean.class},charging==1);
        }else if(descriptor.endsWith("IUIPageControl")){
            invoke(cb,"notifyConnectState",new Class<?>[]{int.class,String.class},state,MAC.replace(":",""));
            if(percent>=0)invoke(cb,"notifyBatteryLevel",new Class<?>[]{int.class},percent);
        }
        log("CALLBACK_STATE descriptor="+descriptor+" state="+state+" battery="+percent);
    }
    private void invoke(Object o,String name,Class<?>[] types,Object...args) throws Exception{o.getClass().getMethod(name,types).invoke(o,args);}
    private void log(String text){
        Log.i("PenNativeState",text);
        if(logfile==null||++lines>1500)return;
        try{if(logfile.length()>196608)logfile.delete();try(FileOutputStream out=new FileOutputStream(logfile,true)){out.write((SystemClock.elapsedRealtime()+" "+text+"\n").getBytes("UTF-8"));}}catch(Exception ignored){}
    }
    private void report(String where,Throwable e){log(where+"_ERROR "+e.getClass().getSimpleName()+" "+e.getMessage());}
}
