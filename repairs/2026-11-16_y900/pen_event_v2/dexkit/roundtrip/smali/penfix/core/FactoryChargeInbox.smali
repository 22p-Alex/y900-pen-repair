.class public final Lpenfix/core/FactoryChargeInbox;
.super Ljava/lang/Object;
.source "FactoryChargeInbox.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/FactoryChargeInbox$Batch;
    }
.end annotation


# instance fields
.field private final capacity:I

.field private final events:Ljava/util/ArrayDeque;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayDeque<",
            "Lpenfix/core/FactoryChargeEvent;",
            ">;"
        }
    .end annotation
.end field

.field private invalidated:Z

.field private last:Lpenfix/core/FactoryChargeEvent;

.field private sequence:J


# direct methods
.method public constructor <init>(I)V
    .registers 4

    .line 17
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 13
    new-instance v0, Ljava/util/ArrayDeque;

    invoke-direct {v0}, Ljava/util/ArrayDeque;-><init>()V

    iput-object v0, p0, Lpenfix/core/FactoryChargeInbox;->events:Ljava/util/ArrayDeque;

    .line 14
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/FactoryChargeInbox;->sequence:J

    .line 17
    const/4 v0, 0x1

    if-lt p1, v0, :cond_14

    iput p1, p0, Lpenfix/core/FactoryChargeInbox;->capacity:I

    return-void

    :cond_14
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string v0, "capacity"

    invoke-direct {p1, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1
.end method


# virtual methods
.method public declared-synchronized drain()Lpenfix/core/FactoryChargeInbox$Batch;
    .registers 5

    monitor-enter p0

    .line 29
    :try_start_1
    new-instance v0, Lpenfix/core/FactoryChargeInbox$Batch;

    iget-boolean v1, p0, Lpenfix/core/FactoryChargeInbox;->invalidated:Z

    new-instance v2, Ljava/util/ArrayList;

    iget-object v3, p0, Lpenfix/core/FactoryChargeInbox;->events:Ljava/util/ArrayDeque;

    invoke-direct {v2, v3}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryChargeInbox$Batch;-><init>(ZLjava/util/List;)V

    iget-object v1, p0, Lpenfix/core/FactoryChargeInbox;->events:Ljava/util/ArrayDeque;

    invoke-virtual {v1}, Ljava/util/ArrayDeque;->clear()V

    const/4 v1, 0x0

    iput-boolean v1, p0, Lpenfix/core/FactoryChargeInbox;->invalidated:Z
    :try_end_17
    .catchall {:try_start_1 .. :try_end_17} :catchall_19

    monitor-exit p0

    return-object v0

    .line 29
    :catchall_19
    move-exception v0

    monitor-exit p0

    throw v0
.end method

.method public declared-synchronized offer(Lpenfix/core/FactoryChargeEvent;)Z
    .registers 8

    monitor-enter p0

    .line 21
    const/4 v0, 0x0

    const/4 v1, 0x1

    if-nez p1, :cond_16

    :try_start_5
    iget-boolean p1, p0, Lpenfix/core/FactoryChargeInbox;->invalidated:Z

    if-nez p1, :cond_a

    move v0, v1

    :cond_a
    iput-boolean v1, p0, Lpenfix/core/FactoryChargeInbox;->invalidated:Z

    iget-object p1, p0, Lpenfix/core/FactoryChargeInbox;->events:Ljava/util/ArrayDeque;

    invoke-virtual {p1}, Ljava/util/ArrayDeque;->clear()V

    const/4 p1, 0x0

    iput-object p1, p0, Lpenfix/core/FactoryChargeInbox;->last:Lpenfix/core/FactoryChargeEvent;
    :try_end_14
    .catchall {:try_start_5 .. :try_end_14} :catchall_48

    monitor-exit p0

    return v0

    .line 22
    :cond_16
    :try_start_16
    iget-wide v2, p1, Lpenfix/core/FactoryChargeEvent;->sequence:J

    iget-wide v4, p0, Lpenfix/core/FactoryChargeInbox;->sequence:J
    :try_end_1a
    .catchall {:try_start_16 .. :try_end_1a} :catchall_48

    cmp-long v2, v2, v4

    if-gtz v2, :cond_20

    monitor-exit p0

    return v0

    .line 23
    :cond_20
    :try_start_20
    iget-wide v2, p1, Lpenfix/core/FactoryChargeEvent;->sequence:J

    iput-wide v2, p0, Lpenfix/core/FactoryChargeInbox;->sequence:J

    .line 24
    iget-object v2, p0, Lpenfix/core/FactoryChargeInbox;->last:Lpenfix/core/FactoryChargeEvent;

    invoke-virtual {p1, v2}, Lpenfix/core/FactoryChargeEvent;->same(Lpenfix/core/FactoryChargeEvent;)Z

    move-result v2
    :try_end_2a
    .catchall {:try_start_20 .. :try_end_2a} :catchall_48

    if-eqz v2, :cond_2e

    monitor-exit p0

    return v0

    .line 25
    :cond_2e
    :try_start_2e
    iget-object v0, p0, Lpenfix/core/FactoryChargeInbox;->events:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->size()I

    move-result v0

    iget v2, p0, Lpenfix/core/FactoryChargeInbox;->capacity:I

    if-lt v0, v2, :cond_3f

    iget-object v0, p0, Lpenfix/core/FactoryChargeInbox;->events:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->clear()V

    iput-boolean v1, p0, Lpenfix/core/FactoryChargeInbox;->invalidated:Z

    .line 26
    :cond_3f
    iget-object v0, p0, Lpenfix/core/FactoryChargeInbox;->events:Ljava/util/ArrayDeque;

    invoke-virtual {v0, p1}, Ljava/util/ArrayDeque;->addLast(Ljava/lang/Object;)V

    iput-object p1, p0, Lpenfix/core/FactoryChargeInbox;->last:Lpenfix/core/FactoryChargeEvent;
    :try_end_46
    .catchall {:try_start_2e .. :try_end_46} :catchall_48

    monitor-exit p0

    return v1

    .line 20
    :catchall_48
    move-exception p1

    monitor-exit p0

    throw p1
.end method
