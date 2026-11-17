package harness.api;
import java.util.Objects;
/** Adapter-normalized observation; never drives the implementation. */
public final class Snapshot {
    public final String phase;public final long epoch,revision;
    public final boolean linked,pending,identityReady,primed;
    public Snapshot(String phase,long epoch,long revision,boolean linked,boolean pending,boolean identityReady,boolean primed) { this.phase=phase;this.epoch=epoch;this.revision=revision;this.linked=linked;this.pending=pending;this.identityReady=identityReady;this.primed=primed; }
    public boolean sameState(Snapshot s) { return Objects.equals(phase,s.phase) && epoch==s.epoch && revision==s.revision && linked==s.linked && pending==s.pending && identityReady==s.identityReady && primed==s.primed; }
    public String toString() { return phase+" epoch="+epoch+" revision="+revision+" linked="+linked+" pending="+pending+" identity="+identityReady+" primed="+primed; }
}
