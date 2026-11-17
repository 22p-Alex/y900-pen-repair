.class public final synthetic Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/ControllerDaemon;

.field public final synthetic f$1:Ljava/lang/Process;

.field public final synthetic f$2:Z

.field public final synthetic f$3:Z


# direct methods
.method public synthetic constructor <init>(Lpenfix/ControllerDaemon;Ljava/lang/Process;ZZ)V
    .registers 5

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;->f$0:Lpenfix/ControllerDaemon;

    iput-object p2, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;->f$1:Ljava/lang/Process;

    iput-boolean p3, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;->f$2:Z

    iput-boolean p4, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;->f$3:Z

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 5

    .line 0
    iget-object v0, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;->f$0:Lpenfix/ControllerDaemon;

    iget-object v1, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;->f$1:Ljava/lang/Process;

    iget-boolean v2, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;->f$2:Z

    iget-boolean v3, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;->f$3:Z

    invoke-virtual {v0, v1, v2, v3}, Lpenfix/ControllerDaemon;->lambda$scanInputs$1$penfix-ControllerDaemon(Ljava/lang/Process;ZZ)V

    return-void
.end method
