package com.oplus.ipemanager.btadsorb.ble;
import android.content.Context;import harness.nativebridge.TestSeams;import de.robv.android.xposed.XposedBridge;
public class k0 {
 public int L=-1;
 public d0 d=new d0(this);public e0 e=new e0(this);public h0 h=new h0(this);public i0 i=new i0(this);public f0 f=new f0(this);
 public void B0(int percent){try{XposedBridge.dispatch(k0.class.getDeclaredMethod("B0",int.class),this,new Object[]{percent},args->{
  if((Integer)args[0]<0)throw new AssertionError("unknown battery must not display");
  TestSeams.shownPercent=(Integer)args[0];x3.c.g(TestSeams.env.context);TestSeams.env.note("SHOW");return null;
 });}catch(Throwable t){throw new IllegalStateException(t);}}
}
