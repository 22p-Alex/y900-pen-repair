package harness.runtime;

import java.io.File;
import java.util.*;
import java.util.function.*;

/** The test owns this process-wide runtime; each case resets all statics. */
public final class HostRuntime {
    public static VirtualClock clock=new VirtualClock();
    public static Consumer<String> audit=event -> {};
    public static BiConsumer<File,byte[]> fileWritten=(file,bytes) -> {};
    public static int pid=4242;
    public static final List<String> logs=new ArrayList<>();
    public static void reset(VirtualClock value) {
        clock=value; audit=event -> {}; fileWritten=(file,bytes) -> {}; logs.clear(); pid=4242;
    }
    public static void note(String event) { audit.accept(event); }
    private HostRuntime() {}
}
