.class public final Lpenfix/core/HidRecoveryPolicy;
.super Ljava/lang/Object;
.source "HidRecoveryPolicy.java"


# static fields
.field public static final COOLDOWN_MS:J = 0x7530L


# instance fields
.field private established:Z

.field private lastRequest:J

.field private outage:Z

.field private used:Z


# direct methods
.method public constructor <init>()V
    .registers 3

    .line 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 6
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/HidRecoveryPolicy;->lastRequest:J

    return-void
.end method

.method public static restored(I)Z
    .registers 2

    .line 25
    const/4 v0, 0x2

    if-ne p0, v0, :cond_5

    const/4 p0, 0x1

    goto :goto_6

    :cond_5
    const/4 p0, 0x0

    :goto_6
    return p0
.end method


# virtual methods
.method public consume(J)V
    .registers 4

    .line 18
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/core/HidRecoveryPolicy;->used:Z

    iput-wide p1, p0, Lpenfix/core/HidRecoveryPolicy;->lastRequest:J

    return-void
.end method

.method public observe(I)V
    .registers 4

    .line 9
    const/4 v0, 0x2

    const/4 v1, 0x1

    if-ne p1, v0, :cond_c

    iput-boolean v1, p0, Lpenfix/core/HidRecoveryPolicy;->established:Z

    const/4 p1, 0x0

    iput-boolean p1, p0, Lpenfix/core/HidRecoveryPolicy;->outage:Z

    iput-boolean p1, p0, Lpenfix/core/HidRecoveryPolicy;->used:Z

    goto :goto_14

    .line 10
    :cond_c
    if-nez p1, :cond_14

    iget-boolean p1, p0, Lpenfix/core/HidRecoveryPolicy;->established:Z

    if-eqz p1, :cond_14

    iput-boolean v1, p0, Lpenfix/core/HidRecoveryPolicy;->outage:Z

    .line 12
    :cond_14
    :goto_14
    return-void
.end method

.method public take(JIIZZZZ)Z
    .registers 9

    .line 14
    if-nez p3, :cond_2e

    const/16 p3, 0x64

    if-ne p4, p3, :cond_2e

    if-eqz p5, :cond_2e

    if-eqz p6, :cond_2e

    if-eqz p7, :cond_2e

    if-nez p8, :cond_2e

    iget-boolean p3, p0, Lpenfix/core/HidRecoveryPolicy;->outage:Z

    if-eqz p3, :cond_2e

    iget-boolean p3, p0, Lpenfix/core/HidRecoveryPolicy;->used:Z

    if-nez p3, :cond_2e

    iget-wide p3, p0, Lpenfix/core/HidRecoveryPolicy;->lastRequest:J

    const-wide/16 p5, 0x0

    cmp-long p3, p3, p5

    if-ltz p3, :cond_29

    iget-wide p3, p0, Lpenfix/core/HidRecoveryPolicy;->lastRequest:J

    sub-long p3, p1, p3

    const-wide/16 p5, 0x7530

    cmp-long p3, p3, p5

    if-gez p3, :cond_29

    goto :goto_2e

    .line 16
    :cond_29
    invoke-virtual {p0, p1, p2}, Lpenfix/core/HidRecoveryPolicy;->consume(J)V

    const/4 p1, 0x1

    return p1

    .line 15
    :cond_2e
    :goto_2e
    const/4 p1, 0x0

    return p1
.end method

.method public takeTp(JLpenfix/core/FactoryTpEvent;IIZZZZ)Z
    .registers 11

    .line 21
    if-eqz p3, :cond_38

    invoke-virtual {p3}, Lpenfix/core/FactoryTpEvent;->owned()Z

    move-result v0

    if-eqz v0, :cond_38

    invoke-virtual {p3, p1, p2}, Lpenfix/core/FactoryTpEvent;->fresh(J)Z

    move-result p3

    if-eqz p3, :cond_38

    if-nez p4, :cond_38

    const/16 p3, 0x64

    if-ne p5, p3, :cond_38

    if-eqz p6, :cond_38

    if-eqz p7, :cond_38

    if-eqz p8, :cond_38

    if-nez p9, :cond_38

    iget-boolean p3, p0, Lpenfix/core/HidRecoveryPolicy;->used:Z

    if-nez p3, :cond_38

    iget-wide p3, p0, Lpenfix/core/HidRecoveryPolicy;->lastRequest:J

    const-wide/16 p5, 0x0

    cmp-long p3, p3, p5

    if-ltz p3, :cond_33

    iget-wide p3, p0, Lpenfix/core/HidRecoveryPolicy;->lastRequest:J

    sub-long p3, p1, p3

    const-wide/16 p5, 0x7530

    cmp-long p3, p3, p5

    if-gez p3, :cond_33

    goto :goto_38

    .line 23
    :cond_33
    invoke-virtual {p0, p1, p2}, Lpenfix/core/HidRecoveryPolicy;->consume(J)V

    const/4 p1, 0x1

    return p1

    .line 22
    :cond_38
    :goto_38
    const/4 p1, 0x0

    return p1
.end method
