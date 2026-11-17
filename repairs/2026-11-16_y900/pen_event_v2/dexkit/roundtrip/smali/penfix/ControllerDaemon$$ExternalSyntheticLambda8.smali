.class public final synthetic Lpenfix/ControllerDaemon$$ExternalSyntheticLambda8;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/function/Consumer;


# instance fields
.field public final synthetic f$0:Lpenfix/ControllerDaemon;


# direct methods
.method public synthetic constructor <init>(Lpenfix/ControllerDaemon;)V
    .registers 2

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda8;->f$0:Lpenfix/ControllerDaemon;

    return-void
.end method


# virtual methods
.method public final accept(Ljava/lang/Object;)V
    .registers 3

    .line 0
    iget-object v0, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda8;->f$0:Lpenfix/ControllerDaemon;

    check-cast p1, Lpenfix/core/FactoryChargeEvent;

    invoke-virtual {v0, p1}, Lpenfix/ControllerDaemon;->lambda$run$8$penfix-ControllerDaemon(Lpenfix/core/FactoryChargeEvent;)V

    return-void
.end method
