.class public final Lpenfix/core/OrderedDockPublisher;
.super Ljava/lang/Object;
.source "OrderedDockPublisher.java"

# interfaces
.implements Ljava/lang/AutoCloseable;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/OrderedDockPublisher$Sink;,
        Lpenfix/core/OrderedDockPublisher$Edge;
    }
.end annotation


# static fields
.field private static final FAILURE_RETRY_MS:J = 0x7530L

.field private static final MAX_PENDING:I = 0x10


# instance fields
.field private final clock:Ljava/util/function/LongSupplier;

.field private closed:Z

.field private failedSequence:J

.field private final log:Ljava/util/function/Consumer;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/function/Consumer<",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private final pending:Ljava/util/ArrayDeque;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayDeque<",
            "Lpenfix/core/OrderedDockPublisher$Edge;",
            ">;"
        }
    .end annotation
.end field

.field private requested:I

.field private retryAt:J

.field private sequence:J

.field private final sink:Lpenfix/core/OrderedDockPublisher$Sink;

.field private final worker:Ljava/lang/Thread;


# direct methods
.method public static synthetic $r8$lambda$5kAis2_LXYCuoXoE-fLbPnLlJlY(Lpenfix/core/OrderedDockPublisher;)V
    .registers 1

    invoke-direct {p0}, Lpenfix/core/OrderedDockPublisher;->run()V

    return-void
.end method

.method public constructor <init>(Lpenfix/core/OrderedDockPublisher$Sink;Ljava/util/function/LongSupplier;Ljava/util/function/Consumer;)V
    .registers 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lpenfix/core/OrderedDockPublisher$Sink;",
            "Ljava/util/function/LongSupplier;",
            "Ljava/util/function/Consumer<",
            "Ljava/lang/String;",
            ">;)V"
        }
    .end annotation

    .line 31
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 25
    new-instance v0, Ljava/util/ArrayDeque;

    invoke-direct {v0}, Ljava/util/ArrayDeque;-><init>()V

    iput-object v0, p0, Lpenfix/core/OrderedDockPublisher;->pending:Ljava/util/ArrayDeque;

    .line 28
    const/4 v0, -0x1

    iput v0, p0, Lpenfix/core/OrderedDockPublisher;->requested:I

    .line 29
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/OrderedDockPublisher;->failedSequence:J

    .line 32
    iput-object p1, p0, Lpenfix/core/OrderedDockPublisher;->sink:Lpenfix/core/OrderedDockPublisher$Sink;

    iput-object p2, p0, Lpenfix/core/OrderedDockPublisher;->clock:Ljava/util/function/LongSupplier;

    iput-object p3, p0, Lpenfix/core/OrderedDockPublisher;->log:Ljava/util/function/Consumer;

    .line 33
    new-instance p1, Ljava/lang/Thread;

    new-instance p2, Lpenfix/core/OrderedDockPublisher$$ExternalSyntheticLambda0;

    invoke-direct {p2, p0}, Lpenfix/core/OrderedDockPublisher$$ExternalSyntheticLambda0;-><init>(Lpenfix/core/OrderedDockPublisher;)V

    const-string p3, "pen-native-dock-state"

    invoke-direct {p1, p2, p3}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    iput-object p1, p0, Lpenfix/core/OrderedDockPublisher;->worker:Ljava/lang/Thread;

    .line 34
    iget-object p1, p0, Lpenfix/core/OrderedDockPublisher;->worker:Ljava/lang/Thread;

    const/4 p2, 0x1

    invoke-virtual {p1, p2}, Ljava/lang/Thread;->setDaemon(Z)V

    .line 35
    iget-object p1, p0, Lpenfix/core/OrderedDockPublisher;->worker:Ljava/lang/Thread;

    invoke-virtual {p1}, Ljava/lang/Thread;->start()V

    .line 36
    return-void
.end method

.method private run()V
    .registers 9

    .line 61
    nop

    :goto_1
    :try_start_1
    monitor-enter p0
    :try_end_2
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_2} :catch_f2

    .line 62
    :goto_2
    :try_start_2
    iget-object v0, p0, Lpenfix/core/OrderedDockPublisher;->pending:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_12

    iget-boolean v0, p0, Lpenfix/core/OrderedDockPublisher;->closed:Z

    if-nez v0, :cond_12

    invoke-virtual {p0}, Ljava/lang/Object;->wait()V

    goto :goto_2

    .line 63
    :cond_12
    iget-boolean v0, p0, Lpenfix/core/OrderedDockPublisher;->closed:Z

    if-eqz v0, :cond_18

    monitor-exit p0

    return-void

    .line 64
    :cond_18
    iget-object v0, p0, Lpenfix/core/OrderedDockPublisher;->pending:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->removeFirst()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lpenfix/core/OrderedDockPublisher$Edge;

    .line 65
    monitor-exit p0
    :try_end_21
    .catchall {:try_start_2 .. :try_end_21} :catchall_ef

    .line 66
    nop

    .line 67
    iget-object v1, p0, Lpenfix/core/OrderedDockPublisher;->clock:Ljava/util/function/LongSupplier;

    invoke-interface {v1}, Ljava/util/function/LongSupplier;->getAsLong()J

    move-result-wide v1

    .line 69
    :try_start_28
    iget v3, v0, Lpenfix/core/OrderedDockPublisher$Edge;->value:I

    invoke-static {v3}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v3

    iget-object v4, p0, Lpenfix/core/OrderedDockPublisher;->sink:Lpenfix/core/OrderedDockPublisher$Sink;

    invoke-interface {v4}, Lpenfix/core/OrderedDockPublisher$Sink;->read()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    .line 70
    xor-int/lit8 v3, v3, 0x1

    if-eqz v3, :cond_43

    iget-object v4, p0, Lpenfix/core/OrderedDockPublisher;->sink:Lpenfix/core/OrderedDockPublisher$Sink;

    iget v5, v0, Lpenfix/core/OrderedDockPublisher$Edge;->value:I

    invoke-interface {v4, v5}, Lpenfix/core/OrderedDockPublisher$Sink;->write(I)V

    .line 71
    :cond_43
    monitor-enter p0
    :try_end_44
    .catch Ljava/lang/Exception; {:try_start_28 .. :try_end_44} :catch_aa

    .line 72
    :try_start_44
    iget-boolean v4, p0, Lpenfix/core/OrderedDockPublisher;->closed:Z

    if-eqz v4, :cond_4a

    monitor-exit p0

    return-void

    .line 73
    :cond_4a
    iget-wide v4, p0, Lpenfix/core/OrderedDockPublisher;->failedSequence:J

    iget-wide v6, v0, Lpenfix/core/OrderedDockPublisher$Edge;->sequence:J

    cmp-long v4, v4, v6

    if-nez v4, :cond_56

    const-wide/16 v4, -0x1

    iput-wide v4, p0, Lpenfix/core/OrderedDockPublisher;->failedSequence:J

    .line 74
    :cond_56
    monitor-exit p0
    :try_end_57
    .catchall {:try_start_44 .. :try_end_57} :catchall_a7

    .line 75
    :try_start_57
    iget-object v4, p0, Lpenfix/core/OrderedDockPublisher;->log:Ljava/util/function/Consumer;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "NATIVE_DOCK_PUBLISHED dock="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget v6, v0, Lpenfix/core/OrderedDockPublisher$Edge;->value:I

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " changed="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, " observed_at="

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v5, v0, Lpenfix/core/OrderedDockPublisher$Edge;->observedAt:J

    invoke-virtual {v3, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, " queue_age_ms="

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v5, v0, Lpenfix/core/OrderedDockPublisher$Edge;->observedAt:J

    sub-long v5, v1, v5

    invoke-virtual {v3, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v5, " elapsed_ms="

    invoke-virtual {v3, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v5, p0, Lpenfix/core/OrderedDockPublisher;->clock:Ljava/util/function/LongSupplier;

    .line 77
    invoke-interface {v5}, Ljava/util/function/LongSupplier;->getAsLong()J

    move-result-wide v5

    sub-long/2addr v5, v1

    invoke-virtual {v3, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 75
    invoke-interface {v4, v1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V
    :try_end_a6
    .catch Ljava/lang/Exception; {:try_start_57 .. :try_end_a6} :catch_aa

    .line 88
    goto :goto_ea

    .line 74
    :catchall_a7
    move-exception v1

    :try_start_a8
    monitor-exit p0
    :try_end_a9
    .catchall {:try_start_a8 .. :try_end_a9} :catchall_a7

    :try_start_a9
    throw v1
    :try_end_aa
    .catch Ljava/lang/Exception; {:try_start_a9 .. :try_end_aa} :catch_aa

    .line 78
    :catch_aa
    move-exception v1

    .line 79
    monitor-enter p0

    .line 80
    :try_start_ac
    iget-boolean v2, p0, Lpenfix/core/OrderedDockPublisher;->closed:Z

    if-eqz v2, :cond_b2

    monitor-exit p0

    return-void

    .line 81
    :cond_b2
    iget-wide v2, p0, Lpenfix/core/OrderedDockPublisher;->sequence:J

    iget-wide v4, v0, Lpenfix/core/OrderedDockPublisher$Edge;->sequence:J

    cmp-long v2, v2, v4

    if-nez v2, :cond_c9

    .line 82
    iget-wide v2, v0, Lpenfix/core/OrderedDockPublisher$Edge;->sequence:J

    iput-wide v2, p0, Lpenfix/core/OrderedDockPublisher;->failedSequence:J

    .line 83
    iget-object v0, p0, Lpenfix/core/OrderedDockPublisher;->clock:Ljava/util/function/LongSupplier;

    invoke-interface {v0}, Ljava/util/function/LongSupplier;->getAsLong()J

    move-result-wide v2

    const-wide/16 v4, 0x7530

    add-long/2addr v2, v4

    iput-wide v2, p0, Lpenfix/core/OrderedDockPublisher;->retryAt:J

    .line 85
    :cond_c9
    monitor-exit p0
    :try_end_ca
    .catchall {:try_start_ac .. :try_end_ca} :catchall_ec

    .line 86
    iget-object v0, p0, Lpenfix/core/OrderedDockPublisher;->log:Ljava/util/function/Consumer;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "NATIVE_DOCK_PUBLISH_FAILED retry_ms=30000 error="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    .line 87
    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    .line 86
    invoke-interface {v0, v1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 89
    :goto_ea
    goto/16 :goto_1

    .line 85
    :catchall_ec
    move-exception v0

    :try_start_ed
    monitor-exit p0
    :try_end_ee
    .catchall {:try_start_ed .. :try_end_ee} :catchall_ec

    throw v0

    .line 65
    :catchall_ef
    move-exception v0

    :try_start_f0
    monitor-exit p0
    :try_end_f1
    .catchall {:try_start_f0 .. :try_end_f1} :catchall_ef

    :try_start_f1
    throw v0
    :try_end_f2
    .catch Ljava/lang/InterruptedException; {:try_start_f1 .. :try_end_f2} :catch_f2

    .line 66
    :catch_f2
    move-exception v0

    return-void
.end method


# virtual methods
.method public close()V
    .registers 2

    .line 93
    monitor-enter p0

    .line 94
    :try_start_1
    iget-boolean v0, p0, Lpenfix/core/OrderedDockPublisher;->closed:Z

    if-eqz v0, :cond_7

    monitor-exit p0

    return-void

    .line 95
    :cond_7
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/core/OrderedDockPublisher;->closed:Z

    iget-object v0, p0, Lpenfix/core/OrderedDockPublisher;->pending:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->clear()V

    invoke-virtual {p0}, Ljava/lang/Object;->notifyAll()V

    .line 96
    monitor-exit p0
    :try_end_13
    .catchall {:try_start_1 .. :try_end_13} :catchall_19

    .line 98
    iget-object v0, p0, Lpenfix/core/OrderedDockPublisher;->worker:Ljava/lang/Thread;

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    .line 99
    return-void

    .line 96
    :catchall_19
    move-exception v0

    :try_start_1a
    monitor-exit p0
    :try_end_1b
    .catchall {:try_start_1a .. :try_end_1b} :catchall_19

    throw v0
.end method

.method public observe(I)V
    .registers 11

    .line 40
    const/4 v0, 0x1

    if-eqz p1, :cond_6

    if-eq p1, v0, :cond_6

    return-void

    .line 41
    :cond_6
    nop

    .line 42
    monitor-enter p0

    .line 43
    :try_start_8
    iget-boolean v1, p0, Lpenfix/core/OrderedDockPublisher;->closed:Z

    if-eqz v1, :cond_e

    monitor-exit p0

    return-void

    .line 44
    :cond_e
    iget-object v1, p0, Lpenfix/core/OrderedDockPublisher;->clock:Ljava/util/function/LongSupplier;

    invoke-interface {v1}, Ljava/util/function/LongSupplier;->getAsLong()J

    move-result-wide v6

    .line 45
    iget v1, p0, Lpenfix/core/OrderedDockPublisher;->requested:I

    if-ne p1, v1, :cond_28

    iget-wide v1, p0, Lpenfix/core/OrderedDockPublisher;->failedSequence:J

    iget-wide v3, p0, Lpenfix/core/OrderedDockPublisher;->sequence:J

    cmp-long v1, v1, v3

    if-nez v1, :cond_26

    iget-wide v1, p0, Lpenfix/core/OrderedDockPublisher;->retryAt:J

    cmp-long v1, v6, v1

    if-gez v1, :cond_28

    :cond_26
    monitor-exit p0

    return-void

    .line 46
    :cond_28
    iput p1, p0, Lpenfix/core/OrderedDockPublisher;->requested:I

    .line 47
    iget-object v1, p0, Lpenfix/core/OrderedDockPublisher;->pending:Ljava/util/ArrayDeque;

    invoke-virtual {v1}, Ljava/util/ArrayDeque;->size()I

    move-result v1

    const/16 v2, 0x10

    if-lt v1, v2, :cond_3a

    .line 48
    iget-object v1, p0, Lpenfix/core/OrderedDockPublisher;->pending:Ljava/util/ArrayDeque;

    invoke-virtual {v1}, Ljava/util/ArrayDeque;->clear()V

    .line 49
    goto :goto_3b

    .line 47
    :cond_3a
    const/4 v0, 0x0

    .line 51
    :goto_3b
    iget-object v1, p0, Lpenfix/core/OrderedDockPublisher;->pending:Ljava/util/ArrayDeque;

    new-instance v8, Lpenfix/core/OrderedDockPublisher$Edge;

    iget-wide v2, p0, Lpenfix/core/OrderedDockPublisher;->sequence:J

    const-wide/16 v4, 0x1

    add-long/2addr v4, v2

    iput-wide v4, p0, Lpenfix/core/OrderedDockPublisher;->sequence:J

    move-object v2, v8

    move v3, p1

    invoke-direct/range {v2 .. v7}, Lpenfix/core/OrderedDockPublisher$Edge;-><init>(IJJ)V

    invoke-virtual {v1, v8}, Ljava/util/ArrayDeque;->addLast(Ljava/lang/Object;)V

    .line 52
    invoke-virtual {p0}, Ljava/lang/Object;->notifyAll()V

    .line 53
    monitor-exit p0
    :try_end_52
    .catchall {:try_start_8 .. :try_end_52} :catchall_5c

    .line 54
    if-eqz v0, :cond_5b

    iget-object p1, p0, Lpenfix/core/OrderedDockPublisher;->log:Ljava/util/function/Consumer;

    const-string v0, "NATIVE_DOCK_QUEUE_OVERFLOW latest_actual_state_only=1"

    invoke-interface {p1, v0}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 55
    :cond_5b
    return-void

    .line 53
    :catchall_5c
    move-exception p1

    :try_start_5d
    monitor-exit p0
    :try_end_5e
    .catchall {:try_start_5d .. :try_end_5e} :catchall_5c

    throw p1
.end method
