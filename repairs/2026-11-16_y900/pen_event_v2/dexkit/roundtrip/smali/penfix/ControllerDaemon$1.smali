.class Lpenfix/ControllerDaemon$1;
.super Ljava/lang/Object;
.source "ControllerDaemon.java"

# interfaces
.implements Lpenfix/core/OrderedDockPublisher$Sink;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lpenfix/ControllerDaemon;->run(I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lpenfix/ControllerDaemon;


# direct methods
.method constructor <init>(Lpenfix/ControllerDaemon;)V
    .registers 2

    .line 295
    iput-object p1, p0, Lpenfix/ControllerDaemon$1;->this$0:Lpenfix/ControllerDaemon;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public read()Ljava/lang/String;
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 296
    iget-object v0, p0, Lpenfix/ControllerDaemon$1;->this$0:Lpenfix/ControllerDaemon;

    # getter for: Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;
    invoke-static {v0}, Lpenfix/ControllerDaemon;->access$000(Lpenfix/ControllerDaemon;)Lpenfix/RomBluetooth;

    move-result-object v0

    const-string v1, "lenovo_pen_physical_docked"

    invoke-virtual {v0, v1}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method

.method public write(I)V
    .registers 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 297
    iget-object v0, p0, Lpenfix/ControllerDaemon$1;->this$0:Lpenfix/ControllerDaemon;

    # getter for: Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;
    invoke-static {v0}, Lpenfix/ControllerDaemon;->access$000(Lpenfix/ControllerDaemon;)Lpenfix/RomBluetooth;

    move-result-object v0

    const-string v1, "lenovo_pen_physical_docked"

    invoke-virtual {v0, v1, p1}, Lpenfix/RomBluetooth;->writeGlobal(Ljava/lang/String;I)V

    return-void
.end method
