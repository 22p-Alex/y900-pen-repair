package android.app;
import android.content.*;
import android.os.IBinder;
public abstract class Service extends ContextWrapper {
    public Service(Context context) { super(context); }
    public void onCreate() {}
    public void onDestroy() {}
    public abstract IBinder onBind(Intent intent);
}
