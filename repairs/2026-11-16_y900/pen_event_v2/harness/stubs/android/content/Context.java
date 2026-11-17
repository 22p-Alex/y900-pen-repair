package android.content;
import android.os.*;
import harness.runtime.HostRuntime;
import java.io.*;
import java.nio.file.Files;
import java.util.*;
public class Context {
    public static final String POWER_SERVICE="power",BLUETOOTH_SERVICE="bluetooth";
    public static final int MODE_PRIVATE=0,MODE_APPEND=32768,RECEIVER_EXPORTED=2,RECEIVER_NOT_EXPORTED=4;
    private static final class Subscription {
        final BroadcastReceiver receiver;final IntentFilter filter;final Handler handler;
        Subscription(BroadcastReceiver r,IntentFilter f,Handler h) { receiver=r;filter=f;handler=h; }
    }
    private final File filesDir;private final ContentResolver resolver;
    private final List<Subscription> receivers=new ArrayList<>();
    private final Map<String,Object> services=new HashMap<>();
    public Context(File filesDir,ContentResolver resolver) { this.filesDir=filesDir;this.resolver=resolver; }
    public Context getApplicationContext() { return this; }
    public ContentResolver getContentResolver() { return resolver; }
    public Object getSystemService(String name) { return services.get(name); }
    public <T> T getSystemService(Class<T> type) { return services.values().stream().filter(type::isInstance).map(type::cast).findFirst().orElse(null); }
    public void setSystemServiceForTest(String name,Object service) { services.put(name,service); }
    public File getFilesDir() { return filesDir; }
    public File getCacheDir() { return filesDir; }
    public File getFileStreamPath(String name) {
        if(name.contains("/") || name.contains("\\") || name.equals(".."))throw new IllegalArgumentException("simple in-process filename required");
        return new File(filesDir,name);
    }
    public FileOutputStream openFileOutput(String name,int mode) throws IOException {
        File file=getFileStreamPath(name);Files.createDirectories(filesDir.toPath());
        return new FileOutputStream(file,(mode&MODE_APPEND)!=0) {
            private boolean closed;
            public void close() throws IOException { if(closed)return;super.close();closed=true;HostRuntime.fileWritten.accept(file,Files.readAllBytes(file.toPath())); }
        };
    }
    public FileInputStream openFileInput(String name) throws IOException { return new FileInputStream(getFileStreamPath(name)); }
    public boolean deleteFile(String name) { HostRuntime.note("DELETE "+name);return getFileStreamPath(name).delete(); }
    public String getPackageName() { return "com.oplus.ipemanager"; }
    public ClassLoader getClassLoader() { return getClass().getClassLoader(); }
    public Intent registerReceiver(BroadcastReceiver r,IntentFilter f) { return registerReceiver(r,f,null,null); }
    public Intent registerReceiver(BroadcastReceiver r,IntentFilter f,int flags) { return registerReceiver(r,f,null,null); }
    public Intent registerReceiver(BroadcastReceiver r,IntentFilter f,String permission,Handler scheduler) { receivers.add(new Subscription(r,f,scheduler));HostRuntime.note("RECEIVER "+f.actionsForTest());return null; }
    public Intent registerReceiver(BroadcastReceiver r,IntentFilter f,String permission,Handler scheduler,int flags) { return registerReceiver(r,f,permission,scheduler); }
    public void unregisterReceiver(BroadcastReceiver r) { receivers.removeIf(s -> s.receiver==r); }
    public void sendBroadcast(Intent intent) { HostRuntime.note("BROADCAST "+intent.getAction());for(Subscription s:new ArrayList<>(receivers))if(s.filter.hasAction(intent.getAction())) { Runnable call=() -> s.receiver.onReceive(this,intent);if(s.handler==null)call.run();else s.handler.post(call); } }
    public int receiverCountForTest() { return receivers.size(); }
    public boolean receivesForTest(String action) { return receivers.stream().anyMatch(s -> s.filter.hasAction(action)); }
}
