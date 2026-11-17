.class public interface abstract Lpenfix/core/FactoryCommonLifecycle$Port;
.super Ljava/lang/Object;
.source "FactoryCommonLifecycle.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryCommonLifecycle;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x609
    name = "Port"
.end annotation


# virtual methods
.method public beforeEnableReadback()V
    .registers 1

    .line 18
    return-void
.end method

.method public abstract clearPending()Z
.end method

.method public abstract enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V
.end method

.method public abstract finished(Z)V
.end method

.method public abstract later(Ljava/lang/Runnable;J)V
.end method

.method public abstract log(Ljava/lang/String;)V
.end method

.method public abstract now()J
.end method

.method public abstract persist(Lpenfix/core/FactoryCommonLifecycle$Pending;)Z
.end method

.method public abstract ready(Z)V
.end method

.method public abstract screenPermitted(ZZ)Z
.end method
