package harness.api;
import harness.runtime.TestEnvironment;
/** Real implementation integration points. A new adapter is constructed for each case. */
public interface BridgeAdapter {
    enum AsyncTaskKind { LINK_STATE, RESOURCE_REGISTRATION }
    void boot(TestEnvironment environment) throws Exception;
    Snapshot snapshot();
    /** Capture an ACTUAL production callback with its generation/revision NOW, then deliver it later. */
    Runnable captureLinkCallback(boolean linked);
    /** State ingress and resource registration have different stale-task contracts. */
    default AsyncTaskKind asyncTaskKind() { return AsyncTaskKind.LINK_STATE; }
    /** Registration adapters must capture the actual queued register task WITHOUT mutating link cache. */
    default Runnable captureAsyncTask(boolean linked) { return captureLinkCallback(linked); }
    /** Observation of the actual resource registry; not inferred from link state or show count. */
    default int registeredCallbackCount() { throw new UnsupportedOperationException("not a resource adapter"); }
    long requestTtlMillis();
    default String stateFileName() { return Contract.STATE_FILE; }
    /** A source containing static state must reset it here, or run cases in isolated classloaders. */
    default void close() throws Exception {}
}
