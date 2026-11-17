package android.content;
import android.os.Handler;
import java.io.*;
/** Delegate service operations to the same process context, including registration audits. */
public class ContextWrapper extends Context {
    private Context base;
    public ContextWrapper(Context base) { super(base.getFilesDir(),base.getContentResolver());this.base=base; }
    public Context getBaseContext() { return base; }
    protected void attachBaseContext(Context base) { this.base=base; }
    @Override public Context getApplicationContext() { return base.getApplicationContext(); }
    @Override public ContentResolver getContentResolver() { return base.getContentResolver(); }
    @Override public Object getSystemService(String name) { return base.getSystemService(name); }
    @Override public <T> T getSystemService(Class<T> type) { return base.getSystemService(type); }
    @Override public File getFilesDir() { return base.getFilesDir(); }
    @Override public File getCacheDir() { return base.getCacheDir(); }
    @Override public File getFileStreamPath(String name) { return base.getFileStreamPath(name); }
    @Override public FileOutputStream openFileOutput(String name,int mode) throws IOException { return base.openFileOutput(name,mode); }
    @Override public FileInputStream openFileInput(String name) throws IOException { return base.openFileInput(name); }
    @Override public boolean deleteFile(String name) { return base.deleteFile(name); }
    @Override public String getPackageName() { return base.getPackageName(); }
    @Override public ClassLoader getClassLoader() { return base.getClassLoader(); }
    @Override public Intent registerReceiver(BroadcastReceiver r,IntentFilter f) { return base.registerReceiver(r,f); }
    @Override public Intent registerReceiver(BroadcastReceiver r,IntentFilter f,int flags) { return base.registerReceiver(r,f,flags); }
    @Override public Intent registerReceiver(BroadcastReceiver r,IntentFilter f,String permission,Handler scheduler) { return base.registerReceiver(r,f,permission,scheduler); }
    @Override public Intent registerReceiver(BroadcastReceiver r,IntentFilter f,String permission,Handler scheduler,int flags) { return base.registerReceiver(r,f,permission,scheduler,flags); }
    @Override public void unregisterReceiver(BroadcastReceiver r) { base.unregisterReceiver(r); }
    @Override public void sendBroadcast(Intent intent) { base.sendBroadcast(intent); }
    @Override public int receiverCountForTest() { return base.receiverCountForTest(); }
    @Override public boolean receivesForTest(String action) { return base.receivesForTest(action); }
}
