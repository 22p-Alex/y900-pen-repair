.class public final Llocal/penfix/compat/FeedbackPolicy$Lease;
.super Ljava/lang/Object;
.source "FeedbackPolicy.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Llocal/penfix/compat/FeedbackPolicy;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Lease"
.end annotation


# instance fields
.field public active:Z

.field public sequence:J

.field public session:J

.field public strokeUntil:J

.field public until:J

.field public writing:Z


# direct methods
.method public constructor <init>()V
    .registers 1

    .line 27
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public accept(JJJJZ)Z
    .registers 14

    .line 31
    cmp-long v0, p3, p1

    const/4 v1, 0x0

    if-gtz v0, :cond_57

    sub-long p3, p1, p3

    const-wide/16 v2, 0x3e8

    cmp-long p3, p3, v2

    if-gtz p3, :cond_57

    const-wide/16 p3, 0x0

    cmp-long v0, p5, p3

    if-lez v0, :cond_57

    cmp-long p3, p7, p3

    if-gtz p3, :cond_18

    goto :goto_57

    .line 32
    :cond_18
    iget-wide p3, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->session:J

    cmp-long p3, p5, p3

    if-ltz p3, :cond_56

    iget-wide p3, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->session:J

    cmp-long p3, p5, p3

    if-nez p3, :cond_2b

    iget-wide p3, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->sequence:J

    cmp-long p3, p7, p3

    if-gtz p3, :cond_2b

    goto :goto_56

    .line 33
    :cond_2b
    iget-wide p3, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->session:J

    cmp-long p3, p5, p3

    if-eqz p3, :cond_34

    if-nez p9, :cond_34

    return v1

    .line 34
    :cond_34
    if-nez p9, :cond_41

    iget-boolean p3, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->active:Z

    if-eqz p3, :cond_40

    iget-wide p3, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->until:J

    cmp-long p3, p1, p3

    if-ltz p3, :cond_41

    :cond_40
    return v1

    .line 35
    :cond_41
    iget-wide p3, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->session:J

    cmp-long p3, p5, p3

    if-eqz p3, :cond_4b

    iput-wide p5, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->session:J

    iput-boolean v1, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    .line 36
    :cond_4b
    iput-wide p7, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->sequence:J

    const/4 p3, 0x1

    iput-boolean p3, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->active:Z

    const-wide/16 p4, 0xdac

    add-long/2addr p1, p4

    iput-wide p1, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->until:J

    return p3

    .line 32
    :cond_56
    :goto_56
    return v1

    .line 31
    :cond_57
    :goto_57
    return v1
.end method

.method public expiredStroke(J)Z
    .registers 5

    .line 43
    iget-boolean v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-eqz v0, :cond_12

    invoke-virtual {p0, p1, p2}, Llocal/penfix/compat/FeedbackPolicy$Lease;->owns(J)Z

    move-result v0

    if-eqz v0, :cond_10

    iget-wide v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->strokeUntil:J

    cmp-long p1, p1, v0

    if-ltz p1, :cond_12

    :cond_10
    const/4 p1, 0x1

    goto :goto_13

    :cond_12
    const/4 p1, 0x0

    :goto_13
    return p1
.end method

.method public motion(J)V
    .registers 5

    .line 40
    iget-boolean v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-eqz v0, :cond_9

    const-wide/16 v0, 0x5dc

    add-long/2addr p1, v0

    iput-wide p1, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->strokeUntil:J

    :cond_9
    return-void
.end method

.method public owns(J)Z
    .registers 5

    .line 38
    iget-boolean v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->active:Z

    if-eqz v0, :cond_c

    iget-wide v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->until:J

    cmp-long p1, p1, v0

    if-gez p1, :cond_c

    const/4 p1, 0x1

    goto :goto_d

    :cond_c
    const/4 p1, 0x0

    :goto_d
    return p1
.end method

.method public release()V
    .registers 3

    .line 42
    invoke-virtual {p0}, Llocal/penfix/compat/FeedbackPolicy$Lease;->stop()V

    const/4 v0, 0x0

    iput-boolean v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->active:Z

    const-wide/16 v0, 0x0

    iput-wide v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->until:J

    return-void
.end method

.method public start(J)V
    .registers 5

    .line 39
    const/4 v0, 0x1

    iput-boolean v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    const-wide/16 v0, 0x5dc

    add-long/2addr p1, v0

    iput-wide p1, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->strokeUntil:J

    return-void
.end method

.method public stop()V
    .registers 3

    .line 41
    const/4 v0, 0x0

    iput-boolean v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    const-wide/16 v0, 0x0

    iput-wide v0, p0, Llocal/penfix/compat/FeedbackPolicy$Lease;->strokeUntil:J

    return-void
.end method
