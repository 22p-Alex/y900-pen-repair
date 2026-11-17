package harness.nativebridge;import harness.api.Snapshot;
public final class BeforeAdapter extends NativeAdapter {
 protected String className(){return "local.penfix.compat.NativeBridge";}
 public long requestTtlMillis(){return 5000;} // Legacy has no TTL: prospective V2 deadline used to expose absent latch.
 public Snapshot snapshot(){return new Snapshot((Boolean)field("verified")?"READY":"WAIT_IDENTITY",0,number("revision"),number("state")==2,false,(Boolean)field("verified"),(Boolean)field("primed"));}
}
