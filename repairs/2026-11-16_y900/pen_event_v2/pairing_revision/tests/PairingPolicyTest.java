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
        check(p.dispatchBlock(first.generation).equals("bonding"),"bonding is the concrete dispatch block");
        check(event(p,"DOCKED",true,10,10002).reason==PairingPolicy.Reason.PAIRING_FAILED,"failed bond explicit result");
        check(p.dispatchBlock(first.generation).equals("round_inactive"),"failed round is no longer dispatchable");
        check(!event(p,"DOCKED",true,10,10003).send,"failure no new round");
        event(p,"UNDOCKED",true,10,10004);
        check(event(p,"DOCKED",true,10,10005).send,"next physical attach re-arms");
        check(event(p,"DOCKED",true,12,10006).reason==PairingPolicy.Reason.PAIRING_SUCCEEDED,"success recorded");

        p=new PairingPolicy();
        check(!event(p,"DOCKED",false,10,0).send,"off no requests");
        check(!event(p,"DOCKED",true,10,500).send,"ON without new attach does not reopen off round");
        event(p,"UNDOCKED",true,10,501);
        check(event(p,"DOCKED",true,10,502).send,"fresh attach after ON starts a round");
        event(p,"DOCKED",false,10,600);
        check(!event(p,"DOCKED",true,10,700).send,"off after send ends round");
        check(!p.awaitingBondResult(),"Bluetooth OFF clears late-result observation qualification");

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

        p=new PairingPolicy();first=event(p,"DOCKED",true,10,0);event(p,"DOCKED",true,11,1);
        PairingPolicy.Decision bondingExpired=event(p,"DOCKED",true,11,45000);
        check(bondingExpired.reason==PairingPolicy.Reason.ROUND_DEADLINE_WHILE_BONDING &&
                        bondingExpired.deadline<0 && bondingExpired.retryAt<0,
                "expired BONDING is not a failure and leaves no timer");
        check(!p.permits(first.generation),"expired BONDING cannot dispatch again");
        check(event(p,"DOCKED",true,12,45001).reason==PairingPolicy.Reason.PAIRING_SUCCEEDED,
                "same attach BONDED after expired BONDING is success");
        event(p,"UNDOCKED",true,10,45002);
        check(event(p,"DOCKED",true,12,45003).reason==PairingPolicy.Reason.ALREADY_BONDED,
                "next attach does not inherit expired BONDING success state");

        p=new PairingPolicy();event(p,"DOCKED",true,10,0);event(p,"DOCKED",true,11,1);
        check(event(p,"DOCKED",true,11,45000).reason==PairingPolicy.Reason.ROUND_DEADLINE_WHILE_BONDING,
                "BONDING deadline reason precedes NONE classification");
        check(event(p,"DOCKED",true,10,45001).reason==PairingPolicy.Reason.PAIRING_FAILED,
                "same attach NONE after expired BONDING keeps failure classification");
        check(event(p,"DOCKED",true,12,45002).reason==PairingPolicy.Reason.ALREADY_BONDED,
                "late BONDED does not rewrite a terminal failed attempt");

        p=new PairingPolicy();event(p,"DOCKED",true,10,0);event(p,"DOCKED",true,11,1);
        PairingPolicy.Decision unknownWhileBonding=event(p,"DOCKED",true,-1,45000);
        check(unknownWhileBonding.reason==PairingPolicy.Reason.ROUND_DEADLINE_WHILE_BONDING &&
                        unknownWhileBonding.deadline<0 && unknownWhileBonding.retryAt<0,
                "BONDING binder loss at deadline clears timers without failure mapping");
        check(event(p,"DOCKED",true,12,45001).reason==PairingPolicy.Reason.PAIRING_SUCCEEDED,
                "BONDED after deadline binder loss is not ALREADY_BONDED");

        p=new PairingPolicy();event(p,"DOCKED",true,10,0);event(p,"DOCKED",true,11,1);
        event(p,"DOCKED",true,11,45000);event(p,"UNDOCKED",true,10,45001);
        check(event(p,"DOCKED",true,12,45002).reason==PairingPolicy.Reason.ALREADY_BONDED,
                "next attach does not inherit pending BONDING result");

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
