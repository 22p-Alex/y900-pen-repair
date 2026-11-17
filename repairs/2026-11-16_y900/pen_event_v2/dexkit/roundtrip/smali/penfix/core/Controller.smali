.class public final Lpenfix/core/Controller;
.super Ljava/lang/Object;
.source "Controller.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/Controller$Dock;,
        Lpenfix/core/Controller$Phase;,
        Lpenfix/core/Controller$Action;
    }
.end annotation


# static fields
.field public static final GRACE_MS:J = 0x4b0L

.field public static final NATIVE_INPUT_WINDOW_MS:J = 0xbb8L

.field public static final RESTED_PICKUP_GRACE_MS:J = 0xfaL

.field public static final RETRY_COOLDOWN_MS:J = 0x7530L

.field public static final SLEEP_RISK_MS:J = 0xea60L

.field public static final VERIFY_MS:J = 0x3a98L


# instance fields
.field public active:Z

.field private actualHid:I

.field public allowed:Z

.field public awake:Z

.field public deadline:J

.field public dock:Lpenfix/core/Controller$Dock;

.field public dockedSince:J

.field private factoryNative:Z

.field private factoryNativeCompleted:Z

.field public generation:J

.field private lastAction:J

.field private lastInput:J

.field private lastWakeAction:J

.field public linked:Z

.field private nativeCandidate:Z

.field private final nativeWakeEnabled:Z

.field public phase:Lpenfix/core/Controller$Phase;

.field private servicePaused:Z

.field private sessionStart:J

.field private sleepRisk:Z

.field private trialArmed:Z

.field private used:Z

.field private wakeUsed:Z


# direct methods
.method public constructor <init>(Z)V
    .registers 3

    .line 31
    const/4 v0, 0x0

    invoke-direct {p0, p1, v0}, Lpenfix/core/Controller;-><init>(ZZ)V

    return-void
.end method

.method public constructor <init>(ZZ)V
    .registers 6

    .line 32
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 8
    sget-object v0, Lpenfix/core/Controller$Dock;->UNKNOWN:Lpenfix/core/Controller$Dock;

    iput-object v0, p0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    .line 9
    sget-object v0, Lpenfix/core/Controller$Phase;->IDLE:Lpenfix/core/Controller$Phase;

    iput-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    .line 10
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/Controller;->dockedSince:J

    iput-wide v0, p0, Lpenfix/core/Controller;->deadline:J

    .line 17
    const/4 v2, -0x1

    iput v2, p0, Lpenfix/core/Controller;->actualHid:I

    .line 18
    iput-wide v0, p0, Lpenfix/core/Controller;->lastWakeAction:J

    .line 19
    iput-wide v0, p0, Lpenfix/core/Controller;->lastInput:J

    iput-wide v0, p0, Lpenfix/core/Controller;->sessionStart:J

    iput-wide v0, p0, Lpenfix/core/Controller;->lastAction:J

    .line 33
    iput-boolean p1, p0, Lpenfix/core/Controller;->active:Z

    iput-boolean p2, p0, Lpenfix/core/Controller;->nativeWakeEnabled:Z

    .line 34
    return-void
.end method

.method private pickupGrace()J
    .registers 3

    .line 25
    iget-boolean v0, p0, Lpenfix/core/Controller;->nativeCandidate:Z

    if-eqz v0, :cond_b

    iget-boolean v0, p0, Lpenfix/core/Controller;->wakeUsed:Z

    if-nez v0, :cond_b

    const-wide/16 v0, 0x0

    return-wide v0

    .line 28
    :cond_b
    iget-boolean v0, p0, Lpenfix/core/Controller;->sleepRisk:Z

    if-eqz v0, :cond_16

    iget-boolean v0, p0, Lpenfix/core/Controller;->linked:Z

    if-eqz v0, :cond_16

    const-wide/16 v0, 0xfa

    goto :goto_18

    :cond_16
    const-wide/16 v0, 0x4b0

    :goto_18
    return-wide v0
.end method


# virtual methods
.method public actualHid(I)V
    .registers 2

    .line 45
    iput p1, p0, Lpenfix/core/Controller;->actualHid:I

    return-void
.end method

.method public armTrial()V
    .registers 2

    .line 35
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/core/Controller;->trialArmed:Z

    return-void
.end method

.method public completed(JJ)V
    .registers 7

    .line 177
    iget-wide v0, p0, Lpenfix/core/Controller;->generation:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_3c

    iget-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object p2, Lpenfix/core/Controller$Phase;->CONNECTING:Lpenfix/core/Controller$Phase;

    if-eq p1, p2, :cond_d

    goto :goto_3c

    .line 178
    :cond_d
    iget-wide p1, p0, Lpenfix/core/Controller;->lastInput:J

    iget-wide v0, p0, Lpenfix/core/Controller;->sessionStart:J

    cmp-long p1, p1, v0

    if-ltz p1, :cond_20

    iget-wide p1, p0, Lpenfix/core/Controller;->lastInput:J

    const-wide/16 v0, 0x0

    cmp-long p1, p1, v0

    if-ltz p1, :cond_20

    sget-object p1, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    goto :goto_22

    :cond_20
    sget-object p1, Lpenfix/core/Controller$Phase;->WAIT_INPUT:Lpenfix/core/Controller$Phase;

    :goto_22
    iput-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    .line 179
    iget-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object p2, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    if-ne p1, p2, :cond_2d

    const-wide/16 p1, -0x1

    goto :goto_30

    :cond_2d
    const-wide/16 p1, 0x3a98

    add-long/2addr p1, p3

    :goto_30
    iput-wide p1, p0, Lpenfix/core/Controller;->deadline:J

    .line 180
    iget-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object p2, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    if-ne p1, p2, :cond_3b

    const/4 p1, 0x0

    iput-boolean p1, p0, Lpenfix/core/Controller;->sleepRisk:Z

    .line 181
    :cond_3b
    return-void

    .line 177
    :cond_3c
    :goto_3c
    return-void
.end method

.method public factoryNative()Z
    .registers 2

    .line 46
    iget-boolean v0, p0, Lpenfix/core/Controller;->factoryNative:Z

    return v0
.end method

.method public factoryPickup(J)Z
    .registers 7

    .line 38
    iget-boolean v0, p0, Lpenfix/core/Controller;->active:Z

    if-eqz v0, :cond_5a

    iget-boolean v0, p0, Lpenfix/core/Controller;->nativeWakeEnabled:Z

    if-eqz v0, :cond_5a

    iget-boolean v0, p0, Lpenfix/core/Controller;->allowed:Z

    if-eqz v0, :cond_5a

    iget-boolean v0, p0, Lpenfix/core/Controller;->linked:Z

    if-eqz v0, :cond_5a

    iget v0, p0, Lpenfix/core/Controller;->actualHid:I

    const/4 v1, 0x2

    if-ne v0, v1, :cond_5a

    iget-object v0, p0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v1, :cond_5a

    iget-wide v0, p0, Lpenfix/core/Controller;->sessionStart:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-ltz v0, :cond_5a

    iget-wide v0, p0, Lpenfix/core/Controller;->sessionStart:J

    cmp-long v0, p1, v0

    if-ltz v0, :cond_5a

    iget-wide v0, p0, Lpenfix/core/Controller;->sessionStart:J

    sub-long v0, p1, v0

    const-wide/16 v2, 0x7d0

    cmp-long v0, v0, v2

    if-gtz v0, :cond_5a

    iget-boolean v0, p0, Lpenfix/core/Controller;->used:Z

    if-nez v0, :cond_5a

    iget-boolean v0, p0, Lpenfix/core/Controller;->factoryNative:Z

    if-nez v0, :cond_5a

    iget-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    if-eq v0, v1, :cond_48

    iget-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    if-eq v0, v1, :cond_48

    goto :goto_5a

    .line 41
    :cond_48
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/core/Controller;->factoryNative:Z

    .line 42
    iget-object v1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v2, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    if-eq v1, v2, :cond_59

    iput-boolean v0, p0, Lpenfix/core/Controller;->nativeCandidate:Z

    sget-object v1, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    iput-object v1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    iput-wide p1, p0, Lpenfix/core/Controller;->deadline:J

    .line 43
    :cond_59
    return v0

    .line 40
    :cond_5a
    :goto_5a
    const/4 p1, 0x0

    return p1
.end method

.method public input(J)V
    .registers 7

    .line 124
    iget-object v0, p0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v1, :cond_32

    iget-boolean v0, p0, Lpenfix/core/Controller;->awake:Z

    if-eqz v0, :cond_32

    iget-boolean v0, p0, Lpenfix/core/Controller;->allowed:Z

    if-nez v0, :cond_f

    goto :goto_32

    .line 125
    :cond_f
    iget-wide v0, p0, Lpenfix/core/Controller;->sessionStart:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-ltz v0, :cond_1e

    iget-wide v0, p0, Lpenfix/core/Controller;->sessionStart:J

    cmp-long v0, p1, v0

    if-gez v0, :cond_1e

    return-void

    .line 126
    :cond_1e
    iput-wide p1, p0, Lpenfix/core/Controller;->lastInput:J

    .line 127
    iget-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object p2, Lpenfix/core/Controller$Phase;->CONNECTING:Lpenfix/core/Controller$Phase;

    if-eq p1, p2, :cond_31

    sget-object p1, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    iput-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    const-wide/16 p1, -0x1

    iput-wide p1, p0, Lpenfix/core/Controller;->deadline:J

    const/4 p1, 0x0

    iput-boolean p1, p0, Lpenfix/core/Controller;->sleepRisk:Z

    .line 128
    :cond_31
    return-void

    .line 124
    :cond_32
    :goto_32
    return-void
.end method

.method public nativeWakeResult(JJZ)V
    .registers 8

    .line 169
    iget-wide v0, p0, Lpenfix/core/Controller;->generation:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_1d

    iget-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object p2, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    if-eq p1, p2, :cond_d

    goto :goto_1d

    .line 170
    :cond_d
    iput-boolean p5, p0, Lpenfix/core/Controller;->factoryNativeCompleted:Z

    .line 171
    iget-boolean p1, p0, Lpenfix/core/Controller;->factoryNative:Z

    if-eqz p1, :cond_18

    if-eqz p5, :cond_18

    const/4 p1, 0x0

    iput-boolean p1, p0, Lpenfix/core/Controller;->sleepRisk:Z

    .line 173
    :cond_18
    if-nez p5, :cond_1c

    iput-wide p3, p0, Lpenfix/core/Controller;->deadline:J

    .line 174
    :cond_1c
    return-void

    .line 169
    :cond_1d
    :goto_1d
    return-void
.end method

.method public sample(JLpenfix/core/Controller$Dock;ZZZ)V
    .registers 27

    .line 58
    move-object/from16 v0, p0

    move-wide/from16 v1, p1

    move-object/from16 v3, p3

    move/from16 v4, p4

    move/from16 v5, p5

    move/from16 v6, p6

    iget-wide v7, v0, Lpenfix/core/Controller;->dockedSince:J

    const-wide/16 v9, 0x0

    cmp-long v7, v7, v9

    const/4 v8, 0x1

    if-ltz v7, :cond_22

    iget-wide v11, v0, Lpenfix/core/Controller;->dockedSince:J

    sub-long v11, v1, v11

    const-wide/32 v13, 0xea60

    cmp-long v7, v11, v13

    if-ltz v7, :cond_22

    iput-boolean v8, v0, Lpenfix/core/Controller;->sleepRisk:Z

    .line 59
    :cond_22
    iget-object v7, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    const/4 v11, 0x0

    if-eq v3, v7, :cond_29

    move v7, v8

    goto :goto_2a

    :cond_29
    move v7, v11

    .line 60
    :goto_2a
    if-eqz v4, :cond_32

    iget-boolean v12, v0, Lpenfix/core/Controller;->awake:Z

    if-nez v12, :cond_32

    move v12, v8

    goto :goto_33

    :cond_32
    move v12, v11

    .line 61
    :goto_33
    iget-boolean v13, v0, Lpenfix/core/Controller;->linked:Z

    if-eqz v13, :cond_3b

    if-nez v5, :cond_3b

    move v13, v8

    goto :goto_3c

    :cond_3b
    move v13, v11

    .line 62
    :goto_3c
    if-eqz v6, :cond_44

    iget-boolean v14, v0, Lpenfix/core/Controller;->allowed:Z

    if-nez v14, :cond_44

    move v14, v8

    goto :goto_45

    :cond_44
    move v14, v11

    .line 63
    :goto_45
    if-eqz v6, :cond_4d

    iget-boolean v15, v0, Lpenfix/core/Controller;->servicePaused:Z

    if-eqz v15, :cond_4d

    move v15, v8

    goto :goto_4e

    :cond_4d
    move v15, v11

    .line 64
    :goto_4e
    const-wide/16 v16, 0x1

    if-nez v6, :cond_6c

    .line 65
    iput-boolean v11, v0, Lpenfix/core/Controller;->servicePaused:Z

    .line 66
    iget-object v11, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v8, Lpenfix/core/Controller$Phase;->BLOCKED:Lpenfix/core/Controller$Phase;

    if-eq v11, v8, :cond_60

    iget-wide v9, v0, Lpenfix/core/Controller;->generation:J

    add-long v9, v9, v16

    iput-wide v9, v0, Lpenfix/core/Controller;->generation:J

    .line 67
    :cond_60
    sget-object v8, Lpenfix/core/Controller$Phase;->BLOCKED:Lpenfix/core/Controller$Phase;

    iput-object v8, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    const-wide/16 v8, -0x1

    iput-wide v8, v0, Lpenfix/core/Controller;->deadline:J

    const/4 v8, 0x1

    iput-boolean v8, v0, Lpenfix/core/Controller;->used:Z

    goto :goto_7f

    .line 68
    :cond_6c
    iget-boolean v9, v0, Lpenfix/core/Controller;->allowed:Z

    if-nez v9, :cond_7f

    .line 69
    sget-object v9, Lpenfix/core/Controller$Phase;->IDLE:Lpenfix/core/Controller$Phase;

    iput-object v9, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    .line 70
    iget-boolean v9, v0, Lpenfix/core/Controller;->servicePaused:Z

    if-nez v9, :cond_7c

    const/4 v9, 0x0

    iput-boolean v9, v0, Lpenfix/core/Controller;->used:Z

    goto :goto_7d

    :cond_7c
    const/4 v9, 0x0

    .line 71
    :goto_7d
    iput-boolean v9, v0, Lpenfix/core/Controller;->servicePaused:Z

    .line 73
    :cond_7f
    :goto_7f
    iput-boolean v6, v0, Lpenfix/core/Controller;->allowed:Z

    iput-boolean v5, v0, Lpenfix/core/Controller;->linked:Z

    iput-boolean v4, v0, Lpenfix/core/Controller;->awake:Z

    .line 74
    const-wide/16 v4, 0x7530

    if-eqz v7, :cond_117

    .line 75
    iget-object v6, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    .line 76
    iput-object v3, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    .line 77
    const/4 v3, 0x0

    iput-boolean v3, v0, Lpenfix/core/Controller;->nativeCandidate:Z

    iput-boolean v3, v0, Lpenfix/core/Controller;->wakeUsed:Z

    iput-boolean v3, v0, Lpenfix/core/Controller;->factoryNative:Z

    iput-boolean v3, v0, Lpenfix/core/Controller;->factoryNativeCompleted:Z

    .line 78
    iget-wide v9, v0, Lpenfix/core/Controller;->generation:J

    add-long v9, v9, v16

    iput-wide v9, v0, Lpenfix/core/Controller;->generation:J

    const-wide/16 v9, -0x1

    iput-wide v9, v0, Lpenfix/core/Controller;->deadline:J

    iput-boolean v3, v0, Lpenfix/core/Controller;->used:Z

    iput-wide v9, v0, Lpenfix/core/Controller;->lastInput:J

    .line 79
    iget-object v3, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v11, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-ne v3, v11, :cond_b1

    .line 81
    sget-object v3, Lpenfix/core/Controller$Phase;->IDLE:Lpenfix/core/Controller$Phase;

    iput-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    iput-wide v9, v0, Lpenfix/core/Controller;->sessionStart:J

    goto :goto_117

    .line 82
    :cond_b1
    iget-object v3, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v9, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v3, v9, :cond_105

    sget-object v3, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-ne v6, v3, :cond_105

    iget-boolean v3, v0, Lpenfix/core/Controller;->allowed:Z

    if-eqz v3, :cond_105

    .line 83
    iput-wide v1, v0, Lpenfix/core/Controller;->sessionStart:J

    .line 84
    iget-boolean v3, v0, Lpenfix/core/Controller;->sleepRisk:Z

    iget-boolean v6, v0, Lpenfix/core/Controller;->trialArmed:Z

    or-int/2addr v3, v6

    iput-boolean v3, v0, Lpenfix/core/Controller;->sleepRisk:Z

    .line 85
    const/4 v3, 0x0

    iput-boolean v3, v0, Lpenfix/core/Controller;->trialArmed:Z

    .line 86
    iget-boolean v3, v0, Lpenfix/core/Controller;->nativeWakeEnabled:Z

    if-eqz v3, :cond_e8

    iget-boolean v3, v0, Lpenfix/core/Controller;->sleepRisk:Z

    if-eqz v3, :cond_e8

    iget-boolean v3, v0, Lpenfix/core/Controller;->linked:Z

    if-eqz v3, :cond_e8

    iget-wide v9, v0, Lpenfix/core/Controller;->lastWakeAction:J

    const-wide/16 v18, 0x0

    cmp-long v3, v9, v18

    if-ltz v3, :cond_e7

    iget-wide v9, v0, Lpenfix/core/Controller;->lastWakeAction:J

    sub-long v9, v1, v9

    cmp-long v3, v9, v4

    if-ltz v3, :cond_e8

    :cond_e7
    goto :goto_e9

    :cond_e8
    const/4 v8, 0x0

    :goto_e9
    iput-boolean v8, v0, Lpenfix/core/Controller;->nativeCandidate:Z

    .line 88
    iget-boolean v3, v0, Lpenfix/core/Controller;->awake:Z

    if-eqz v3, :cond_f2

    sget-object v3, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    goto :goto_f4

    :cond_f2
    sget-object v3, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    :goto_f4
    iput-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    .line 89
    iget-boolean v3, v0, Lpenfix/core/Controller;->awake:Z

    if-eqz v3, :cond_100

    invoke-direct/range {p0 .. p0}, Lpenfix/core/Controller;->pickupGrace()J

    move-result-wide v8

    add-long/2addr v8, v1

    goto :goto_102

    :cond_100
    const-wide/16 v8, -0x1

    :goto_102
    iput-wide v8, v0, Lpenfix/core/Controller;->deadline:J

    goto :goto_117

    .line 91
    :cond_105
    iget-boolean v3, v0, Lpenfix/core/Controller;->allowed:Z

    if-eqz v3, :cond_10c

    sget-object v3, Lpenfix/core/Controller$Phase;->IDLE:Lpenfix/core/Controller$Phase;

    goto :goto_10e

    :cond_10c
    sget-object v3, Lpenfix/core/Controller$Phase;->BLOCKED:Lpenfix/core/Controller$Phase;

    :goto_10e
    iput-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    .line 92
    const/4 v3, 0x0

    iput-boolean v3, v0, Lpenfix/core/Controller;->sleepRisk:Z

    const-wide/16 v8, -0x1

    iput-wide v8, v0, Lpenfix/core/Controller;->sessionStart:J

    .line 95
    :cond_117
    :goto_117
    iget-object v3, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v6, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-ne v3, v6, :cond_12a

    .line 96
    iget-wide v8, v0, Lpenfix/core/Controller;->dockedSince:J

    const-wide/16 v10, 0x0

    cmp-long v3, v8, v10

    if-gez v3, :cond_127

    iput-wide v1, v0, Lpenfix/core/Controller;->dockedSince:J

    :cond_127
    const-wide/16 v8, -0x1

    goto :goto_12e

    .line 97
    :cond_12a
    const-wide/16 v8, -0x1

    iput-wide v8, v0, Lpenfix/core/Controller;->dockedSince:J

    .line 98
    :goto_12e
    iget-boolean v3, v0, Lpenfix/core/Controller;->allowed:Z

    if-nez v3, :cond_138

    sget-object v3, Lpenfix/core/Controller$Phase;->BLOCKED:Lpenfix/core/Controller$Phase;

    iput-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    iput-wide v8, v0, Lpenfix/core/Controller;->deadline:J

    .line 99
    :cond_138
    iget-object v3, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v6, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v3, v6, :cond_240

    iget-boolean v3, v0, Lpenfix/core/Controller;->allowed:Z

    if-nez v3, :cond_144

    goto/16 :goto_240

    .line 100
    :cond_144
    if-nez v7, :cond_1a9

    if-eqz v13, :cond_1a9

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v6, Lpenfix/core/Controller$Phase;->CONNECTING:Lpenfix/core/Controller$Phase;

    if-eq v3, v6, :cond_1a9

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v6, Lpenfix/core/Controller$Phase;->WAIT_INPUT:Lpenfix/core/Controller$Phase;

    if-ne v3, v6, :cond_158

    iget-boolean v3, v0, Lpenfix/core/Controller;->used:Z

    if-nez v3, :cond_1a9

    .line 103
    :cond_158
    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v6, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    if-ne v3, v6, :cond_177

    iget-wide v6, v0, Lpenfix/core/Controller;->lastInput:J

    const-wide/16 v8, 0x0

    cmp-long v3, v6, v8

    if-ltz v3, :cond_177

    iget-wide v6, v0, Lpenfix/core/Controller;->lastAction:J

    cmp-long v3, v6, v8

    if-ltz v3, :cond_177

    iget-wide v6, v0, Lpenfix/core/Controller;->lastAction:J

    sub-long v6, v1, v6

    cmp-long v3, v6, v4

    if-ltz v3, :cond_177

    .line 104
    const/4 v3, 0x0

    iput-boolean v3, v0, Lpenfix/core/Controller;->used:Z

    .line 105
    :cond_177
    iget-wide v3, v0, Lpenfix/core/Controller;->generation:J

    add-long v3, v3, v16

    iput-wide v3, v0, Lpenfix/core/Controller;->generation:J

    iput-wide v1, v0, Lpenfix/core/Controller;->sessionStart:J

    const-wide/16 v3, -0x1

    iput-wide v3, v0, Lpenfix/core/Controller;->lastInput:J

    const/4 v3, 0x0

    iput-boolean v3, v0, Lpenfix/core/Controller;->sleepRisk:Z

    .line 106
    iput-boolean v3, v0, Lpenfix/core/Controller;->nativeCandidate:Z

    .line 107
    iget-boolean v3, v0, Lpenfix/core/Controller;->used:Z

    if-eqz v3, :cond_18f

    sget-object v3, Lpenfix/core/Controller$Phase;->TIMED_OUT:Lpenfix/core/Controller$Phase;

    goto :goto_198

    :cond_18f
    iget-boolean v3, v0, Lpenfix/core/Controller;->awake:Z

    if-eqz v3, :cond_196

    sget-object v3, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    goto :goto_198

    :cond_196
    sget-object v3, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    :goto_198
    iput-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    .line 108
    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    if-ne v3, v4, :cond_1a4

    const-wide/16 v3, 0x4b0

    add-long/2addr v3, v1

    goto :goto_1a6

    :cond_1a4
    const-wide/16 v3, -0x1

    :goto_1a6
    iput-wide v3, v0, Lpenfix/core/Controller;->deadline:J

    goto :goto_1df

    .line 109
    :cond_1a9
    if-eqz v14, :cond_1df

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->IDLE:Lpenfix/core/Controller$Phase;

    if-ne v3, v4, :cond_1df

    iget-boolean v3, v0, Lpenfix/core/Controller;->linked:Z

    if-eqz v3, :cond_1bf

    if-eqz v15, :cond_1df

    iget-boolean v3, v0, Lpenfix/core/Controller;->sleepRisk:Z

    if-eqz v3, :cond_1df

    iget-boolean v3, v0, Lpenfix/core/Controller;->used:Z

    if-nez v3, :cond_1df

    .line 110
    :cond_1bf
    iput-wide v1, v0, Lpenfix/core/Controller;->sessionStart:J

    const-wide/16 v3, -0x1

    iput-wide v3, v0, Lpenfix/core/Controller;->lastInput:J

    .line 111
    iget-boolean v3, v0, Lpenfix/core/Controller;->awake:Z

    if-eqz v3, :cond_1cc

    sget-object v3, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    goto :goto_1ce

    :cond_1cc
    sget-object v3, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    :goto_1ce
    iput-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    .line 112
    iget-boolean v3, v0, Lpenfix/core/Controller;->awake:Z

    if-eqz v3, :cond_1db

    invoke-direct/range {p0 .. p0}, Lpenfix/core/Controller;->pickupGrace()J

    move-result-wide v3

    add-long v8, v1, v3

    goto :goto_1dd

    :cond_1db
    const-wide/16 v8, -0x1

    :goto_1dd
    iput-wide v8, v0, Lpenfix/core/Controller;->deadline:J

    .line 114
    :cond_1df
    :goto_1df
    iget-boolean v3, v0, Lpenfix/core/Controller;->awake:Z

    if-nez v3, :cond_21a

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    if-eq v3, v4, :cond_1fb

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    if-eq v3, v4, :cond_1fb

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->CONNECTING:Lpenfix/core/Controller$Phase;

    if-eq v3, v4, :cond_1fb

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->WAIT_INPUT:Lpenfix/core/Controller$Phase;

    if-ne v3, v4, :cond_21a

    :cond_1fb
    iget-boolean v3, v0, Lpenfix/core/Controller;->factoryNative:Z

    if-eqz v3, :cond_20b

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    if-eq v3, v4, :cond_21a

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    if-eq v3, v4, :cond_21a

    .line 116
    :cond_20b
    sget-object v1, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    iput-object v1, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    const-wide/16 v1, -0x1

    iput-wide v1, v0, Lpenfix/core/Controller;->deadline:J

    iget-wide v1, v0, Lpenfix/core/Controller;->generation:J

    add-long v1, v1, v16

    iput-wide v1, v0, Lpenfix/core/Controller;->generation:J

    goto :goto_23f

    .line 117
    :cond_21a
    if-eqz v12, :cond_23f

    iget-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    if-ne v3, v4, :cond_23f

    .line 118
    iget-boolean v3, v0, Lpenfix/core/Controller;->factoryNative:Z

    if-eqz v3, :cond_234

    iget-boolean v3, v0, Lpenfix/core/Controller;->factoryNativeCompleted:Z

    if-eqz v3, :cond_234

    sget-object v3, Lpenfix/core/Controller$Phase;->WAIT_INPUT:Lpenfix/core/Controller$Phase;

    iput-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    const-wide/16 v3, 0x3a98

    add-long/2addr v1, v3

    iput-wide v1, v0, Lpenfix/core/Controller;->deadline:J

    goto :goto_23f

    .line 119
    :cond_234
    sget-object v3, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    iput-object v3, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    invoke-direct/range {p0 .. p0}, Lpenfix/core/Controller;->pickupGrace()J

    move-result-wide v3

    add-long/2addr v1, v3

    iput-wide v1, v0, Lpenfix/core/Controller;->deadline:J

    .line 121
    :cond_23f
    :goto_23f
    return-void

    .line 99
    :cond_240
    :goto_240
    return-void
.end method

.method public serviceUnavailable(JLpenfix/core/Controller$Dock;Z)V
    .registers 15

    .line 50
    iget-object v0, p0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    const/4 v1, 0x1

    if-ne p3, v0, :cond_7

    move v0, v1

    goto :goto_8

    :cond_7
    const/4 v0, 0x0

    :goto_8
    iget-boolean v2, p0, Lpenfix/core/Controller;->used:Z

    .line 51
    iget-boolean v8, p0, Lpenfix/core/Controller;->linked:Z

    const/4 v9, 0x0

    move-object v3, p0

    move-wide v4, p1

    move-object v6, p3

    move v7, p4

    invoke-virtual/range {v3 .. v9}, Lpenfix/core/Controller;->sample(JLpenfix/core/Controller$Dock;ZZZ)V

    .line 52
    if-eqz v0, :cond_18

    iput-boolean v2, p0, Lpenfix/core/Controller;->used:Z

    .line 53
    :cond_18
    iput-boolean v1, p0, Lpenfix/core/Controller;->servicePaused:Z

    .line 54
    return-void
.end method

.method public tick(J)Lpenfix/core/Controller$Action;
    .registers 13

    .line 131
    iget-boolean v0, p0, Lpenfix/core/Controller;->active:Z

    if-eqz v0, :cond_115

    iget-boolean v0, p0, Lpenfix/core/Controller;->allowed:Z

    if-eqz v0, :cond_115

    iget-object v0, p0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v1, :cond_115

    iget-boolean v0, p0, Lpenfix/core/Controller;->awake:Z

    if-nez v0, :cond_24

    iget-boolean v0, p0, Lpenfix/core/Controller;->factoryNative:Z

    if-eqz v0, :cond_115

    iget-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    if-eq v0, v1, :cond_24

    iget-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    if-eq v0, v1, :cond_24

    goto/16 :goto_115

    .line 133
    :cond_24
    iget-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    const-wide/16 v2, 0x3a98

    const-wide/16 v4, -0x1

    if-ne v0, v1, :cond_5b

    iget-wide v0, p0, Lpenfix/core/Controller;->deadline:J

    cmp-long v0, p1, v0

    if-ltz v0, :cond_5b

    .line 134
    iget-boolean v0, p0, Lpenfix/core/Controller;->factoryNative:Z

    if-eqz v0, :cond_55

    iget-boolean v0, p0, Lpenfix/core/Controller;->factoryNativeCompleted:Z

    if-eqz v0, :cond_55

    .line 136
    iget-boolean v0, p0, Lpenfix/core/Controller;->awake:Z

    if-eqz v0, :cond_43

    sget-object v0, Lpenfix/core/Controller$Phase;->WAIT_INPUT:Lpenfix/core/Controller$Phase;

    goto :goto_45

    :cond_43
    sget-object v0, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    :goto_45
    iput-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    iget-boolean v0, p0, Lpenfix/core/Controller;->awake:Z

    if-eqz v0, :cond_4d

    add-long v4, p1, v2

    :cond_4d
    iput-wide v4, p0, Lpenfix/core/Controller;->deadline:J

    .line 137
    const/4 p1, 0x0

    iput-boolean p1, p0, Lpenfix/core/Controller;->sleepRisk:Z

    sget-object p1, Lpenfix/core/Controller$Action;->NONE:Lpenfix/core/Controller$Action;

    return-object p1

    .line 141
    :cond_55
    sget-object v0, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    iput-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    iput-wide p1, p0, Lpenfix/core/Controller;->deadline:J

    .line 143
    :cond_5b
    iget-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    if-ne v0, v1, :cond_fa

    iget-wide v0, p0, Lpenfix/core/Controller;->deadline:J

    cmp-long v0, p1, v0

    if-ltz v0, :cond_fa

    .line 144
    iget-wide v0, p0, Lpenfix/core/Controller;->lastInput:J

    iget-wide v6, p0, Lpenfix/core/Controller;->sessionStart:J

    cmp-long v0, v0, v6

    const-wide/16 v6, 0x0

    if-ltz v0, :cond_7e

    iget-wide v0, p0, Lpenfix/core/Controller;->lastInput:J

    cmp-long v0, v0, v6

    if-ltz v0, :cond_7e

    sget-object p1, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    iput-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object p1, Lpenfix/core/Controller$Action;->NONE:Lpenfix/core/Controller$Action;

    return-object p1

    .line 145
    :cond_7e
    iget-boolean v0, p0, Lpenfix/core/Controller;->factoryNative:Z

    const-wide/16 v8, 0xbb8

    const/4 v1, 0x1

    if-eqz v0, :cond_9b

    iget-boolean v0, p0, Lpenfix/core/Controller;->nativeCandidate:Z

    if-eqz v0, :cond_9b

    iget-boolean v0, p0, Lpenfix/core/Controller;->wakeUsed:Z

    if-nez v0, :cond_9b

    .line 146
    iput-boolean v1, p0, Lpenfix/core/Controller;->wakeUsed:Z

    iput-wide p1, p0, Lpenfix/core/Controller;->lastWakeAction:J

    sget-object v0, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    iput-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    .line 147
    add-long/2addr p1, v8

    iput-wide p1, p0, Lpenfix/core/Controller;->deadline:J

    sget-object p1, Lpenfix/core/Controller$Action;->NATIVE_WAKE:Lpenfix/core/Controller$Action;

    return-object p1

    .line 149
    :cond_9b
    iget-boolean v0, p0, Lpenfix/core/Controller;->awake:Z

    if-nez v0, :cond_a8

    sget-object p1, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    iput-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    iput-wide v4, p0, Lpenfix/core/Controller;->deadline:J

    sget-object p1, Lpenfix/core/Controller$Action;->NONE:Lpenfix/core/Controller$Action;

    return-object p1

    .line 150
    :cond_a8
    iget-boolean v0, p0, Lpenfix/core/Controller;->used:Z

    if-nez v0, :cond_f0

    iget-boolean v0, p0, Lpenfix/core/Controller;->linked:Z

    if-eqz v0, :cond_c5

    iget-boolean v0, p0, Lpenfix/core/Controller;->sleepRisk:Z

    if-eqz v0, :cond_f0

    iget-wide v4, p0, Lpenfix/core/Controller;->lastAction:J

    cmp-long v0, v4, v6

    if-ltz v0, :cond_c5

    iget-wide v4, p0, Lpenfix/core/Controller;->lastAction:J

    sub-long v4, p1, v4

    const-wide/16 v6, 0x7530

    cmp-long v0, v4, v6

    if-gez v0, :cond_c5

    goto :goto_f0

    .line 154
    :cond_c5
    iget-boolean v0, p0, Lpenfix/core/Controller;->nativeCandidate:Z

    if-eqz v0, :cond_db

    iget-boolean v0, p0, Lpenfix/core/Controller;->wakeUsed:Z

    if-nez v0, :cond_db

    .line 155
    iput-boolean v1, p0, Lpenfix/core/Controller;->wakeUsed:Z

    iput-wide p1, p0, Lpenfix/core/Controller;->lastWakeAction:J

    sget-object v0, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    iput-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    .line 156
    add-long/2addr p1, v8

    iput-wide p1, p0, Lpenfix/core/Controller;->deadline:J

    sget-object p1, Lpenfix/core/Controller$Action;->NATIVE_WAKE:Lpenfix/core/Controller$Action;

    return-object p1

    .line 158
    :cond_db
    iput-boolean v1, p0, Lpenfix/core/Controller;->used:Z

    iput-wide p1, p0, Lpenfix/core/Controller;->lastAction:J

    sget-object v0, Lpenfix/core/Controller$Phase;->CONNECTING:Lpenfix/core/Controller$Phase;

    iput-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    add-long/2addr p1, v2

    iput-wide p1, p0, Lpenfix/core/Controller;->deadline:J

    .line 159
    iget-boolean p1, p0, Lpenfix/core/Controller;->linked:Z

    if-eqz p1, :cond_ed

    sget-object p1, Lpenfix/core/Controller$Action;->CYCLE_ACL:Lpenfix/core/Controller$Action;

    goto :goto_ef

    :cond_ed
    sget-object p1, Lpenfix/core/Controller$Action;->CONNECT:Lpenfix/core/Controller$Action;

    :goto_ef
    return-object p1

    .line 152
    :cond_f0
    :goto_f0
    sget-object v0, Lpenfix/core/Controller$Phase;->WAIT_INPUT:Lpenfix/core/Controller$Phase;

    iput-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    add-long/2addr p1, v2

    iput-wide p1, p0, Lpenfix/core/Controller;->deadline:J

    sget-object p1, Lpenfix/core/Controller$Action;->NONE:Lpenfix/core/Controller$Action;

    return-object p1

    .line 161
    :cond_fa
    iget-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->CONNECTING:Lpenfix/core/Controller$Phase;

    if-eq v0, v1, :cond_106

    iget-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->WAIT_INPUT:Lpenfix/core/Controller$Phase;

    if-ne v0, v1, :cond_112

    :cond_106
    iget-wide v0, p0, Lpenfix/core/Controller;->deadline:J

    cmp-long p1, p1, v0

    if-ltz p1, :cond_112

    .line 163
    sget-object p1, Lpenfix/core/Controller$Phase;->TIMED_OUT:Lpenfix/core/Controller$Phase;

    iput-object p1, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    iput-wide v4, p0, Lpenfix/core/Controller;->deadline:J

    .line 165
    :cond_112
    sget-object p1, Lpenfix/core/Controller$Action;->NONE:Lpenfix/core/Controller$Action;

    return-object p1

    .line 132
    :cond_115
    :goto_115
    sget-object p1, Lpenfix/core/Controller$Action;->NONE:Lpenfix/core/Controller$Action;

    return-object p1
.end method

.method public wakeDeadlineDue(J)Z
    .registers 7

    .line 47
    iget-object v0, p0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    if-ne v0, v1, :cond_16

    iget-wide v0, p0, Lpenfix/core/Controller;->deadline:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-ltz v0, :cond_16

    iget-wide v0, p0, Lpenfix/core/Controller;->deadline:J

    cmp-long p1, p1, v0

    if-ltz p1, :cond_16

    const/4 p1, 0x1

    goto :goto_17

    :cond_16
    const/4 p1, 0x0

    :goto_17
    return p1
.end method
