package harness.nativebridge;import android.os.*;
public class Panel implements IInterface {
 private final IBinder binder=new Binder();public IBinder asBinder(){return binder;}
 public void onConnectState(int s){}public void onBatteryLevel(int s){}public void onChargingState(boolean c){}
}
