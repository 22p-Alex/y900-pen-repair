.class public final synthetic Lpenfix/FeedbackServer$$ExternalSyntheticLambda3;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/concurrent/Callable;


# instance fields
.field public final synthetic f$0:Lpenfix/FeedbackServer;

.field public final synthetic f$1:I

.field public final synthetic f$2:Lpenfix/protocol/FeedbackWire$Request;


# direct methods
.method public synthetic constructor <init>(Lpenfix/FeedbackServer;ILpenfix/protocol/FeedbackWire$Request;)V
    .registers 4

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda3;->f$0:Lpenfix/FeedbackServer;

    iput p2, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda3;->f$1:I

    iput-object p3, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda3;->f$2:Lpenfix/protocol/FeedbackWire$Request;

    return-void
.end method


# virtual methods
.method public final call()Ljava/lang/Object;
    .registers 4

    .line 0
    iget-object v0, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda3;->f$0:Lpenfix/FeedbackServer;

    iget v1, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda3;->f$1:I

    iget-object v2, p0, Lpenfix/FeedbackServer$$ExternalSyntheticLambda3;->f$2:Lpenfix/protocol/FeedbackWire$Request;

    invoke-virtual {v0, v1, v2}, Lpenfix/FeedbackServer;->lambda$receive$3$penfix-FeedbackServer(ILpenfix/protocol/FeedbackWire$Request;)Ljava/lang/Boolean;

    move-result-object v0

    return-object v0
.end method
