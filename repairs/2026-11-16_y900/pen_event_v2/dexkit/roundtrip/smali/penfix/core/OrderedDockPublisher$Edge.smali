.class final Lpenfix/core/OrderedDockPublisher$Edge;
.super Ljava/lang/Object;
.source "OrderedDockPublisher.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/OrderedDockPublisher;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "Edge"
.end annotation


# instance fields
.field final observedAt:J

.field final sequence:J

.field final value:I


# direct methods
.method constructor <init>(IJJ)V
    .registers 6

    .line 18
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 19
    iput p1, p0, Lpenfix/core/OrderedDockPublisher$Edge;->value:I

    iput-wide p2, p0, Lpenfix/core/OrderedDockPublisher$Edge;->sequence:J

    iput-wide p4, p0, Lpenfix/core/OrderedDockPublisher$Edge;->observedAt:J

    .line 20
    return-void
.end method
