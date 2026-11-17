package harness.fixtures;
import harness.runtime.HostRuntime;
/** Adapt this spy to the actual native UI entry point once source supplies its signature. */
public final class NativeCard { public static void show(String address) { HostRuntime.note("SHOW");HostRuntime.note("SHOW_ADDRESS "+address); } }
