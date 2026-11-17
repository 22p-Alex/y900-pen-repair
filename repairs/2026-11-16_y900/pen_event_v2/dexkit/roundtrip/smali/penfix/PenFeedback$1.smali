.class Lpenfix/PenFeedback$1;
.super Landroid/bluetooth/BluetoothGattCallback;
.source "PenFeedback.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/PenFeedback;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lpenfix/PenFeedback;


# direct methods
.method constructor <init>(Lpenfix/PenFeedback;)V
    .registers 2

    .line 302
    iput-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    invoke-direct {p0}, Landroid/bluetooth/BluetoothGattCallback;-><init>()V

    return-void
.end method


# virtual methods
.method public onCharacteristicChanged(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;)V
    .registers 5

    .line 322
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    invoke-virtual {p2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getValue()[B

    move-result-object v1

    # invokes: Lpenfix/PenFeedback;->observedNotification(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;[B)V
    invoke-static {v0, p1, p2, v1}, Lpenfix/PenFeedback;->access$1200(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;[B)V

    return-void
.end method

.method public onCharacteristicChanged(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;[B)V
    .registers 5

    .line 323
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->observedNotification(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;[B)V
    invoke-static {v0, p1, p2, p3}, Lpenfix/PenFeedback;->access$1200(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;[B)V

    return-void
.end method

.method public onCharacteristicRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .registers 10

    .line 318
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    const/4 v3, 0x0

    invoke-virtual {p2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getValue()[B

    move-result-object v4

    move-object v1, p1

    move-object v2, p2

    move v5, p3

    # invokes: Lpenfix/PenFeedback;->observedRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V
    invoke-static/range {v0 .. v5}, Lpenfix/PenFeedback;->access$1100(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V

    return-void
.end method

.method public onCharacteristicRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;[BI)V
    .registers 11

    .line 319
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    const/4 v3, 0x0

    move-object v1, p1

    move-object v2, p2

    move-object v4, p3

    move v5, p4

    # invokes: Lpenfix/PenFeedback;->observedRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V
    invoke-static/range {v0 .. v5}, Lpenfix/PenFeedback;->access$1100(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V

    return-void
.end method

.method public onCharacteristicWrite(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;I)V
    .registers 5

    .line 317
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v0

    if-ne p1, v0, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;
    invoke-static {p1}, Lpenfix/PenFeedback;->access$900(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Write;

    move-result-object p1

    if-eqz p1, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;
    invoke-static {p1}, Lpenfix/PenFeedback;->access$900(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Write;

    move-result-object p1

    iget-boolean p1, p1, Lpenfix/PenFeedback$Write;->read:Z

    if-nez p1, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;
    invoke-static {p1}, Lpenfix/PenFeedback;->access$900(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Write;

    move-result-object p1

    iget-object p1, p1, Lpenfix/PenFeedback$Write;->ch:Landroid/bluetooth/BluetoothGattCharacteristic;

    if-ne p1, p2, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->done(I)V
    invoke-static {p1, p3}, Lpenfix/PenFeedback;->access$1000(Lpenfix/PenFeedback;I)V

    :cond_29
    return-void
.end method

.method public onConnectionStateChange(Landroid/bluetooth/BluetoothGatt;II)V
    .registers 7

    .line 304
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v0

    if-eq p1, v0, :cond_9

    return-void

    :cond_9
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "CONNECTION status="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " state="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 305
    if-nez p2, :cond_3e

    const/4 v0, 0x2

    if-ne p3, v0, :cond_3e

    invoke-virtual {p1}, Landroid/bluetooth/BluetoothGatt;->discoverServices()Z

    move-result p1

    if-nez p1, :cond_5a

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    const-string p2, "DISCOVERY_REJECTED"

    # invokes: Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V
    invoke-static {p1, p2}, Lpenfix/PenFeedback;->access$100(Lpenfix/PenFeedback;Ljava/lang/String;)V

    goto :goto_5a

    .line 306
    :cond_3e
    if-eqz p3, :cond_42

    if-eqz p2, :cond_5a

    :cond_42
    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "DISCONNECTED "

    invoke-virtual {p3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p3, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    # invokes: Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V
    invoke-static {p1, p2}, Lpenfix/PenFeedback;->access$100(Lpenfix/PenFeedback;Ljava/lang/String;)V

    .line 307
    :cond_5a
    :goto_5a
    return-void
.end method

.method public onDescriptorRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattDescriptor;I)V
    .registers 10

    .line 320
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    const/4 v2, 0x0

    invoke-virtual {p2}, Landroid/bluetooth/BluetoothGattDescriptor;->getValue()[B

    move-result-object v4

    move-object v1, p1

    move-object v3, p2

    move v5, p3

    # invokes: Lpenfix/PenFeedback;->observedRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V
    invoke-static/range {v0 .. v5}, Lpenfix/PenFeedback;->access$1100(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V

    return-void
.end method

.method public onDescriptorRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattDescriptor;I[B)V
    .registers 11

    .line 321
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    const/4 v2, 0x0

    move-object v1, p1

    move-object v3, p2

    move-object v4, p4

    move v5, p3

    # invokes: Lpenfix/PenFeedback;->observedRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V
    invoke-static/range {v0 .. v5}, Lpenfix/PenFeedback;->access$1100(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V

    return-void
.end method

.method public onDescriptorWrite(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattDescriptor;I)V
    .registers 5

    .line 316
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v0

    if-ne p1, v0, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;
    invoke-static {p1}, Lpenfix/PenFeedback;->access$900(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Write;

    move-result-object p1

    if-eqz p1, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;
    invoke-static {p1}, Lpenfix/PenFeedback;->access$900(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Write;

    move-result-object p1

    iget-boolean p1, p1, Lpenfix/PenFeedback$Write;->read:Z

    if-nez p1, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;
    invoke-static {p1}, Lpenfix/PenFeedback;->access$900(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Write;

    move-result-object p1

    iget-object p1, p1, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    if-ne p1, p2, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->done(I)V
    invoke-static {p1, p3}, Lpenfix/PenFeedback;->access$1000(Lpenfix/PenFeedback;I)V

    :cond_29
    return-void
.end method

.method public onServicesDiscovered(Landroid/bluetooth/BluetoothGatt;I)V
    .registers 5

    .line 309
    iget-object v0, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v0

    if-eq p1, v0, :cond_9

    return-void

    .line 310
    :cond_9
    if-eqz p2, :cond_24

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "DISCOVERY_STATUS "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    # invokes: Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V
    invoke-static {p1, p2}, Lpenfix/PenFeedback;->access$100(Lpenfix/PenFeedback;Ljava/lang/String;)V

    return-void

    .line 311
    :cond_24
    iget-object p2, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    const/4 v0, 0x1

    # setter for: Lpenfix/PenFeedback;->servicesReady:Z
    invoke-static {p2, v0}, Lpenfix/PenFeedback;->access$202(Lpenfix/PenFeedback;Z)Z

    .line 312
    iget-object p2, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;
    invoke-static {p2}, Lpenfix/PenFeedback;->access$300(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Wake;

    move-result-object p2

    if-nez p2, :cond_42

    iget-object p2, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonJournal:Lpenfix/core/FactoryCommonJournal;
    invoke-static {p2}, Lpenfix/PenFeedback;->access$400(Lpenfix/PenFeedback;)Lpenfix/core/FactoryCommonJournal;

    move-result-object p2

    invoke-virtual {p2}, Lpenfix/core/FactoryCommonJournal;->load()Lpenfix/core/FactoryCommonJournal$Loaded;

    move-result-object p2

    iget-object p2, p2, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    sget-object v0, Lpenfix/core/FactoryCommonJournal$Kind;->MISSING:Lpenfix/core/FactoryCommonJournal$Kind;

    if-eq p2, v0, :cond_47

    :cond_42
    iget-object p2, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->startCommonOrWake()V
    invoke-static {p2}, Lpenfix/PenFeedback;->access$500(Lpenfix/PenFeedback;)V

    .line 313
    :cond_47
    iget-object p2, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {p2}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object p2

    if-eq p1, p2, :cond_50

    return-void

    .line 314
    :cond_50
    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->feedbackDemand:Z
    invoke-static {p1}, Lpenfix/PenFeedback;->access$600(Lpenfix/PenFeedback;)Z

    move-result p1

    if-eqz p1, :cond_65

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonRecovering:Z
    invoke-static {p1}, Lpenfix/PenFeedback;->access$700(Lpenfix/PenFeedback;)Z

    move-result p1

    if-nez p1, :cond_65

    iget-object p1, p0, Lpenfix/PenFeedback$1;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->initializeFeedback()V
    invoke-static {p1}, Lpenfix/PenFeedback;->access$800(Lpenfix/PenFeedback;)V

    .line 315
    :cond_65
    return-void
.end method
