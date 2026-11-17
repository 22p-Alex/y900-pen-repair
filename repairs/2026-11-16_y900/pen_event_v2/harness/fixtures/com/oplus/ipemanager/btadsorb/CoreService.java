package com.oplus.ipemanager.btadsorb;
import android.content.*;
import android.app.Service;
import android.os.IBinder;
import de.robv.android.xposed.XposedBridge;
/** Cooperative OFFLINE fixture, not a replacement for the actual native process. */
public class CoreService extends Service {
    public CoreService(Context context) { super(context); }
    @Override public IBinder onBind(Intent intent) { return null; }
    @Override public void onCreate() { try { XposedBridge.dispatch(CoreService.class.getDeclaredMethod("onCreate"),this,new Object[0],args -> null); }catch(Throwable t) { throw new IllegalStateException(t); } }
}
