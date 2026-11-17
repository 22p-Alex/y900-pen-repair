package harness.example;

import harness.api.*;
import harness.runtime.*;
import java.io.*;
import java.lang.reflect.*;
import java.nio.file.*;

/**
 * Source-arrival adapter TEMPLATE. Compile it only with --sources.
 * Every TODO must map to ACTUAL production state/callback/write/UI paths.
 * Never replace a production callback with a reference callback or manufacture JSON.
 */
public final class RealNativeBridgeAdapter implements BridgeAdapter {
    private TestEnvironment env;
    private IsolatedProductionLoader loader;
    private Class<?> nativeBridge;
    @Override public void boot(TestEnvironment environment) throws Exception {
        env=environment;
        if(loader==null) {
            loader=new IsolatedProductionLoader("local.penfix.compat.");
            nativeBridge=Class.forName("local.penfix.compat.NativeBridge",true,loader);
            installObservationSeams();
        }
        // Known task signature. Direct invocation tests the after-onCreate boot body.
        // If hook installation is separate, adapt this to that REAL entry method and drive CoreService.onCreate.
        Method boot=nativeBridge.getDeclaredMethod("boot",android.content.Context.class);
        boot.setAccessible(true);
        try { boot.invoke(null,env.context); }catch(InvocationTargetException e) {
            Throwable cause=e.getCause();if(cause instanceof Exception)throw (Exception)cause;if(cause instanceof Error)throw (Error)cause;throw e;
        }
    }
    private void installObservationSeams() {
        throw todo("observe actual phase transitions, actual writer, and actual successful native show entry");
    }
    @Override public Snapshot snapshot() {
        throw todo("read actual phase/epoch/revision/link/pending/identityReady/primed fields; normalize ONLY observations");
    }
    @Override public Runnable captureLinkCallback(boolean linked) {
        throw todo("capture an actual registered/scheduled callback NOW with its original epoch/revision; return delayed delivery closure");
    }
    @Override public long requestTtlMillis() {
        throw todo("return actual production expiry duration; 5000ms is reference-only");
    }
    @Override public String stateFileName() { return Contract.STATE_FILE; } // adapt if production chooses another NEW filename
    private static UnsupportedOperationException todo(String point) { return new UnsupportedOperationException("Real adapter mapping required: "+point); }
    // Useful read-only observation helpers; hook/source-copy seams must call these at the actual operations.
    private Object readStatic(String name) { return de.robv.android.xposed.XposedHelpers.getStaticObjectField(nativeBridge,name); }
    public void observedActualPhase(String phase,String reason,long epoch) { env.observeTransition(phase,reason,epoch); }
    public void observedActualStructuredWrite(Path file) throws IOException {
        if(!file.toAbsolutePath().normalize().startsWith(env.context.getFilesDir().toPath().toAbsolutePath().normalize()))throw new AssertionError("state must stay in fixture process directory");
        env.recordStateWrite(file.toFile(),Files.readAllBytes(file));
    }
    public void observedSuccessfulNativeShow() { env.note("SHOW"); }
    @Override public void close() throws IOException { if(loader!=null)loader.close(); }
}
