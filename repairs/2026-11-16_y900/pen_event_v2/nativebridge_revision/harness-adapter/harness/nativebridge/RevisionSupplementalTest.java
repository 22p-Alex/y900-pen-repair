package harness.nativebridge;
import harness.api.*;
import harness.runtime.*;
import android.bluetooth.BluetoothDevice;
import android.os.*;
import com.oplus.ipemanager.btadsorb.CoreService;
import java.lang.reflect.*;
import java.util.*;

/** Additional real-hook checks; no production decision is replaced. */
public final class RevisionSupplementalTest {
 private static int cases,checks;
 private static void check(boolean value,String message){checks++;if(!value)throw new AssertionError(message);}
 private static void done(String name){cases++;System.out.println("PASS REVISION."+name);}
 private static Object field(Object object,String name)throws Exception{Field f=object.getClass().getDeclaredField(name);f.setAccessible(true);return f.get(object);}
 private static Object f(NativeAdapter a,String name)throws Exception{Field f=a.type.getDeclaredField(name);f.setAccessible(true);return f.get(a.bridge);}
 private static int deaths(NativeAdapter a)throws Exception{return ((Map<?,?>)f(a,"deaths")).size();}
 private static Map<?,?> request(TestEnvironment e)throws Exception{return (Map<?,?>)FlatJson.parse(e.readFile(Contract.STATE_FILE)).get("request");}
 private static long time(Map<?,?> r,String name){return ((Number)r.get(name)).longValue();}
 private static Runnable hold(Runnable action){Runnable[] held={null};Handler.capture=r->{check(held[0]==null,"single actual task");held[0]=r;};try{action.run();}finally{Handler.capture=null;}check(held[0]!=null,"actual hook queued task");return held[0];}
 private static final class Pair implements AutoCloseable {
  final TestEnvironment e;final NativeAdapter a;
  Pair(String name,boolean identity)throws Exception{
   e=new TestEnvironment("revision-extra-"+name);if(identity)e.identityAvailable();e.setting(Contract.LINK,1);
   a=new NativeAdapter(){protected void configure(){TestSeams.debounceCollapsed=false;TestSeams.hideCount=0;}};
   e.boot(a);e.clock.advanceBy(100);
  }
  void dock(int value){e.setting(Contract.DOCK,value);e.clock.advanceBy(100);}
  void register(IInterface cb){a.service.b.d.registerPencilPanelCallback(cb);e.clock.runCurrent();}
  public void close()throws Exception{a.close();}
 }
 public static final class TrackedBinder implements IBinder {
  DeathRecipient recipient;int links,unlinks;boolean alive=true;
  public void linkToDeath(DeathRecipient r,int flags){links++;recipient=r;}
  public boolean unlinkToDeath(DeathRecipient r,int flags){unlinks++;if(recipient==r)recipient=null;return true;}
  public boolean isBinderAlive(){return alive;}
 }
 public static class TrackedPanel implements IInterface {
  final TrackedBinder binder=new TrackedBinder();public IBinder asBinder(){return binder;}
  public void onConnectState(int state){}public void onBatteryLevel(int level){}public void onChargingState(boolean charging){}
 }
 public static final class BadPanel extends TrackedPanel {public void onConnectState(int state){throw new IllegalStateException("fixture callback failed");}}
 public static void main(String[] args)throws Exception{
  try(Pair p=new Pair("application-context",true)){
   check(f(p.a,"subscriptionContext")==p.e.context&&f(p.a,"context")==p.a.service,"listeners belong to application, active owner is actual Service");
   CoreService next=new CoreService(p.e.context);next.onCreate();p.e.clock.advanceBy(100);
   check(f(p.a,"subscriptionContext")==p.e.context&&f(p.a,"context")==next,"cutover preserves process context and changes service owner");
  }done("application_listener_context_separate_from_service_owner");
  try(Pair p=new Pair("active-destroy",true)){
   TrackedPanel cb=new TrackedPanel();p.register(cb);p.dock(1);
   int observers=p.e.resolver.observerCountForTest(),receivers=p.e.context.receiverCountForTest();
   p.a.service.onDestroy();p.e.clock.runCurrent();
   check(f(p.a,"context")==null&&f(p.a,"manager")==null&&!p.a.snapshot().identityReady,"active destroy retires actual service and manager");
   check(p.a.registeredCallbackCount()==0&&deaths(p.a)==0&&cb.binder.unlinks==1,"destroy cleans callback resources and unlink");
   check(TestSeams.hideCount==1&&p.a.snapshot().phase.equals("DEGRADED"),"destroy closes owned card and persists DEGRADED");
   int reads=p.e.identityReads.size();p.e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);p.e.clock.advanceBy(10000);
   check(p.e.identityReads.size()==reads,"no manager lookup or polling while service owner absent");
   check(p.e.resolver.observerCountForTest()==observers&&p.e.context.receiverCountForTest()==receivers,"process listeners outlast service destruction");
   CoreService next=new CoreService(p.e.context);next.onCreate();p.e.clock.advanceBy(100);
   check(f(p.a,"context")==next&&f(p.a,"manager")==next.b&&p.a.snapshot().phase.equals("READY"),"actual new onCreate rehandshakes after destroy");
  }done("active_destroy_invalidates_owner_and_preserves_process_listeners");
  try(Pair p=new Pair("stale-destroy",true)){
   CoreService old=p.a.service;CoreService next=new CoreService(p.e.context);next.onCreate();p.e.clock.advanceBy(100);
   Panel cb=new Panel();next.b.d.registerPencilPanelCallback(cb);p.e.clock.runCurrent();long epoch=p.a.snapshot().epoch;
   old.onDestroy();p.e.clock.runCurrent();
   check(f(p.a,"context")==next&&f(p.a,"manager")==next.b&&p.a.snapshot().epoch==epoch,"late old owner destroy cannot retire current service");
   check(p.a.registeredCallbackCount()==1&&deaths(p.a)==1,"late old destroy preserves current callback registration");
  }done("old_service_destroy_cannot_touch_new_owner");
  try(Pair p=new Pair("destroy-latch",false)){
   p.dock(1);long created=time(request(p.e),"created");p.a.service.onDestroy();p.e.clock.runCurrent();
   check(p.a.snapshot().pending&&time(request(p.e),"created")==created,"service destruction keeps physical request without renewing TTL");
   p.e.identityAvailable();new CoreService(p.e.context).onCreate();p.e.clock.advanceBy(100);
   check(p.e.showCount==1&&time(request(p.e),"created")==created,"new lifecycle event completes existing adsorption exactly once");
  }done("pending_request_survives_service_destroy_without_renewal");
  try(Pair p=new Pair("tx",true)){
   p.dock(1);long rev=p.a.snapshot().revision;
   for(int i=0;i<4;i++){p.e.setting(Contract.TX,i%2);p.e.clock.advanceBy(100);check(p.a.snapshot().revision==rev,"TX must not advance card revision");}
   check(p.e.showCount==1,"TX must not show twice");p.e.clock.advanceBy(4500);
   check(TestSeams.hideCount==1,"TX preserves current dismiss timer");
   p.e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);p.e.clock.advanceBy(100);check(p.e.showCount==1,"data events after dismissal do not renew request");
  }done("tx_revision_and_no_lease_renewal");
  try(Pair p=new Pair("late-death",true)){
   TrackedPanel cb=new TrackedPanel();p.register(cb);IBinder.DeathRecipient old=cb.binder.recipient;
   p.register(cb);old.binderDied();p.e.clock.runCurrent();
   check(p.a.registeredCallbackCount()==1&&deaths(p.a)==1,"old death must not delete new same-binder registration");
   cb.binder.alive=false;cb.binder.recipient.binderDied();p.e.clock.runCurrent();
   check(p.a.registeredCallbackCount()==0&&deaths(p.a)==0&&cb.binder.recipient==null,"current death cleans callbacks, deaths and unlink");
   check(cb.binder.links==2&&cb.binder.unlinks==2,"each actual death subscription unlinked exactly once");
  }done("same_binder_old_death_and_unlink");
  try(Pair p=new Pair("pending-cancel",true)){
   TrackedPanel cb=new TrackedPanel();Runnable reg=hold(()->p.a.service.b.d.registerPencilPanelCallback(cb));
   p.a.service.b.d.unregisterPencilPanelCallback(cb);p.e.clock.runCurrent();reg.run();
   check(p.a.registeredCallbackCount()==0&&deaths(p.a)==0,"unregister invalidates a not-yet-delivered registration");
   check(((Map<?,?>)f(p.a,"registrations")).isEmpty()&&cb.binder.links==0,"pending token removed without linking");
  }done("pending_registration_cannot_resurrect_after_unregister");
  try(Pair p=new Pair("epoch-cleanup",true)){
   TrackedPanel cb=new TrackedPanel();p.register(cb);Runnable unreg=hold(()->p.a.service.b.d.unregisterPencilPanelCallback(cb));
   long old=p.a.snapshot().epoch;p.e.setting(Contract.LINK,0);p.e.clock.advanceBy(100);
   check(p.a.snapshot().epoch>old,"actual link loss advances epoch");unreg.run();
   check(p.a.registeredCallbackCount()==0&&deaths(p.a)==0&&cb.binder.unlinks==1,"resource cleanup outlasts connection epoch");
  }done("cleanup_crosses_connection_epoch");
  try(Pair p=new Pair("failed-callback",true)){
   BadPanel cb=new BadPanel();p.register(cb);
   check(p.a.registeredCallbackCount()==0&&deaths(p.a)==0&&cb.binder.recipient==null,"notify failure completes all resource cleanup");
  }done("failed_notify_unlinks_registration");
  try(Pair p=new Pair("owner-refresh",true)){
   CoreService old=p.a.service;p.e.setting(Contract.DOCK,1);p.e.clock.runCurrent();Runnable stale=(Runnable)f(p.a,"refreshTask");
   CoreService next=new CoreService(p.e.context);next.onCreate();Runnable current=(Runnable)f(p.a,"refreshTask");
   stale.run();check(f(p.a,"refreshTask")==current&&(Boolean)f(p.a,"queued"),"old queued refresh must not clear new owner's queue");
   p.e.clock.advanceBy(100);check(p.e.showCount==1&&f(p.a,"manager")==next.b,"new owner delivers existing request once");
   long revision=p.a.snapshot().revision;old.b.B0(1);
   check(p.e.showCount==1&&p.a.snapshot().revision==revision,"retired manager show cannot replace new owner's card");
   old.b.d.registerPencilPanelCallback(new Panel());p.e.clock.runCurrent();check(p.a.registeredCallbackCount()==0,"old owner cannot create new registration");
  }done("old_refresh_show_and_registration_cannot_touch_new_owner");
  try(Pair p=new Pair("owner-timer",true)){
   p.dock(1);p.e.clock.advanceBy(1000);new CoreService(p.e.context).onCreate();p.e.clock.advanceBy(100);
   check(TestSeams.hideCount==1,"cutover dismisses old owner card");p.dock(0);p.dock(1);
   p.e.clock.advanceBy(3200);check(TestSeams.hideCount==1,"old owner timer must not close new card");
   p.e.clock.advanceBy(1300);check(TestSeams.hideCount==2,"new owner keeps its own 4500ms timer");
  }done("owner_cutover_preserves_new_dismiss_timer");
  try(Pair p=new Pair("owner-retry",false)){
   Runnable old=(Runnable)f(p.a,"retryTask");p.e.identityAvailable();new CoreService(p.e.context).onCreate();p.e.clock.advanceBy(100);
   int reads=p.e.identityReads.size();old.run();check(p.e.identityReads.size()==reads&&p.a.snapshot().identityReady,"old retry cannot rehandshake new owner");
  }done("old_owner_retry_is_rejected");
  try(Pair p=new Pair("timeline",false)){
   TestSeams.battery=-1;p.e.setting(Contract.LINK,0);p.e.power.setInteractiveForTest(false);p.dock(1);
   Map<?,?> initial=request(p.e);long created=time(initial,"created");
   check(created==200&&time(initial,"identity_ready")==-1&&time(initial,"battery_ready")==-1,"real debounce creates request before dependencies");
   p.e.clock.advanceBy(700);p.e.identityAvailable();p.e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);p.e.clock.advanceBy(100);
   check(time(request(p.e),"created")==created&&time(request(p.e),"identity_ready")==900,"identity event does not reset created");
   p.e.clock.advanceBy(300);p.e.setting(Contract.LINK,1);p.e.clock.advanceBy(100);
   p.e.clock.advanceBy(300);TestSeams.battery=81;p.e.broadcast(BluetoothDevice.ACTION_BATTERY_LEVEL_CHANGED);p.e.clock.advanceBy(100);
   p.e.clock.advanceBy(300);p.e.power.setInteractiveForTest(true);p.e.broadcast(android.content.Intent.ACTION_SCREEN_ON);p.e.clock.advanceBy(100);
   Map<?,?> r=request(p.e);check(time(r,"created")==created&&time(r,"link_ready")<=time(r,"battery_ready")&&time(r,"battery_ready")<=time(r,"screen_allowed"),"dependency timeline is monotonic");
   check(time(r,"displayed")==time(r,"screen_allowed")&&time(r,"expired")==-1&&p.e.showCount==1,"display completion timeline recorded");
  }done("monotonic_dependency_timeline_without_renewal");
  try(Pair p=new Pair("ttl",false)){
   p.dock(1);long created=time(request(p.e),"created");p.e.clock.advanceBy(4800);
   p.e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);p.e.clock.advanceBy(200);
   Map<?,?> r=request(p.e);check(time(r,"created")==created&&time(r,"expired")-created==5000,"dependency retries do not extend default 5000ms lease");
   p.e.identityAvailable();p.e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED);p.e.clock.advanceBy(100);check(p.e.showCount==0,"late recovery after expiry cannot show");
  }done("default_ttl_not_renewed_by_dependency_events");
  {
   TestEnvironment e=new TestEnvironment("revision-extra-config");e.seedFile("penfix-bridge-config.properties","request_ttl_ms=9000\n");e.identityAvailable();e.setting(Contract.LINK,1);
   try(NativeAdapter a=new NativeAdapter()){e.boot(a);check(a.requestTtlMillis()==9000,"single file policy source applies");
    e.power.setInteractiveForTest(false);e.setting(Contract.DOCK,1);e.clock.runCurrent();long created=time(request(e),"created");
    e.seedFile("penfix-bridge-config.properties","request_ttl_ms=1000\n");a.service.onCreate();e.clock.runCurrent();
    check(a.requestTtlMillis()==9000&&time(request(e),"created")==created,"policy is read once and owner handshake never renews TTL");
    e.clock.advanceBy(8900);check(a.snapshot().pending,"configured long screen wait retains request before deadline");
    e.power.setInteractiveForTest(true);e.broadcast(android.content.Intent.ACTION_SCREEN_ON);e.clock.runCurrent();check(e.showCount==1,"configured late screen event completes same request");
   }
  }done("single_config_source_long_screen_wait");
  System.out.println("SUMMARY REVISION passed="+cases+" checks="+checks+" real_hooks=true exact_100ms_debounce=true");
 }
}
