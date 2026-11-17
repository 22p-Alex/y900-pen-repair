.class public final synthetic Lpenfix/PenFeedback$$ExternalSyntheticLambda6;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/PenFeedback;

.field public final synthetic f$1:J

.field public final synthetic f$2:Lpenfix/PenFeedback$Wake;


# direct methods
.method public synthetic constructor <init>(Lpenfix/PenFeedback;JLpenfix/PenFeedback$Wake;)V
    .registers 5

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda6;->f$0:Lpenfix/PenFeedback;

    iput-wide p2, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda6;->f$1:J

    iput-object p4, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda6;->f$2:Lpenfix/PenFeedback$Wake;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 5

    .line 0
    iget-object v0, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda6;->f$0:Lpenfix/PenFeedback;

    iget-wide v1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda6;->f$1:J

    iget-object v3, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda6;->f$2:Lpenfix/PenFeedback$Wake;

    invoke-virtual {v0, v1, v2, v3}, Lpenfix/PenFeedback;->lambda$finishWake$10$penfix-PenFeedback(JLpenfix/PenFeedback$Wake;)V

    return-void
.end method
