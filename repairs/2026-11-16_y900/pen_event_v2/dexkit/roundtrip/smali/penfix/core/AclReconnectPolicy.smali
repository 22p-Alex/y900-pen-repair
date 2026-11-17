.class public final Lpenfix/core/AclReconnectPolicy;
.super Ljava/lang/Object;
.source "AclReconnectPolicy.java"


# static fields
.field public static final FALLBACK_MS:J = 0x258L


# direct methods
.method private constructor <init>()V
    .registers 1

    .line 7
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static ready(JJIII)Z
    .registers 9

    .line 10
    const-wide/16 v0, 0x0

    cmp-long v0, p2, v0

    const/4 v1, 0x0

    if-gez v0, :cond_8

    return v1

    .line 13
    :cond_8
    if-eqz p4, :cond_19

    if-lez p4, :cond_15

    if-ltz p6, :cond_15

    const p4, 0xffff

    if-eq p6, p4, :cond_15

    if-ne p6, p5, :cond_19

    :cond_15
    cmp-long p0, p0, p2

    if-ltz p0, :cond_1a

    :cond_19
    const/4 v1, 0x1

    :cond_1a
    return v1
.end method
