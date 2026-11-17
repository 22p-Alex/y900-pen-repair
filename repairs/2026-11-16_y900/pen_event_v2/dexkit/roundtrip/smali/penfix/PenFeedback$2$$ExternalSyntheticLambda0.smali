.class public final synthetic Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/PenFeedback$2;

.field public final synthetic f$1:Landroid/bluetooth/BluetoothGatt;

.field public final synthetic f$2:J

.field public final synthetic f$3:Ljava/lang/Runnable;


# direct methods
.method public synthetic constructor <init>(Lpenfix/PenFeedback$2;Landroid/bluetooth/BluetoothGatt;JLjava/lang/Runnable;)V
    .registers 6

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;->f$0:Lpenfix/PenFeedback$2;

    iput-object p2, p0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;->f$1:Landroid/bluetooth/BluetoothGatt;

    iput-wide p3, p0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;->f$2:J

    iput-object p5, p0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;->f$3:Ljava/lang/Runnable;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 6

    .line 0
    iget-object v0, p0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;->f$0:Lpenfix/PenFeedback$2;

    iget-object v1, p0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;->f$1:Landroid/bluetooth/BluetoothGatt;

    iget-wide v2, p0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;->f$2:J

    iget-object v4, p0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;->f$3:Ljava/lang/Runnable;

    invoke-virtual {v0, v1, v2, v3, v4}, Lpenfix/PenFeedback$2;->lambda$later$1$penfix-PenFeedback$2(Landroid/bluetooth/BluetoothGatt;JLjava/lang/Runnable;)V

    return-void
.end method
