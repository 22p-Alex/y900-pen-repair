.class final Lpenfix/PenFeedback$Write;
.super Ljava/lang/Object;
.source "PenFeedback.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/PenFeedback;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Write"
.end annotation


# instance fields
.field final bytes:[B

.field final ch:Landroid/bluetooth/BluetoothGattCharacteristic;

.field final commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

.field final descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

.field final effect:Z

.field final preparation:Z

.field final read:Z

.field final type:I

.field final wake:Z


# direct methods
.method constructor <init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZ)V
    .registers 11

    .line 59
    const/4 v5, 0x0

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move v3, p3

    move v4, p4

    invoke-direct/range {v0 .. v5}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZZ)V

    return-void
.end method

.method constructor <init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZZ)V
    .registers 13

    .line 60
    const/4 v6, 0x0

    move-object v0, p0

    move-object v1, p1

    move-object v2, p2

    move v3, p3

    move v4, p4

    move v5, p5

    invoke-direct/range {v0 .. v6}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZZZ)V

    return-void
.end method

.method constructor <init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZZZ)V
    .registers 7

    .line 61
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/PenFeedback$Write;->ch:Landroid/bluetooth/BluetoothGattCharacteristic;

    const/4 p1, 0x0

    iput-object p1, p0, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    iput-object p2, p0, Lpenfix/PenFeedback$Write;->bytes:[B

    iput p3, p0, Lpenfix/PenFeedback$Write;->type:I

    iput-boolean p4, p0, Lpenfix/PenFeedback$Write;->effect:Z

    iput-boolean p5, p0, Lpenfix/PenFeedback$Write;->wake:Z

    iput-boolean p6, p0, Lpenfix/PenFeedback$Write;->preparation:Z

    iput-object p1, p0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    const/4 p1, 0x0

    iput-boolean p1, p0, Lpenfix/PenFeedback$Write;->read:Z

    return-void
.end method

.method constructor <init>(Landroid/bluetooth/BluetoothGattDescriptor;[B)V
    .registers 4

    .line 62
    const/4 v0, 0x0

    invoke-direct {p0, p1, p2, v0}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattDescriptor;[BZ)V

    return-void
.end method

.method constructor <init>(Landroid/bluetooth/BluetoothGattDescriptor;[BZ)V
    .registers 5

    .line 63
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    const/4 v0, 0x0

    iput-object v0, p0, Lpenfix/PenFeedback$Write;->ch:Landroid/bluetooth/BluetoothGattCharacteristic;

    iput-object p1, p0, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    iput-object p2, p0, Lpenfix/PenFeedback$Write;->bytes:[B

    const/4 p1, 0x0

    iput p1, p0, Lpenfix/PenFeedback$Write;->type:I

    iput-boolean p1, p0, Lpenfix/PenFeedback$Write;->effect:Z

    iput-boolean p1, p0, Lpenfix/PenFeedback$Write;->wake:Z

    iput-boolean p3, p0, Lpenfix/PenFeedback$Write;->preparation:Z

    iput-object v0, p0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    iput-boolean p1, p0, Lpenfix/PenFeedback$Write;->read:Z

    return-void
.end method

.method constructor <init>(Lpenfix/core/FactoryCommonLifecycle$Op;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[B)V
    .registers 5

    .line 64
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p2, p0, Lpenfix/PenFeedback$Write;->ch:Landroid/bluetooth/BluetoothGattCharacteristic;

    iput-object p3, p0, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    if-nez p4, :cond_b

    const/4 p2, 0x0

    goto :goto_11

    :cond_b
    invoke-virtual {p4}, [B->clone()Ljava/lang/Object;

    move-result-object p2

    check-cast p2, [B

    :goto_11
    iput-object p2, p0, Lpenfix/PenFeedback$Write;->bytes:[B

    const/4 p2, 0x2

    iput p2, p0, Lpenfix/PenFeedback$Write;->type:I

    const/4 p2, 0x0

    iput-boolean p2, p0, Lpenfix/PenFeedback$Write;->effect:Z

    iput-boolean p2, p0, Lpenfix/PenFeedback$Write;->wake:Z

    iput-boolean p2, p0, Lpenfix/PenFeedback$Write;->preparation:Z

    iput-object p1, p0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-nez p4, :cond_22

    const/4 p2, 0x1

    :cond_22
    iput-boolean p2, p0, Lpenfix/PenFeedback$Write;->read:Z

    return-void
.end method
