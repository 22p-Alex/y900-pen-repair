.class public final Lpenfix/core/WakePreparationOrder;
.super Ljava/lang/Object;
.source "WakePreparationOrder.java"


# direct methods
.method public constructor <init>()V
    .registers 1

    .line 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static afterSubscription(ZZZLjava/lang/Runnable;Ljava/lang/Runnable;)Z
    .registers 5

    .line 9
    if-eqz p0, :cond_f

    if-nez p1, :cond_f

    if-nez p2, :cond_7

    goto :goto_f

    .line 10
    :cond_7
    invoke-interface {p3}, Ljava/lang/Runnable;->run()V

    invoke-interface {p4}, Ljava/lang/Runnable;->run()V

    const/4 p0, 0x1

    return p0

    .line 9
    :cond_f
    :goto_f
    const/4 p0, 0x0

    return p0
.end method

.method public static defer(ZZZ)Z
    .registers 3

    .line 6
    if-nez p0, :cond_8

    if-eqz p1, :cond_8

    if-eqz p2, :cond_8

    const/4 p0, 0x1

    goto :goto_9

    :cond_8
    const/4 p0, 0x0

    :goto_9
    return p0
.end method
