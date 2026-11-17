package harness.nativebridge;
import harness.api.*;import harness.runtime.*;import android.bluetooth.*;import android.content.*;import android.os.*;import java.util.*;import java.nio.file.*;import de.robv.android.xposed.XposedBridge;
/** Additional independent checks for exact production timing and contracts outside the reference oracle. */
public final class SupplementalTest {
 private static int checks,cases;
 private static void check(boolean b,String m){checks++;if(!b)throw new AssertionError(m);}
 private static void done(String name){cases++;System.out.println("PASS EXTRA."+name);}
 private static final class Pair implements AutoCloseable {
  final TestEnvironment e;final NativeAdapter a;
  Pair(boolean identity,boolean link,int dock,boolean realDelay,int error,boolean nullManager)throws Exception{
   e=new TestEnvironment("extra-"+cases+"-"+checks);if(identity)e.identityAvailable();e.setting(Contract.LINK,link?1:0);e.setting(Contract.DOCK,dock);
   a=new NativeAdapter(){protected void configure(){TestSeams.debounceCollapsed=!realDelay;TestSeams.hideCount=0;TestSeams.sender=2000;
    if(error==1)TestSeams.fingerprint="bad";if(error==2)TestSeams.version=1;if(error==3)Build.VERSION.SDK_INT=36;if(nullManager)service.b=null;
   }};
   e.boot(a);Build.VERSION.SDK_INT=37;
  }
  void run(){e.clock.runCurrent();}
  void dock(int d){e.setting(Contract.DOCK,d);run();}
  void broadcast(String action){e.broadcast(action);run();}
  public void close()throws Exception{a.close();}
 }
 public static void main(String[] args)throws Exception {
  try(Pair p=new Pair(false,true,0,true,0,false)){
   p.dock(1);check(!p.e.snapshot().pending,"debounce must not execute immediately");p.e.clock.advanceBy(99);check(!p.e.snapshot().pending,"early debounce");
   p.e.clock.advanceBy(1);check(p.e.snapshot().pending,"100ms must latch");p.e.identityAvailable();p.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);
   p.e.clock.advanceBy(99);check(p.e.showCount==0,"native path must keep debounce");p.e.clock.advanceBy(1);check(p.e.showCount==1,"late identity completes one show");
  }done("unmodified_100ms_debounce_late_identity");
  try(Pair p=new Pair(false,true,0,true,0,false)){
   p.e.setting(Contract.DOCK,1);p.e.identityAvailable();p.e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);p.run();
   check(p.e.snapshot().pending,"snapshot during queued dock must preserve the actual edge");check(p.e.showCount==0,"pending must still use debounce");
   p.e.clock.advanceBy(100);check(p.e.showCount==1,"snapshot race must deliver exactly once");
  }done("identity_snapshot_inside_100ms_dock_window");
  try(Pair p=new Pair(false,true,0,false,0,false)){
   check(p.e.identityReads.size()==2,"initial attempt must read remote and bond");p.e.clock.advanceBy(100000);
   int count=p.e.identityReads.size();check(count==10,"one initial + four bounded attempts expected");check(p.e.snapshot().phase.equals("WAIT_IDENTITY"),"exhaustion phase");
   check(p.e.readFile(Contract.STATE_FILE).contains("retry_budget_exhausted"),"budget failure must persist");p.e.clock.advanceBy(100000);check(p.e.identityReads.size()==count,"no periodic scan after budget");
   p.e.identityAvailable();p.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);check(p.e.snapshot().identityReady,"real event rearms budget");
  }done("four_one_shot_backoffs_then_event_recovery");
  for(int error=1;error<=3;error++)try(Pair p=new Pair(true,true,0,false,error,false)){
   check(p.e.snapshot().phase.equals("ERROR"),"static validation must ERROR");check(p.e.identityReads.isEmpty(),"static failure must not resolve identity");
   String state=p.e.readFile(Contract.STATE_FILE);check(state.contains("static_contract"),"ERROR must persist reason");
   p.e.clock.advanceBy(100000);p.a.boot(p.e);p.run();check(p.e.snapshot().phase.equals("ERROR")&&p.e.identityReads.isEmpty(),"ERROR does not retry");done("static_error_contract_"+error);
  }
  try(Pair p=new Pair(true,true,0,false,0,true)){
   check(p.e.snapshot().phase.equals("WAIT_IDENTITY"),"null k0.b is transient");p.a.service.b=new com.oplus.ipemanager.btadsorb.ble.k0();p.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);
   check(p.e.snapshot().phase.equals("READY"),"manager late arrival recovers");int hooks=XposedBridge.hookCountForTest();p.broadcast(BluetoothDevice.ACTION_BOND_STATE_CHANGED);check(XposedBridge.hookCountForTest()==hooks,"manager recovery must not duplicate hooks");
  }done("late_manager_contract_recovers");
  try(Pair p=new Pair(true,true,0,false,0,false)){
   TestSeams.battery=-1;p.dock(1);check(p.e.snapshot().pending&&p.e.showCount==0,"unknown battery cannot fabricate popup");check(p.a.service.b.L==-1,"cache unknown stays -1");
   TestSeams.battery=73;p.broadcast(BluetoothDevice.ACTION_BATTERY_LEVEL_CHANGED);check(p.e.showCount==1&&!p.e.snapshot().pending,"battery event satisfies latch");
  }done("unknown_battery_and_late_cache");
  try(Pair p=new Pair(true,true,0,false,0,false)){
   p.a.service.b.B0(3);check(p.e.showCount==1&&TestSeams.shownPercent==73,"stock h.args[0] must use Bluetooth battery");
   p.e.clock.advanceBy(1799);p.a.service.b.B0(3);check(p.e.showCount==1,"stock dedup retains 1800ms window");p.e.clock.advanceBy(1);p.a.service.b.B0(3);check(p.e.showCount==2,"exact 1800ms allowed");
  }done("stock_1800ms_and_percent_override");
  for(int uid:new int[]{12345,0,2000,android.os.Process.myUid()})try(Pair p=new Pair(true,true,1,false,0,false)){
   TestSeams.sender=uid;p.broadcast(Contract.SHOW);check(p.e.showCount==(uid==12345?0:1),"SHOW uid contract "+uid);done("uid_gate_"+uid);
  }
  try(Pair p=new Pair(true,true,0,false,0,false)){
   p.dock(1);check(p.e.showCount==1,"first show");p.e.clock.advanceBy(1);p.dock(0);check(TestSeams.hideCount==1,"undock must dismiss owned revision before advancing");p.dock(1);check(p.e.showCount==2,"new adsorption gets own revision");
   p.e.clock.advanceBy(4499);check(TestSeams.hideCount==1,"old dismiss timer must reject newer revision");p.e.clock.advanceBy(1);check(TestSeams.hideCount==2,"current 4500ms dismiss completes");
  }done("old_dismiss_cannot_hide_new_card");
  {
   TestEnvironment e=new TestEnvironment("extra-large-log");e.identityAvailable();e.setting(Contract.LINK,1);String prior="earlier failure\n"+"z".repeat(220000);e.seedFile(Contract.LOG_FILE,prior);
   try(NativeAdapter a=new NativeAdapter()){e.boot(a);boolean found=false;try(java.util.stream.Stream<Path> paths=Files.list(e.context.getFilesDir().toPath())){
    for(Path f:(Iterable<Path>)paths::iterator)if(f.getFileName().toString().startsWith(Contract.LOG_FILE))found|=Files.readString(f).contains(prior);
   }check(found,"rotation must preserve complete >196608-byte log");}
  }done("large_log_archived_without_erasure");
  try(Pair p=new Pair(true,true,0,true,0,false)){
   p.e.setting(Contract.DOCK,1);p.run();p.a.service.b.B0(1);check(p.e.showCount==1&&!p.e.snapshot().pending,"successful stock display consumes same pending request");
   p.e.clock.advanceBy(100);check(p.e.showCount==1,"queued adapter debounce must not duplicate stock display");
  }done("stock_display_consumes_queued_adsorption");
  try(Pair p=new Pair(true,false,0,false,0,false)){
   p.dock(1);check(p.e.snapshot().pending,"ERROR test must start with a real pending expiry timer");
   java.lang.reflect.Method transition=p.a.type.getDeclaredMethod("transition",String.class,String.class);transition.setAccessible(true);transition.invoke(p.a.bridge,"ERROR","static_contract: test \"reason\"\n");
   String failure=p.e.readFile(Contract.STATE_FILE);p.e.clock.advanceBy(p.a.requestTtlMillis()+1000);
   check(p.e.readFile(Contract.STATE_FILE).equals(failure),"late expiry must not erase static ERROR reason");check(!p.e.snapshot().pending,"ERROR must cancel request deadline");
  }done("error_cancels_old_expiry_preserves_reason");
  System.out.println("SUMMARY EXTRA passed="+cases+" checks="+checks+" offline=true exact_debounce_tested=true");
 }
}
