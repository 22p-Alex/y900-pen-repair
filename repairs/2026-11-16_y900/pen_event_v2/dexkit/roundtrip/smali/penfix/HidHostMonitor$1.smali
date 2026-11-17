.class Lpenfix/HidHostMonitor$1;
.super Landroid/content/BroadcastReceiver;
.source "HidHostMonitor.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/HidHostMonitor;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lpenfix/HidHostMonitor;


# direct methods
.method constructor <init>(Lpenfix/HidHostMonitor;)V
    .registers 2

    .line 23
    iput-object p1, p0, Lpenfix/HidHostMonitor$1;->this$0:Lpenfix/HidHostMonitor;

    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V

    return-void
.end method


# virtual methods
.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .registers 4

    .line 25
    const-string p1, "android.bluetooth.device.extra.DEVICE"

    invoke-virtual {p2, p1}, Landroid/content/Intent;->getParcelableExtra(Ljava/lang/String;)Landroid/os/Parcelable;

    move-result-object p1

    check-cast p1, Landroid/bluetooth/BluetoothDevice;

    .line 26
    const-string v0, "android.bluetooth.adapter.action.STATE_CHANGED"

    invoke-virtual {p2}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-nez p2, :cond_2a

    if-eqz p1, :cond_31

    iget-object p2, p0, Lpenfix/HidHostMonitor$1;->this$0:Lpenfix/HidHostMonitor;

    iget-object p2, p2, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object p2, p2, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    .line 27
    invoke-virtual {p2}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p1}, Landroid/bluetooth/BluetoothDevice;->getAddress()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_31

    :cond_2a
    iget-object p1, p0, Lpenfix/HidHostMonitor$1;->this$0:Lpenfix/HidHostMonitor;

    iget-object p1, p1, Lpenfix/HidHostMonitor;->cue:Ljava/lang/Runnable;

    invoke-interface {p1}, Ljava/lang/Runnable;->run()V

    .line 28
    :cond_31
    return-void
.end method
