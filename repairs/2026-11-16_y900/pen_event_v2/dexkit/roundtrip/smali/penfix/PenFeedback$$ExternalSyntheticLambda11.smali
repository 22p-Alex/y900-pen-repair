.class public final synthetic Lpenfix/PenFeedback$$ExternalSyntheticLambda11;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/PenFeedback;

.field public final synthetic f$1:J

.field public final synthetic f$2:Landroid/bluetooth/BluetoothGatt;

.field public final synthetic f$3:J


# direct methods
.method public synthetic constructor <init>(Lpenfix/PenFeedback;JLandroid/bluetooth/BluetoothGatt;J)V
    .registers 7

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;->f$0:Lpenfix/PenFeedback;

    iput-wide p2, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;->f$1:J

    iput-object p4, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;->f$2:Landroid/bluetooth/BluetoothGatt;

    iput-wide p5, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;->f$3:J

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 7

    .line 0
    iget-object v0, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;->f$0:Lpenfix/PenFeedback;

    iget-wide v1, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;->f$1:J

    iget-object v3, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;->f$2:Landroid/bluetooth/BluetoothGatt;

    iget-wide v4, p0, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;->f$3:J

    invoke-virtual/range {v0 .. v5}, Lpenfix/PenFeedback;->lambda$armCommonRestore$18$penfix-PenFeedback(JLandroid/bluetooth/BluetoothGatt;J)V

    return-void
.end method
