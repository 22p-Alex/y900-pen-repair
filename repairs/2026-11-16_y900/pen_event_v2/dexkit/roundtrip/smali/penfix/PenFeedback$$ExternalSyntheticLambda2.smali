.class public final synthetic Lpenfix/PenFeedback$$ExternalSyntheticLambda2;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/PenFeedback;

.field public final synthetic f$1:Landroid/bluetooth/BluetoothGatt;

.field public final synthetic f$2:J


# direct methods
.method public synthetic constructor <init>(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;J)V
    .registers 5

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda2;->f$0:Lpenfix/PenFeedback;

    iput-object p2, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda2;->f$1:Landroid/bluetooth/BluetoothGatt;

    iput-wide p3, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda2;->f$2:J

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 5

    .line 0
    iget-object v0, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda2;->f$0:Lpenfix/PenFeedback;

    iget-object v1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda2;->f$1:Landroid/bluetooth/BluetoothGatt;

    iget-wide v2, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda2;->f$2:J

    invoke-virtual {v0, v1, v2, v3}, Lpenfix/PenFeedback;->lambda$closeGatt$25$penfix-PenFeedback(Landroid/bluetooth/BluetoothGatt;J)V

    return-void
.end method
