.class final Lpenfix/HidHostMonitor;
.super Ljava/lang/Object;
.source "HidHostMonitor.java"

# interfaces
.implements Ljava/lang/AutoCloseable;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/HidHostMonitor$State;
    }
.end annotation


# static fields
.field static final ACTION:Ljava/lang/String; = "android.bluetooth.input.profile.action.CONNECTION_STATE_CHANGED"

.field static final PROFILE:I = 0x4


# instance fields
.field final bt:Lpenfix/RomBluetooth;

.field volatile closed:Z

.field final cue:Ljava/lang/Runnable;

.field private endpoint:Landroid/os/IBinder;

.field private epoch:J

.field final events:Landroid/os/HandlerThread;

.field final policyMethod:Ljava/lang/reflect/Method;

.field volatile proxy:Landroid/bluetooth/BluetoothProfile;

.field private final receiver:Landroid/content/BroadcastReceiver;

.field private registered:Z

.field final serviceField:Ljava/lang/reflect/Field;

.field final stateMethod:Ljava/lang/reflect/Method;


# direct methods
.method constructor <init>(Lpenfix/RomBluetooth;Ljava/lang/Runnable;)V
    .registers 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 34
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 17
    new-instance v0, Landroid/os/HandlerThread;

    const-string v1, "pen-hid-events"

    invoke-direct {v0, v1}, Landroid/os/HandlerThread;-><init>(Ljava/lang/String;)V

    iput-object v0, p0, Lpenfix/HidHostMonitor;->events:Landroid/os/HandlerThread;

    .line 23
    new-instance v0, Lpenfix/HidHostMonitor$1;

    invoke-direct {v0, p0}, Lpenfix/HidHostMonitor$1;-><init>(Lpenfix/HidHostMonitor;)V

    iput-object v0, p0, Lpenfix/HidHostMonitor;->receiver:Landroid/content/BroadcastReceiver;

    .line 35
    iput-object p1, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iput-object p2, p0, Lpenfix/HidHostMonitor;->cue:Ljava/lang/Runnable;

    .line 36
    const-string v0, "android.bluetooth.BluetoothHidHost"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    .line 37
    const-string v1, "android.bluetooth.IBluetoothHidHost"

    invoke-static {v1}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v1

    .line 38
    const-string v2, "android.content.AttributionSource"

    invoke-static {v2}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v2

    .line 39
    const-string v3, "mService"

    invoke-virtual {v0, v3}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v0

    iput-object v0, p0, Lpenfix/HidHostMonitor;->serviceField:Ljava/lang/reflect/Field;

    iget-object v0, p0, Lpenfix/HidHostMonitor;->serviceField:Ljava/lang/reflect/Field;

    const/4 v3, 0x1

    invoke-virtual {v0, v3}, Ljava/lang/reflect/Field;->setAccessible(Z)V

    .line 40
    const-class v0, Landroid/bluetooth/BluetoothDevice;

    filled-new-array {v0, v2}, [Ljava/lang/Class;

    move-result-object v0

    const-string v4, "getConnectionState"

    invoke-virtual {v1, v4, v0}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    iput-object v0, p0, Lpenfix/HidHostMonitor;->stateMethod:Ljava/lang/reflect/Method;

    .line 41
    const-class v0, Landroid/bluetooth/BluetoothDevice;

    filled-new-array {v0, v2}, [Ljava/lang/Class;

    move-result-object v0

    const-string v2, "getConnectionPolicy"

    invoke-virtual {v1, v2, v0}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    iput-object v0, p0, Lpenfix/HidHostMonitor;->policyMethod:Ljava/lang/reflect/Method;

    .line 42
    iget-object v0, p0, Lpenfix/HidHostMonitor;->events:Landroid/os/HandlerThread;

    invoke-virtual {v0}, Landroid/os/HandlerThread;->start()V

    .line 44
    :try_start_58
    new-instance v6, Landroid/content/IntentFilter;

    const-string v0, "android.bluetooth.input.profile.action.CONNECTION_STATE_CHANGED"

    invoke-direct {v6, v0}, Landroid/content/IntentFilter;-><init>(Ljava/lang/String;)V

    const-string v0, "android.bluetooth.adapter.action.STATE_CHANGED"

    invoke-virtual {v6, v0}, Landroid/content/IntentFilter;->addAction(Ljava/lang/String;)V

    .line 45
    iget-object v4, p1, Lpenfix/RomBluetooth;->context:Landroid/content/Context;

    iget-object v5, p0, Lpenfix/HidHostMonitor;->receiver:Landroid/content/BroadcastReceiver;

    new-instance v8, Landroid/os/Handler;

    iget-object v0, p0, Lpenfix/HidHostMonitor;->events:Landroid/os/HandlerThread;

    invoke-virtual {v0}, Landroid/os/HandlerThread;->getLooper()Landroid/os/Looper;

    move-result-object v0

    invoke-direct {v8, v0}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    const/4 v9, 0x2

    const/4 v7, 0x0

    invoke-virtual/range {v4 .. v9}, Landroid/content/Context;->registerReceiver(Landroid/content/BroadcastReceiver;Landroid/content/IntentFilter;Ljava/lang/String;Landroid/os/Handler;I)Landroid/content/Intent;

    .line 46
    iput-boolean v3, p0, Lpenfix/HidHostMonitor;->registered:Z

    .line 47
    const-class v0, Landroid/bluetooth/BluetoothAdapter;

    const-string v1, "getProfileProxy"

    const-class v2, Landroid/content/Context;

    const-class v4, Landroid/bluetooth/BluetoothProfile$ServiceListener;

    sget-object v5, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    const-class v6, Ljava/util/concurrent/Executor;

    filled-new-array {v2, v4, v5, v6}, [Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v0, v1, v2}, Ljava/lang/Class;->getDeclaredMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    .line 48
    invoke-virtual {v0, v3}, Ljava/lang/reflect/Method;->setAccessible(Z)V

    .line 49
    new-instance v1, Lpenfix/HidHostMonitor$2;

    invoke-direct {v1, p0, p1, p2}, Lpenfix/HidHostMonitor$2;-><init>(Lpenfix/HidHostMonitor;Lpenfix/RomBluetooth;Ljava/lang/Runnable;)V

    .line 56
    sget-object p2, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    iget-object v2, p1, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    iget-object p1, p1, Lpenfix/RomBluetooth;->context:Landroid/content/Context;

    const/4 v3, 0x4

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    new-instance v4, Lpenfix/HidHostMonitor$$ExternalSyntheticLambda0;

    invoke-direct {v4}, Lpenfix/HidHostMonitor$$ExternalSyntheticLambda0;-><init>()V

    filled-new-array {p1, v1, v3, v4}, [Ljava/lang/Object;

    move-result-object p1

    invoke-virtual {v0, v2, p1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_b6

    .line 58
    nop

    .line 59
    return-void

    .line 57
    :cond_b6
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string p2, "HID profile unsupported"

    invoke-direct {p1, p2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_be
    .catch Ljava/lang/Exception; {:try_start_58 .. :try_end_be} :catch_be

    .line 58
    :catch_be
    move-exception p1

    invoke-virtual {p0}, Lpenfix/HidHostMonitor;->close()V

    throw p1
.end method

.method private service()Ljava/lang/Object;
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 61
    iget-object v0, p0, Lpenfix/HidHostMonitor;->proxy:Landroid/bluetooth/BluetoothProfile;

    .line 62
    iget-boolean v1, p0, Lpenfix/HidHostMonitor;->closed:Z

    if-nez v1, :cond_32

    if-eqz v0, :cond_32

    iget-object v1, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object v1, v1, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    invoke-virtual {v1}, Landroid/bluetooth/BluetoothAdapter;->isEnabled()Z

    move-result v1

    if-eqz v1, :cond_32

    .line 63
    iget-object v1, p0, Lpenfix/HidHostMonitor;->serviceField:Ljava/lang/reflect/Field;

    invoke-virtual {v1, v0}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    .line 64
    instance-of v1, v0, Landroid/os/IInterface;

    if-eqz v1, :cond_2a

    move-object v1, v0

    check-cast v1, Landroid/os/IInterface;

    invoke-interface {v1}, Landroid/os/IInterface;->asBinder()Landroid/os/IBinder;

    move-result-object v1

    invoke-interface {v1}, Landroid/os/IBinder;->isBinderAlive()Z

    move-result v1

    if-eqz v1, :cond_2a

    .line 65
    return-object v0

    .line 64
    :cond_2a
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "HID binder unavailable"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 62
    :cond_32
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "HID service unavailable"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method


# virtual methods
.method public close()V
    .registers 4

    .line 92
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/HidHostMonitor;->closed:Z

    .line 93
    iget-boolean v0, p0, Lpenfix/HidHostMonitor;->registered:Z

    if-eqz v0, :cond_15

    :try_start_7
    iget-object v0, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object v0, v0, Lpenfix/RomBluetooth;->context:Landroid/content/Context;

    iget-object v1, p0, Lpenfix/HidHostMonitor;->receiver:Landroid/content/BroadcastReceiver;

    invoke-virtual {v0, v1}, Landroid/content/Context;->unregisterReceiver(Landroid/content/BroadcastReceiver;)V
    :try_end_10
    .catch Ljava/lang/Exception; {:try_start_7 .. :try_end_10} :catch_11

    goto :goto_12

    :catch_11
    move-exception v0

    :goto_12
    const/4 v0, 0x0

    iput-boolean v0, p0, Lpenfix/HidHostMonitor;->registered:Z

    .line 94
    :cond_15
    iget-object v0, p0, Lpenfix/HidHostMonitor;->proxy:Landroid/bluetooth/BluetoothProfile;

    const/4 v1, 0x0

    iput-object v1, p0, Lpenfix/HidHostMonitor;->proxy:Landroid/bluetooth/BluetoothProfile;

    .line 95
    if-eqz v0, :cond_24

    iget-object v1, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object v1, v1, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    const/4 v2, 0x4

    invoke-virtual {v1, v2, v0}, Landroid/bluetooth/BluetoothAdapter;->closeProfileProxy(ILandroid/bluetooth/BluetoothProfile;)V

    .line 96
    :cond_24
    iget-object v0, p0, Lpenfix/HidHostMonitor;->events:Landroid/os/HandlerThread;

    invoke-virtual {v0}, Landroid/os/HandlerThread;->quitSafely()Z

    .line 97
    return-void
.end method

.method declared-synchronized read()Lpenfix/HidHostMonitor$State;
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 68
    :try_start_1
    invoke-direct {p0}, Lpenfix/HidHostMonitor;->service()Ljava/lang/Object;

    move-result-object v0

    move-object v1, v0

    check-cast v1, Landroid/os/IInterface;

    invoke-interface {v1}, Landroid/os/IInterface;->asBinder()Landroid/os/IBinder;

    move-result-object v7

    .line 69
    const-string v1, "android.bluetooth.IBluetoothHidHost"

    invoke-interface {v7}, Landroid/os/IBinder;->getInterfaceDescriptor()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_7e

    .line 70
    iget-object v1, p0, Lpenfix/HidHostMonitor;->stateMethod:Ljava/lang/reflect/Method;

    iget-object v2, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object v2, v2, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    iget-object v3, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object v3, v3, Lpenfix/RomBluetooth;->attribution:Ljava/lang/Object;

    filled-new-array {v2, v3}, [Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {v1, v0, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Number;

    invoke-virtual {v1}, Ljava/lang/Number;->intValue()I

    move-result v3

    .line 71
    iget-object v1, p0, Lpenfix/HidHostMonitor;->policyMethod:Ljava/lang/reflect/Method;

    iget-object v2, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object v2, v2, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    iget-object v4, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object v4, v4, Lpenfix/RomBluetooth;->attribution:Ljava/lang/Object;

    filled-new-array {v2, v4}, [Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {v1, v0, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Number;

    invoke-virtual {v0}, Ljava/lang/Number;->intValue()I

    move-result v4

    .line 72
    if-ltz v3, :cond_76

    const/4 v0, 0x3

    if-gt v3, v0, :cond_76

    invoke-direct {p0}, Lpenfix/HidHostMonitor;->service()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/os/IInterface;

    invoke-interface {v0}, Landroid/os/IInterface;->asBinder()Landroid/os/IBinder;

    move-result-object v0

    if-ne v0, v7, :cond_76

    invoke-interface {v7}, Landroid/os/IBinder;->isBinderAlive()Z

    move-result v0

    if-eqz v0, :cond_76

    .line 73
    iget-object v0, p0, Lpenfix/HidHostMonitor;->endpoint:Landroid/os/IBinder;

    if-eq v7, v0, :cond_6c

    iput-object v7, p0, Lpenfix/HidHostMonitor;->endpoint:Landroid/os/IBinder;

    iget-wide v0, p0, Lpenfix/HidHostMonitor;->epoch:J

    const-wide/16 v5, 0x1

    add-long/2addr v0, v5

    iput-wide v0, p0, Lpenfix/HidHostMonitor;->epoch:J

    .line 74
    :cond_6c
    new-instance v0, Lpenfix/HidHostMonitor$State;

    iget-wide v5, p0, Lpenfix/HidHostMonitor;->epoch:J

    move-object v2, v0

    invoke-direct/range {v2 .. v7}, Lpenfix/HidHostMonitor$State;-><init>(IIJLandroid/os/IBinder;)V
    :try_end_74
    .catchall {:try_start_1 .. :try_end_74} :catchall_86

    monitor-exit p0

    return-object v0

    .line 72
    :cond_76
    :try_start_76
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "HID changed during read"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 69
    :cond_7e
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "HID descriptor changed"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_86
    .catchall {:try_start_76 .. :try_end_86} :catchall_86

    .line 67
    :catchall_86
    move-exception v0

    monitor-exit p0

    throw v0
.end method

.method declared-synchronized requestReconnect(Lpenfix/HidHostMonitor$State;)Z
    .registers 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 79
    if-eqz p1, :cond_82

    :try_start_3
    iget v0, p1, Lpenfix/HidHostMonitor$State;->value:I

    if-nez v0, :cond_82

    iget v0, p1, Lpenfix/HidHostMonitor$State;->policy:I

    const/16 v1, 0x64

    if-ne v0, v1, :cond_82

    invoke-virtual {p0, p1}, Lpenfix/HidHostMonitor;->same(Lpenfix/HidHostMonitor$State;)Z

    move-result v0

    if-eqz v0, :cond_82

    iget-object v0, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0}, Lpenfix/RomBluetooth;->permitsControl()Z

    move-result v0

    if-eqz v0, :cond_82

    .line 81
    invoke-virtual {p0}, Lpenfix/HidHostMonitor;->read()Lpenfix/HidHostMonitor$State;

    move-result-object v0

    .line 82
    iget v2, v0, Lpenfix/HidHostMonitor$State;->value:I

    if-nez v2, :cond_7a

    iget v2, v0, Lpenfix/HidHostMonitor$State;->policy:I

    if-ne v2, v1, :cond_7a

    iget-object v0, v0, Lpenfix/HidHostMonitor$State;->endpoint:Landroid/os/IBinder;

    iget-object v2, p1, Lpenfix/HidHostMonitor$State;->endpoint:Landroid/os/IBinder;

    if-ne v0, v2, :cond_7a

    .line 85
    iget-object v0, p0, Lpenfix/HidHostMonitor;->stateMethod:Ljava/lang/reflect/Method;

    invoke-virtual {v0}, Ljava/lang/reflect/Method;->getDeclaringClass()Ljava/lang/Class;

    move-result-object v0

    const-string v2, "setConnectionPolicy"

    const-class v3, Landroid/bluetooth/BluetoothDevice;

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    const-string v5, "android.content.AttributionSource"

    .line 86
    invoke-static {v5}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v5

    filled-new-array {v3, v4, v5}, [Ljava/lang/Class;

    move-result-object v3

    .line 85
    invoke-virtual {v0, v2, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    .line 87
    invoke-direct {p0}, Lpenfix/HidHostMonitor;->service()Ljava/lang/Object;

    move-result-object v2

    .line 88
    move-object v3, v2

    check-cast v3, Landroid/os/IInterface;

    invoke-interface {v3}, Landroid/os/IInterface;->asBinder()Landroid/os/IBinder;

    move-result-object v3

    iget-object p1, p1, Lpenfix/HidHostMonitor$State;->endpoint:Landroid/os/IBinder;

    if-ne v3, p1, :cond_72

    .line 89
    sget-object p1, Ljava/lang/Boolean;->TRUE:Ljava/lang/Boolean;

    iget-object v3, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object v3, v3, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    iget-object v4, p0, Lpenfix/HidHostMonitor;->bt:Lpenfix/RomBluetooth;

    iget-object v4, v4, Lpenfix/RomBluetooth;->attribution:Ljava/lang/Object;

    filled-new-array {v3, v1, v4}, [Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {v0, v2, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/lang/Boolean;->equals(Ljava/lang/Object;)Z

    move-result p1
    :try_end_70
    .catchall {:try_start_3 .. :try_end_70} :catchall_8a

    monitor-exit p0

    return p1

    .line 88
    :cond_72
    :try_start_72
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "HID endpoint replaced"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 83
    :cond_7a
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "HID changed before request"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 80
    :cond_82
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "HID reconnect gate changed"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_8a
    .catchall {:try_start_72 .. :try_end_8a} :catchall_8a

    .line 78
    :catchall_8a
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method same(Lpenfix/HidHostMonitor$State;)Z
    .registers 5

    .line 76
    const/4 v0, 0x0

    :try_start_1
    invoke-direct {p0}, Lpenfix/HidHostMonitor;->service()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Landroid/os/IInterface;

    invoke-interface {v1}, Landroid/os/IInterface;->asBinder()Landroid/os/IBinder;

    move-result-object v1

    iget-object v2, p1, Lpenfix/HidHostMonitor$State;->endpoint:Landroid/os/IBinder;

    if-ne v1, v2, :cond_18

    iget-object p1, p1, Lpenfix/HidHostMonitor$State;->endpoint:Landroid/os/IBinder;

    invoke-interface {p1}, Landroid/os/IBinder;->isBinderAlive()Z

    move-result p1
    :try_end_15
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_15} :catch_19

    if-eqz p1, :cond_18

    const/4 v0, 0x1

    :cond_18
    return v0

    :catch_19
    move-exception p1

    return v0
.end method
