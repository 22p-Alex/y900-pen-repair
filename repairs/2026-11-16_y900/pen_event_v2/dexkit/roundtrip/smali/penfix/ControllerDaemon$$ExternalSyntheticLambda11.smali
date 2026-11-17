.class public final synthetic Lpenfix/ControllerDaemon$$ExternalSyntheticLambda11;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/function/Consumer;


# instance fields
.field public final synthetic f$0:Lpenfix/ControllerDaemon;

.field public final synthetic f$1:J


# direct methods
.method public synthetic constructor <init>(Lpenfix/ControllerDaemon;J)V
    .registers 4

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda11;->f$0:Lpenfix/ControllerDaemon;

    iput-wide p2, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda11;->f$1:J

    return-void
.end method


# virtual methods
.method public final accept(Ljava/lang/Object;)V
    .registers 5

    .line 0
    iget-object v0, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda11;->f$0:Lpenfix/ControllerDaemon;

    iget-wide v1, p0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda11;->f$1:J

    check-cast p1, Ljava/lang/Boolean;

    invoke-virtual {v0, v1, v2, p1}, Lpenfix/ControllerDaemon;->lambda$beginNativeWake$3$penfix-ControllerDaemon(JLjava/lang/Boolean;)V

    return-void
.end method
