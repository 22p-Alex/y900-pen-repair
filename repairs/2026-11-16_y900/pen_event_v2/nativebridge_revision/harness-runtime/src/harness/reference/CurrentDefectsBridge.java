package harness.reference;
/**
 * REFERENCE-ONLY negative control for the verified CURRENT defects:
 * identity before subscription, omitted bond/name retry signals, skipped request loss,
 * report without structured state, and destructive log recreation. P6 is retained.
 * This is NOT a reconstruction of the real NativeBridge.
 */
public final class CurrentDefectsBridge extends ReferenceBridge {
    public CurrentDefectsBridge() { super(Fault.CURRENT_DEFECTS); }
}
