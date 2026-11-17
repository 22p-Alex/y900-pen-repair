package harness.tests;

import harness.api.*;
import harness.runtime.*;
import harness.reference.*;
import harness.fixtures.*;
import android.bluetooth.*;
import android.content.*;
import android.os.*;
import de.robv.android.xposed.*;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
import java.util.function.Supplier;
import static harness.runtime.Events.*;

/** Independent event/property oracles; mutations change only the bridge, never the oracle. */
public final class PropertiesSuite {
    private static int assertions;
    private static String suite,propertyFilter;
    private static Supplier<BridgeAdapter> factory;
    @FunctionalInterface private interface Body { void run(CaseContext ctx) throws Exception; }
    private static final class TestCase {
        final String property,name;final Body body;
        TestCase(String property,String name,Body body) { this.property=property;this.name=name;this.body=body; }
    }
    private static final List<TestCase> cases=new ArrayList<>();
    private static void test(String property,String name,Body body) { cases.add(new TestCase(property,name,body)); }
    private static void check(boolean condition,String message) { assertions++;if(!condition)throw new AssertionError(message); }
    private static final class CaseContext implements AutoCloseable {
        final String name;final List<TestEnvironment> environments=new ArrayList<>();
        final List<BridgeAdapter> bridges=new ArrayList<>();
        CaseContext(String name) { this.name=name; }
        TestEnvironment create(boolean identity,boolean linked,int dock,boolean tx,boolean screen) throws Exception {
            if(!bridges.isEmpty())bridges.get(bridges.size()-1).close();
            TestEnvironment env=new TestEnvironment(suite+"--"+name+"--"+environments.size());
            if(identity)env.identityAvailable();env.setting(Contract.LINK,linked?1:0);env.setting(Contract.DOCK,dock);env.setting(Contract.TX,tx?1:0);env.power.setInteractiveForTest(screen);
            environments.add(env);return env;
        }
        void boot(TestEnvironment env) throws Exception { BridgeAdapter bridge=factory.get();bridges.add(bridge);env.boot(bridge); }
        TestEnvironment start(boolean identity,boolean linked,int dock,boolean tx,boolean screen) throws Exception { TestEnvironment env=create(identity,linked,dock,tx,screen);boot(env);return env; }
        TestEnvironment ready() throws Exception { return start(true,true,0,true,true); }
        void saveTraces(boolean failed) throws IOException {
            // Keep each case's first trace and every failing permutation, without losing failure evidence.
            for(int i=0;i<environments.size();i++)if(i==0 || failed)environments.get(i).saveTrace(suite,name+"--"+i);
        }
        @Override public void close() throws Exception { for(BridgeAdapter bridge:bridges)bridge.close(); }
    }
    private static Sequence seq(TestEnvironment env) { return new Sequence(env); }
    private static void shows(TestEnvironment env,int expected) { check(env.showCount==expected,"show count expected="+expected+" actual="+env.showCount+" state="+env.snapshot()); }
    private static void subscriptions(TestEnvironment env) {
        for(String key:Contract.SETTINGS)check(env.resolver.subscribedForTest(android.provider.Settings.Global.getUriFor(key)),"missing observer coverage: "+key);
        check(env.context.receiverCountForTest()>0,"receiver must remain registered");
    }
    private static void ordering(TestEnvironment env) {
        check(!env.identityReads.isEmpty(),"oracle must observe a real dynamic identity read");
        for(TestEnvironment.IdentityRead read:env.identityReads) {
            check(read.allSettings,"P1 identity before all settings subscriptions: "+read.operation);
            check(read.receiver,"P1 identity before broadcast subscription: "+read.operation);
        }
    }
    private static long ttl(TestEnvironment env) { long value=env.bridge().requestTtlMillis();check(value>1,"adapter must expose actual positive TTL >1ms");return value; }
    private static void unchanged(TestEnvironment env,Snapshot before) { check(before.sameState(env.snapshot()),"stale callback changed state: before="+before+" after="+env.snapshot()); }
    private static boolean resourceTask(TestEnvironment env) { return env.bridge().asyncTaskKind()==BridgeAdapter.AsyncTaskKind.RESOURCE_REGISTRATION; }
    private static int registered(TestEnvironment env) { int count=env.bridge().registeredCallbackCount();check(count>=0,"resource registry observation must be actual nonnegative count");return count; }
    private static long number(Map<String,Object> json,String key) {
        Object value=json.get(key);boolean valid=true;long integer=0;
        try { if(value instanceof Number || value instanceof String)integer=new java.math.BigDecimal(value.toString()).longValueExact();else valid=false; }
        catch(ArithmeticException | NumberFormatException e) { valid=false; }
        check(valid,"structured field must encode an exact integer: "+key);return integer;
    }
    private static Map<String,Object> parse(String contents) {
        try { return FlatJson.parse(contents); }catch(IllegalArgumentException e) { check(false,e.getMessage());return Collections.emptyMap(); }
    }
    private static void structured(TestEnvironment env) throws IOException {
        String name=env.bridge().stateFileName();
        check(!Arrays.asList(Contract.ENABLE_FILE,Contract.LOG_FILE,Contract.PID_FILE).contains(name),"structured state must use a new filename");
        List<TestEnvironment.StateWrite> writes=new ArrayList<>();
        for(TestEnvironment.StateWrite write:env.stateWrites)if(write.file.getName().equals(name))writes.add(write);
        check(!env.transitions.isEmpty(),"oracle must observe actual phase changes");
        check(!writes.isEmpty(),"no structured state write; log-only report is insufficient");
        long previousEpoch=-1;
        List<Map<String,Object>> records=new ArrayList<>();
        for(TestEnvironment.StateWrite write:writes) {
            Map<String,Object> json=parse(write.contents);records.add(json);
            for(String key:new String[]{"boot_id","pid","starttime","phase","reason","epoch"})check(json.containsKey(key),"missing structured field "+key);
            check(json.get("boot_id") instanceof String && !((String)json.get("boot_id")).trim().isEmpty(),"nonempty boot_id required");
            check(json.get("boot_id").equals(env.bootId),"boot_id must identify fixture's actual boot");
            check(number(json,"pid")==android.os.Process.myPid(),"pid must identify this process");
            check(number(json,"starttime")==env.processStarttime,"starttime must identify process instance");
            check(json.get("phase") instanceof String && !((String)json.get("phase")).isEmpty(),"phase must be nonempty");
            check(json.get("reason") instanceof String && !((String)json.get("reason")).isEmpty(),"reason must be nonempty");
            long epoch=number(json,"epoch");json.put("epoch",epoch);check(epoch>=previousEpoch,"state epoch moved backwards");previousEpoch=epoch;
        }
        for(int i=0;i<env.transitions.size();i++) {
            TestEnvironment.Transition transition=env.transitions.get(i);
            int next=i+1<env.transitions.size()?env.transitions.get(i+1).index:Integer.MAX_VALUE;
            boolean found=false;
            for(int j=0;j<writes.size();j++) { TestEnvironment.StateWrite write=writes.get(j);Map<String,Object> json=records.get(j);
                if(write.index>transition.index && write.index<next && transition.phase.equals(json.get("phase")) && transition.reason.equals(json.get("reason")) && ((Number)json.get("epoch")).longValue()==transition.epoch)found=true;
            }
            check(found,"phase transition lacks its OWN persisted state before next transition: "+transition.phase+" reason="+transition.reason);
        }
        check(env.readFile(name).equals(writes.get(writes.size()-1).contents),"latest state on disk disagrees with recorded actual write");
    }
    private static Event adapter(boolean enabled) { return env -> { env.adapter.setStateForTest(enabled?BluetoothAdapter.STATE_ON:BluetoothAdapter.STATE_OFF);env.broadcast(BluetoothAdapter.ACTION_STATE_CHANGED); }; }
    private static void permutations(List<Integer> remaining,List<Integer> prefix,List<List<Integer>> out) {
        if(remaining.isEmpty()) { out.add(new ArrayList<>(prefix));return; }
        for(Integer n:new ArrayList<>(remaining)) { List<Integer> rest=new ArrayList<>(remaining);rest.remove(n);prefix.add(n);permutations(rest,prefix,out);prefix.remove(prefix.size()-1); }
    }

    private static void define() {
        test("R0","virtual_clock_fifo_cancel_no_sleep",ctx -> {
            TestEnvironment env=ctx.create(true,false,0,true,true);Handler h=new Handler();StringBuilder order=new StringBuilder();
            h.postDelayed(() -> { order.append('A');h.post(() -> order.append('C')); },100);h.postDelayed(() -> order.append('B'),100);
            env.clock.advanceBy(99);check(order.length()==0,"no early callbacks");check(SystemClock.elapsedRealtime()==99,"elapsedRealtime must use explicit virtual clock");
            env.clock.advanceBy(1);check(order.toString().equals("ABC"),"equal deadlines and nested zero delay must be stable FIFO");
            Runnable removed=() -> order.append('X');h.postDelayed(removed,1);h.removeCallbacks(removed);Object token=new Object();h.postDelayed(removed,token,1);h.removeCallbacksAndMessages(token);env.clock.advanceBy(1);check(order.toString().equals("ABC"),"remove callbacks and token cancellation");
            boolean rejected=false;try { SystemClock.sleep(1); }catch(AssertionError expected) { rejected=true; }check(rejected,"sleep poison must reject wall-clock waits");
            boolean backwards=false;try { env.clock.advanceBy(-1); }catch(IllegalArgumentException expected) { backwards=true; }check(backwards,"virtual time cannot regress");
        });
        test("R0","xposed_after_hook_and_unhook",ctx -> {
            ctx.create(true,false,0,true,true);HookTarget target=new HookTarget();List<String> calls=new ArrayList<>();
            XC_MethodHook.Unhook hook=XposedHelpers.findAndHookMethod(HookTarget.class,"call",int.class,new XC_MethodHook() {
                @Override protected void beforeHookedMethod(MethodHookParam p) { calls.add("before");p.args[0]=(Integer)p.args[0]*2; }
                @Override protected void afterHookedMethod(MethodHookParam p) { calls.add("after");p.setResult((Integer)p.getResult()+10); }
            });
            try { check(target.call(3)==17,"hook must alter actual fixture invocation"); }catch(Throwable t) { throw new AssertionError(t); }
            check(calls.equals(Arrays.asList("before","after")),"Xposed before/after ordering");hook.unhook();
            try { check(target.call(3)==4,"unhook must restore original invocation"); }catch(Throwable t) { throw new AssertionError(t); }
            check(XposedBridge.hookCountForTest()==0,"hooks must actually be removed");
        });
        test("R0","state_json_parser_negative_controls",ctx -> {
            check(FlatJson.parse("{\"a\":1,\"b\":\"x\\n\"}").get("a").equals(1L),"JSON parses actual values");
            check(FlatJson.parse("{\"extra\":{\"list\":[1,true,null,1.25]}}").containsKey("extra"),"valid extra nested fields must not invalidate required state fields");
            for(String bad:new String[]{"not-json","{} trailing","{\"a\":1,\"a\":2}","{\"a\":01}","{\"a\":1,}","{\"a\":\"\\q\"}"}) { boolean rejected=false;try { FlatJson.parse(bad); }catch(IllegalArgumentException expected) { rejected=true; }check(rejected,"parser accepted malformed state: "+bad); }
        });
        test("R0","production_statics_are_isolated",ctx -> {
            try(IsolatedProductionLoader first=new IsolatedProductionLoader("harness.isolation.");
                IsolatedProductionLoader second=new IsolatedProductionLoader("harness.isolation.")) {
                Class<?> a=Class.forName("harness.isolation.StaticHolder",true,first);
                Class<?> b=Class.forName("harness.isolation.StaticHolder",true,second);
                check(!a.equals(b),"production class must be distinct per isolated loader");
                check(a.getDeclaredMethod("increment").invoke(null).equals(1),"first process starts with clean statics");
                check(b.getDeclaredMethod("increment").invoke(null).equals(1),"second process must not inherit first process statics");
            }
        });

        test("P1","subscriptions_before_identity_success",ctx -> ordering(ctx.ready()));
        for(String operation:new String[]{"remote","bond","name"})test("P1","subscriptions_before_identity_failure_"+operation,ctx -> {
            TestEnvironment env=ctx.create(true,true,0,true,true);
            if(operation.equals("remote"))env.adapter.failRemoteForTest(true);else env.pen.failForTest(operation);
            ctx.boot(env);ordering(env);
        });
        test("P2","identity_failure_keeps_listeners",ctx -> {
            TestEnvironment env=ctx.start(false,true,0,true,true);check(!env.snapshot().identityReady,"must really exercise initial identity failure");subscriptions(env);seq(env).events(dock(1));subscriptions(env);
        });
        String[] retries={BluetoothDevice.ACTION_BOND_STATE_CHANGED,BluetoothDevice.ACTION_NAME_CHANGED,BluetoothDevice.ACTION_ACL_CONNECTED,BluetoothAdapter.ACTION_STATE_CHANGED};
        String[] retryNames={"bond","name","acl","adapter"};
        for(int i=0;i<retries.length;i++) { final String action=retries[i];test("P2","retry_on_"+retryNames[i],ctx -> {
            TestEnvironment env=ctx.start(false,true,0,true,true);int before=env.identityReads.size();env.identityAvailable();seq(env).events(broadcast(action));
            check(env.identityReads.size()>before,"retry signal did not invoke dynamic identity resolver: "+action);check(env.snapshot().identityReady,"identity did not recover on "+action);subscriptions(env);
        }); }
        test("P2","all_ten_actions_registered",ctx -> {
            TestEnvironment env=ctx.ready();for(String action:new String[]{Contract.PROBE,Contract.SHOW,BluetoothDevice.ACTION_ACL_CONNECTED,BluetoothDevice.ACTION_ACL_DISCONNECTED,BluetoothDevice.ACTION_BATTERY_LEVEL_CHANGED,BluetoothAdapter.ACTION_STATE_CHANGED,Intent.ACTION_SCREEN_ON,Intent.ACTION_SCREEN_OFF,BluetoothDevice.ACTION_BOND_STATE_CHANGED,BluetoothDevice.ACTION_NAME_CHANGED})check(env.context.receivesForTest(action),"missing IntentFilter action: "+action);
        });
        test("P2","success_no_duplicate_subscriptions_or_hooks",ctx -> {
            TestEnvironment env=ctx.start(false,true,0,true,true);seq(env).events(identityReady());check(env.snapshot().identityReady,"precondition: recovered identity");
            int observers=env.resolver.observerCountForTest(),receivers=env.context.receiverCountForTest(),hooks=XposedBridge.hookCountForTest();check(hooks>0,"oracle must observe actual hook registration");
            for(int n=0;n<20;n++)seq(env).events(broadcast(retries[n%retries.length]));env.bridge().boot(env);env.bridge().boot(env);env.clock.runCurrent();
            check(env.resolver.observerCountForTest()==observers,"success duplicated ContentObserver registration");check(env.context.receiverCountForTest()==receivers,"success duplicated BroadcastReceiver registration");check(XposedBridge.hookCountForTest()==hooks,"success duplicated Xposed hook registration");
        });
        for(String operation:new String[]{"remote","bond","name"})test("P2","lookup_exception_recovers_"+operation,ctx -> {
            TestEnvironment env=ctx.create(true,true,0,true,true);if(operation.equals("remote"))env.adapter.failRemoteForTest(true);else env.pen.failForTest(operation);ctx.boot(env);check(!env.snapshot().identityReady,"lookup exception must leave identity unresolved");subscriptions(env);seq(env).events(identityReady());check(env.snapshot().identityReady,"lookup exception did not recover");
        });
        test("P2","ready_contract_and_no_gatt",ctx -> {
            TestEnvironment env=ctx.ready();check(HostRuntime.logs.stream().anyMatch(s -> s.contains("/"+Contract.TAG+": READY") && s.contains("mode=native_state no_gatt_client=true")),"READY tag/mode contract changed");check(env.trace.stream().noneMatch(s -> s.contains("GATT_CLIENT_ATTEMPT")),"bridge created an extra GATT client");
        });

        test("P3","dock_then_identity_latched_once",ctx -> {
            TestEnvironment env=ctx.start(false,true,0,true,true);seq(env).events(dock(1)).expect(e -> { shows(e,0);check(e.snapshot().pending,"adsorption before identity must latch"); });seq(env).events(identityReady()).expect(e -> { shows(e,1);check(!e.snapshot().pending,"display must consume request"); });seq(env).events(broadcast(BluetoothDevice.ACTION_NAME_CHANGED),dock(1));shows(env,1);
        });
        test("P3","identity_then_dock_once",ctx -> { TestEnvironment env=ctx.ready();seq(env).events(dock(1),dock(1),broadcast(BluetoothDevice.ACTION_NAME_CHANGED));shows(env,1);check(!env.snapshot().pending,"already displayed request must be cancelled"); });
        for(String dependency:new String[]{"link","screen","adapter"})test("P3","late_"+dependency,ctx -> {
            TestEnvironment env=ctx.create(true,!dependency.equals("link"),0,!dependency.equals("tx"),!dependency.equals("screen"));if(dependency.equals("adapter"))env.adapter.setStateForTest(BluetoothAdapter.STATE_OFF);ctx.boot(env);
            seq(env).events(dock(1));shows(env,0);check(env.snapshot().pending,"request lost while waiting for "+dependency);
            Event ready=dependency.equals("link")?link(true):dependency.equals("tx")?tx(true):dependency.equals("screen")?screen(true):adapter(true);seq(env).events(ready);shows(env,1);seq(env).events(ready);shows(env,1);
        });
        test("P3","tx_is_data_not_display_permission",ctx -> {
            TestEnvironment env=ctx.start(true,true,0,false,true);seq(env).events(dock(1));shows(env,1);check(!env.snapshot().pending,"TX=0 must not retain an otherwise satisfied request");
            seq(env).events(tx(true),tx(false),tx(true));shows(env,1);
        });
        test("P3","all_120_dependency_orderings",ctx -> {
            List<List<Integer>> orders=new ArrayList<>();permutations(Arrays.asList(0,1,2,3,4),new ArrayList<>(),orders);check(orders.size()==120,"permutation enumeration must cover 5!");
            for(List<Integer> order:orders) {
                TestEnvironment env=ctx.start(false,false,0,false,false);Event[] events={dock(1),identityReady(),link(true),tx(true),screen(true)};
                boolean[] received=new boolean[5];
                for(int i=0;i<order.size();i++) { int event=order.get(i);received[event]=true;seq(env).events(events[event]);boolean permitted=received[0]&&received[1]&&received[2]&&received[4];check(env.showCount==(permitted?1:0),"wrong popup count for order="+order+" step="+i+" actual="+env.showCount); }
                seq(env).events(dock(1),screen(true),broadcast(BluetoothDevice.ACTION_NAME_CHANGED));shows(env,1);
            }
        });
        test("P3","undock_revokes_request",ctx -> { TestEnvironment env=ctx.start(true,false,0,true,true);seq(env).events(dock(1),dock(0));check(!env.snapshot().pending,"taking pen must revoke request");seq(env).events(link(true),identityReady(),screen(true));shows(env,0); });
        test("P3","expiry_revokes_request",ctx -> {
            TestEnvironment env=ctx.start(true,false,0,true,true);seq(env).events(dock(1));long ttl=ttl(env);seq(env).events(advance(ttl-1));check(env.snapshot().pending,"request expired too early");shows(env,0);seq(env).events(advance(1));check(!env.snapshot().pending,"request not revoked at expiry");seq(env).events(link(true));shows(env,0);
        });
        test("P3","dependency_at_exact_expiry_rejected",ctx -> { TestEnvironment env=ctx.start(true,false,0,true,true);seq(env).events(dock(1),advance(ttl(env)),link(true));shows(env,0);check(!env.snapshot().pending,"expired request must not survive"); });
        test("P3","display_consumes_request_no_repeats",ctx -> {
            TestEnvironment env=ctx.ready();seq(env).events(dock(1));shows(env,1);check(!env.snapshot().pending,"shown request must be cancelled");seq(env).events(broadcast(BluetoothDevice.ACTION_NAME_CHANGED),broadcast(BluetoothDevice.ACTION_BOND_STATE_CHANGED),screen(false),screen(true),link(false),link(true),advance(ttl(env)));shows(env,1);
        });
        test("P3","old_expiry_cannot_cancel_new_request",ctx -> {
            TestEnvironment env=ctx.start(true,false,0,true,true);long ttl=ttl(env);seq(env).events(dock(1),advance(1),dock(0),dock(1),advance(ttl-1));check(env.snapshot().pending,"old request deadline cancelled a newer request");seq(env).events(link(true));shows(env,1);seq(env).events(advance(1));shows(env,1);
        });
        test("P3","next_adsorption_is_new_request",ctx -> { TestEnvironment env=ctx.ready();seq(env).events(dock(1),dock(0),dock(1));shows(env,2);check(!env.snapshot().pending,"second display must consume its own request"); });

        test("P4","current_callback_actually_delivers",ctx -> {
            TestEnvironment env=ctx.start(true,false,0,true,true);Runnable callback=env.bridge().captureAsyncTask(true);seq(env).events(callback(callback,25),advance(24));check(!env.snapshot().linked,"callback ran before virtual deadline");if(resourceTask(env))check(registered(env)==0,"registration ran before deadline");seq(env).events(advance(1));
            if(resourceTask(env)){check(registered(env)==1,"current actual registration task must register");check(!env.snapshot().linked,"resource fixture must not synthesize a link update");}else check(env.snapshot().linked,"callback seam is a no-op: current callback must update real state");shows(env,0);
        });
        test("P4","stale_epoch_cannot_show_or_mutate",ctx -> {
            TestEnvironment env=ctx.start(true,false,0,true,true);seq(env).events(dock(1));Runnable old=env.bridge().captureAsyncTask(true);long oldEpoch=env.snapshot().epoch;seq(env).events(broadcast(BluetoothDevice.ACTION_ACL_DISCONNECTED));check(env.snapshot().epoch>oldEpoch,"precondition: connection generation must advance");Snapshot before=env.snapshot();seq(env).events(callback(old,30),advance(30));unchanged(env,before);if(resourceTask(env))check(registered(env)==0,"old epoch registration resurrected a resource");shows(env,0);
        });
        test("P4","card_revision_respects_task_kind",ctx -> {
            TestEnvironment env=ctx.start(true,false,0,true,true);seq(env).events(dock(1));Snapshot captured=env.snapshot();Runnable old=env.bridge().captureAsyncTask(true);seq(env).events(dock(0),dock(1));check(env.snapshot().epoch==captured.epoch && env.snapshot().revision>captured.revision,"precondition: same generation, newer card revision");Snapshot before=env.snapshot();seq(env).events(callback(old,5),advance(5));
            if(resourceTask(env)){check(registered(env)==1,"valid resource registration cannot be rejected by card revision");check(!env.snapshot().linked,"resource fixture must not synthesize link state");}else unchanged(env,before);shows(env,0);
        });
        test("P4","stale_disconnect_cannot_roll_back",ctx -> {
            TestEnvironment env=ctx.ready();Runnable old=env.bridge().captureAsyncTask(false);seq(env).events(broadcast(BluetoothDevice.ACTION_ACL_DISCONNECTED),link(true));check(env.snapshot().linked,"precondition: new generation is connected");Snapshot before=env.snapshot();seq(env).events(callback(old,10),advance(10));unchanged(env,before);if(resourceTask(env))check(registered(env)==0,"old epoch registration resurrected a resource");check(env.snapshot().linked,"late disconnect rolled back new connection");
        });
        test("P4","callback_after_display_cannot_roll_back",ctx -> {
            TestEnvironment env=ctx.ready();Runnable old=env.bridge().captureAsyncTask(false);seq(env).events(dock(1));shows(env,1);Snapshot before=env.snapshot();seq(env).events(callback(old,10),advance(10));
            if(resourceTask(env)){check(registered(env)==1,"registration remains valid after a card displayed");check(env.snapshot().linked,"registration must not roll back actual current link");}else unchanged(env,before);shows(env,1);
        });

        test("P5","each_boot_phase_has_structured_state",ctx -> { TestEnvironment env=ctx.ready();check(env.transitions.size()>=4,"need actual boot phase migrations, not a fabricated READY-only sample");structured(env); });
        test("P5","identity_failure_has_structured_state",ctx -> {
            TestEnvironment env=ctx.start(false,true,0,true,true);check(env.transitions.stream().anyMatch(t -> t.reason.contains("identity_failure")),"oracle must observe an actual failure phase");structured(env);
        });
        test("P5","request_cancel_show_phases_have_state",ctx -> {
            TestEnvironment env=ctx.start(true,false,0,true,true);seq(env).events(dock(1),dock(0),dock(1),link(true),dock(0),link(false),dock(1),advance(ttl(env)));structured(env);
        });
        test("P5","lookup_exception_failure_has_state",ctx -> { TestEnvironment env=ctx.create(true,true,0,true,true);env.adapter.failRemoteForTest(true);ctx.boot(env);structured(env); });
        test("P5","long_log_preserves_failure_evidence",ctx -> {
            TestEnvironment env=ctx.create(true,true,0,true,true);String sentinel="EARLIER_FAILURE_EVIDENCE_DO_NOT_ERASE\n";
            String previous=sentinel+"x".repeat(32768)+"\n";env.seedFile(Contract.LOG_FILE,previous);ctx.boot(env);
            boolean marker=false,complete=false;
            // Safe archival/rotation is allowed if prior bytes survive under the same log prefix.
            try(java.util.stream.Stream<Path> files=Files.walk(env.context.getFilesDir().toPath())) {
                for(Path path:(Iterable<Path>)files.filter(Files::isRegularFile)::iterator)if(path.getFileName().toString().startsWith(Contract.LOG_FILE)) {
                    String contents=new String(Files.readAllBytes(path),StandardCharsets.UTF_8);
                    marker |= contents.contains(sentinel);complete |= contents.contains(previous);
                }
            }
            check(marker,"long log recreation erased prior failure evidence");check(complete,"prior log bytes were partially lost during growth/rotation");
        });

        test("P6","fully_ready_startup_snapshot_no_popup",ctx -> {
            TestEnvironment env=ctx.start(true,true,1,true,true);check(env.snapshot().primed,"first refresh must prime");shows(env,0);check(!env.snapshot().pending,"initial snapshot must not fabricate an adsorption request");seq(env).events(screen(true),identityReady());shows(env,0);
        });
        test("P6","startup_dock_late_link_no_popup",ctx -> { TestEnvironment env=ctx.start(true,false,1,true,true);shows(env,0);seq(env).events(link(true),screen(true));shows(env,0);check(!env.snapshot().pending,"startup dock must not become a late request"); });
        test("P6","post_priming_real_edge_still_shows",ctx -> { TestEnvironment env=ctx.start(true,true,1,true,true);shows(env,0);seq(env).events(dock(0),dock(1),screen(true));shows(env,1); });
    }
    public static void main(String[] args) throws Exception {
        String mode="reference",adapterClass=null; suite="reference";propertyFilter=null;
        for(int i=0;i<args.length;i++)switch(args[i]) { case "--mode":mode=args[++i];break;case "--suite":suite=args[++i];break;case "--property":propertyFilter=args[++i];break;case "--adapter":adapterClass=args[++i];break;default:throw new IllegalArgumentException(args[i]); }
        if(adapterClass!=null) { final Class<?> type=Class.forName(adapterClass);factory=() -> { try { return (BridgeAdapter)type.getDeclaredConstructor().newInstance(); }catch(Exception e) { throw new IllegalStateException(e); } }; }
        else if(mode.equals("current"))factory=CurrentDefectsBridge::new;
        else { final ReferenceBridge.Fault fault=mode.equals("reference")?ReferenceBridge.Fault.NONE:ReferenceBridge.Fault.valueOf(mode);factory=() -> new ReferenceBridge(fault); }
        define();int passed=0,failed=0,errors=0;List<String> failedCases=new ArrayList<>();Set<String> failedProperties=new TreeSet<>();
        System.out.println("SUITE "+suite+" implementation="+(adapterClass==null?mode:adapterClass)+" virtual_time=true offline=true");
        for(TestCase tc:cases)if(propertyFilter==null || tc.property.equals(propertyFilter)) {
            int before=assertions;boolean failure=false;CaseContext ctx=new CaseContext(tc.name);
            try { tc.body.run(ctx);passed++;System.out.println("PASS "+tc.property+"."+tc.name+" assertions="+(assertions-before)); }
            catch(AssertionError e) { failed++;failure=true;failedCases.add(tc.property+"."+tc.name);failedProperties.add(tc.property);System.out.println("FAIL "+tc.property+"."+tc.name+" :: "+e.getMessage()); }
            catch(Throwable e) { errors++;failure=true;System.out.println("ERROR "+tc.property+"."+tc.name+" :: "+e);e.printStackTrace(System.out); }
            finally { ctx.saveTraces(failure);ctx.close(); }
        }
        String summary="{\"suite\":"+FlatJson.quote(suite)+",\"passed\":"+passed+",\"failed\":"+failed+",\"errors\":"+errors+",\"assertions\":"+assertions+",\"failed_properties\":"+array(failedProperties)+",\"failed_cases\":"+array(failedCases)+"}\n";
        Path output=Paths.get(System.getProperty("harness.root"),"evidence",suite+"-summary.json");Files.createDirectories(output.getParent());Files.write(output,summary.getBytes(StandardCharsets.UTF_8));
        System.out.println("SUMMARY "+suite+" passed="+passed+" failed="+failed+" errors="+errors+" assertions="+assertions+" failed_properties="+failedProperties);
        if(passed+failed+errors==0)throw new AssertionError("no tests selected");
        System.exit(errors>0?2:failed>0?1:0);
    }
    private static String array(Collection<String> values) { List<String> quoted=new ArrayList<>();for(String value:values)quoted.add(FlatJson.quote(value));return "["+String.join(",",quoted)+"]"; }
}
