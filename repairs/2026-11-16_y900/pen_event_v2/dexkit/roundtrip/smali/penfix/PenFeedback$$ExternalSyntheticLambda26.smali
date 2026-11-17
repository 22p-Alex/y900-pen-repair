.class public final synthetic Lpenfix/PenFeedback$$ExternalSyntheticLambda26;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/PenFeedback;

.field public final synthetic f$1:J

.field public final synthetic f$2:Z


# direct methods
.method public synthetic constructor <init>(Lpenfix/PenFeedback;JZ)V
    .registers 5

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda26;->f$0:Lpenfix/PenFeedback;

    iput-wide p2, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda26;->f$1:J

    iput-boolean p4, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda26;->f$2:Z

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 5

    .line 0
    iget-object v0, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda26;->f$0:Lpenfix/PenFeedback;

    iget-wide v1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda26;->f$1:J

    iget-boolean v3, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda26;->f$2:Z

    invoke-virtual {v0, v1, v2, v3}, Lpenfix/PenFeedback;->lambda$cancelNativeWake$8$penfix-PenFeedback(JZ)V

    return-void
.end method
