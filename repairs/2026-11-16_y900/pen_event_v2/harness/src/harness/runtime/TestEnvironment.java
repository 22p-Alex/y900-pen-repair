package harness.runtime;
import harness.api.*;
import android.bluetooth.*;
import android.content.*;
import android.os.*;
import android.provider.Settings;
import de.robv.android.xposed.XposedBridge;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.*;
public final class TestEnvironment {
    public static final class IdentityRead {
        public final String operation;public final boolean allSettings,receiver;public final int index;
        IdentityRead(String op,boolean settings,boolean receiver,int index) { operation=op;allSettings=settings;this.receiver=receiver;this.index=index; }
    }
    public static final class Transition {
        public final String phase,reason;public final long epoch;public final int index;
        Transition(String phase,String reason,long epoch,int index) { this.phase=phase;this.reason=reason;this.epoch=epoch;this.index=index; }
    }
    public static final class StateWrite {
        public final File file;public final String contents;public final int index;
        StateWrite(File file,byte[] contents,int index) { this.file=file;this.contents=new String(contents,StandardCharsets.UTF_8);this.index=index; }
    }
    public final VirtualClock clock=new VirtualClock();
    public final ContentResolver resolver=new ContentResolver();
    public final PowerManager power=new PowerManager();
    public final BluetoothAdapter adapter=new BluetoothAdapter();
    public final BluetoothDevice pen=new BluetoothDevice(Contract.ADDRESS);
    public final Context context;
    public final String bootId="offline-boot-id-0001";
    public final long processStarttime=123456;
    public final List<String> trace=new ArrayList<>();
    public final List<IdentityRead> identityReads=new ArrayList<>();
    public final List<Transition> transitions=new ArrayList<>();
    public final List<StateWrite> stateWrites=new ArrayList<>();
    public int showCount;
    private BridgeAdapter bridge;
    public TestEnvironment(String name) throws IOException {
        Path root=Paths.get(System.getProperty("harness.root")).toRealPath();
        Path dir=root.resolve(".build/runtime/"+name.replaceAll("[^a-zA-Z0-9_.-]","_"));
        if(!dir.normalize().startsWith(root))throw new AssertionError("outside harness");Files.createDirectories(dir);
        HostRuntime.reset(clock);Looper.resetForTest();XposedBridge.resetForTest();BluetoothAdapter.setDefaultForTest(adapter);
        context=new Context(dir.toFile(),resolver);context.setSystemServiceForTest(Context.POWER_SERVICE,power);context.setSystemServiceForTest(Context.BLUETOOTH_SERVICE,new BluetoothManager(adapter));adapter.addDeviceForTest(pen);
        HostRuntime.audit=this::note;HostRuntime.fileWritten=this::recordStateWrite;
        Settings.Global.putInt(resolver,Contract.DOCK,0);Settings.Global.putInt(resolver,Contract.LINK,0);Settings.Global.putInt(resolver,Contract.TX,1);
    }
    public void note(String event) {
        int index=trace.size();trace.add(clock.now()+" "+event);
        if(event.startsWith("IDENTITY ")) { boolean all=true;for(String key:Contract.SETTINGS)all &= resolver.subscribedForTest(Settings.Global.getUriFor(key));identityReads.add(new IdentityRead(event,all,context.receiverCountForTest()>0,index)); }
        if(event.equals("SHOW"))showCount++;
    }
    /** Observation seam: called AFTER actual phase mutation and BEFORE its actual state write. */
    public void observeTransition(String phase,String reason,long epoch) { note("PHASE "+phase+" reason="+reason+" epoch="+epoch);transitions.add(new Transition(phase,reason,epoch,trace.size()-1)); }
    /** Observation seam for real writers that bypass Context.openFileOutput. Pass actual bytes on disk. */
    public void recordStateWrite(File file,byte[] bytes) { note("FILE_WRITE "+file.getName());stateWrites.add(new StateWrite(file,bytes,trace.size()-1)); }
    public void boot(BridgeAdapter bridge) throws Exception { this.bridge=bridge;bridge.boot(this);clock.runCurrent(); }
    public BridgeAdapter bridge() { return bridge; }
    public Snapshot snapshot() { return bridge.snapshot(); }
    public void identityAvailable() { pen.failForTest(null);adapter.failRemoteForTest(false);pen.setIdentityForTest(Contract.NAME,BluetoothDevice.BOND_BONDED); }
    public void broadcast(String action) { context.sendBroadcast(new Intent(action).putExtra(BluetoothDevice.EXTRA_DEVICE,pen).putExtra(BluetoothDevice.EXTRA_BOND_STATE,BluetoothDevice.BOND_BONDED).putExtra(BluetoothAdapter.EXTRA_STATE,adapter.getState())); }
    public void setting(String key,int value) { Settings.Global.putInt(resolver,key,value); }
    public void seedFile(String name,String contents) throws IOException { Files.write(context.getFileStreamPath(name).toPath(),contents.getBytes(StandardCharsets.UTF_8)); }
    public String readFile(String name) throws IOException { return new String(Files.readAllBytes(context.getFileStreamPath(name).toPath()),StandardCharsets.UTF_8); }
    public void saveTrace(String suite,String name) throws IOException { Path p=Paths.get(System.getProperty("harness.root"),"evidence/traces",suite+"--"+name+".txt");Files.createDirectories(p.getParent());Files.write(p,trace,StandardCharsets.UTF_8); }
}
