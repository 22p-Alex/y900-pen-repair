package android.bluetooth;
import android.content.Context;
import harness.runtime.HostRuntime;
public class BluetoothDevice {
    public static final String ACTION_ACL_CONNECTED="android.bluetooth.device.action.ACL_CONNECTED",ACTION_ACL_DISCONNECTED="android.bluetooth.device.action.ACL_DISCONNECTED",ACTION_BOND_STATE_CHANGED="android.bluetooth.device.action.BOND_STATE_CHANGED",ACTION_NAME_CHANGED="android.bluetooth.device.action.NAME_CHANGED",ACTION_BATTERY_LEVEL_CHANGED="android.bluetooth.device.action.BATTERY_LEVEL_CHANGED";
    public static final String EXTRA_DEVICE="android.bluetooth.device.extra.DEVICE",EXTRA_BOND_STATE="android.bluetooth.device.extra.BOND_STATE",EXTRA_PREVIOUS_BOND_STATE="android.bluetooth.device.extra.PREVIOUS_BOND_STATE",EXTRA_BATTERY_LEVEL="android.bluetooth.device.extra.BATTERY_LEVEL";
    public static final int BOND_NONE=10,BOND_BONDING=11,BOND_BONDED=12;
    private final String address;private String name;private int bond=BOND_NONE;private String failure;
    public BluetoothDevice(String address) { this.address=address; }
    public String getAddress() { return address; }
    public String getName() { HostRuntime.note("IDENTITY getName");if("name".equals(failure))throw new IllegalStateException("name unavailable");return name; }
    public String getAlias() { return getName(); }
    public int getBondState() { HostRuntime.note("IDENTITY getBondState");if("bond".equals(failure))throw new IllegalStateException("bond unavailable");return bond; }
    public void setIdentityForTest(String name,int bond) { this.name=name;this.bond=bond; }
    public void failForTest(String operation) { failure=operation; }
    public BluetoothGatt connectGatt(Context c,boolean autoConnect,BluetoothGattCallback callback) { HostRuntime.note("GATT_CLIENT_ATTEMPT");throw new AssertionError("no extra GATT client allowed"); }
    public BluetoothGatt connectGatt(Context c,boolean autoConnect,BluetoothGattCallback callback,int transport) { return connectGatt(c,autoConnect,callback); }
    public String toString() { return address; }
    public boolean equals(Object o) { return o instanceof BluetoothDevice && address.equals(((BluetoothDevice)o).address); }
    public int hashCode() { return address.hashCode(); }
}
