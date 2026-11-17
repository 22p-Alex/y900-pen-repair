.class final Lpenfix/HidHostMonitor$State;
.super Ljava/lang/Object;
.source "HidHostMonitor.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/HidHostMonitor;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "State"
.end annotation


# instance fields
.field final endpoint:Landroid/os/IBinder;

.field final epoch:J

.field final policy:I

.field final value:I


# direct methods
.method constructor <init>(IIJLandroid/os/IBinder;)V
    .registers 6

    .line 32
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput p1, p0, Lpenfix/HidHostMonitor$State;->value:I

    iput p2, p0, Lpenfix/HidHostMonitor$State;->policy:I

    iput-wide p3, p0, Lpenfix/HidHostMonitor$State;->epoch:J

    iput-object p5, p0, Lpenfix/HidHostMonitor$State;->endpoint:Landroid/os/IBinder;

    return-void
.end method
