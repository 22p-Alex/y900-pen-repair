.class public final Lpenfix/core/FactoryChargeState;
.super Ljava/lang/Object;
.source "FactoryChargeState.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/FactoryChargeState$Action;,
        Lpenfix/core/FactoryChargeState$Change;
    }
.end annotation


# instance fields
.field private attachedIdentity:Ljava/lang/String;

.field private attachedType:I

.field private last:Lpenfix/core/FactoryChargeEvent;

.field private sequence:J


# direct methods
.method public constructor <init>()V
    .registers 3

    .line 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 10
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/FactoryChargeState;->sequence:J

    return-void
.end method


# virtual methods
.method public accept(Lpenfix/core/FactoryChargeEvent;IZ)Lpenfix/core/FactoryChargeState$Change;
    .registers 9

    .line 24
    const/4 v0, 0x0

    if-eqz p1, :cond_6c

    iget-wide v1, p1, Lpenfix/core/FactoryChargeEvent;->sequence:J

    iget-wide v3, p0, Lpenfix/core/FactoryChargeState;->sequence:J

    cmp-long v1, v1, v3

    if-gtz v1, :cond_c

    goto :goto_6c

    .line 25
    :cond_c
    iget-wide v1, p1, Lpenfix/core/FactoryChargeEvent;->sequence:J

    iput-wide v1, p0, Lpenfix/core/FactoryChargeState;->sequence:J

    .line 26
    iget-object v1, p0, Lpenfix/core/FactoryChargeState;->last:Lpenfix/core/FactoryChargeEvent;

    invoke-virtual {p1, v1}, Lpenfix/core/FactoryChargeEvent;->same(Lpenfix/core/FactoryChargeEvent;)Z

    move-result v1

    if-eqz v1, :cond_19

    return-object v0

    .line 27
    :cond_19
    iget-object v1, p0, Lpenfix/core/FactoryChargeState;->attachedIdentity:Ljava/lang/String;

    .line 28
    const-string v2, "DC:EB:4D:06:AC:79"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    .line 29
    sget-object v3, Lpenfix/core/FactoryChargeState$Action;->NONE:Lpenfix/core/FactoryChargeState$Action;

    .line 30
    if-eqz p3, :cond_4b

    const/4 p3, 0x2

    if-ne p2, p3, :cond_4b

    iget p2, p0, Lpenfix/core/FactoryChargeState;->attachedType:I

    if-eq p2, p3, :cond_31

    iget p2, p0, Lpenfix/core/FactoryChargeState;->attachedType:I

    const/4 p3, 0x4

    if-ne p2, p3, :cond_4b

    :cond_31
    if-eqz v2, :cond_4b

    iget p2, p1, Lpenfix/core/FactoryChargeEvent;->charge:I

    if-eqz p2, :cond_4b

    .line 31
    iget p2, p1, Lpenfix/core/FactoryChargeEvent;->attached:I

    if-nez p2, :cond_3e

    sget-object v3, Lpenfix/core/FactoryChargeState$Action;->WAKE_0505_SPEC:Lpenfix/core/FactoryChargeState$Action;

    goto :goto_4b

    .line 32
    :cond_3e
    iget p2, p1, Lpenfix/core/FactoryChargeEvent;->charge:I

    const/4 p3, 0x3

    if-ne p2, p3, :cond_4b

    invoke-virtual {p1}, Lpenfix/core/FactoryChargeEvent;->owned()Z

    move-result p2

    if-eqz p2, :cond_4b

    sget-object v3, Lpenfix/core/FactoryChargeState$Action;->SLEEP_0503_SPEC:Lpenfix/core/FactoryChargeState$Action;

    .line 35
    :cond_4b
    :goto_4b
    iget p2, p1, Lpenfix/core/FactoryChargeEvent;->attached:I

    const/4 p3, 0x1

    if-ne p2, p3, :cond_5f

    invoke-virtual {p1}, Lpenfix/core/FactoryChargeEvent;->owned()Z

    move-result p2

    if-eqz p2, :cond_5f

    iget-object p2, p1, Lpenfix/core/FactoryChargeEvent;->mac:Ljava/lang/String;

    iput-object p2, p0, Lpenfix/core/FactoryChargeState;->attachedIdentity:Ljava/lang/String;

    iget p2, p1, Lpenfix/core/FactoryChargeEvent;->type:I

    iput p2, p0, Lpenfix/core/FactoryChargeState;->attachedType:I

    goto :goto_64

    .line 36
    :cond_5f
    iput-object v0, p0, Lpenfix/core/FactoryChargeState;->attachedIdentity:Ljava/lang/String;

    const/4 p2, 0x0

    iput p2, p0, Lpenfix/core/FactoryChargeState;->attachedType:I

    .line 37
    :goto_64
    iput-object p1, p0, Lpenfix/core/FactoryChargeState;->last:Lpenfix/core/FactoryChargeEvent;

    new-instance p2, Lpenfix/core/FactoryChargeState$Change;

    invoke-direct {p2, p1, v1, v3}, Lpenfix/core/FactoryChargeState$Change;-><init>(Lpenfix/core/FactoryChargeEvent;Ljava/lang/String;Lpenfix/core/FactoryChargeState$Action;)V

    return-object p2

    .line 24
    :cond_6c
    :goto_6c
    return-object v0
.end method

.method public attachedMatches()Z
    .registers 3

    .line 15
    const-string v0, "DC:EB:4D:06:AC:79"

    iget-object v1, p0, Lpenfix/core/FactoryChargeState;->attachedIdentity:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_16

    iget v0, p0, Lpenfix/core/FactoryChargeState;->attachedType:I

    const/4 v1, 0x2

    if-eq v0, v1, :cond_14

    iget v0, p0, Lpenfix/core/FactoryChargeState;->attachedType:I

    const/4 v1, 0x4

    if-ne v0, v1, :cond_16

    :cond_14
    const/4 v0, 0x1

    goto :goto_17

    :cond_16
    const/4 v0, 0x0

    :goto_17
    return v0
.end method

.method public fullAttached()Z
    .registers 4

    .line 16
    iget-object v0, p0, Lpenfix/core/FactoryChargeState;->last:Lpenfix/core/FactoryChargeEvent;

    if-eqz v0, :cond_19

    iget-object v0, p0, Lpenfix/core/FactoryChargeState;->last:Lpenfix/core/FactoryChargeEvent;

    iget v0, v0, Lpenfix/core/FactoryChargeEvent;->attached:I

    const/4 v1, 0x1

    if-ne v0, v1, :cond_19

    iget-object v0, p0, Lpenfix/core/FactoryChargeState;->last:Lpenfix/core/FactoryChargeEvent;

    iget v0, v0, Lpenfix/core/FactoryChargeEvent;->charge:I

    const/4 v2, 0x3

    if-ne v0, v2, :cond_19

    invoke-virtual {p0}, Lpenfix/core/FactoryChargeState;->attachedMatches()Z

    move-result v0

    if-eqz v0, :cond_19

    goto :goto_1a

    :cond_19
    const/4 v1, 0x0

    :goto_1a
    return v1
.end method

.method public invalidate()V
    .registers 3

    .line 17
    const/4 v0, 0x0

    iput-object v0, p0, Lpenfix/core/FactoryChargeState;->attachedIdentity:Ljava/lang/String;

    const/4 v1, 0x0

    iput v1, p0, Lpenfix/core/FactoryChargeState;->attachedType:I

    iput-object v0, p0, Lpenfix/core/FactoryChargeState;->last:Lpenfix/core/FactoryChargeEvent;

    return-void
.end method

.method public restoreIdentity(Lpenfix/core/FactoryIdentityJournal$Snapshot;)Z
    .registers 8

    .line 20
    if-eqz p1, :cond_39

    iget-wide v0, p0, Lpenfix/core/FactoryChargeState;->sequence:J

    const-wide/16 v2, -0x1

    cmp-long v0, v0, v2

    if-nez v0, :cond_39

    iget-object v0, p0, Lpenfix/core/FactoryChargeState;->attachedIdentity:Ljava/lang/String;

    if-nez v0, :cond_39

    iget-object v0, p1, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    iget v0, v0, Lpenfix/core/FactoryChargeEvent;->attached:I

    const/4 v1, 0x1

    if-ne v0, v1, :cond_39

    iget-object v0, p1, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    invoke-virtual {v0}, Lpenfix/core/FactoryChargeEvent;->owned()Z

    move-result v0

    if-nez v0, :cond_1e

    goto :goto_39

    .line 21
    :cond_1e
    iget-object v0, p1, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    iget-wide v4, v0, Lpenfix/core/FactoryChargeEvent;->sequence:J

    iput-wide v4, p0, Lpenfix/core/FactoryChargeState;->sequence:J

    iget-object p1, p1, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    invoke-virtual {p1, v2, v3}, Lpenfix/core/FactoryChargeEvent;->received(J)Lpenfix/core/FactoryChargeEvent;

    move-result-object p1

    iput-object p1, p0, Lpenfix/core/FactoryChargeState;->last:Lpenfix/core/FactoryChargeEvent;

    iget-object p1, p0, Lpenfix/core/FactoryChargeState;->last:Lpenfix/core/FactoryChargeEvent;

    iget-object p1, p1, Lpenfix/core/FactoryChargeEvent;->mac:Ljava/lang/String;

    iput-object p1, p0, Lpenfix/core/FactoryChargeState;->attachedIdentity:Ljava/lang/String;

    iget-object p1, p0, Lpenfix/core/FactoryChargeState;->last:Lpenfix/core/FactoryChargeEvent;

    iget p1, p1, Lpenfix/core/FactoryChargeEvent;->type:I

    iput p1, p0, Lpenfix/core/FactoryChargeState;->attachedType:I

    return v1

    .line 20
    :cond_39
    :goto_39
    const/4 p1, 0x0

    return p1
.end method
