.class public final synthetic Lpenfix/FeedbackServer$$ExternalSyntheticLambda2;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/FeedbackServer;

.field public final synthetic f$1:I

.field public final synthetic f$2:Lpenfix/PenFeedback;


# direct methods
.method public synthetic constructor <init>(Lpenfix/FeedbackServer;ILpenfix/PenFeedback;)V
    .registers 4

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda2;->f$0:Lpenfix/FeedbackServer;

    iput p2, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda2;->f$1:I

    iput-object p3, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda2;->f$2:Lpenfix/PenFeedback;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 4

    .line 0
    iget-object v0, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda2;->f$0:Lpenfix/FeedbackServer;

    iget v1, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda2;->f$1:I

    iget-object v2, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda2;->f$2:Lpenfix/PenFeedback;

    invoke-virtual {v0, v1, v2}, Lpenfix/FeedbackServer;->lambda$new$2$penfix-FeedbackServer(ILpenfix/PenFeedback;)V

    return-void
.end method
