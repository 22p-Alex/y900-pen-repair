package android.bluetooth;

import java.util.HashSet;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

/** Host adapter with explicit state and query instrumentation. */
public final class BluetoothAdapter {
    public static final String ACTION_STATE_CHANGED = "android.bluetooth.adapter.action.STATE_CHANGED";
    public static final String EXTRA_STATE = "android.bluetooth.adapter.extra.STATE";

    public static final int STATE_OFF = 10;
    public static final int STATE_TURNING_ON = 11;
    public static final int STATE_ON = 12;
    public static final int STATE_TURNING_OFF = 13;

    private final Map<String, BluetoothDevice> devices = new ConcurrentHashMap<>();
    private final AtomicInteger enabledQueries = new AtomicInteger();
    private final AtomicInteger remoteDeviceQueries = new AtomicInteger();
    private final AtomicInteger bondedSetQueries = new AtomicInteger();
    private volatile boolean enabled;

    public BluetoothAdapter(boolean enabled) {
        this.enabled = enabled;
    }

    public boolean isEnabled() {
        enabledQueries.incrementAndGet();
        return enabled;
    }

    public BluetoothDevice getRemoteDevice(String address) {
        remoteDeviceQueries.incrementAndGet();
        return devices.computeIfAbsent(address,
                key -> new BluetoothDevice(key, null, BluetoothDevice.BOND_NONE));
    }

    public Set<BluetoothDevice> getBondedDevices() {
        bondedSetQueries.incrementAndGet();
        return new HashSet<>(devices.values());
    }

    public BluetoothDevice addDeviceForTest(String address, String name, int bondState) {
        BluetoothDevice device = devices.computeIfAbsent(address,
                key -> new BluetoothDevice(key, name, bondState));
        device.setBondStateForTest(bondState);
        return device;
    }

    public void setEnabledForTest(boolean value) {
        enabled = value;
    }

    public int enabledQueryCountForTest() {
        return enabledQueries.get();
    }

    public int remoteDeviceQueryCountForTest() {
        return remoteDeviceQueries.get();
    }

    public int bondedSetQueryCountForTest() {
        return bondedSetQueries.get();
    }
}
