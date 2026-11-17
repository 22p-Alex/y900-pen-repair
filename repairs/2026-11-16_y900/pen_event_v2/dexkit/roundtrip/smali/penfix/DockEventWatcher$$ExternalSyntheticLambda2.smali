.class public final synthetic Lpenfix/DockEventWatcher$$ExternalSyntheticLambda2;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/function/Consumer;


# direct methods
.method public synthetic constructor <init>()V
    .registers 1

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public final accept(Ljava/lang/Object;)V
    .registers 2

    .line 0
    check-cast p1, Lpenfix/core/FactoryChargeEvent;

    invoke-static {p1}, Lpenfix/DockEventWatcher;->lambda$new$0(Lpenfix/core/FactoryChargeEvent;)V

    return-void
.end method
