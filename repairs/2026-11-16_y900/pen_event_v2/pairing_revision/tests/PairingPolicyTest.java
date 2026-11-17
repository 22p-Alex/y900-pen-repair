package penfix.pairing;

/** Tests the actual production policy, including bounded retries and event ordering. */
public final class PairingPolicyTest {
    static final String MAC = "DC:EB:4D:06:AC:79";
    static int checks;
    static void check(boolean value, String why) {
        checks++; if (!value) throw new AssertionError(why);
    }
    static PairingPolicy.Decision event(PairingPolicy p, String dock, boolean on, int bond, long time) {
        return p.update(dock, on, bond, MAC, "", time);
    }
    public static void main(String[] args) {
        PairingPolicy p = new PairingPolicy();
        check(!event(p,"DOCKED",true,12,0).send,"bonded startup no send");
        check(!event(p,"DOCKED",true,10,1).send,"delete bond needs new attach");
        event(p,"UNDOCKED",true,10,2);
        PairingPolicy.Decision first=event(p,"DOCKED",true,10,3);
        check(first.send && first.mac.equals(MAC),"fresh attach with stale setting still sends real NONE");
        check(first.deadline==45003 && first.retryAt==-1,"known address single request, 45 second budget");
        check(!event(p,"DOCKED",true,10,10000).send,"no duplicate on stable dock");
        check(!event(p,"DOCKED",true,11,10001).send,"bonding no retry");
        check(!p.permits(first.generation),"bonding revokes queued worker");
        check(event(p,"DOCKED",true,10,10002).reason==PairingPolicy.Reason.PAIRING_FAILED,"failed bond explicit result");
        check(!event(p,"DOCKED",true,10,10003).send,"failure no new round");
        event(p,"UNDOCKED",true,10,10004);
        check(event(p,"DOCKED",true,10,10005).send,"next physical attach re-arms");
        check(event(p,"DOCKED",true,12,10006).reason==PairingPolicy.Reason.PAIRING_SUCCEEDED,"success recorded");

        p=new PairingPolicy();
        check(!event(p,"DOCKED",false,10,0).send,"off no requests");
        check(event(p,"DOCKED",true,10,500).send,"subsequent ON docked starts unsent round");
        event(p,"DOCKED",false,10,600);
        check(!event(p,"DOCKED",true,10,700).send,"off after send ends round");

        p=new PairingPolicy();first=event(p,"DOCKED",true,10,0);
        event(p,"UNDOCKED",true,10,1);
        check(!p.permits(first.generation),"undock revokes old generation");
        check(event(p,"DOCKED",true,10,2).send,"rapid undock/attach creates new generation");
        check(!event(p,"UNKNOWN",true,10,3).send,"unknown physical cancels");
        check(!event(p,"DOCKED",true,10,4).send,"uncertain physical does not rearm");
        p.close();check(!event(p,"DOCKED",true,10,5).send,"closed no send");

        p=new PairingPolicy();
        check(!event(p,"DOCKED",true,-1,0).send,"unknown binder not NONE");
        check(event(p,"DOCKED",true,10,1).send,"actual bond query recovers before first send");
        check(!event(p,"DOCKED",true,10,45001).send,"deadline stops");
        check(!event(p,"DOCKED",true,10,90000).send,"deadline cannot open new round");

        p=new PairingPolicy();event(p,"DOCKED",true,10,0);
        PairingPolicy.Decision lost=event(p,"DOCKED",true,-1,45000);
        check(lost.reason==PairingPolicy.Reason.ROUND_TIMEOUT && lost.deadline<0 && lost.retryAt<0,
                "unknown bond at expired deadline clears timers instead of spinning");
        check(!event(p,"DOCKED",true,10,45001).send,"bond query recovery after timeout cannot rearm");

        p=new PairingPolicy();int sends=0;
        for(int i=0;i<=45;i++) {
            PairingPolicy.Decision d=p.update("DOCKED",true,10,"",null,i*1000L);
            if(d.send) { sends++;check(d.mac.isEmpty(),"unknown address uses empty mac"); }
        }
        check(sends==5,"unknown exactly five attempts under 45 seconds");
        check(!p.update("DOCKED",true,10,"",null,90000).send,"unknown round finite");
        p=new PairingPolicy();p.update("DOCKED",true,10,"",null,0);
        p.update("DOCKED",true,11,"",null,9000);
        check(!p.update("DOCKED",true,10,"",null,10000).send,"unknown BONDING then NONE cancels retry");
        p=new PairingPolicy();p.update("DOCKED",true,10,"",null,0);
        p.update("UNDOCKED",true,10,"",null,9000);
        check(!p.update("UNDOCKED",true,10,"",null,10000).send,"undock cancels retry");

        for(String value:new String[]{null,"","000000000000","FFFFFFFFFFFF","00:00:00:00:00:00","FF:FF:FF:FF:FF:FF","garbage"})
            check(PairingPolicy.normalize(value).isEmpty(),"reject invalid "+value);
        check(PairingPolicy.normalize("dceb4d06ac79").equals(MAC),"normalize compact coil address");
        check(PairingPolicy.address(MAC,"11:22:33:44:55:66").equals(MAC),"known identity first");
        check(PairingPolicy.address("000000000000",MAC).equals(MAC),"valid coil fallback");
        System.out.println("PairingPolicyTest PASS checks="+checks);
    }
}
