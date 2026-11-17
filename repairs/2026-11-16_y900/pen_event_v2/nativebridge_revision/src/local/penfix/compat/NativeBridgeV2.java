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
public final class NativeBridgeV2 implements IXposedHookLoadPackage {
    private static final String PKG="com.oplus.ipemanager", MAC="DC:EB:4D:06:AC:79", NAME="Lenovo Tab Pen Pro 2";
    private static final String HASH="9c3a563d8cd917505b86c32b0c11b3875d910f6a99a6f6c1a73a1f6327bfa1c8";
    private Handler main;
    private final Set<Object> callbacks=Collections.newSetFromMap(new IdentityHashMap<Object,Boolean>());
    private final Map<IBinder,IBinder.DeathRecipient> deaths=new java.util.concurrent.ConcurrentHashMap<>();
    // Tokens are issued at hook entry, including pending registrations. UI revision is irrelevant.
    private final Map<IBinder,Registration> registrations=new java.util.concurrent.ConcurrentHashMap<>();
    private final ThreadLocal<Object> displayOwner=new ThreadLocal<>();
    private volatile Context context;
    private Context subscriptionContext;
    private ClassLoader loader;
    private volatile Object manager;
    private BluetoothAdapter adapter;
    private BluetoothDevice device;
    private File enabled,logfile;
    private Method battery,connected,show,hide;
    private Field level;
    private volatile int dock=-1,percent=-1,charging=-1,state=-1,lastDock=-1;
    private volatile boolean verified;
    private boolean internal,queued,primed;
    private long lastShow=-10000,ownedRevision=-1;
    private volatile long revision;
    private int lines;
    private String phase="INSTALLING",reason="created",bootId="unknown";
    // Dependency/lifecycle diagnostics and the last single request have independent lifetimes.
    // reason remains the latest write's reason for existing readers.
    private String dependencyReason="created",requestReason="request_none";
    private long dependencyReasonElapsed=-1;
    private volatile long epoch;
    private long starttime;
    private boolean installed,everReady;
    private final Set<Method> hooked=new java.util.HashSet<>();
    private static final long DEFAULT_REQUEST_TTL=5000;
    // Sole policy source: read once from penfix-bridge-config.properties/request_ttl_ms.
    // 5000ms is provisional; no device latency evidence establishes its adequacy.
    private long requestTtl=DEFAULT_REQUEST_TTL;
    private static final long[] BACKOFF={250,500,1000,2000};
    private int retryAttempt;
    private Runnable retryTask,expiryTask,refreshTask;
    private PendingShow pending;
    private PendingShow lastRequest;
    private static final class PendingShow {
        final long revision,created,ttl;
        long identityReady=-1,linkReady=-1,batteryReady=-1,screenAllowed=-1,finished=-1;
        String outcome="pending";
        PendingShow(long revision,long created,long ttl){this.revision=revision;this.created=created;this.ttl=ttl;}
    }
    private final class Registration implements IBinder.DeathRecipient {
        final IBinder binder;
        final Object owner;
        final long generation;
        Registration(IBinder binder,Object owner,long generation){this.binder=binder;this.owner=owner;this.generation=generation;}
        @Override public void binderDied(){main.post(()->removeCallback(binder,this));}
    }


    @Override public void handleLoadPackage(XC_LoadPackage.LoadPackageParam p) throws Throwable {
        if(!PKG.equals(p.packageName)||!(PKG+":ble").equals(p.processName))return;
        if(loader!=null)return;
        loader=p.classLoader;
        Class<?> service=Class.forName(PKG+".btadsorb.CoreService",false,loader);
        hookOnce(service.getDeclaredMethod("onCreate"),new XC_MethodHook(){
            @Override protected void afterHookedMethod(MethodHookParam h){
                boot((Context)h.thisObject);
            }
        });
        // Verified ROM declares public final no-argument onDestroy: hook, do not subclass.
        hookOnce(service.getDeclaredMethod("onDestroy"),new XC_MethodHook(){
            @Override protected void beforeHookedMethod(MethodHookParam h){retireService((Context)h.thisObject);}
        });
    }
    private void retireService(Context owner){
        if(main==null)return;
        final Object target=manager;
        Runnable cleanup=()->{
            // Connection changes do not cancel a valid Service destruction; owner/manager cutover does.
            if(owner!=context||target!=manager)return;
            retireOwner();context=null;
            if(!"ERROR".equals(phase))transition(everReady?"DEGRADED":"WAIT_IDENTITY","service_owner_destroyed");
        };
        if(Looper.myLooper()==main.getLooper())cleanup.run();else main.post(cleanup);
    }
    private void boot(Context c) {
        if(main==null)main=new Handler(Looper.getMainLooper());
        // CoreService runs on main; marshal a non-main entry to the same single writer.
        if(Looper.myLooper()!=main.getLooper()){main.post(()->boot(c));return;}
        if(context!=c){
            retireOwner();context=c;
        }
        if("ERROR".equals(phase))return;
        if(!installed){
            enabled=new File(c.getFilesDir(),"penfix-native-state.enable");
            logfile=new File(c.getFilesDir(),"penfix-native-state.txt");
            try{
                initProcessIdentity();
                transition("INSTALLING","static_install");
                if(!enabled.isFile())throw new IllegalStateException("bridge disabled: enable file missing");
                validateRom(c);
                loadRequestPolicy(c);
                if(loader==null)loader=c.getClassLoader();
                // Validate structure and install display hooks without reading Bluetooth identity.
                Class<?> owner=Class.forName(PKG+".btadsorb.CoreService",false,loader);
                owner.getDeclaredField("b");
                Class<?> type=Class.forName(PKG+".btadsorb.ble.k0",false,loader);
                show=type.getDeclaredMethod("B0",int.class);show.setAccessible(true);
                level=type.getDeclaredField("L");level.setAccessible(true);
                Class<?> fluid=Class.forName("x3.c",false,loader);
                hide=fluid.getDeclaredMethod("i",Context.class);hide.setAccessible(true);
                Method render=fluid.getDeclaredMethod("g",Context.class);
                hookOnce(render,new XC_MethodHook(){@Override protected void beforeHookedMethod(MethodHookParam h){
                    // B0 supplies the real manager identity even when g receives application Context.
                    Object renderer=displayOwner.get();
                    if(renderer!=manager && !(renderer==null&&h.args[0]==context))return;
                    final Context serviceOwner=context;final Object current=manager;
                    final long generation=epoch,token=revision;
                    if(Looper.myLooper()==main.getLooper())revision++;
                    else main.post(()->{if(serviceOwner==context&&current==manager&&generation==epoch&&token==revision)revision++;});
                }});
                hookOnce(show,new XC_MethodHook(){@Override protected void beforeHookedMethod(MethodHookParam h){
                    displayOwner.set(h.thisObject);
                    // A retired manager must not render a new card over the current owner.
                    if(installed&&h.thisObject!=manager){h.setResult(null);return;}
                    if(!active()||internal)return;
                    if(Looper.myLooper()!=main.getLooper()){
                        final Object owner=h.thisObject;final long generation=epoch,token=revision;
                        h.setResult(null);
                        main.post(()->{if(active()&&owner==manager&&generation==epoch&&token==revision)try{show.invoke(owner,percent);}catch(Throwable e){runtimeFailure("STOCK_SHOW",e);}});
                        return;
                    }
                    try{
                        // Stock entry keeps its original 1800ms dedup and argument override.
                        refresh(false);
                        if(!interactive()||state!=2||SystemClock.elapsedRealtime()-lastShow<1800){h.setResult(null);return;}
                        h.args[0]=percent;lastShow=SystemClock.elapsedRealtime();
                        writeCache();h.setObjectExtra("penfix.pending",pending);
                    }catch(Throwable e){report("STOCK_SHOW",e);}
                }
                @Override protected void afterHookedMethod(MethodHookParam h){
                    displayOwner.remove();
                    if(!h.hasThrowable()&&active()&&h.thisObject==manager&&pending!=null&&pending==h.getObjectExtra("penfix.pending"))
                        cancelPending("request_stock_displayed");
                }});
                subscriptionContext=c.getApplicationContext();
                if(subscriptionContext==null)throw new IllegalStateException("application context unavailable");
                ContentObserver observer=new ContentObserver(main){@Override public void onChange(boolean self){schedule();}};
                for(String key:new String[]{"lenovo_pen_physical_docked","lenovo_pen_link_connected","lenovo_pen_tx_enabled"})
                    subscriptionContext.getContentResolver().registerContentObserver(Settings.Global.getUriFor(key),false,observer);
                IntentFilter events=new IntentFilter();
                for(String action:new String[]{BluetoothDevice.ACTION_ACL_CONNECTED,BluetoothDevice.ACTION_ACL_DISCONNECTED,
                    "android.bluetooth.device.action.BATTERY_LEVEL_CHANGED",BluetoothAdapter.ACTION_STATE_CHANGED,
                    Intent.ACTION_SCREEN_ON,Intent.ACTION_SCREEN_OFF,"local.penfix.nativeui.PROBE","local.penfix.nativeui.SHOW",
                    BluetoothDevice.ACTION_BOND_STATE_CHANGED,BluetoothDevice.ACTION_NAME_CHANGED})events.addAction(action);
                subscriptionContext.registerReceiver(new BroadcastReceiver(){@Override public void onReceive(Context c,Intent i){
                    String action=i.getAction();
                    if(action!=null&&action.startsWith("local.penfix.nativeui.")){
                        int sender=getSentFromUid();if(sender!=0&&sender!=2000&&sender!=android.os.Process.myUid())return;
                        try{refresh(false);if(active()){probeQueries();if(action.endsWith(".SHOW")){if(pending==null&&dock==1&&ownedRevision<0){revision++;newRequest("request_explicit_show");}schedule();}}}catch(Throwable e){runtimeFailure("PROBE",e);}return;
                    }
                    if(action!=null&&action.startsWith("android.bluetooth.device.")){
                        BluetoothDevice d=i.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);if(d==null||!MAC.equals(d.getAddress()))return;
                    }
                    if(BluetoothDevice.ACTION_ACL_DISCONNECTED.equals(action)||BluetoothAdapter.ACTION_STATE_CHANGED.equals(action)
                        &&i.getIntExtra(BluetoothAdapter.EXTRA_STATE,-1)!=BluetoothAdapter.STATE_ON)degrade("dependency_lost");
                    boolean retry=BluetoothDevice.ACTION_BOND_STATE_CHANGED.equals(action)||BluetoothDevice.ACTION_NAME_CHANGED.equals(action)
                        ||BluetoothDevice.ACTION_ACL_CONNECTED.equals(action)||BluetoothAdapter.ACTION_STATE_CHANGED.equals(action)
                        &&i.getIntExtra(BluetoothAdapter.EXTRA_STATE,-1)==BluetoothAdapter.STATE_ON;
                    if(retry)restartResolution("identity_event");
                    schedule();
                }},events,null,main,Context.RECEIVER_EXPORTED);
                try(FileOutputStream out=new FileOutputStream(new File(c.getFilesDir(),"penfix-native-state.pid"),false)){
                    out.write((android.os.Process.myPid()+"\n").getBytes("UTF-8"));
                }
                installed=true;
                transition("WAIT_IDENTITY","subscribed_snapshot");
                // Prime physical state even when identity is unavailable: boot dock is not an edge.
                refresh(false);
            }catch(Throwable e){transition("ERROR","static_contract: "+e);report("INSTALL",e);return;}
        }
        // Every onCreate is an owner handshake, including same-instance replacement of b.
        restartResolution("service_oncreate");
    }
    private void retireOwner(){
        cancelRetry();cancelRefresh();
        try{if(ownedRevision>=0)dismissOwned();}catch(Throwable e){report("DISMISS",e);}
        epoch++;verified=false;clearCallbacks();manager=null;
        adapter=null;device=null;state=0;percent=-1;
    }
    private void loadRequestPolicy(Context c) throws Exception {
        File file=new File(c.getFilesDir(),"penfix-bridge-config.properties");
        if(!file.isFile())return;
        java.util.Properties policy=new java.util.Properties();
        try(FileInputStream in=new FileInputStream(file)){policy.load(in);}
        String value=policy.getProperty("request_ttl_ms");
        if(value!=null){long ttl=Long.parseLong(value.trim());if(ttl<=0)throw new IllegalArgumentException("request_ttl_ms must be positive");requestTtl=ttl;}
    }
    private void validateRom(Context c) throws Exception {
        if(android.os.Build.VERSION.SDK_INT!=37||c.getPackageManager().getPackageInfo(PKG,0).getLongVersionCode()!=17040000)
            throw new IllegalStateException("ROM version mismatch");
        if(!HASH.equals(fingerprint(c)))throw new IllegalStateException("ROM fingerprint mismatch");
    }
    private String fingerprint(Context c) throws Exception {
        MessageDigest md=MessageDigest.getInstance("SHA-256");
        try(FileInputStream in=new FileInputStream(c.getApplicationInfo().sourceDir)){
            byte[] b=new byte[32768];int n;while((n=in.read(b))>=0)if(n>0)md.update(b,0,n);
        }
        StringBuilder digest=new StringBuilder();for(byte b:md.digest())digest.append(String.format("%02x",b&255));
        return digest.toString();
    }
    private void initProcessIdentity() throws Exception {
        bootId=new String(java.nio.file.Files.readAllBytes(java.nio.file.Paths.get("/proc/sys/kernel/random/boot_id")),"UTF-8").trim();
        String stat=new String(java.nio.file.Files.readAllBytes(java.nio.file.Paths.get("/proc/self/stat")),"UTF-8");
        // Field 2 (comm) may contain spaces and ')': start after the LAST closing parenthesis.
        starttime=Long.parseLong(stat.substring(stat.lastIndexOf(')')+2).trim().split("\\s+")[19]);
    }
    private void hookOnce(Method method,XC_MethodHook hook){if(hooked.add(method))try{XposedBridge.hookMethod(method,hook);}catch(Throwable e){hooked.remove(method);throw e;}}
    private void cancelRetry(){if(retryTask!=null){main.removeCallbacks(retryTask);retryTask=null;}}
    private void restartResolution(String why){
        if(!installed||"ERROR".equals(phase))return;
        cancelRetry();retryAttempt=0;
        resolveDynamic(why);
    }
    private void resolveDynamic(String why){
        if("ERROR".equals(phase))return;
        if(context==null){transition(everReady?"DEGRADED":"WAIT_IDENTITY","awaiting_service_owner");return;}
        transition("RESOLVING",why);
        String identityDiagnostic=null;
        try{
            Field owner=context.getClass().getDeclaredField("b");owner.setAccessible(true);Object next=owner.get(context);
            if(next==null)throw new IllegalStateException("manager not ready");
            if(!next.getClass().getName().equals(PKG+".btadsorb.ble.k0"))throw new NoSuchFieldException("Manager contract mismatch");
            if(manager!=next){
                cancelRefresh();try{if(ownedRevision>=0)dismissOwned();}catch(Throwable e){report("DISMISS",e);}
                epoch++;verified=false;clearCallbacks();manager=next;
            }
            BluetoothManager bt=context.getSystemService(BluetoothManager.class);
            if(bt==null||(adapter=bt.getAdapter())==null)throw new IllegalStateException("adapter not ready");
            device=adapter.getRemoteDevice(MAC);
            int actualBond=device.getBondState();
            if(actualBond!=BluetoothDevice.BOND_BONDED||!NAME.equals(device.getName())){
                // Reuse the existing identity read; these diagnostics do not initiate pairing.
                if(actualBond==BluetoothDevice.BOND_NONE)identityDiagnostic="target_pen_unpaired";
                else if(actualBond==BluetoothDevice.BOND_BONDING)identityDiagnostic="target_pen_bonding";
                throw new IllegalStateException("Pen identity mismatch");
            }
            battery=BluetoothDevice.class.getMethod("getBatteryLevel");connected=BluetoothDevice.class.getMethod("isConnected");
            // Recheck the dynamic manager contract before enabling queries/callbacks.
            manager.getClass().getDeclaredMethod("B0",int.class);manager.getClass().getDeclaredField("L");
            Class.forName("x3.c",false,loader).getDeclaredMethod("i",Context.class);
            Class.forName("x3.c",false,loader).getDeclaredMethod("g",Context.class);
            installQueries();installCallbacks();
            verified=true;refresh(false);probeQueries();
            everReady=true;cancelRetry();
            transition("READY","identity_resolved");
            log("READY version=1.0 unified pid="+android.os.Process.myPid()+" mode=native_state no_gatt_client=true");
            schedule();
        }catch(Throwable e){
            verified=false;
            if(e instanceof ReflectiveOperationException && !(e instanceof java.lang.reflect.InvocationTargetException)){
                cancelRetry();transition("ERROR","static_contract: "+e);report("RESOLVE",e);return;
            }
            dependencyTransition("WAIT_IDENTITY","identity_failure: "+e,identityDiagnostic!=null?identityDiagnostic:"identity_failure: "+e);report("IDENTITY",e);
            if(retryAttempt<BACKOFF.length){
                final long token=epoch;final Context owner=context;long delay=BACKOFF[retryAttempt++];
                retryTask=new Runnable(){public void run(){if(retryTask!=this)return;retryTask=null;if(owner==context&&token==epoch&&!"ERROR".equals(phase))resolveDynamic("identity_deadline");}};
                main.postDelayed(retryTask,delay);
            }else dependencyTransition("WAIT_IDENTITY","identity_failure: retry_budget_exhausted",identityDiagnostic!=null?identityDiagnostic:"identity_failure: retry_budget_exhausted");
        }
    }
    private void clearCallbacks(){for(IBinder binder:new java.util.ArrayList<>(deaths.keySet()))removeCallback(binder,deaths.get(binder));callbacks.clear();registrations.clear();}
    private void degrade(String why){
        if("ERROR".equals(phase))return;
        epoch++;cancelRetry();cancelRefresh();state=0;percent=-1;
        transition(everReady?"DEGRADED":"WAIT_IDENTITY",why);
        try{if(ownedRevision>=0)dismissOwned();}catch(Throwable e){report("DISMISS",e);}
    }
    private void runtimeFailure(String where,Throwable e){degrade(where+": "+e);report(where,e);}
    private void transition(String next,String why){
        dependencyTransition(next,why,why);
    }
    private void dependencyTransition(String next,String why,String dependencyWhy){
        dependencyReason=dependencyWhy;
        dependencyReasonElapsed=SystemClock.elapsedRealtime();
        recordTransition(next,why);
    }
    private void requestTransition(String why){
        requestReason=why;
        recordTransition(phase,why);
    }
    private void recordTransition(String next,String why){
        if("ERROR".equals(next)){cancelRetry();cancelRefresh();if(expiryTask!=null){main.removeCallbacks(expiryTask);expiryTask=null;}if(pending!=null){pending.finished=SystemClock.elapsedRealtime();pending.outcome="request_error";requestReason="request_error";}pending=null;}
        phase=next;reason=why;
        try{writeStructuredState();}catch(Exception e){Log.e("PenNativeState","STATE_WRITE_ERROR "+e);}
    }
    private static String json(String value){
        StringBuilder out=new StringBuilder("\"");for(int i=0;i<value.length();i++){char c=value.charAt(i);
            if(c=='"'||c=='\\')out.append('\\').append(c);else if(c<32)out.append(String.format("\\u%04x",(int)c));else out.append(c);
        }return out.append('"').toString();
    }
    private void writeStructuredState() throws Exception {
        Context process=subscriptionContext!=null?subscriptionContext:context;
        File target=new File(process.getFilesDir(),"penfix-bridge-state.json"),temp=new File(process.getFilesDir(),"penfix-bridge-state.json.tmp");
        String record="{\"boot_id\":"+json(bootId)+",\"pid\":"+android.os.Process.myPid()+",\"starttime\":"+starttime
            +",\"phase\":"+json(phase)+",\"reason\":"+json(reason)+",\"dependency_reason\":"+json(dependencyReason)+",\"dependency_reason_elapsed_ms\":"+dependencyReasonElapsed+",\"request_reason\":"+json(requestReason)+",\"epoch\":"+epoch+",\"revision\":"+revision+",\"request_ttl_ms\":"+requestTtl+",\"request\":"+requestJson()+"}\n";
        try(FileOutputStream out=new FileOutputStream(temp,false)){out.write(record.getBytes("UTF-8"));out.getFD().sync();}
        if(!temp.renameTo(target))throw new java.io.IOException("atomic state rename failed");
    }
    private String requestJson(){
        PendingShow r=lastRequest;if(r==null)return "null";
        return "{\"revision\":"+r.revision+",\"created\":"+r.created+",\"ttl_ms\":"+r.ttl
            +",\"identity_ready\":"+r.identityReady+",\"link_ready\":"+r.linkReady+",\"battery_ready\":"+r.batteryReady
            +",\"screen_allowed\":"+r.screenAllowed+",\"finished\":"+r.finished
            +",\"displayed\":"+(("request_displayed".equals(r.outcome)||"request_stock_displayed".equals(r.outcome))?r.finished:-1)
            +",\"expired\":"+("request_expired".equals(r.outcome)?r.finished:-1)+",\"outcome\":"+json(r.outcome)+"}";
    }
    private void observeDependencies(){
        PendingShow r=pending;if(r==null)return;long now=SystemClock.elapsedRealtime();boolean changed=false;
        if(verified&&r.identityReady<0){r.identityReady=now;changed=true;}
        if(state==2&&r.linkReady<0){r.linkReady=now;changed=true;}
        if(percent>=0&&r.batteryReady<0){r.batteryReady=now;changed=true;}
        if(interactive()&&r.screenAllowed<0){r.screenAllowed=now;changed=true;}
        if(changed)requestTransition("request_dependencies");
    }
    private void newRequest(String why){
        pending=new PendingShow(revision,SystemClock.elapsedRealtime(),requestTtl);lastRequest=pending;
        armExpiry();observeDependencies();requestTransition(why);
    }
    private boolean active(){return verified&&enabled.isFile();}
    private boolean interactive(){Context process=subscriptionContext!=null?subscriptionContext:context;PowerManager p=process==null?null:process.getSystemService(PowerManager.class);return p!=null&&p.isInteractive();}
    private void cancelRefresh(){if(refreshTask!=null){main.removeCallbacks(refreshTask);refreshTask=null;}queued=false;}
    private void schedule(){
        if(Looper.myLooper()!=main.getLooper()){
            final Context owner=context;final long generation=epoch;
            main.post(()->{if(owner==context&&generation==epoch)schedule();});return;
        }
        if(context==null||queued||"ERROR".equals(phase))return;queued=true;
        final Context owner=context;final long generation=epoch;
        refreshTask=new Runnable(){public void run(){
            if(refreshTask!=this||owner!=context||generation!=epoch)return;
            refreshTask=null;queued=false;try{refresh(true);}catch(Throwable e){runtimeFailure("REFRESH",e);}
        }};
        main.postDelayed(refreshTask,100);
    }
    private void read() throws Exception {
        dock=Settings.Global.getInt(context.getContentResolver(),"lenovo_pen_physical_docked",-1);
        state=adapter!=null&&device!=null&&connected!=null&&adapter.isEnabled()&&(Boolean)connected.invoke(device)?2:0;
        int raw=state==2?((Number)battery.invoke(device)).intValue():-1;
        percent=raw>=0&&raw<=100?raw:-1;
        int tx=Settings.Global.getInt(context.getContentResolver(),"lenovo_pen_tx_enabled",-1);
        charging=dock==0?0:dock==1&&(tx==0||tx==1)?tx:-1;
    }
    private void refresh(boolean edge) throws Exception {
        if(context==null||enabled==null||!enabled.isFile()||"ERROR".equals(phase))return;
        int oldState=state,oldPercent=percent,oldCharging=charging;read();
        boolean arrived=primed&&lastDock==0&&dock==1;
        boolean changed=primed&&lastDock!=dock;
        if(changed){if(dock==0&&ownedRevision>=0)dismissOwned();revision++;}
        lastDock=dock;primed=true;
        if(arrived)newRequest("request_pending");
        observeDependencies();
        if(pending!=null&&(dock==0||SystemClock.elapsedRealtime()-pending.created>=pending.ttl))cancelPending(dock==0?"request_undocked":"request_expired");
        if(active()){
            writeCache();
            if(oldState!=state||oldPercent!=percent||oldCharging!=charging)notifyClients();
            if("DEGRADED".equals(phase)&&state==2)transition("READY","dependency_recovered");
            else if("READY".equals(phase)&&state!=2)degrade("link_unavailable");
        }
        log("STATE connected="+state+" dock="+dock+" battery="+percent+" source=bluetooth_cache charging="+charging+" screen="+interactive());
        if(edge&&pending!=null)showNative();
        if(edge&&(!interactive()||dock==0)&&ownedRevision>=0)dismissOwned();
    }
    private void armExpiry(){
        if(expiryTask!=null)main.removeCallbacks(expiryTask);
        final PendingShow request=pending;
        expiryTask=()->{if(pending==request){cancelPending("request_expired");schedule();}};
        main.postDelayed(expiryTask,Math.max(0,request.ttl-(SystemClock.elapsedRealtime()-request.created)));
    }
    private void cancelPending(String why){if(pending!=null){pending.finished=SystemClock.elapsedRealtime();pending.outcome=why;}pending=null;if(expiryTask!=null){main.removeCallbacks(expiryTask);expiryTask=null;}requestTransition(why);}
    private void writeCache() throws Exception {
        if(percent>=0){level.setInt(manager,percent);putInt("pencil_sp_battery_level",percent);putString("sp_key_unic_battery_level",String.valueOf(percent));}
        else level.setInt(manager,-1);
        putString("sp_key_pencil_bluetooth_name",NAME);putString("sp_key_pencil_device_name",NAME);
        if(charging>=0)putInt("pencil_sp_charging_state",charging);
    }
    private void putInt(String key,int value) throws Exception {Class<?> c=Class.forName("c2.b",false,loader);c.getMethod("g",Context.class,int.class,String.class).invoke(null,context,value,key);}
    private void putString(String key,String value) throws Exception {Class<?> c=Class.forName("c2.b",false,loader);c.getMethod("i",Context.class,String.class,String.class).invoke(null,context,key,value);}
    private void showNative() throws Exception {
        if(pending==null||!active()||!"READY".equals(phase))return;read();
        PendingShow request=pending;
        if(dock==0||SystemClock.elapsedRealtime()-request.created>=request.ttl){cancelPending(dock==0?"request_undocked":"request_expired");return;}
        observeDependencies();
        if(!interactive()||state!=2||dock!=1||percent<0){log("SHOW_SKIPPED dock_or_screen_or_link");return;}
        if(ownedRevision==request.revision){cancelPending("request_already_shown");return;}
        writeCache();lastShow=SystemClock.elapsedRealtime();internal=true;
        try{show.invoke(manager,percent);}finally{internal=false;}
        ownedRevision=revision;
        cancelPending("request_displayed");
        log("NATIVE_REQUEST battery="+percent+" revision="+revision);
        long token=ownedRevision,generation=epoch;final Context owner=context;final Object target=manager;
        main.postDelayed(()->{if(active()&&owner==context&&target==manager&&epoch==generation&&revision==token&&ownedRevision==token)try{dismissOwned();}catch(Throwable e){report("DISMISS",e);}},4500);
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
                if(m.getParameterTypes().length>1)throw new NoSuchMethodException("Query contract mismatch");
                hookOnce(m,new XC_MethodHook(){@Override protected void beforeHookedMethod(MethodHookParam h){
                    if(!active())return;
                    if(h.args.length==1&&h.args[0] instanceof String&&!MAC.replace(":","").equalsIgnoreCase(((String)h.args[0]).replace(":","")))return;
                    try{
                        Object owner=getOwner(h.thisObject);if(owner!=manager)return;
                        if(Looper.myLooper()==main.getLooper())read();else schedule();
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
                hookOnce(m,new XC_MethodHook(){@Override protected void afterHookedMethod(MethodHookParam h){
                    if(!active()||h.hasThrowable())return;
                    try{
                        final Object owner=getOwner(h.thisObject);if(owner!=manager)return;
                        final long generation=epoch;
                        for(Object value:h.args){
                            final Object cb=resolveCallback(value);if(cb==null)continue;
                            IBinder binder=((IInterface)cb).asBinder();if(binder==null)continue;
                            final Registration token=new Registration(binder,owner,generation);
                            registrations.put(binder,token);
                            main.post(()->{
                                if(!active()||owner!=manager||generation!=epoch||registrations.get(binder)!=token){registrations.remove(binder,token);return;}
                                try{
                                    for(IBinder old:new java.util.ArrayList<>(deaths.keySet()))if(!old.isBinderAlive())removeCallback(old,deaths.get(old));
                                    IBinder.DeathRecipient old=deaths.get(binder);if(old!=null)removeCallback(binder,old);
                                    if(callbacks.size()>=16||!binder.isBinderAlive()){registrations.remove(binder,token);return;}
                                    binder.linkToDeath(token,0);deaths.put(binder,token);callbacks.add(cb);
                                    read();notifyOne(cb);schedule();
                                }catch(Throwable e){removeCallback(binder,token);report("CALLBACK_REGISTER",e);}
                            });
                        }
                    }catch(Throwable e){report("CALLBACK_REGISTER",e);}
                }});
            }
            for(Method m:cls.getDeclaredMethods())if(m.getName().equals("unregisterPencilPanelCallback")||m.getName().equals("unsetISdkAidlCallback")||m.getName().equals("clearIUIPageCbBinder")){
                hookOnce(m,new XC_MethodHook(){@Override protected void afterHookedMethod(MethodHookParam h){
                    if(h.hasThrowable())return;
                    try{
                        final Object owner=getOwner(h.thisObject);
                        for(Object value:h.args){IBinder binder=value instanceof IInterface?((IInterface)value).asBinder():value instanceof IBinder?(IBinder)value:null;
                            if(binder==null)continue;
                            final Registration token=registrations.get(binder);
                            // A cleanup is valid for its registration, even after UI or connection changes.
                            // Token identity also protects a later registration of the same binder.
                            main.post(()->{if(token!=null&&token.owner==owner)removeCallback(binder,token);});
                        }
                    }catch(Throwable e){report("CALLBACK_UNREGISTER",e);}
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
    private void removeCallback(IBinder binder,IBinder.DeathRecipient token){
        if(token==null)return;
        if(token instanceof Registration)registrations.remove(binder,(Registration)token);
        if(!deaths.remove(binder,token))return;
        callbacks.removeIf(cb->((IInterface)cb).asBinder()==binder);
        try{binder.unlinkToDeath(token,0);}catch(Exception ignored){}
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
        for(Object cb:new java.util.ArrayList<>(callbacks)){
            IBinder binder=((IInterface)cb).asBinder();
            IBinder.DeathRecipient token=deaths.get(binder);
            try{if(!binder.isBinderAlive())removeCallback(binder,token);else notifyOne(cb);}
            catch(Throwable e){removeCallback(binder,token);report("CALLBACK",e);}
        }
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
        if(main!=null&&Looper.myLooper()!=main.getLooper()){main.post(()->log(text));return;}
        Log.i("PenNativeState",text);
        if(logfile==null||++lines>1500)return;
        try{if(logfile.length()>196608){File archive=new File(logfile.getPath()+"."+SystemClock.elapsedRealtime()+"."+lines);if(!logfile.renameTo(archive))return;}try(FileOutputStream out=new FileOutputStream(logfile,true)){out.write((SystemClock.elapsedRealtime()+" "+text+"\n").getBytes("UTF-8"));}}catch(Exception ignored){}
    }
    private void report(String where,Throwable e){log(where+"_ERROR "+e.getClass().getSimpleName()+" "+e.getMessage());}
}
