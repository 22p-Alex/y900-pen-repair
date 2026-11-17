.class final Lpenfix/PenFeedback$Wake;
.super Ljava/lang/Object;
.source "PenFeedback.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/PenFeedback;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Wake"
.end annotation


# instance fields
.field final deadline:J

.field final epoch:J

.field final factory:Z

.field final handle:I

.field final hidGate:Ljava/util/function/BooleanSupplier;

.field queued:Z

.field final result:Ljava/util/function/Consumer;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/function/Consumer<",
            "Ljava/lang/Boolean;",
            ">;"
        }
    .end annotation
.end field

.field final token:J


# direct methods
.method constructor <init>(JJIJZLjava/util/function/BooleanSupplier;Ljava/util/function/Consumer;)V
    .registers 11
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(JJIJZ",
            "Ljava/util/function/BooleanSupplier;",
            "Ljava/util/function/Consumer<",
            "Ljava/lang/Boolean;",
            ">;)V"
        }
    .end annotation

    .line 70
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 71
    iput-wide p1, p0, Lpenfix/PenFeedback$Wake;->token:J

    iput-wide p3, p0, Lpenfix/PenFeedback$Wake;->epoch:J

    iput p5, p0, Lpenfix/PenFeedback$Wake;->handle:I

    iput-wide p6, p0, Lpenfix/PenFeedback$Wake;->deadline:J

    iput-boolean p8, p0, Lpenfix/PenFeedback$Wake;->factory:Z

    iput-object p9, p0, Lpenfix/PenFeedback$Wake;->hidGate:Ljava/util/function/BooleanSupplier;

    iput-object p10, p0, Lpenfix/PenFeedback$Wake;->result:Ljava/util/function/Consumer;

    .line 72
    return-void
.end method
