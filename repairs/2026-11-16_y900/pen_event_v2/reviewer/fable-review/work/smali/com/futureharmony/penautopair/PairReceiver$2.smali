.class Lcom/futureharmony/penautopair/PairReceiver$2;
.super Landroid/bluetooth/le/ScanCallback;
.source "PairReceiver.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/futureharmony/penautopair/PairReceiver;->scanAndBond(Landroid/bluetooth/BluetoothAdapter;Ljava/lang/String;J)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/futureharmony/penautopair/PairReceiver;

.field final synthetic val$done:Ljava/util/concurrent/atomic/AtomicBoolean;

.field final synthetic val$hintHex:Ljava/lang/String;

.field final synthetic val$hintTail:Ljava/lang/String;

.field final synthetic val$lock:Ljava/lang/Object;

.field final synthetic val$seen:Ljava/util/concurrent/atomic/AtomicInteger;


# direct methods
.method constructor <init>(Lcom/futureharmony/penautopair/PairReceiver;Ljava/util/concurrent/atomic/AtomicInteger;Ljava/lang/String;Ljava/lang/String;Ljava/util/concurrent/atomic/AtomicBoolean;Ljava/lang/Object;)V
    .registers 7
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010,
            0x1010,
            0x1010,
            0x1010,
            0x1010
        }
        names = {
            null,
            null,
            null,
            null,
            null,
            null
        }
    .end annotation

    .line 258
    iput-object p2, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$seen:Ljava/util/concurrent/atomic/AtomicInteger;

    iput-object p3, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$hintHex:Ljava/lang/String;

    iput-object p4, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$hintTail:Ljava/lang/String;

    iput-object p5, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$done:Ljava/util/concurrent/atomic/AtomicBoolean;

    iput-object p6, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$lock:Ljava/lang/Object;

    iput-object p1, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->this$0:Lcom/futureharmony/penautopair/PairReceiver;

    invoke-direct {p0}, Landroid/bluetooth/le/ScanCallback;-><init>()V

    return-void
.end method


# virtual methods
.method public onScanFailed(I)V
    .registers 5

    .line 308
    const-string v0, "PenAutoPair"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "scan_failed="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {v0, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 309
    iget-object p1, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$done:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    .line 310
    iget-object p1, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$lock:Ljava/lang/Object;

    monitor-enter p1

    .line 311
    :try_start_21
    iget-object v0, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$lock:Ljava/lang/Object;

    invoke-virtual {v0}, Ljava/lang/Object;->notifyAll()V

    .line 312
    monitor-exit p1

    .line 313
    return-void

    .line 312
    :catchall_28
    move-exception v0

    monitor-exit p1
    :try_end_2a
    .catchall {:try_start_21 .. :try_end_2a} :catchall_28

    throw v0
.end method

.method public onScanResult(ILandroid/bluetooth/le/ScanResult;)V
    .registers 10

    .line 261
    if-nez p2, :cond_3

    .line 262
    return-void

    .line 264
    :cond_3
    invoke-virtual {p2}, Landroid/bluetooth/le/ScanResult;->getDevice()Landroid/bluetooth/BluetoothDevice;

    move-result-object p1

    .line 265
    if-nez p1, :cond_a

    .line 266
    return-void

    .line 268
    :cond_a
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;

    move-result-object v0

    .line 269
    iget-object v1, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->this$0:Lcom/futureharmony/penautopair/PairReceiver;

    # invokes: Lcom/futureharmony/penautopair/PairReceiver;->safeName(Landroid/bluetooth/BluetoothDevice;Landroid/bluetooth/le/ScanResult;)Ljava/lang/String;
    invoke-static {v1, p1, p2}, Lcom/futureharmony/penautopair/PairReceiver;->access$100(Lcom/futureharmony/penautopair/PairReceiver;Landroid/bluetooth/BluetoothDevice;Landroid/bluetooth/le/ScanResult;)Ljava/lang/String;

    move-result-object v1

    .line 270
    # invokes: Lcom/futureharmony/penautopair/PairReceiver;->rawHex(Landroid/bluetooth/le/ScanResult;)Ljava/lang/String;
    invoke-static {p2}, Lcom/futureharmony/penautopair/PairReceiver;->access$200(Landroid/bluetooth/le/ScanResult;)Ljava/lang/String;

    move-result-object v2

    .line 271
    iget-object v3, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$seen:Ljava/util/concurrent/atomic/AtomicInteger;

    invoke-virtual {v3}, Ljava/util/concurrent/atomic/AtomicInteger;->incrementAndGet()I

    move-result v3

    .line 275
    const/16 v4, 0x28

    if-gt v3, v4, :cond_6c

    .line 276
    const-string v4, "PenAutoPair"

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "result#"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, " "

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, " name="

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, " rssi="

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    .line 277
    invoke-virtual {p2}, Landroid/bluetooth/le/ScanResult;->getRssi()I

    move-result p2

    invoke-virtual {v3, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v3, " raw="

    invoke-virtual {p2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const/16 v3, 0x40

    # invokes: Lcom/futureharmony/penautopair/PairReceiver;->shorten(Ljava/lang/String;I)Ljava/lang/String;
    invoke-static {v2, v3}, Lcom/futureharmony/penautopair/PairReceiver;->access$300(Ljava/lang/String;I)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 276
    invoke-static {v4, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 279
    :cond_6c
    iget-object p2, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$hintHex:Ljava/lang/String;

    const/4 v3, 0x1

    const/4 v4, 0x0

    if-eqz p2, :cond_80

    iget-object p2, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$hintHex:Ljava/lang/String;

    # invokes: Lcom/futureharmony/penautopair/PairReceiver;->normMac(Ljava/lang/String;)Ljava/lang/String;
    invoke-static {v0}, Lcom/futureharmony/penautopair/PairReceiver;->access$400(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {p2, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_80

    move p2, v3

    goto :goto_81

    :cond_80
    move p2, v4

    .line 280
    :goto_81
    if-eqz v1, :cond_8d

    const-string v5, "Lenovo Tab Pen"

    invoke-virtual {v1, v5}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v5

    if-eqz v5, :cond_8d

    move v5, v3

    goto :goto_8e

    :cond_8d
    move v5, v4

    .line 284
    :goto_8e
    iget-object v6, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$hintHex:Ljava/lang/String;

    if-eqz v6, :cond_aa

    if-eqz v2, :cond_aa

    iget-object v6, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$hintHex:Ljava/lang/String;

    .line 285
    invoke-virtual {v2, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v6

    if-nez v6, :cond_a8

    iget-object v6, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$hintTail:Ljava/lang/String;

    if-eqz v6, :cond_aa

    iget-object v6, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$hintTail:Ljava/lang/String;

    .line 286
    invoke-virtual {v2, v6}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v2

    if-eqz v2, :cond_aa

    :cond_a8
    move v2, v3

    goto :goto_ab

    :cond_aa
    move v2, v4

    .line 287
    :goto_ab
    if-nez p2, :cond_b2

    if-nez v5, :cond_b2

    if-nez v2, :cond_b2

    .line 288
    return-void

    .line 290
    :cond_b2
    iget-object v2, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$done:Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-virtual {v2, v4, v3}, Ljava/util/concurrent/atomic/AtomicBoolean;->compareAndSet(ZZ)Z

    move-result v2

    if-nez v2, :cond_bb

    .line 291
    return-void

    .line 293
    :cond_bb
    const-string v2, "PenAutoPair"

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "found "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " name="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, " bond="

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getBondState()I

    move-result v3

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, " by="

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    .line 294
    if-eqz p2, :cond_ef

    const-string p2, "mac"

    goto :goto_f6

    :cond_ef
    if-eqz v5, :cond_f4

    const-string p2, "name"

    goto :goto_f6

    :cond_f4
    const-string p2, "raw"

    :goto_f6
    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 293
    invoke-static {v2, p2}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 296
    :try_start_101
    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->createBond()Z

    move-result p1

    .line 297
    const-string p2, "PenAutoPair"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "createBond="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, " mac="

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_127
    .catchall {:try_start_101 .. :try_end_127} :catchall_128

    .line 300
    goto :goto_141

    .line 298
    :catchall_128
    move-exception p1

    .line 299
    const-string p2, "PenAutoPair"

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "createBond_err "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p2, p1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I

    .line 301
    :goto_141
    iget-object p1, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$lock:Ljava/lang/Object;

    monitor-enter p1

    .line 302
    :try_start_144
    iget-object p2, p0, Lcom/futureharmony/penautopair/PairReceiver$2;->val$lock:Ljava/lang/Object;

    invoke-virtual {p2}, Ljava/lang/Object;->notifyAll()V

    .line 303
    monitor-exit p1

    .line 304
    return-void

    .line 303
    :catchall_14b
    move-exception p2

    monitor-exit p1
    :try_end_14d
    .catchall {:try_start_144 .. :try_end_14d} :catchall_14b

    throw p2
.end method
