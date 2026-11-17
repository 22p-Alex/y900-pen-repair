.class public final synthetic Lpenfix/ControllerDaemon$$ExternalSyntheticLambda4;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/function/BooleanSupplier;


# instance fields
.field public final synthetic f$0:Lpenfix/ControllerDaemon;


# direct methods
.method public synthetic constructor <init>(Lpenfix/ControllerDaemon;)V
    .registers 2

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda4;->f$0:Lpenfix/ControllerDaemon;

    return-void
.end method


# virtual methods
.method public final getAsBoolean()Z
    .registers 2

    .line 0
    iget-object v0, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda4;->f$0:Lpenfix/ControllerDaemon;

    invoke-virtual {v0}, Lpenfix/ControllerDaemon;->lambda$run$5$penfix-ControllerDaemon()Z

    move-result v0

    return v0
.end method
