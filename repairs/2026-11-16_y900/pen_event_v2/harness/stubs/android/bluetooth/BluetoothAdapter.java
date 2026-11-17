package android.bluetooth;
import harness.runtime.HostRuntime;
import java.util.*;
public class BluetoothAdapter {
    public static final String ACTION_STATE_CHANGED="android.bluetooth.adapter.action.STATE_CHANGED",EXTRA_STATE="android.bluetooth.adapter.extra.STATE",EXTRA_PREVIOUS_STATE="android.bluetooth.adapter.extra.PREVIOUS_STATE";
    public static final int STATE_OFF=10,STATE_TURNING_ON=11,STATE_ON=12,STATE_TURNING_OFF=13;
    private static BluetoothAdapter defaultAdapter;
    private final Map<String,BluetoothDevice> devices=new HashMap<>();private int state=STATE_ON;private boolean failRemote;
    public static BluetoothAdapter getDefaultAdapter() { return defaultAdapter; }
    public static void setDefaultForTest(BluetoothAdapter adapter) { defaultAdapter=adapter; }
    public BluetoothDevice getRemoteDevice(String address) { HostRuntime.note("IDENTITY getRemoteDevice");if(failRemote)throw new IllegalStateException("remote device unavailable");return devices.computeIfAbsent(address,BluetoothDevice::new); }
    public void addDeviceForTest(BluetoothDevice device) { devices.put(device.getAddress(),device); }
    public void failRemoteForTest(boolean value) { failRemote=value; }
    public boolean isEnabled() { return state==STATE_ON; }
    public int getState() { return state; }
    public void setStateForTest(int state) { this.state=state; }
    public Set<BluetoothDevice> getBondedDevices() { Set<BluetoothDevice> result=new HashSet<>();for(BluetoothDevice d:devices.values())if(d.getBondState()==BluetoothDevice.BOND_BONDED)result.add(d);return result; }
}
