.class public final Lpenfix/core/WakePreparationPolicy;
.super Ljava/lang/Object;
.source "WakePreparationPolicy.java"


# direct methods
.method public constructor <init>()V
    .registers 1

    .line 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static allows(JJZZZZZZZZ)Z
    .registers 14

    .line 6
    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-ltz v0, :cond_1c

    cmp-long p0, p2, p0

    if-lez p0, :cond_1c

    if-eqz p4, :cond_1c

    if-eqz p5, :cond_1c

    if-eqz p6, :cond_1c

    if-eqz p7, :cond_1c

    if-eqz p8, :cond_1c

    if-eqz p9, :cond_1c

    if-eqz p10, :cond_1c

    if-nez p11, :cond_1c

    const/4 p0, 0x1

    goto :goto_1d

    :cond_1c
    const/4 p0, 0x0

    :goto_1d
    return p0
.end method
