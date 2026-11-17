.class final Lpenfix/ControllerDaemon$WakeResult;
.super Ljava/lang/Object;
.source "ControllerDaemon.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/ControllerDaemon;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "WakeResult"
.end annotation


# instance fields
.field final completed:Z

.field final received:J

.field final token:J


# direct methods
.method constructor <init>(JJZ)V
    .registers 6

    .line 60
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-wide p1, p0, Lpenfix/ControllerDaemon$WakeResult;->token:J

    iput-wide p3, p0, Lpenfix/ControllerDaemon$WakeResult;->received:J

    iput-boolean p5, p0, Lpenfix/ControllerDaemon$WakeResult;->completed:Z

    return-void
.end method
