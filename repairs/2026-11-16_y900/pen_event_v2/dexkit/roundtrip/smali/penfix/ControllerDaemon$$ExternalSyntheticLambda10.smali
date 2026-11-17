.class public final synthetic Lpenfix/ControllerDaemon$$ExternalSyntheticLambda10;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/function/BooleanSupplier;


# instance fields
.field public final synthetic f$0:Lpenfix/ControllerDaemon;

.field public final synthetic f$1:Lpenfix/HidHostMonitor$State;


# direct methods
.method public synthetic constructor <init>(Lpenfix/ControllerDaemon;Lpenfix/HidHostMonitor$State;)V
    .registers 3

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda10;->f$0:Lpenfix/ControllerDaemon;

    iput-object p2, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda10;->f$1:Lpenfix/HidHostMonitor$State;

    return-void
.end method


# virtual methods
.method public final getAsBoolean()Z
    .registers 3

    .line 0
    iget-object v0, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda10;->f$0:Lpenfix/ControllerDaemon;

    iget-object v1, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda10;->f$1:Lpenfix/HidHostMonitor$State;

    invoke-virtual {v0, v1}, Lpenfix/ControllerDaemon;->lambda$beginNativeWake$2$penfix-ControllerDaemon(Lpenfix/HidHostMonitor$State;)Z

    move-result v0

    return v0
.end method
