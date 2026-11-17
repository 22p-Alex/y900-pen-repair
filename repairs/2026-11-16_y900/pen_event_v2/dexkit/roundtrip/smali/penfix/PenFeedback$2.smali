.class Lpenfix/PenFeedback$2;
.super Ljava/lang/Object;
.source "PenFeedback.java"

# interfaces
.implements Lpenfix/core/FactoryCommonLifecycle$Port;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lpenfix/PenFeedback;->startCommonOrWake()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lpenfix/PenFeedback;

.field final synthetic val$descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

.field final synthetic val$owner:Landroid/bluetooth/BluetoothGatt;

.field final synthetic val$session:J


# direct methods
.method constructor <init>(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;JLandroid/bluetooth/BluetoothGattDescriptor;)V
    .registers 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 356
    iput-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    iput-object p2, p0, Lpenfix/PenFeedback$2;->val$owner:Landroid/bluetooth/BluetoothGatt;

    iput-wide p3, p0, Lpenfix/PenFeedback$2;->val$session:J

    iput-object p5, p0, Lpenfix/PenFeedback$2;->val$descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public beforeEnableReadback()V
    .registers 6

    .line 373
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$300(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Wake;

    move-result-object v0

    .line 374
    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {v1}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v1

    iget-object v2, p0, Lpenfix/PenFeedback$2;->val$owner:Landroid/bluetooth/BluetoothGatt;

    if-ne v1, v2, :cond_7b

    iget-wide v1, p0, Lpenfix/PenFeedback$2;->val$session:J

    iget-object v3, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonSession:J
    invoke-static {v3}, Lpenfix/PenFeedback;->access$1300(Lpenfix/PenFeedback;)J

    move-result-wide v3

    cmp-long v1, v1, v3

    if-nez v1, :cond_7b

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gattClosing:Z
    invoke-static {v1}, Lpenfix/PenFeedback;->access$1800(Lpenfix/PenFeedback;)Z

    move-result v1

    if-nez v1, :cond_7b

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->hardClosing:Z
    invoke-static {v1}, Lpenfix/PenFeedback;->access$1900(Lpenfix/PenFeedback;)Z

    move-result v1

    if-nez v1, :cond_7b

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->closed:Z
    invoke-static {v1}, Lpenfix/PenFeedback;->access$2000(Lpenfix/PenFeedback;)Z

    move-result v1

    if-nez v1, :cond_7b

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonRecovering:Z
    invoke-static {v1}, Lpenfix/PenFeedback;->access$700(Lpenfix/PenFeedback;)Z

    move-result v1

    if-nez v1, :cond_7b

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    .line 375
    # getter for: Lpenfix/PenFeedback;->feedbackDemand:Z
    invoke-static {v1}, Lpenfix/PenFeedback;->access$600(Lpenfix/PenFeedback;)Z

    move-result v1

    if-nez v1, :cond_7b

    if-eqz v0, :cond_7b

    iget-boolean v1, v0, Lpenfix/PenFeedback$Wake;->factory:Z

    if-eqz v1, :cond_7b

    iget-boolean v1, v0, Lpenfix/PenFeedback$Wake;->queued:Z

    if-nez v1, :cond_7b

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->wakeGate(Lpenfix/PenFeedback$Wake;)Z
    invoke-static {v1, v0}, Lpenfix/PenFeedback;->access$2100(Lpenfix/PenFeedback;Lpenfix/PenFeedback$Wake;)Z

    move-result v1

    if-nez v1, :cond_57

    goto :goto_7b

    .line 376
    :cond_57
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "NATIVE_WAKE_PRIORITY generation="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-wide v2, v0, Lpenfix/PenFeedback$Wake;->token:J

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " source=CCCD_ENABLE_CALLBACK readback_pending=1 new_commands=0"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback$2;->log(Ljava/lang/String;)V

    .line 377
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->queueWake()V
    invoke-static {v0}, Lpenfix/PenFeedback;->access$2200(Lpenfix/PenFeedback;)V

    .line 378
    return-void

    .line 375
    :cond_7b
    :goto_7b
    return-void
.end method

.method public clearPending()Z
    .registers 4

    .line 366
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonJournal:Lpenfix/core/FactoryCommonJournal;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$400(Lpenfix/PenFeedback;)Lpenfix/core/FactoryCommonJournal;

    move-result-object v0

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->pendingRecord:Lpenfix/core/FactoryCommonLifecycle$Pending;
    invoke-static {v1}, Lpenfix/PenFeedback;->access$1600(Lpenfix/PenFeedback;)Lpenfix/core/FactoryCommonLifecycle$Pending;

    move-result-object v1

    invoke-virtual {v0, v1}, Lpenfix/core/FactoryCommonJournal;->clear(Lpenfix/core/FactoryCommonLifecycle$Pending;)Z

    move-result v0

    if-eqz v0, :cond_18

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    const/4 v2, 0x0

    # setter for: Lpenfix/PenFeedback;->pendingRecord:Lpenfix/core/FactoryCommonLifecycle$Pending;
    invoke-static {v1, v2}, Lpenfix/PenFeedback;->access$1602(Lpenfix/PenFeedback;Lpenfix/core/FactoryCommonLifecycle$Pending;)Lpenfix/core/FactoryCommonLifecycle$Pending;

    :cond_18
    return v0
.end method

.method public enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V
    .registers 8

    .line 359
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v0

    iget-object v1, p0, Lpenfix/PenFeedback$2;->val$owner:Landroid/bluetooth/BluetoothGatt;

    if-ne v0, v1, :cond_4c

    iget-wide v0, p0, Lpenfix/PenFeedback$2;->val$session:J

    iget-object v2, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonSession:J
    invoke-static {v2}, Lpenfix/PenFeedback;->access$1300(Lpenfix/PenFeedback;)J

    move-result-wide v2

    cmp-long v0, v0, v2

    if-eqz v0, :cond_17

    goto :goto_4c

    .line 360
    :cond_17
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-eq p1, v0, :cond_21

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-eq p1, v0, :cond_21

    const/4 v0, 0x1

    goto :goto_22

    :cond_21
    const/4 v0, 0x0

    .line 361
    :goto_22
    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;
    invoke-static {v1}, Lpenfix/PenFeedback;->access$1500(Lpenfix/PenFeedback;)Ljava/util/ArrayDeque;

    move-result-object v1

    new-instance v2, Lpenfix/PenFeedback$Write;

    const/4 v3, 0x0

    if-eqz v0, :cond_2f

    move-object v4, v3

    goto :goto_35

    :cond_2f
    iget-object v4, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;
    invoke-static {v4}, Lpenfix/PenFeedback;->access$1400(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v4

    :goto_35
    if-eqz v0, :cond_39

    iget-object v3, p0, Lpenfix/PenFeedback$2;->val$descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    :cond_39
    invoke-direct {v2, p1, v4, v3, p2}, Lpenfix/PenFeedback$Write;-><init>(Lpenfix/core/FactoryCommonLifecycle$Op;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[B)V

    invoke-virtual {v1, v2}, Ljava/util/ArrayDeque;->addFirst(Ljava/lang/Object;)V

    .line 362
    iget-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    iget-object p1, p1, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance p2, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda1;

    invoke-direct {p2, p0}, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda1;-><init>(Lpenfix/PenFeedback$2;)V

    invoke-virtual {p1, p2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 363
    return-void

    .line 359
    :cond_4c
    :goto_4c
    return-void
.end method

.method public finished(Z)V
    .registers 5

    .line 386
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "COMMON_OWNER_FINISHED session="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v1, p0, Lpenfix/PenFeedback$2;->val$session:J

    invoke-virtual {v0, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " restored="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback$2;->log(Ljava/lang/String;)V

    .line 387
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v0

    iget-object v1, p0, Lpenfix/PenFeedback$2;->val$owner:Landroid/bluetooth/BluetoothGatt;

    if-ne v0, v1, :cond_94

    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->hardClosing:Z
    invoke-static {v0}, Lpenfix/PenFeedback;->access$1900(Lpenfix/PenFeedback;)Z

    move-result v0

    if-eqz v0, :cond_35

    goto :goto_94

    .line 388
    :cond_35
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$1400(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v0

    const/4 v1, 0x0

    if-eqz v0, :cond_4b

    :try_start_3e
    iget-object v0, p0, Lpenfix/PenFeedback$2;->val$owner:Landroid/bluetooth/BluetoothGatt;

    iget-object v2, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;
    invoke-static {v2}, Lpenfix/PenFeedback;->access$1400(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v2

    invoke-virtual {v0, v2, v1}, Landroid/bluetooth/BluetoothGatt;->setCharacteristicNotification(Landroid/bluetooth/BluetoothGattCharacteristic;Z)Z
    :try_end_49
    .catch Ljava/lang/Exception; {:try_start_3e .. :try_end_49} :catch_4a

    goto :goto_4b

    :catch_4a
    move-exception v0

    .line 389
    :cond_4b
    :goto_4b
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gattClosing:Z
    invoke-static {v0}, Lpenfix/PenFeedback;->access$1800(Lpenfix/PenFeedback;)Z

    move-result v0

    if-eqz v0, :cond_5b

    iget-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    const-string v0, "RESTORE_FINISHED"

    # invokes: Lpenfix/PenFeedback;->hardCloseGatt(Ljava/lang/String;)V
    invoke-static {p1, v0}, Lpenfix/PenFeedback;->access$2400(Lpenfix/PenFeedback;Ljava/lang/String;)V

    return-void

    .line 390
    :cond_5b
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonRecovering:Z
    invoke-static {v0}, Lpenfix/PenFeedback;->access$700(Lpenfix/PenFeedback;)Z

    move-result v0

    if-eqz v0, :cond_87

    .line 391
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # setter for: Lpenfix/PenFeedback;->commonRecovering:Z
    invoke-static {v0, v1}, Lpenfix/PenFeedback;->access$702(Lpenfix/PenFeedback;Z)Z

    .line 392
    if-eqz p1, :cond_82

    iget-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    const/4 v0, 0x0

    # setter for: Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;
    invoke-static {p1, v0}, Lpenfix/PenFeedback;->access$2502(Lpenfix/PenFeedback;Lpenfix/core/FactoryCommonLifecycle;)Lpenfix/core/FactoryCommonLifecycle;

    iget-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # setter for: Lpenfix/PenFeedback;->commonAttempted:Z
    invoke-static {p1, v1}, Lpenfix/PenFeedback;->access$2602(Lpenfix/PenFeedback;Z)Z

    iget-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    iget-object p1, p1, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda5;

    invoke-direct {v0, p0}, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda5;-><init>(Lpenfix/PenFeedback$2;)V

    invoke-virtual {p1, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    goto :goto_87

    .line 393
    :cond_82
    iget-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->queueWake()V
    invoke-static {p1}, Lpenfix/PenFeedback;->access$2200(Lpenfix/PenFeedback;)V

    .line 395
    :cond_87
    :goto_87
    iget-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    iget-object p1, p1, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda6;

    invoke-direct {v0, p0}, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda6;-><init>(Lpenfix/PenFeedback$2;)V

    invoke-virtual {p1, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 396
    return-void

    .line 387
    :cond_94
    :goto_94
    return-void
.end method

.method synthetic lambda$enqueue$0$penfix-PenFeedback$2()V
    .registers 2

    .line 362
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->drain()V
    invoke-static {v0}, Lpenfix/PenFeedback;->access$2700(Lpenfix/PenFeedback;)V

    return-void
.end method

.method synthetic lambda$finished$5$penfix-PenFeedback$2()V
    .registers 2

    .line 392
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->startCommonOrWake()V
    invoke-static {v0}, Lpenfix/PenFeedback;->access$500(Lpenfix/PenFeedback;)V

    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->feedbackDemand:Z
    invoke-static {v0}, Lpenfix/PenFeedback;->access$600(Lpenfix/PenFeedback;)Z

    move-result v0

    if-eqz v0, :cond_12

    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->initializeFeedback()V
    invoke-static {v0}, Lpenfix/PenFeedback;->access$800(Lpenfix/PenFeedback;)V

    :cond_12
    return-void
.end method

.method synthetic lambda$finished$6$penfix-PenFeedback$2()V
    .registers 2

    .line 395
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->drain()V
    invoke-static {v0}, Lpenfix/PenFeedback;->access$2700(Lpenfix/PenFeedback;)V

    return-void
.end method

.method synthetic lambda$later$1$penfix-PenFeedback$2(Landroid/bluetooth/BluetoothGatt;JLjava/lang/Runnable;)V
    .registers 7

    .line 364
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v0

    if-ne v0, p1, :cond_15

    iget-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonSession:J
    invoke-static {p1}, Lpenfix/PenFeedback;->access$1300(Lpenfix/PenFeedback;)J

    move-result-wide v0

    cmp-long p1, p2, v0

    if-nez p1, :cond_15

    invoke-interface {p4}, Ljava/lang/Runnable;->run()V

    :cond_15
    return-void
.end method

.method synthetic lambda$ready$2$penfix-PenFeedback$2()V
    .registers 2

    .line 383
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->maybeSyncScreen()V
    invoke-static {v0}, Lpenfix/PenFeedback;->access$2800(Lpenfix/PenFeedback;)V

    return-void
.end method

.method synthetic lambda$ready$3$penfix-PenFeedback$2()V
    .registers 2

    .line 383
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->initializeFeedback()V
    invoke-static {v0}, Lpenfix/PenFeedback;->access$800(Lpenfix/PenFeedback;)V

    return-void
.end method

.method synthetic lambda$ready$4$penfix-PenFeedback$2()V
    .registers 2

    .line 383
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->maybeSyncScreen()V
    invoke-static {v0}, Lpenfix/PenFeedback;->access$2800(Lpenfix/PenFeedback;)V

    return-void
.end method

.method public later(Ljava/lang/Runnable;J)V
    .registers 12

    .line 364
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    iget-object v0, v0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    iget-object v3, p0, Lpenfix/PenFeedback$2;->val$owner:Landroid/bluetooth/BluetoothGatt;

    iget-wide v4, p0, Lpenfix/PenFeedback$2;->val$session:J

    new-instance v7, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;

    move-object v1, v7

    move-object v2, p0

    move-object v6, p1

    invoke-direct/range {v1 .. v6}, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda0;-><init>(Lpenfix/PenFeedback$2;Landroid/bluetooth/BluetoothGatt;JLjava/lang/Runnable;)V

    invoke-virtual {v0, v7, p2, p3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    return-void
.end method

.method public log(Ljava/lang/String;)V
    .registers 3

    .line 397
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    invoke-virtual {v0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    return-void
.end method

.method public now()J
    .registers 3

    .line 357
    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v0

    return-wide v0
.end method

.method public persist(Lpenfix/core/FactoryCommonLifecycle$Pending;)Z
    .registers 4

    .line 365
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonJournal:Lpenfix/core/FactoryCommonJournal;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$400(Lpenfix/PenFeedback;)Lpenfix/core/FactoryCommonJournal;

    move-result-object v0

    invoke-virtual {v0, p1}, Lpenfix/core/FactoryCommonJournal;->store(Lpenfix/core/FactoryCommonLifecycle$Pending;)Z

    move-result v0

    if-eqz v0, :cond_12

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # setter for: Lpenfix/PenFeedback;->pendingRecord:Lpenfix/core/FactoryCommonLifecycle$Pending;
    invoke-static {v1, p1}, Lpenfix/PenFeedback;->access$1602(Lpenfix/PenFeedback;Lpenfix/core/FactoryCommonLifecycle$Pending;)Lpenfix/core/FactoryCommonLifecycle$Pending;

    goto :goto_17

    :cond_12
    const-string p1, "COMMON_JOURNAL_SAVE_FAILED"

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback$2;->log(Ljava/lang/String;)V

    :goto_17
    return v0
.end method

.method public ready(Z)V
    .registers 6

    .line 380
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;
    invoke-static {v0}, Lpenfix/PenFeedback;->access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v0

    iget-object v1, p0, Lpenfix/PenFeedback$2;->val$owner:Landroid/bluetooth/BluetoothGatt;

    if-ne v0, v1, :cond_5e

    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->gattClosing:Z
    invoke-static {v0}, Lpenfix/PenFeedback;->access$1800(Lpenfix/PenFeedback;)Z

    move-result v0

    if-nez v0, :cond_5e

    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->hardClosing:Z
    invoke-static {v0}, Lpenfix/PenFeedback;->access$1900(Lpenfix/PenFeedback;)Z

    move-result v0

    if-nez v0, :cond_5e

    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->closed:Z
    invoke-static {v0}, Lpenfix/PenFeedback;->access$2000(Lpenfix/PenFeedback;)Z

    move-result v0

    if-nez v0, :cond_5e

    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->commonRecovering:Z
    invoke-static {v0}, Lpenfix/PenFeedback;->access$700(Lpenfix/PenFeedback;)Z

    move-result v0

    if-eqz v0, :cond_2b

    goto :goto_5e

    .line 381
    :cond_2b
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->queueWake()V
    invoke-static {v0}, Lpenfix/PenFeedback;->access$2200(Lpenfix/PenFeedback;)V

    .line 382
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->feedbackDemand:Z
    invoke-static {v0}, Lpenfix/PenFeedback;->access$600(Lpenfix/PenFeedback;)Z

    move-result v0

    iget-object v1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # getter for: Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;
    invoke-static {v1}, Lpenfix/PenFeedback;->access$2300(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Wake;

    move-result-object v1

    if-eqz v1, :cond_40

    const/4 v1, 0x1

    goto :goto_41

    :cond_40
    const/4 v1, 0x0

    :goto_41
    new-instance v2, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda2;

    invoke-direct {v2, p0}, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda2;-><init>(Lpenfix/PenFeedback$2;)V

    new-instance v3, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda3;

    invoke-direct {v3, p0}, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda3;-><init>(Lpenfix/PenFeedback$2;)V

    invoke-static {p1, v0, v1, v2, v3}, Lpenfix/core/WakePreparationOrder;->afterSubscription(ZZZLjava/lang/Runnable;Ljava/lang/Runnable;)Z

    move-result p1

    if-nez p1, :cond_5d

    .line 383
    iget-object p1, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    iget-object p1, p1, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v0, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda4;

    invoke-direct {v0, p0}, Lpenfix/PenFeedback$2$$ExternalSyntheticLambda4;-><init>(Lpenfix/PenFeedback$2;)V

    invoke-virtual {p1, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 384
    :cond_5d
    return-void

    .line 380
    :cond_5e
    :goto_5e
    return-void
.end method

.method public screenPermitted(ZZ)Z
    .registers 4

    .line 367
    iget-object v0, p0, Lpenfix/PenFeedback$2;->this$0:Lpenfix/PenFeedback;

    # invokes: Lpenfix/PenFeedback;->factoryScreenGate(ZZ)Z
    invoke-static {v0, p1, p2}, Lpenfix/PenFeedback;->access$1700(Lpenfix/PenFeedback;ZZ)Z

    move-result p1

    return p1
.end method
