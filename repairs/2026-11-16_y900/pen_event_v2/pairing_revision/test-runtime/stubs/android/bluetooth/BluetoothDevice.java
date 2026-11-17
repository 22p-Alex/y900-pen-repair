package android.bluetooth;

import java.util.concurrent.atomic.AtomicInteger;

/** Host BluetoothDevice with an independently mutable queried bond state. */
public final class BluetoothDevice {
    public static final String ACTION_BOND_STATE_CHANGED =
            "android.bluetooth.device.action.BOND_STATE_CHANGED";
    public static final String ACTION_PAIRING_REQUEST =
            "android.bluetooth.device.action.PAIRING_REQUEST";
    public static final String ACTION_ACL_CONNECTED =
            "android.bluetooth.device.action.ACL_CONNECTED";
    public static final String EXTRA_DEVICE = "android.bluetooth.device.extra.DEVICE";
    public static final String EXTRA_BOND_STATE = "android.bluetooth.device.extra.BOND_STATE";
    public static final String EXTRA_PREVIOUS_BOND_STATE =
            "android.bluetooth.device.extra.PREVIOUS_BOND_STATE";
    public static final String EXTRA_REASON = "android.bluetooth.device.extra.REASON";

    public static final int BOND_NONE = 10;
    public static final int BOND_BONDING = 11;
    public static final int BOND_BONDED = 12;

    private final String address;
    private final String name;
    private final AtomicInteger bondStateQueries = new AtomicInteger();
    private volatile int bondState;

    public BluetoothDevice(String address, String name, int bondState) {
        this.address = address;
        this.name = name;
        this.bondState = bondState;
    }

    public String getAddress() {
        return address;
    }

    public String getName() {
        return name;
    }

    public int getBondState() {
        bondStateQueries.incrementAndGet();
        return bondState;
    }

    public void setBondStateForTest(int state) {
        bondState = state;
    }

    public int peekBondStateForTest() {
        return bondState;
    }

    public int bondStateQueryCountForTest() {
        return bondStateQueries.get();
    }
}
