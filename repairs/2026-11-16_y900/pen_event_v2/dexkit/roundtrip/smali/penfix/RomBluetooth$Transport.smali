.class final Lpenfix/RomBluetooth$Transport;
.super Ljava/lang/Object;
.source "RomBluetooth.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/RomBluetooth;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x18
    name = "Transport"
.end annotation


# instance fields
.field final epoch:J

.field final handle:I

.field final state:I


# direct methods
.method constructor <init>(IIJ)V
    .registers 5

    .line 28
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput p1, p0, Lpenfix/RomBluetooth$Transport;->state:I

    iput p2, p0, Lpenfix/RomBluetooth$Transport;->handle:I

    iput-wide p3, p0, Lpenfix/RomBluetooth$Transport;->epoch:J

    return-void
.end method
