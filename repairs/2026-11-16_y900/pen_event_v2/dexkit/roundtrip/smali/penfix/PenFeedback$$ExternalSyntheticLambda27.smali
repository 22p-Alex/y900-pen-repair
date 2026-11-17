.class public final synthetic Lpenfix/PenFeedback$$ExternalSyntheticLambda27;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/PenFeedback;


# direct methods
.method public synthetic constructor <init>(Lpenfix/PenFeedback;)V
    .registers 2

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda27;->f$0:Lpenfix/PenFeedback;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 2

    .line 0
    iget-object v0, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda27;->f$0:Lpenfix/PenFeedback;

    invoke-virtual {v0}, Lpenfix/PenFeedback;->lambda$observedNotification$17$penfix-PenFeedback()V

    return-void
.end method
