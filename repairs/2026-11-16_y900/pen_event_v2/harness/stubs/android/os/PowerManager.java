package android.os;
public class PowerManager {
    private boolean interactive=true;
    public boolean isInteractive() { return interactive; }
    public boolean isScreenOn() { return interactive; }
    public void setInteractiveForTest(boolean value) { interactive=value; }
}
