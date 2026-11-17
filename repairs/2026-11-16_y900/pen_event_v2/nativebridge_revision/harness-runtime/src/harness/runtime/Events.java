package harness.runtime;
import harness.api.Contract;
import android.content.Intent;
import android.bluetooth.*;
public final class Events {
    @FunctionalInterface public interface Event { void inject(TestEnvironment environment) throws Exception; }
    public static Event dock(int value) { return e -> e.setting(Contract.DOCK,value); }
    public static Event link(boolean value) { return e -> e.setting(Contract.LINK,value?1:0); }
    public static Event tx(boolean value) { return e -> e.setting(Contract.TX,value?1:0); }
    public static Event screen(boolean value) { return e -> { e.power.setInteractiveForTest(value);e.context.sendBroadcast(new Intent(value?Intent.ACTION_SCREEN_ON:Intent.ACTION_SCREEN_OFF)); }; }
    public static Event identityReady() { return e -> { e.identityAvailable();e.broadcast(BluetoothDevice.ACTION_NAME_CHANGED); }; }
    public static Event broadcast(String action) { return e -> e.broadcast(action); }
    public static Event advance(long millis) { return e -> e.clock.advanceBy(millis); }
    public static Event callback(Runnable callback,long delay) { return e -> new android.os.Handler().postDelayed(callback,delay); }
    /** Event sequence followed by checkpoint assertions; no sleeps, polling or hidden worker threads. */
    public static final class Sequence {
        private final TestEnvironment environment;
        public Sequence(TestEnvironment environment) { this.environment=environment; }
        public Sequence events(Event... events) throws Exception { for(Event event:events) { event.inject(environment);environment.clock.runCurrent(); }return this; }
        public Sequence expect(java.util.function.Consumer<TestEnvironment> assertion) { assertion.accept(environment);return this; }
    }
}
