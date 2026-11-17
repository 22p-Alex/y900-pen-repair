.class public final synthetic Lpenfix/PenFeedback$$ExternalSyntheticLambda21;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/PenFeedback;

.field public final synthetic f$1:Lpenfix/PenFeedback$Wake;


# direct methods
.method public synthetic constructor <init>(Lpenfix/PenFeedback;Lpenfix/PenFeedback$Wake;)V
    .registers 3

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda21;->f$0:Lpenfix/PenFeedback;

    iput-object p2, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda21;->f$1:Lpenfix/PenFeedback$Wake;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 3

    .line 0
    iget-object v0, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda21;->f$0:Lpenfix/PenFeedback;

    iget-object v1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda21;->f$1:Lpenfix/PenFeedback$Wake;

    invoke-virtual {v0, v1}, Lpenfix/PenFeedback;->lambda$nativeWake$5$penfix-PenFeedback(Lpenfix/PenFeedback$Wake;)V

    return-void
.end method
