package com.oplus.ipemanager.btadsorb.ble;
import android.os.IInterface;import de.robv.android.xposed.XposedBridge;
public class e0 {
 public final k0 owner;
 public e0(k0 owner){this.owner=owner;}
 private Object dispatch(String n,Class<?>[] types,Object...args){try{return XposedBridge.dispatch(e0.class.getDeclaredMethod(n,types),this,args,a->n.equals("getChargingState")?false:0);}catch(Throwable e){throw new IllegalStateException(e);}}
 public int getBatteryLevel(){return (Integer)dispatch("getBatteryLevel",new Class<?>[0]);}
 public int getConnectState(){return (Integer)dispatch("getConnectState",new Class<?>[0]);}
 public boolean getChargingState(){return (Boolean)dispatch("getChargingState",new Class<?>[0]);}
 public int getPencilConnectState(String mac){return (Integer)dispatch("getPencilConnectState",new Class<?>[]{String.class},mac);}
 public void registerPencilPanelCallback(IInterface cb){dispatch("registerPencilPanelCallback",new Class<?>[]{IInterface.class},cb);}
 public void setIUIPageCbBinder(IInterface cb){dispatch("setIUIPageCbBinder",new Class<?>[]{IInterface.class},cb);}
 public void setISdkAidlCallback(IInterface cb){dispatch("setISdkAidlCallback",new Class<?>[]{IInterface.class},cb);}
 public void unregisterPencilPanelCallback(IInterface cb){dispatch("unregisterPencilPanelCallback",new Class<?>[]{IInterface.class},cb);}
 public void unsetISdkAidlCallback(IInterface cb){dispatch("unsetISdkAidlCallback",new Class<?>[]{IInterface.class},cb);}
 public void clearIUIPageCbBinder(IInterface cb){dispatch("clearIUIPageCbBinder",new Class<?>[]{IInterface.class},cb);}
}
