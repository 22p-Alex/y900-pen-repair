.class final Lpenfix/RomBluetooth;
.super Ljava/lang/Object;
.source "RomBluetooth.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/RomBluetooth$Transport;
    }
.end annotation


# instance fields
.field final adapter:Landroid/bluetooth/BluetoothAdapter;

.field private final api:Ljava/lang/Class;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/lang/Class<",
            "*>;"
        }
    .end annotation
.end field

.field final attribution:Ljava/lang/Object;

.field private final calls:Lpenfix/core/RecoverableService;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Lpenfix/core/RecoverableService<",
            "Ljava/lang/Object;",
            ">;"
        }
    .end annotation
.end field

.field final context:Landroid/content/Context;

.field final device:Landroid/bluetooth/BluetoothDevice;

.field private final disconnectPolicy:Lpenfix/DisconnectPolicyReader;

.field private endpointEpoch:J

.field private lastEndpoint:Landroid/os/IBinder;

.field private final remote:Ljava/lang/reflect/Field;

.field private final serviceLock:Ljava/util/concurrent/locks/ReadWriteLock;


# direct methods
.method constructor <init>(Ljava/lang/String;)V
    .registers 8
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 32
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 30
    const-string v0, "android.bluetooth.IBluetooth"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    iput-object v0, p0, Lpenfix/RomBluetooth;->api:Ljava/lang/Class;

    .line 33
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x25

    if-ne v0, v1, :cond_107

    .line 34
    invoke-static {p1}, Landroid/bluetooth/BluetoothAdapter;->checkBluetoothAddress(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_ff

    .line 35
    const-string v0, "android.bluetooth.BluetoothFrameworkInitializer"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    .line 36
    const-string v1, "android.os.BluetoothServiceManager"

    invoke-static {v1}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v1

    .line 37
    const-string v2, "setBluetoothServiceManager"

    filled-new-array {v1}, [Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v0, v2, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    const/4 v2, 0x0

    new-array v3, v2, [Ljava/lang/Class;

    invoke-virtual {v1, v3}, Ljava/lang/Class;->getConstructor([Ljava/lang/Class;)Ljava/lang/reflect/Constructor;

    move-result-object v1

    new-array v3, v2, [Ljava/lang/Object;

    invoke-virtual {v1, v3}, Ljava/lang/reflect/Constructor;->newInstance([Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    filled-new-array {v1}, [Ljava/lang/Object;

    move-result-object v1

    const/4 v3, 0x0

    invoke-virtual {v0, v3, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    .line 38
    const-string v0, "android.app.ActivityThread"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    const-string v1, "systemMain"

    new-array v4, v2, [Ljava/lang/Class;

    invoke-virtual {v0, v1, v4}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    new-array v1, v2, [Ljava/lang/Object;

    invoke-virtual {v0, v3, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    .line 39
    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    const-string v4, "getSystemContext"

    new-array v5, v2, [Ljava/lang/Class;

    invoke-virtual {v1, v4, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v1

    new-array v2, v2, [Ljava/lang/Object;

    invoke-virtual {v1, v0, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/content/Context;

    iput-object v0, p0, Lpenfix/RomBluetooth;->context:Landroid/content/Context;

    .line 40
    iget-object v0, p0, Lpenfix/RomBluetooth;->context:Landroid/content/Context;

    const-class v1, Landroid/bluetooth/BluetoothManager;

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/Class;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/bluetooth/BluetoothManager;

    invoke-virtual {v0}, Landroid/bluetooth/BluetoothManager;->getAdapter()Landroid/bluetooth/BluetoothAdapter;

    move-result-object v0

    iput-object v0, p0, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    .line 41
    iget-object v0, p0, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    if-eqz v0, :cond_f7

    .line 42
    iget-object v0, p0, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    invoke-virtual {v0, p1}, Landroid/bluetooth/BluetoothAdapter;->getRemoteDevice(Ljava/lang/String;)Landroid/bluetooth/BluetoothDevice;

    move-result-object v0

    iput-object v0, p0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    .line 44
    const-string v0, "DC:EB:4D:06:AC:79"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_ef

    .line 46
    const-class p1, Landroid/bluetooth/BluetoothAdapter;

    const-string v0, "mAttributionSource"

    invoke-virtual {p1, v0}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object p1

    .line 47
    const-class v0, Landroid/bluetooth/BluetoothAdapter;

    const-string v1, "mService"

    invoke-virtual {v0, v1}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v0

    iput-object v0, p0, Lpenfix/RomBluetooth;->remote:Ljava/lang/reflect/Field;

    .line 48
    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Ljava/lang/reflect/Field;->setAccessible(Z)V

    iget-object v1, p0, Lpenfix/RomBluetooth;->remote:Ljava/lang/reflect/Field;

    invoke-virtual {v1, v0}, Ljava/lang/reflect/Field;->setAccessible(Z)V

    .line 49
    iget-object v1, p0, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    invoke-virtual {p1, v1}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    iput-object p1, p0, Lpenfix/RomBluetooth;->attribution:Ljava/lang/Object;

    .line 50
    nop

    .line 52
    :try_start_b4
    const-class p1, Landroid/bluetooth/BluetoothAdapter;

    const-string v1, "mServiceLock"

    invoke-virtual {p1, v1}, Ljava/lang/Class;->getDeclaredField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/reflect/Field;->setAccessible(Z)V

    .line 53
    iget-object v0, p0, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    invoke-virtual {p1, v0}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    .line 54
    instance-of v0, p1, Ljava/util/concurrent/locks/ReadWriteLock;

    if-eqz v0, :cond_cc

    check-cast p1, Ljava/util/concurrent/locks/ReadWriteLock;
    :try_end_cb
    .catch Ljava/lang/NoSuchFieldException; {:try_start_b4 .. :try_end_cb} :catch_ce

    goto :goto_cd

    :cond_cc
    move-object p1, v3

    .line 55
    :goto_cd
    goto :goto_d0

    :catch_ce
    move-exception p1

    move-object p1, v3

    .line 56
    :goto_d0
    iput-object p1, p0, Lpenfix/RomBluetooth;->serviceLock:Ljava/util/concurrent/locks/ReadWriteLock;

    .line 57
    new-instance p1, Lpenfix/core/RecoverableService;

    new-instance v0, Lpenfix/RomBluetooth$1;

    invoke-direct {v0, p0}, Lpenfix/RomBluetooth$1;-><init>(Lpenfix/RomBluetooth;)V

    new-instance v1, Lpenfix/RomBluetooth$$ExternalSyntheticLambda1;

    invoke-direct {v1}, Lpenfix/RomBluetooth$$ExternalSyntheticLambda1;-><init>()V

    invoke-direct {p1, v0, v1}, Lpenfix/core/RecoverableService;-><init>(Lpenfix/core/RecoverableService$Source;Lpenfix/core/RecoverableService$RemoteFailure;)V

    iput-object p1, p0, Lpenfix/RomBluetooth;->calls:Lpenfix/core/RecoverableService;

    .line 71
    nop

    .line 72
    :try_start_e4
    new-instance p1, Lpenfix/DisconnectPolicyReader;

    invoke-direct {p1}, Lpenfix/DisconnectPolicyReader;-><init>()V
    :try_end_e9
    .catch Ljava/lang/Exception; {:try_start_e4 .. :try_end_e9} :catch_eb

    .line 73
    move-object v3, p1

    goto :goto_ec

    :catch_eb
    move-exception p1

    .line 74
    :goto_ec
    iput-object v3, p0, Lpenfix/RomBluetooth;->disconnectPolicy:Lpenfix/DisconnectPolicyReader;

    .line 75
    return-void

    .line 45
    :cond_ef
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "Unverified pen identity"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 41
    :cond_f7
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "Bluetooth adapter unavailable"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 34
    :cond_ff
    new-instance p1, Ljava/lang/IllegalArgumentException;

    const-string v0, "Invalid address"

    invoke-direct {p1, v0}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 33
    :cond_107
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "Unverified SDK"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method static synthetic access$000(Lpenfix/RomBluetooth;)Ljava/util/concurrent/locks/ReadWriteLock;
    .registers 1

    .line 15
    iget-object p0, p0, Lpenfix/RomBluetooth;->serviceLock:Ljava/util/concurrent/locks/ReadWriteLock;

    return-object p0
.end method

.method static synthetic access$100(Lpenfix/RomBluetooth;)Ljava/lang/reflect/Field;
    .registers 1

    .line 15
    iget-object p0, p0, Lpenfix/RomBluetooth;->remote:Ljava/lang/reflect/Field;

    return-object p0
.end method

.method private disconnectPermitted()Z
    .registers 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 124
    iget-object v0, p0, Lpenfix/RomBluetooth;->disconnectPolicy:Lpenfix/DisconnectPolicyReader;

    const/4 v1, 0x1

    const/4 v2, 0x0

    const-string v3, "0"

    if-eqz v0, :cond_22

    .line 126
    :try_start_8
    iget-object v0, p0, Lpenfix/RomBluetooth;->disconnectPolicy:Lpenfix/DisconnectPolicyReader;

    invoke-virtual {v0}, Lpenfix/DisconnectPolicyReader;->read()[Ljava/lang/String;

    move-result-object v0

    .line 127
    aget-object v4, v0, v2

    invoke-virtual {v4, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_1f

    aget-object v0, v0, v1

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0
    :try_end_1c
    .catch Ljava/lang/Exception; {:try_start_8 .. :try_end_1c} :catch_21

    if-eqz v0, :cond_1f

    goto :goto_20

    :cond_1f
    move v1, v2

    :goto_20
    return v1

    .line 128
    :catch_21
    move-exception v0

    .line 130
    :cond_22
    const-string v0, "lenovo_pen_user_disconnect_requested"

    invoke-virtual {p0, v0}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3b

    .line 131
    const-string v0, "lenovo_pen_disconnect_requested"

    invoke-virtual {p0, v0}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3b

    goto :goto_3c

    :cond_3b
    move v1, v2

    .line 130
    :goto_3c
    return v1
.end method

.method static synthetic lambda$new$0(Ljava/lang/Throwable;)Z
    .registers 2

    .line 68
    nop

    :goto_1
    if-eqz p0, :cond_e

    instance-of v0, p0, Landroid/os/RemoteException;

    if-eqz v0, :cond_9

    const/4 p0, 0x1

    return p0

    :cond_9
    invoke-virtual {p0}, Ljava/lang/Throwable;->getCause()Ljava/lang/Throwable;

    move-result-object p0

    goto :goto_1

    .line 69
    :cond_e
    const/4 p0, 0x0

    return p0
.end method

.method private readSetting(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;
    .registers 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 141
    new-instance v0, Ljava/lang/ProcessBuilder;

    const-string v1, "/system/bin/settings"

    const-string v2, "get"

    filled-new-array {v1, v2, p1, p2}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/lang/ProcessBuilder;-><init>([Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object p1

    .line 142
    invoke-virtual {p1}, Ljava/lang/Process;->getOutputStream()Ljava/io/OutputStream;

    move-result-object p2

    invoke-virtual {p2}, Ljava/io/OutputStream;->close()V

    .line 144
    :try_start_18
    sget-object p2, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v0, 0x3

    invoke-virtual {p1, v0, v1, p2}, Ljava/lang/Process;->waitFor(JLjava/util/concurrent/TimeUnit;)Z

    move-result p2

    if-eqz p2, :cond_51

    .line 145
    invoke-virtual {p1}, Ljava/lang/Process;->exitValue()I

    move-result p2

    if-nez p2, :cond_49

    .line 146
    const/16 p2, 0x40

    new-array p2, p2, [B

    .line 147
    invoke-virtual {p1}, Ljava/lang/Process;->getInputStream()Ljava/io/InputStream;

    move-result-object v0

    invoke-virtual {v0, p2}, Ljava/io/InputStream;->read([B)I

    move-result v0

    .line 148
    if-gez v0, :cond_39

    const-string p2, ""

    goto :goto_45

    :cond_39
    new-instance v1, Ljava/lang/String;

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    const/4 v3, 0x0

    invoke-direct {v1, p2, v3, v0, v2}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    invoke-virtual {v1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2
    :try_end_45
    .catchall {:try_start_18 .. :try_end_45} :catchall_59

    .line 149
    :goto_45
    invoke-virtual {p1}, Ljava/lang/Process;->destroy()V

    .line 148
    return-object p2

    .line 145
    :cond_49
    :try_start_49
    new-instance p2, Ljava/lang/IllegalStateException;

    const-string v0, "Settings read failed"

    invoke-direct {p2, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p2

    .line 144
    :cond_51
    new-instance p2, Ljava/lang/IllegalStateException;

    const-string v0, "Settings timeout"

    invoke-direct {p2, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p2
    :try_end_59
    .catchall {:try_start_49 .. :try_end_59} :catchall_59

    .line 149
    :catchall_59
    move-exception p2

    invoke-virtual {p1}, Ljava/lang/Process;->destroy()V

    throw p2
.end method


# virtual methods
.method batteryLevel()I
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 112
    const-class v0, Landroid/bluetooth/BluetoothDevice;

    const/4 v1, 0x0

    new-array v2, v1, [Ljava/lang/Class;

    const-string v3, "getBatteryLevel"

    invoke-virtual {v0, v3, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    iget-object v2, p0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    new-array v1, v1, [Ljava/lang/Object;

    invoke-virtual {v0, v2, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Number;

    invoke-virtual {v0}, Ljava/lang/Number;->intValue()I

    move-result v0

    return v0
.end method

.method call(Ljava/lang/String;)I
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 78
    iget-object v0, p0, Lpenfix/RomBluetooth;->api:Ljava/lang/Class;

    const-class v1, Landroid/bluetooth/BluetoothDevice;

    const-string v2, "android.content.AttributionSource"

    invoke-static {v2}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v2

    filled-new-array {v1, v2}, [Ljava/lang/Class;

    move-result-object v1

    invoke-virtual {v0, p1, v1}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    .line 79
    const-string v1, "getConnectionState"

    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    .line 80
    iget-object v1, p0, Lpenfix/RomBluetooth;->calls:Lpenfix/core/RecoverableService;

    new-instance v2, Lpenfix/RomBluetooth$$ExternalSyntheticLambda0;

    invoke-direct {v2, p0, v0}, Lpenfix/RomBluetooth$$ExternalSyntheticLambda0;-><init>(Lpenfix/RomBluetooth;Ljava/lang/reflect/Method;)V

    invoke-virtual {v1, p1, v2}, Lpenfix/core/RecoverableService;->invoke(ZLpenfix/core/RecoverableService$Call;)I

    move-result p1

    return p1
.end method

.method connectProfiles()I
    .registers 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 85
    const-string v0, "connectAllEnabledProfiles"

    invoke-virtual {p0, v0}, Lpenfix/RomBluetooth;->call(Ljava/lang/String;)I

    move-result v0

    return v0
.end method

.method disconnectAcl()I
    .registers 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 84
    const-string v0, "disconnectAllAcl"

    invoke-virtual {p0, v0}, Lpenfix/RomBluetooth;->call(Ljava/lang/String;)I

    move-result v0

    return v0
.end method

.method factoryDfu()Ljava/lang/String;
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 88
    iget-object v0, p0, Lpenfix/RomBluetooth;->disconnectPolicy:Lpenfix/DisconnectPolicyReader;

    if-eqz v0, :cond_b

    .line 89
    iget-object v0, p0, Lpenfix/RomBluetooth;->disconnectPolicy:Lpenfix/DisconnectPolicyReader;

    invoke-virtual {v0}, Lpenfix/DisconnectPolicyReader;->factoryDfu()Ljava/lang/String;

    move-result-object v0

    return-object v0

    .line 88
    :cond_b
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "No verified provider for DFU gate"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method handle()I
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 92
    iget-object v0, p0, Lpenfix/RomBluetooth;->api:Ljava/lang/Class;

    const-class v1, Landroid/bluetooth/BluetoothDevice;

    sget-object v2, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    .line 93
    const-string v3, "android.content.AttributionSource"

    invoke-static {v3}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v3

    filled-new-array {v1, v2, v3}, [Ljava/lang/Class;

    move-result-object v1

    .line 92
    const-string v2, "getConnectionHandle"

    invoke-virtual {v0, v2, v1}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    .line 94
    iget-object v1, p0, Lpenfix/RomBluetooth;->calls:Lpenfix/core/RecoverableService;

    new-instance v2, Lpenfix/RomBluetooth$$ExternalSyntheticLambda3;

    invoke-direct {v2, p0, v0}, Lpenfix/RomBluetooth$$ExternalSyntheticLambda3;-><init>(Lpenfix/RomBluetooth;Ljava/lang/reflect/Method;)V

    const/4 v0, 0x1

    invoke-virtual {v1, v0, v2}, Lpenfix/core/RecoverableService;->invoke(ZLpenfix/core/RecoverableService$Call;)I

    move-result v0

    return v0
.end method

.method synthetic lambda$call$1$penfix-RomBluetooth(Ljava/lang/reflect/Method;Ljava/lang/Object;)I
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 80
    iget-object v0, p0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    iget-object v1, p0, Lpenfix/RomBluetooth;->attribution:Ljava/lang/Object;

    filled-new-array {v0, v1}, [Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {p1, p2, v0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Number;

    invoke-virtual {p1}, Ljava/lang/Number;->intValue()I

    move-result p1

    return p1
.end method

.method synthetic lambda$handle$2$penfix-RomBluetooth(Ljava/lang/reflect/Method;Ljava/lang/Object;)I
    .registers 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 94
    iget-object v0, p0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    const/4 v1, 0x2

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    iget-object v2, p0, Lpenfix/RomBluetooth;->attribution:Ljava/lang/Object;

    filled-new-array {v0, v1, v2}, [Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {p1, p2, v0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Number;

    invoke-virtual {p1}, Ljava/lang/Number;->intValue()I

    move-result p1

    return p1
.end method

.method synthetic lambda$transport$3$penfix-RomBluetooth(Ljava/lang/reflect/Method;Ljava/lang/reflect/Method;[Lpenfix/RomBluetooth$Transport;Ljava/lang/Object;)I
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 101
    iget-object v0, p0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    iget-object v1, p0, Lpenfix/RomBluetooth;->attribution:Ljava/lang/Object;

    filled-new-array {v0, v1}, [Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {p1, p4, v0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/Number;

    invoke-virtual {p1}, Ljava/lang/Number;->intValue()I

    move-result p1

    .line 102
    if-ltz p1, :cond_49

    .line 103
    iget-object v0, p0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    const/4 v1, 0x2

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    iget-object v2, p0, Lpenfix/RomBluetooth;->attribution:Ljava/lang/Object;

    filled-new-array {v0, v1, v2}, [Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {p2, p4, v0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/Number;

    invoke-virtual {p2}, Ljava/lang/Number;->intValue()I

    move-result p2

    .line 104
    check-cast p4, Landroid/os/IInterface;

    invoke-interface {p4}, Landroid/os/IInterface;->asBinder()Landroid/os/IBinder;

    move-result-object p4

    .line 105
    iget-object v0, p0, Lpenfix/RomBluetooth;->lastEndpoint:Landroid/os/IBinder;

    if-eq p4, v0, :cond_3e

    iput-object p4, p0, Lpenfix/RomBluetooth;->lastEndpoint:Landroid/os/IBinder;

    iget-wide v0, p0, Lpenfix/RomBluetooth;->endpointEpoch:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/RomBluetooth;->endpointEpoch:J

    .line 106
    :cond_3e
    new-instance p4, Lpenfix/RomBluetooth$Transport;

    iget-wide v0, p0, Lpenfix/RomBluetooth;->endpointEpoch:J

    invoke-direct {p4, p1, p2, v0, v1}, Lpenfix/RomBluetooth$Transport;-><init>(IIJ)V

    const/4 p1, 0x0

    aput-object p4, p3, p1

    return p1

    .line 102
    :cond_49
    new-instance p1, Lpenfix/core/RecoverableService$Unavailable;

    const-string p2, "Bluetooth transport state unknown"

    const/4 p3, 0x0

    invoke-direct {p1, p2, p3}, Lpenfix/core/RecoverableService$Unavailable;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p1
.end method

.method permitsControl()Z
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 116
    iget-object v0, p0, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    invoke-virtual {v0}, Landroid/bluetooth/BluetoothAdapter;->isEnabled()Z

    move-result v0

    if-eqz v0, :cond_30

    iget-object v0, p0, Lpenfix/RomBluetooth;->calls:Lpenfix/core/RecoverableService;

    .line 117
    invoke-virtual {v0}, Lpenfix/core/RecoverableService;->available()Z

    move-result v0

    if-eqz v0, :cond_30

    iget-object v0, p0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    .line 118
    invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getBondState()I

    move-result v0

    const/16 v1, 0xc

    if-ne v0, v1, :cond_30

    iget-object v0, p0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    .line 119
    invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getName()Ljava/lang/String;

    move-result-object v0

    const-string v1, "Lenovo Tab Pen Pro 2"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_30

    .line 120
    invoke-direct {p0}, Lpenfix/RomBluetooth;->disconnectPermitted()Z

    move-result v0

    if-eqz v0, :cond_30

    const/4 v0, 0x1

    goto :goto_31

    :cond_30
    const/4 v0, 0x0

    .line 116
    :goto_31
    return v0
.end method

.method readGlobal(Ljava/lang/String;)Ljava/lang/String;
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 135
    const-string v0, "global"

    invoke-direct {p0, v0, p1}, Lpenfix/RomBluetooth;->readSetting(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    return-object p1
.end method

.method state()I
    .registers 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 83
    const-string v0, "getConnectionState"

    invoke-virtual {p0, v0}, Lpenfix/RomBluetooth;->call(Ljava/lang/String;)I

    move-result v0

    return v0
.end method

.method declared-synchronized transport()Lpenfix/RomBluetooth$Transport;
    .registers 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    monitor-enter p0

    .line 97
    :try_start_1
    iget-object v0, p0, Lpenfix/RomBluetooth;->api:Ljava/lang/Class;

    const-string v1, "getConnectionState"

    const-class v2, Landroid/bluetooth/BluetoothDevice;

    const-string v3, "android.content.AttributionSource"

    invoke-static {v3}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v3

    filled-new-array {v2, v3}, [Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v0, v1, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    .line 98
    iget-object v1, p0, Lpenfix/RomBluetooth;->api:Ljava/lang/Class;

    const-string v2, "getConnectionHandle"

    const-class v3, Landroid/bluetooth/BluetoothDevice;

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    const-string v5, "android.content.AttributionSource"

    invoke-static {v5}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v5

    filled-new-array {v3, v4, v5}, [Ljava/lang/Class;

    move-result-object v3

    invoke-virtual {v1, v2, v3}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v1

    .line 99
    const/4 v2, 0x1

    new-array v3, v2, [Lpenfix/RomBluetooth$Transport;

    .line 100
    iget-object v4, p0, Lpenfix/RomBluetooth;->calls:Lpenfix/core/RecoverableService;

    new-instance v5, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;

    invoke-direct {v5, p0, v0, v1, v3}, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;-><init>(Lpenfix/RomBluetooth;Ljava/lang/reflect/Method;Ljava/lang/reflect/Method;[Lpenfix/RomBluetooth$Transport;)V

    invoke-virtual {v4, v2, v5}, Lpenfix/core/RecoverableService;->invoke(ZLpenfix/core/RecoverableService$Call;)I

    .line 108
    const/4 v0, 0x0

    aget-object v0, v3, v0
    :try_end_3b
    .catchall {:try_start_1 .. :try_end_3b} :catchall_3d

    monitor-exit p0

    return-object v0

    .line 96
    :catchall_3d
    move-exception v0

    monitor-exit p0

    throw v0
.end method

.method userSetupComplete()Z
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 137
    const-string v0, "secure"

    const-string v1, "user_setup_complete"

    invoke-direct {p0, v0, v1}, Lpenfix/RomBluetooth;->readSetting(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "1"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    return v0
.end method

.method writeGlobal(Ljava/lang/String;I)V
    .registers 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 153
    new-instance v0, Ljava/lang/ProcessBuilder;

    const-string v1, "global"

    invoke-static {p2}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object p2

    const-string v2, "/system/bin/settings"

    const-string v3, "put"

    filled-new-array {v2, v3, v1, p1, p2}, [Ljava/lang/String;

    move-result-object p2

    invoke-direct {v0, p2}, Ljava/lang/ProcessBuilder;-><init>([Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object p2

    .line 154
    invoke-virtual {p2}, Ljava/lang/Process;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/OutputStream;->close()V

    .line 156
    :try_start_1e
    sget-object v0, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v1, 0x3

    invoke-virtual {p2, v1, v2, v0}, Ljava/lang/Process;->waitFor(JLjava/util/concurrent/TimeUnit;)Z

    move-result v0

    if-eqz v0, :cond_32

    invoke-virtual {p2}, Ljava/lang/Process;->exitValue()I

    move-result v0
    :try_end_2c
    .catchall {:try_start_1e .. :try_end_2c} :catchall_4b

    if-nez v0, :cond_32

    .line 158
    invoke-virtual {p2}, Ljava/lang/Process;->destroy()V

    .line 159
    return-void

    .line 157
    :cond_32
    :try_start_32
    new-instance v0, Ljava/lang/IllegalStateException;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Settings write failed: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {v0, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_4b
    .catchall {:try_start_32 .. :try_end_4b} :catchall_4b

    .line 158
    :catchall_4b
    move-exception p1

    invoke-virtual {p2}, Ljava/lang/Process;->destroy()V

    throw p1
.end method
