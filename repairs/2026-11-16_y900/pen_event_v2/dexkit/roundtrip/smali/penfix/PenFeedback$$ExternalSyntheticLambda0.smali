.class public final synthetic Lpenfix/PenFeedback$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/PenFeedback;

.field public final synthetic f$1:Ljava/util/function/Consumer;

.field public final synthetic f$2:J

.field public final synthetic f$3:J

.field public final synthetic f$4:I

.field public final synthetic f$5:J

.field public final synthetic f$6:Z

.field public final synthetic f$7:Ljava/util/function/BooleanSupplier;


# direct methods
.method public synthetic constructor <init>(Lpenfix/PenFeedback;Ljava/util/function/Consumer;JJIJZLjava/util/function/BooleanSupplier;)V
    .registers 12

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$0:Lpenfix/PenFeedback;

    iput-object p2, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$1:Ljava/util/function/Consumer;

    iput-wide p3, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$2:J

    iput-wide p5, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$3:J

    iput p7, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$4:I

    iput-wide p8, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$5:J

    iput-boolean p10, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$6:Z

    iput-object p11, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$7:Ljava/util/function/BooleanSupplier;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 12

    .line 0
    iget-object v0, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$0:Lpenfix/PenFeedback;

    iget-object v1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$1:Ljava/util/function/Consumer;

    iget-wide v2, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$2:J

    iget-wide v4, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$3:J

    iget v6, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$4:I

    iget-wide v7, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$5:J

    iget-boolean v9, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$6:Z

    iget-object v10, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;->f$7:Ljava/util/function/BooleanSupplier;

    invoke-virtual/range {v0 .. v10}, Lpenfix/PenFeedback;->lambda$nativeWake$6$penfix-PenFeedback(Ljava/util/function/Consumer;JJIJZLjava/util/function/BooleanSupplier;)V

    return-void
.end method
