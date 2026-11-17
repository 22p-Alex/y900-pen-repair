package harness.reference;

import harness.api.*;
import harness.runtime.*;
import harness.fixtures.*;
import android.bluetooth.*;
import android.content.*;
import android.database.ContentObserver;
import android.os.*;
import android.provider.Settings;
import android.util.Log;
import de.robv.android.xposed.*;
import com.oplus.ipemanager.btadsorb.CoreService;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.util.*;

/**
 * REFERENCE-ONLY: a minimal executable specification for the OFFLINE harness.
 * NOT the real NativeBridge. NOT deployable. Does not use/reconstruct its DEX.
 * Fault modes are deliberate mutations, never production repair code.
 */
public class ReferenceBridge implements BridgeAdapter {
    public enum Fault {
        NONE, CURRENT_DEFECTS, IDENTITY_FIRST, MISSING_RETRY_ACTIONS, DUPLICATE_REGISTRATION,
        DROP_REQUEST, KEEP_ON_UNDOCK, IGNORE_EXPIRY, REPEAT_SHOWN,
        ACCEPT_STALE_CALLBACKS, NO_STATE_ON_FAILURE, RECREATE_LOG, SKIP_PRIMING, REQUIRE_TX_FOR_SHOW
    }
    protected final Fault fault;
    protected TestEnvironment env;
    private Context context;
    private final Handler handler=new Handler(Looper.getMainLooper());
    private final List<XC_MethodHook.Unhook> installedHooks=new ArrayList<>();
    private boolean entryHook,started,subscribed,nativeHook,identityReady,primed,linked,docked,tx,screen,pending;
    private String phase="NEW",reason="created";
    private long epoch,revision,requestId,expiresAt;
    private Runnable expiry;
    public ReferenceBridge() { this(Fault.NONE); }
    public ReferenceBridge(Fault fault) { this.fault=fault; }
    private boolean current() { return fault==Fault.CURRENT_DEFECTS; }
    private boolean broken(Fault target) { return fault==target; }

    @Override public void boot(TestEnvironment environment) {
        if(env!=null && env!=environment)throw new IllegalArgumentException("one bridge per environment");
        env=environment;context=environment.context;
        if(!entryHook) {
            entryHook=true;
            installedHooks.add(XposedHelpers.findAndHookMethod(CoreService.class,"onCreate",new XC_MethodHook() {
                @Override protected void afterHookedMethod(MethodHookParam param) { onBoot(((CoreService)param.thisObject).getApplicationContext()); }
            }));
        }
        new CoreService(context).onCreate();
    }
    private void onBoot(Context ignored) {
        if(started) {
            if(broken(Fault.DUPLICATE_REGISTRATION)) { subscribe();installNativeHook(); }
            if(!identityReady)resolveIdentity("boot_retry");
            return;
        }
        started=true;transition("STARTING","boot");
        if(current() || broken(Fault.IDENTITY_FIRST)) {
            if(!resolveIdentity("boot"))return; // intentional boot-dead-end mutation
        }
        subscribe();transition("SUBSCRIBED","listeners_registered");
        refresh("initial_refresh");
        if(!identityReady)resolveIdentity("boot");else evaluate("boot_ready");
    }
    private void subscribe() {
        if(subscribed && !broken(Fault.DUPLICATE_REGISTRATION))return;
        ContentObserver observer=new ContentObserver(handler) {
            @Override public void onChange(boolean selfChange,android.net.Uri uri) { refresh("settings:"+uri); }
        };
        for(String key:Contract.SETTINGS)context.getContentResolver().registerContentObserver(Settings.Global.getUriFor(key),false,observer);
        IntentFilter filter=new IntentFilter();
        for(String action:new String[]{Contract.PROBE,Contract.SHOW,BluetoothDevice.ACTION_ACL_CONNECTED,BluetoothDevice.ACTION_ACL_DISCONNECTED,BluetoothDevice.ACTION_BATTERY_LEVEL_CHANGED,BluetoothAdapter.ACTION_STATE_CHANGED,Intent.ACTION_SCREEN_ON,Intent.ACTION_SCREEN_OFF})filter.addAction(action);
        if(!current() && !broken(Fault.MISSING_RETRY_ACTIONS)) { filter.addAction(BluetoothDevice.ACTION_BOND_STATE_CHANGED);filter.addAction(BluetoothDevice.ACTION_NAME_CHANGED); }
        context.registerReceiver(new BroadcastReceiver() {
            @Override public void onReceive(Context ctx,Intent intent) {
                String action=intent.getAction();
                BluetoothDevice device=intent.getParcelableExtra(BluetoothDevice.EXTRA_DEVICE);
                if(device!=null && !Contract.ADDRESS.equals(device.getAddress()))return;
                boolean generation=BluetoothDevice.ACTION_ACL_CONNECTED.equals(action) || BluetoothDevice.ACTION_ACL_DISCONNECTED.equals(action) || BluetoothAdapter.ACTION_STATE_CHANGED.equals(action);
                if(generation) { epoch++;revision++; }
                if(BluetoothDevice.ACTION_ACL_DISCONNECTED.equals(action) || BluetoothAdapter.ACTION_STATE_CHANGED.equals(action) && !env.adapter.isEnabled()) {
                    context.getContentResolver().putGlobalForTest(Contract.LINK,"0");
                }
                boolean retry=BluetoothDevice.ACTION_BOND_STATE_CHANGED.equals(action) || BluetoothDevice.ACTION_NAME_CHANGED.equals(action) || BluetoothDevice.ACTION_ACL_CONNECTED.equals(action) || BluetoothAdapter.ACTION_STATE_CHANGED.equals(action);
                if(retry && !identityReady)resolveIdentity(action);
                refresh("broadcast:"+action);
            }
        },filter,Context.RECEIVER_NOT_EXPORTED);
        subscribed=true;
    }
    private boolean resolveIdentity(String trigger) {
        env.note("RESOLVE "+trigger);
        try {
            BluetoothAdapter adapter=((BluetoothManager)context.getSystemService(Context.BLUETOOTH_SERVICE)).getAdapter();
            BluetoothDevice pen=adapter.getRemoteDevice(Contract.ADDRESS);
            int bond=pen.getBondState();String name=pen.getName();
            if(!adapter.isEnabled() || bond!=BluetoothDevice.BOND_BONDED || !Contract.NAME.equals(name))throw new IllegalStateException("Pen identity mismatch");
            identityReady=true;revision++;
            installNativeHook();
            log("READY mode=native_state no_gatt_client=true");
            transition("READY","identity_ready:"+trigger);
            if(primed)evaluate("identity_ready");
            return true;
        } catch(RuntimeException failure) {
            identityReady=false;
            report("identity_failure:"+failure.getClass().getSimpleName()+":"+trigger);
            return false;
        }
    }
    private void installNativeHook() {
        if(nativeHook && !broken(Fault.DUPLICATE_REGISTRATION))return;
        nativeHook=true;
        installedHooks.add(XposedHelpers.findAndHookMethod(NativeCallbacks.class,"onLinkState",boolean.class,new XC_MethodHook() {
            @Override protected void afterHookedMethod(MethodHookParam param) { captureLinkCallback((Boolean)param.args[0]).run(); }
        }));
    }
    private void refresh(String trigger) {
        boolean nextDock=Settings.Global.getInt(context.getContentResolver(),Contract.DOCK,0)==1;
        boolean nextLink=Settings.Global.getInt(context.getContentResolver(),Contract.LINK,0)==1;
        boolean nextTx=Settings.Global.getInt(context.getContentResolver(),Contract.TX,0)==1;
        boolean nextScreen=((PowerManager)context.getSystemService(Context.POWER_SERVICE)).isInteractive();
        boolean oldDock=docked;
        if(nextDock!=docked || nextLink!=linked || nextTx!=tx || nextScreen!=screen)revision++;
        docked=nextDock;linked=nextLink;tx=nextTx;screen=nextScreen;
        if(!primed) {
            primed=true;
            if(!broken(Fault.SKIP_PRIMING)) { transition("PRIMED","initial_refresh_no_card");return; }
            oldDock=false; // mutation treats a startup snapshot as a new adsorption
        }
        if(oldDock && !docked && pending && !broken(Fault.KEEP_ON_UNDOCK))cancelRequest("CANCELLED","undocked");
        if(!oldDock && docked)latchRequest();
        evaluate(trigger);
    }
    private void latchRequest() {
        pending=true;long id=++requestId;expiresAt=SystemClock.elapsedRealtime()+requestTtlMillis();
        expiry=() -> {
            if(pending && requestId==id && SystemClock.elapsedRealtime()>=expiresAt && !broken(Fault.IGNORE_EXPIRY))cancelRequest("EXPIRED","request_expired");
        };
        handler.postDelayed(expiry,requestTtlMillis());
        transition("REQUESTED","dock_rising_edge");
    }
    private void cancelRequest(String phase,String reason) {
        pending=false;requestId++;if(expiry!=null)handler.removeCallbacks(expiry);transition(phase,reason);
    }
    private void evaluate(String trigger) {
        if(!primed)return;
        if(pending && SystemClock.elapsedRealtime()>=expiresAt && !broken(Fault.IGNORE_EXPIRY))cancelRequest("EXPIRED","request_expired");
        if(pending) {
            if(identityReady && docked && linked && screen && env.adapter.isEnabled() && (!broken(Fault.REQUIRE_TX_FOR_SHOW) || tx)) {
                NativeCard.show(Contract.ADDRESS);
                if(!broken(Fault.REPEAT_SHOWN)) { pending=false;requestId++;if(expiry!=null)handler.removeCallbacks(expiry); }
                transition("SHOWN","request_consumed");
            } else {
                log("SHOW_SKIPPED dock_or_screen_or_link");
                if(current() || broken(Fault.DROP_REQUEST)) { pending=false;requestId++;if(expiry!=null)handler.removeCallbacks(expiry); }
                transition("WAIT_DEPENDENCIES",trigger);
            }
        } else if(!identityReady)transition("WAIT_IDENTITY",trigger);
        else if(!"SHOWN".equals(phase) || !docked)transition("READY",trigger);
    }
    @Override public Runnable captureLinkCallback(boolean value) {
        final long capturedEpoch=epoch,capturedRevision=revision;
        return () -> {
            if(!broken(Fault.ACCEPT_STALE_CALLBACKS) && (capturedEpoch!=epoch || capturedRevision!=revision)) {
                env.note("STALE_REJECT epoch="+capturedEpoch+" revision="+capturedRevision);return;
            }
            Settings.Global.putInt(context.getContentResolver(),Contract.LINK,value?1:0);
            refresh("native_callback");
        };
    }
    private void report(String why) { log("FAIL "+why);transition("WAIT_IDENTITY",why); }
    private void transition(String next,String why) {
        if(phase.equals(next))return;
        phase=next;reason=why;
        // This observation is independent of the writer; dropping writes still changes the observed phase.
        env.observeTransition(phase,reason,epoch);
        if(current() || broken(Fault.NO_STATE_ON_FAILURE) && why.startsWith("identity_failure:"))return;
        String json="{\"boot_id\":"+FlatJson.quote(env.bootId)+",\"pid\":"+android.os.Process.myPid()+",\"starttime\":"+env.processStarttime+",\"phase\":"+FlatJson.quote(phase)+",\"reason\":"+FlatJson.quote(reason)+",\"epoch\":"+epoch+",\"revision\":"+revision+",\"pending\":"+pending+"}\n";
        write(Contract.STATE_FILE,json,Context.MODE_PRIVATE);
    }
    private void log(String message) {
        Log.i(Contract.TAG,message);
        if((current() || broken(Fault.RECREATE_LOG)) && context.getFileStreamPath(Contract.LOG_FILE).length()>1024)context.deleteFile(Contract.LOG_FILE);
        write(Contract.LOG_FILE,message+"\n",Context.MODE_APPEND);
    }
    private void write(String name,String contents,int mode) {
        try(FileOutputStream stream=context.openFileOutput(name,mode)) { stream.write(contents.getBytes(StandardCharsets.UTF_8)); }
        catch(IOException e) { throw new UncheckedIOException(e); }
    }
    @Override public Snapshot snapshot() { return new Snapshot(phase,epoch,revision,linked,pending,identityReady,primed); }
    @Override public long requestTtlMillis() { return Contract.REFERENCE_REQUEST_TTL_MS; }
    @Override public void close() { for(XC_MethodHook.Unhook hook:installedHooks)hook.unhook();handler.removeCallbacksAndMessages(null); }
}
