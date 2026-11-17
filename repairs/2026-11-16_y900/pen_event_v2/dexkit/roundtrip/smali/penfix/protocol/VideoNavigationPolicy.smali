.class public final Lpenfix/protocol/VideoNavigationPolicy;
.super Ljava/lang/Object;
.source "VideoNavigationPolicy.java"


# static fields
.field public static final COOLDOWN_MS:J = 0x258L

.field public static final MAX_EVENT_AGE_MS:J = 0x3e8L


# direct methods
.method private constructor <init>()V
    .registers 1

    .line 6
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static direction(IZ)I
    .registers 3

    .line 8
    const/16 v0, 0x613

    if-ne p0, v0, :cond_6

    const/4 p0, 0x1

    goto :goto_d

    :cond_6
    const/16 v0, 0x612

    if-ne p0, v0, :cond_c

    const/4 p0, -0x1

    goto :goto_d

    :cond_c
    const/4 p0, 0x0

    .line 9
    :goto_d
    if-eqz p1, :cond_10

    neg-int p0, p0

    :cond_10
    return p0
.end method

.method public static fresh(JJ)Z
    .registers 6

    .line 11
    const-wide/16 v0, 0x0

    cmp-long v0, p2, v0

    if-lez v0, :cond_13

    cmp-long v0, p0, p2

    if-ltz v0, :cond_13

    sub-long/2addr p0, p2

    const-wide/16 p2, 0x3e8

    cmp-long p0, p0, p2

    if-gtz p0, :cond_13

    const/4 p0, 0x1

    goto :goto_14

    :cond_13
    const/4 p0, 0x0

    :goto_14
    return p0
.end method

.method public static ready(JJ)Z
    .registers 6

    .line 17
    const-wide/16 v0, 0x0

    cmp-long v0, p2, v0

    if-eqz v0, :cond_14

    cmp-long v0, p0, p2

    if-ltz v0, :cond_12

    sub-long/2addr p0, p2

    const-wide/16 p2, 0x258

    cmp-long p0, p0, p2

    if-ltz p0, :cond_12

    goto :goto_14

    :cond_12
    const/4 p0, 0x0

    goto :goto_15

    :cond_14
    :goto_14
    const/4 p0, 0x1

    :goto_15
    return p0
.end method

.method public static target(III)I
    .registers 5

    .line 13
    const/4 v0, -0x1

    if-lez p1, :cond_14

    if-ltz p0, :cond_14

    if-ge p0, p1, :cond_14

    const/4 v1, 0x1

    if-eq p2, v1, :cond_d

    if-eq p2, v0, :cond_d

    goto :goto_14

    .line 14
    :cond_d
    add-int/2addr p0, p2

    .line 15
    if-ltz p0, :cond_13

    if-ge p0, p1, :cond_13

    move v0, p0

    :cond_13
    return v0

    .line 13
    :cond_14
    :goto_14
    return v0
.end method
