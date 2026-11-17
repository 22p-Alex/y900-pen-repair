.class Lpenfix/HidHostMonitor$2;
.super Ljava/lang/Object;
.source "HidHostMonitor.java"

# interfaces
.implements Landroid/bluetooth/BluetoothProfile$ServiceListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lpenfix/HidHostMonitor;-><init>(Lpenfix/RomBluetooth;Ljava/lang/Runnable;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lpenfix/HidHostMonitor;

.field final synthetic val$bt:Lpenfix/RomBluetooth;

.field final synthetic val$cue:Ljava/lang/Runnable;


# direct methods
.method constructor <init>(Lpenfix/HidHostMonitor;Lpenfix/RomBluetooth;Ljava/lang/Runnable;)V
    .registers 4
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 49
    iput-object p1, p0, Lpenfix/HidHostMonitor$2;->this$0:Lpenfix/HidHostMonitor;

    iput-object p2, p0, Lpenfix/HidHostMonitor$2;->val$bt:Lpenfix/RomBluetooth;

    iput-object p3, p0, Lpenfix/HidHostMonitor$2;->val$cue:Ljava/lang/Runnable;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onServiceConnected(ILandroid/bluetooth/BluetoothProfile;)V
    .registers 4

    .line 51
    iget-object p1, p0, Lpenfix/HidHostMonitor$2;->this$0:Lpenfix/HidHostMonitor;

    iget-boolean p1, p1, Lpenfix/HidHostMonitor;->closed:Z

    if-eqz p1, :cond_f

    iget-object p1, p0, Lpenfix/HidHostMonitor$2;->val$bt:Lpenfix/RomBluetooth;

    iget-object p1, p1, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    const/4 v0, 0x4

    invoke-virtual {p1, v0, p2}, Landroid/bluetooth/BluetoothAdapter;->closeProfileProxy(ILandroid/bluetooth/BluetoothProfile;)V

    return-void

    .line 52
    :cond_f
    iget-object p1, p0, Lpenfix/HidHostMonitor$2;->this$0:Lpenfix/HidHostMonitor;

    iput-object p2, p1, Lpenfix/HidHostMonitor;->proxy:Landroid/bluetooth/BluetoothProfile;

    iget-object p1, p0, Lpenfix/HidHostMonitor$2;->val$cue:Ljava/lang/Runnable;

    invoke-interface {p1}, Ljava/lang/Runnable;->run()V

    .line 53
    return-void
.end method

.method public onServiceDisconnected(I)V
    .registers 3

    .line 54
    iget-object p1, p0, Lpenfix/HidHostMonitor$2;->this$0:Lpenfix/HidHostMonitor;

    const/4 v0, 0x0

    iput-object v0, p1, Lpenfix/HidHostMonitor;->proxy:Landroid/bluetooth/BluetoothProfile;

    iget-object p1, p0, Lpenfix/HidHostMonitor$2;->val$cue:Ljava/lang/Runnable;

    invoke-interface {p1}, Ljava/lang/Runnable;->run()V

    return-void
.end method
