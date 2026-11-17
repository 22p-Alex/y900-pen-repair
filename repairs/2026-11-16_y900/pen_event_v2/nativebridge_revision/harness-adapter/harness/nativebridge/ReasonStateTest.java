package harness.nativebridge;

import harness.api.Contract;
import harness.runtime.FlatJson;
import harness.runtime.TestEnvironment;
import android.bluetooth.BluetoothDevice;
import android.content.Context;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.util.Map;

/** Runs actual production hooks/writers; only Android dependencies use existing fixtures. */
public final class ReasonStateTest {
    private static int passed,failed,errors,checks;
    private interface Case { void run() throws Exception; }
    private static void check(boolean value,String message) {
        checks++;if(!value)throw new AssertionError(message);
    }
    private static void run(String name,Case test) {
        try { test.run();passed++;System.out.println("PASS REASONS."+name); }
        catch(AssertionError e) { failed++;System.out.println("FAIL REASONS."+name+" "+e.getMessage()); }
        catch(Exception e) { errors++;System.out.println("ERROR REASONS."+name+" "+e);e.printStackTrace(System.out); }
    }
    private static Object field(NativeAdapter a,String name)throws Exception {
        Field f=a.type.getDeclaredField(name);f.setAccessible(true);return f.get(a.bridge);
    }
    private static void setField(NativeAdapter a,String name,Object value)throws Exception {
        Field f=a.type.getDeclaredField(name);f.setAccessible(true);f.set(a.bridge,value);
    }
    private static Map<String,Object> state(TestEnvironment e)throws Exception {
        Map<String,Object> s=FlatJson.parse(e.readFile(Contract.STATE_FILE));
        check(s.get("dependency_reason") instanceof String,"dependency_reason must be serialized");
        check(s.get("request_reason") instanceof String,"request_reason must be serialized");
        check(s.get("dependency_reason_elapsed_ms") instanceof Number,"dependency_reason_elapsed_ms must be serialized");
        return s;
    }
    private static Map<?,?> request(Map<String,Object> s) { return (Map<?,?>)s.get("request"); }
    private static long time(Map<?,?> r,String name) { return ((Number)r.get(name)).longValue(); }
    private static long dependencyTime(Map<String,Object> s) { return ((Number)s.get("dependency_reason_elapsed_ms")).longValue(); }
    private static void equalsField(Map<String,Object> s,String name,String expected) {
        check(expected.equals(s.get(name)),name+": expected "+expected+", actual "+s.get(name));
    }
    private static void compatibility(TestEnvironment e)throws Exception {
        check(e.stateWrites.size()==e.transitions.size(),"each real transition still writes one real state");
        for(int i=0;i<e.stateWrites.size();i++) {
            Map<String,Object> s=FlatJson.parse(e.stateWrites.get(i).contents);
            for(String key:new String[]{"boot_id","pid","starttime","phase","reason","epoch","revision","request_ttl_ms","request"})
                check(s.containsKey(key),"legacy JSON field retained: "+key);
            equalsField(s,"reason",e.transitions.get(i).reason);
            equalsField(s,"phase",e.transitions.get(i).phase);
            check(((Number)s.get("epoch")).longValue()==e.transitions.get(i).epoch,"legacy epoch agrees with actual mutation");
            check(s.get("dependency_reason") instanceof String&&s.get("request_reason") instanceof String,"new fields exist in every write");
            check(s.get("dependency_reason_elapsed_ms") instanceof Number,"dependency time exists in every write");
            long written=Long.parseLong(e.trace.get(e.stateWrites.get(i).index).split(" ")[0]);
            check(dependencyTime(s)>=0&&dependencyTime(s)<=written,"dependency time is monotonic elapsed time at or before write");
        }
    }
    private static final class Pair implements AutoCloseable {
        final TestEnvironment e;final NativeAdapter a;
        Pair(String name,boolean identity,boolean screen,boolean adapter,boolean badRom)throws Exception {
            e=new TestEnvironment("reason-state-"+name);
            if(identity)e.identityAvailable();e.setting(Contract.LINK,1);e.power.setInteractiveForTest(screen);
            if(!adapter)e.context.setSystemServiceForTest(Context.BLUETOOTH_SERVICE,null);
            a=new NativeAdapter(){protected void configure(){
                TestSeams.debounceCollapsed=false;TestSeams.hideCount=0;TestSeams.sender=2000;
                if(badRom)TestSeams.fingerprint="not-the-target-ROM";
            }};
            e.boot(a);e.clock.advanceBy(100);
        }
        void dock() { e.setting(Contract.DOCK,1);e.clock.advanceBy(100); }
        void expire()throws Exception {
            Map<?,?> r=request(state(e));long deadline=time(r,"created")+time(r,"ttl_ms");
            e.clock.advanceBy(Math.max(0,deadline-e.clock.now()));
        }
        public void close()throws Exception { a.close(); }
    }
    private static void contractMissing(Pair p,String message)throws Exception {
        ClassLoader parent=(ClassLoader)field(p.a,"loader");
        setField(p.a,"loader",new ClassLoader(parent){
            @Override protected Class<?> loadClass(String name,boolean resolve)throws ClassNotFoundException {
                if(name.equals("x3.c"))throw new ClassNotFoundException(message);
                return super.loadClass(name,resolve);
            }
        });
        p.e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);p.e.clock.runCurrent();
    }
    public static void main(String[] args)throws Exception {
        run("identity_failure_then_request_expiry",()->{
            try(Pair p=new Pair("identity",false,true,true,false)) {
                String identity=(String)state(p.e).get("dependency_reason");
                check(identity.equals("target_pen_unpaired"),"real BOND_NONE has explicit unpaired diagnosis");
                long initialTime=dependencyTime(state(p.e));
                p.dock();Map<String,Object> s=state(p.e);
                equalsField(s,"dependency_reason",identity);equalsField(s,"request_reason","request_pending");
                check(dependencyTime(s)==initialTime,"pending/dependency timeline writes cannot renew dependency time");
                equalsField(s,"reason","request_pending");
                p.e.clock.advanceBy(3800);String exhausted=(String)state(p.e).get("dependency_reason");
                check(exhausted.equals("target_pen_unpaired"),"known BOND_NONE remains distinguishable from retry exhaustion");
                equalsField(state(p.e),"reason","identity_failure: retry_budget_exhausted");
                long failureTime=dependencyTime(state(p.e));
                p.expire();s=state(p.e);equalsField(s,"dependency_reason",exhausted);
                check(dependencyTime(s)==failureTime,"request expiry cannot overwrite dependency time");
                equalsField(s,"request_reason","request_expired");equalsField(s,"reason","request_expired");
                equalsField(s,"phase","WAIT_IDENTITY");check(p.e.showCount==0,"expiry does not display");
                check(time(request(s),"expired")-time(request(s),"created")==5000,"default TTL unchanged");
                compatibility(p.e);p.e.saveTrace("reason-state","identity");
            }
        });
        run("request_dependencies_do_not_mask_identity_failure",()->{
            try(Pair p=new Pair("dependencies",false,true,true,false)) {
                String identity=(String)state(p.e).get("dependency_reason");p.dock();boolean observed=false;
                for(TestEnvironment.StateWrite write:p.e.stateWrites) {
                    Map<String,Object> s=FlatJson.parse(write.contents);
                    if("request_dependencies".equals(s.get("reason"))) {
                        observed=true;equalsField(s,"dependency_reason",identity);
                        equalsField(s,"request_reason","request_dependencies");
                    }
                }
                check(observed,"actual request dependency timeline write observed");compatibility(p.e);
            }
        });
        run("ready_recovery_then_request_expiry",()->{
            try(Pair p=new Pair("recover",false,false,true,false)) {
                state(p.e);p.dock();long created=time(request(state(p.e)),"created");
                p.e.identityAvailable();p.e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);p.e.clock.advanceBy(100);
                Map<String,Object> s=state(p.e);equalsField(s,"phase","READY");
                equalsField(s,"dependency_reason","identity_resolved");equalsField(s,"reason","identity_resolved");
                long recoveredTime=dependencyTime(s);check(recoveredTime>=created,"actual READY recovery updates dependency time");
                equalsField(s,"request_reason","request_dependencies");
                p.expire();s=state(p.e);equalsField(s,"phase","READY");equalsField(s,"dependency_reason","identity_resolved");
                equalsField(s,"request_reason","request_expired");equalsField(s,"reason","request_expired");
                check(dependencyTime(s)==recoveredTime,"expiry after READY keeps recovery diagnostic time");
                check(time(request(s),"created")==created&&p.e.showCount==0,"recovery preserves request lifetime and screen predicate");
                compatibility(p.e);p.e.saveTrace("reason-state","recover");
            }
        });
        run("owner_loss_then_expiry_and_new_owner_recovery",()->{
            try(Pair p=new Pair("owner",true,false,true,false)) {
                state(p.e);p.dock();String requestReason=(String)state(p.e).get("request_reason");
                p.a.service.onDestroy();p.e.clock.runCurrent();Map<String,Object> s=state(p.e);
                equalsField(s,"dependency_reason","service_owner_destroyed");equalsField(s,"request_reason",requestReason);
                long lostTime=dependencyTime(s);check(lostTime==p.e.clock.now(),"actual owner destruction updates dependency time");
                equalsField(s,"reason","service_owner_destroyed");
                p.expire();s=state(p.e);equalsField(s,"phase","DEGRADED");
                equalsField(s,"dependency_reason","service_owner_destroyed");equalsField(s,"request_reason","request_expired");
                check(dependencyTime(s)==lostTime,"owner diagnosis time survives request expiry");
                new com.oplus.ipemanager.btadsorb.CoreService(p.e.context).onCreate();p.e.clock.advanceBy(100);
                s=state(p.e);equalsField(s,"dependency_reason","identity_resolved");equalsField(s,"request_reason","request_expired");
                check(dependencyTime(s)>lostTime,"new active owner updates dependency diagnosis time");
                check(p.e.showCount==0,"new owner cannot renew expired request");compatibility(p.e);
            }
        });
        run("adapter_failure_is_not_request_failure",()->{
            try(Pair p=new Pair("adapter",true,true,false,false)) {
                String dependency=(String)state(p.e).get("dependency_reason");
                check(dependency.contains("adapter not ready"),"real missing adapter failure recorded");
                p.dock();Map<String,Object> s=state(p.e);equalsField(s,"dependency_reason",dependency);
                equalsField(s,"request_reason","request_pending");
                p.expire();s=state(p.e);check(((String)s.get("dependency_reason")).contains("identity_failure"),"latest adapter resolution failure retained");
                equalsField(s,"request_reason","request_expired");compatibility(p.e);
            }
        });
        run("static_error_without_request",()->{
            try(Pair p=new Pair("static-error",true,true,true,true)) {
                Map<String,Object> s=state(p.e);equalsField(s,"phase","ERROR");
                check(((String)s.get("dependency_reason")).contains("ROM fingerprint mismatch"),"actual ROM contract failure recorded");
                equalsField(s,"reason",(String)s.get("dependency_reason"));equalsField(s,"request_reason","request_none");
                check(s.get("request")==null,"no fabricated request on static ERROR");
                String before=p.e.readFile(Contract.STATE_FILE);p.e.clock.advanceBy(10000);p.a.service.onCreate();p.e.clock.runCurrent();
                check(before.equals(p.e.readFile(Contract.STATE_FILE)),"ERROR does not retry");compatibility(p.e);
            }
        });
        run("contract_error_finishes_pending_request_atomically",()->{
            try(Pair p=new Pair("contract-error",true,false,true,false)) {
                state(p.e);p.dock();long created=time(request(state(p.e)),"created");
                contractMissing(p,"required x3.c unavailable");Map<String,Object> s=state(p.e);
                equalsField(s,"phase","ERROR");check(((String)s.get("dependency_reason")).contains("static_contract: java.lang.ClassNotFoundException"),"actual dynamic contract error recorded");
                equalsField(s,"reason",(String)s.get("dependency_reason"));equalsField(s,"request_reason","request_error");
                check(dependencyTime(s)==p.e.clock.now(),"ERROR atomically timestamps contract failure");
                check("request_error".equals(request(s).get("outcome"))&&time(request(s),"created")==created,"same request completed as error");
                check(!p.a.snapshot().pending&&field(p.a,"expiryTask")==null,"ERROR still cancels pending deadline");
                for(TestEnvironment.StateWrite write:p.e.stateWrites) {
                    Map<String,Object> w=FlatJson.parse(write.contents);
                    if("ERROR".equals(w.get("phase"))) { equalsField(w,"request_reason","request_error");equalsField(w,"reason",(String)w.get("dependency_reason")); }
                }
                String before=p.e.readFile(Contract.STATE_FILE);p.e.clock.advanceBy(10000);
                check(before.equals(p.e.readFile(Contract.STATE_FILE)),"late expiry cannot overwrite ERROR");
                compatibility(p.e);p.e.saveTrace("reason-state","error");
            }
        });
        run("dependency_error_json_escape_round_trip",()->{
            try(Pair p=new Pair("json-dependency",true,false,true,false)) {
                state(p.e);p.dock();String message="quote\" slash\\ line\n tab\t control\u0001 中文";
                contractMissing(p,message);Map<String,Object> s=state(p.e);
                String expected="static_contract: java.lang.ClassNotFoundException: "+message;
                equalsField(s,"dependency_reason",expected);equalsField(s,"reason",expected);
                equalsField(s,"request_reason","request_error");String raw=p.e.readFile(Contract.STATE_FILE);
                check(raw.contains("\\\"")&&raw.contains("\\\\")&&raw.contains("\\u000a")&&raw.contains("\\u0009")&&raw.contains("\\u0001"),"writer escapes special JSON characters");
                compatibility(p.e);
            }
        });
        run("request_json_escape_and_legacy_reason",()->{
            try(Pair p=new Pair("json-request",true,false,true,false)) {
                state(p.e);p.dock();String dependency=(String)state(p.e).get("dependency_reason");
                String why="request_fixture_\"\\\n\t\u0001中文";
                // Serializer-only probe: terminate an actual request through its actual writer.
                Method cancel=p.a.type.getDeclaredMethod("cancelPending",String.class);cancel.setAccessible(true);cancel.invoke(p.a.bridge,why);
                Map<String,Object> s=state(p.e);equalsField(s,"dependency_reason",dependency);
                equalsField(s,"request_reason",why);equalsField(s,"reason",why);
                check(why.equals(request(s).get("outcome")),"terminal request JSON also round trips");compatibility(p.e);
            }
        });
        run("actual_bond_none_bonding_and_bonded_diagnostics",()->{
            try(Pair p=new Pair("bond-states",false,false,true,false)) {
                Map<String,Object> s=state(p.e);equalsField(s,"dependency_reason","target_pen_unpaired");
                check(((String)s.get("reason")).contains("Pen identity mismatch"),"legacy NONE reason remains original exception");
                p.dock();long created=time(request(state(p.e)),"created"),noneTime=dependencyTime(state(p.e));
                p.e.pen.setIdentityForTest(Contract.NAME,BluetoothDevice.BOND_BONDING);
                p.e.broadcast(BluetoothDevice.ACTION_BOND_STATE_CHANGED);p.e.clock.runCurrent();s=state(p.e);
                equalsField(s,"dependency_reason","target_pen_bonding");
                check(dependencyTime(s)>noneTime&&!p.a.snapshot().identityReady,"actual BONDING updates diagnostic without passing identity gate");
                check(((String)s.get("reason")).contains("Pen identity mismatch"),"legacy BONDING reason remains original exception");
                p.e.clock.advanceBy(3800);s=state(p.e);
                equalsField(s,"dependency_reason","target_pen_bonding");equalsField(s,"reason","identity_failure: retry_budget_exhausted");
                check(p.a.snapshot().pending&&time(request(s),"created")==created,"BONDING neither renews request nor changes retry behavior");
                p.e.identityAvailable();p.e.broadcast(BluetoothDevice.ACTION_BOND_STATE_CHANGED);p.e.clock.runCurrent();s=state(p.e);
                equalsField(s,"phase","READY");equalsField(s,"dependency_reason","identity_resolved");
                long readyTime=dependencyTime(s);check(readyTime==p.e.clock.now()&&p.a.snapshot().identityReady,"real BONDED recovers identity and diagnostic time");
                p.expire();s=state(p.e);equalsField(s,"request_reason","request_expired");
                equalsField(s,"dependency_reason","identity_resolved");check(dependencyTime(s)==readyTime&&p.e.showCount==0,"expired request keeps BONDED recovery reason/time and screen predicate");
                compatibility(p.e);p.e.saveTrace("reason-state","bond-states");
            }
        });
        System.out.println("SUMMARY REASONS passed="+passed+" failed="+failed+" errors="+errors+" checks="+checks+" real_hooks=true");
        if(errors>0)System.exit(2);if(failed>0)System.exit(1);
    }
}
