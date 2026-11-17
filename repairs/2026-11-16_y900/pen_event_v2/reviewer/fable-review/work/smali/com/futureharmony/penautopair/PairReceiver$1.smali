.class Lcom/futureharmony/penautopair/PairReceiver$1;
.super Ljava/lang/Object;
.source "PairReceiver.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/futureharmony/penautopair/PairReceiver;->onReceive(Landroid/content/Context;Landroid/content/Intent;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/futureharmony/penautopair/PairReceiver;

.field final synthetic val$app:Landroid/content/Context;

.field final synthetic val$fMac:Ljava/lang/String;

.field final synthetic val$fMs:J

.field final synthetic val$fOp:Ljava/lang/String;

.field final synthetic val$pending:Landroid/content/BroadcastReceiver$PendingResult;


# direct methods
.method constructor <init>(Lcom/futureharmony/penautopair/PairReceiver;Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;JLandroid/content/BroadcastReceiver$PendingResult;)V
    .registers 8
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

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 98
    iput-object p2, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$app:Landroid/content/Context;

    iput-object p3, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$fOp:Ljava/lang/String;

    iput-object p4, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$fMac:Ljava/lang/String;

    iput-wide p5, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$fMs:J

    iput-object p7, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$pending:Landroid/content/BroadcastReceiver$PendingResult;

    iput-object p1, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->this$0:Lcom/futureharmony/penautopair/PairReceiver;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 7

    .line 102
    :try_start_0
    iget-object v0, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->this$0:Lcom/futureharmony/penautopair/PairReceiver;

    iget-object v1, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$app:Landroid/content/Context;

    iget-object v2, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$fOp:Ljava/lang/String;

    iget-object v3, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$fMac:Ljava/lang/String;

    iget-wide v4, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$fMs:J

    # invokes: Lcom/futureharmony/penautopair/PairReceiver;->handle(Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;J)V
    invoke-static/range {v0 .. v5}, Lcom/futureharmony/penautopair/PairReceiver;->access$000(Lcom/futureharmony/penautopair/PairReceiver;Landroid/content/Context;Ljava/lang/String;Ljava/lang/String;J)V
    :try_end_d
    .catchall {:try_start_0 .. :try_end_d} :catchall_15

    .line 107
    :try_start_d
    iget-object v0, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$pending:Landroid/content/BroadcastReceiver$PendingResult;

    :goto_f
    invoke-virtual {v0}, Landroid/content/BroadcastReceiver$PendingResult;->finish()V
    :try_end_12
    .catchall {:try_start_d .. :try_end_12} :catchall_13

    .line 110
    goto :goto_3d

    .line 108
    :catchall_13
    move-exception v0

    .line 111
    goto :goto_3d

    .line 103
    :catchall_15
    move-exception v0

    .line 104
    :try_start_16
    const-string v1, "PenAutoPair"

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "ERR op="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v3, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$fOp:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v1, v0}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I
    :try_end_3a
    .catchall {:try_start_16 .. :try_end_3a} :catchall_3e

    .line 107
    :try_start_3a
    iget-object v0, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$pending:Landroid/content/BroadcastReceiver$PendingResult;
    :try_end_3c
    .catchall {:try_start_3a .. :try_end_3c} :catchall_13

    goto :goto_f

    .line 112
    :goto_3d
    return-void

    .line 106
    :catchall_3e
    move-exception v0

    move-object v1, v0

    .line 107
    :try_start_40
    iget-object v0, p0, Lcom/futureharmony/penautopair/PairReceiver$1;->val$pending:Landroid/content/BroadcastReceiver$PendingResult;

    invoke-virtual {v0}, Landroid/content/BroadcastReceiver$PendingResult;->finish()V
    :try_end_45
    .catchall {:try_start_40 .. :try_end_45} :catchall_46

    .line 110
    goto :goto_47

    .line 108
    :catchall_46
    move-exception v0

    .line 111
    :goto_47
    throw v1
.end method
