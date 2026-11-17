package harness.api;
/** Verified task constants. TTL below belongs ONLY to the reference model. */
public final class Contract {
    public static final String ADDRESS="DC:EB:4D:06:AC:79",NAME="Lenovo Tab Pen Pro 2";
    public static final String LINK="lenovo_pen_link_connected",TX="lenovo_pen_tx_enabled",DOCK="lenovo_pen_physical_docked";
    public static final String TAG="PenNativeState",ENABLE_FILE="penfix-native-state.enable",LOG_FILE="penfix-native-state.txt",PID_FILE="penfix-native-state.pid";
    public static final String STATE_FILE="penfix-bridge-state.json";
    public static final String PROBE="local.penfix.nativeui.PROBE",SHOW="local.penfix.nativeui.SHOW";
    public static final String[] SETTINGS={LINK,TX,DOCK};
    public static final long REFERENCE_REQUEST_TTL_MS=5000;
    private Contract() {}
}
