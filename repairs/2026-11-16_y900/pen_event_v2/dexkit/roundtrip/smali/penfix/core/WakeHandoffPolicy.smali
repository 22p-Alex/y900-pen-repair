.class public final Lpenfix/core/WakeHandoffPolicy;
.super Ljava/lang/Object;
.source "WakeHandoffPolicy.java"


# static fields
.field public static final MAX_MS:J = 0xfaL


# direct methods
.method private constructor <init>()V
    .registers 1

    .line 6
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static deadline(JJZ)J
    .registers 7

    .line 8
    if-eqz p4, :cond_24

    const-wide/16 v0, 0x0

    cmp-long p4, p0, v0

    if-ltz p4, :cond_24

    cmp-long p4, p2, p0

    if-gtz p4, :cond_d

    goto :goto_24

    .line 9
    :cond_d
    const-wide v0, 0x7fffffffffffff05L

    cmp-long p4, p0, v0

    if-lez p4, :cond_1c

    const-wide p0, 0x7fffffffffffffffL

    goto :goto_1f

    :cond_1c
    const-wide/16 v0, 0xfa

    add-long/2addr p0, v0

    :goto_1f
    invoke-static {p2, p3, p0, p1}, Ljava/lang/Math;->min(JJ)J

    move-result-wide p0

    return-wide p0

    .line 8
    :cond_24
    :goto_24
    return-wide p0
.end method
