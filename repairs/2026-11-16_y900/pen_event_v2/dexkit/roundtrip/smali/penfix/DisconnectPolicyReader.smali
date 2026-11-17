.class final Lpenfix/DisconnectPolicyReader;
.super Ljava/lang/Object;
.source "DisconnectPolicyReader.java"


# static fields
.field private static final KEYS:[Ljava/lang/String;


# instance fields
.field private final acquire:Ljava/lang/reflect/Method;

.field private final attribution:Ljava/lang/Object;

.field private final call:Ljava/lang/reflect/Method;

.field private final manager:Ljava/lang/Object;

.field private final release:Ljava/lang/reflect/Method;


# direct methods
.method static constructor <clinit>()V
    .registers 2

    .line 12
    const-string v0, "lenovo_pen_user_disconnect_requested"

    const-string v1, "lenovo_pen_disconnect_requested"

    filled-new-array {v0, v1}, [Ljava/lang/String;

    move-result-object v0

    sput-object v0, Lpenfix/DisconnectPolicyReader;->KEYS:[Ljava/lang/String;

    return-void
.end method

.method constructor <init>()V
    .registers 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 14
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 15
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x25

    if-ne v0, v1, :cond_92

    invoke-static {}, Landroid/os/Process;->myUid()I

    move-result v0

    if-nez v0, :cond_92

    .line 17
    const-string v0, "android.app.IActivityManager"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    .line 18
    const-string v1, "android.content.AttributionSource"

    invoke-static {v1}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v1

    .line 19
    const-class v2, Ljava/lang/String;

    sget-object v3, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    const-class v4, Landroid/os/IBinder;

    const-class v5, Ljava/lang/String;

    filled-new-array {v2, v3, v4, v5}, [Ljava/lang/Class;

    move-result-object v2

    const-string v3, "getContentProviderExternal"

    invoke-virtual {v0, v3, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v2

    iput-object v2, p0, Lpenfix/DisconnectPolicyReader;->acquire:Ljava/lang/reflect/Method;

    .line 20
    const-class v2, Ljava/lang/String;

    const-class v3, Landroid/os/IBinder;

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    filled-new-array {v2, v3, v4}, [Ljava/lang/Class;

    move-result-object v2

    const-string v3, "removeContentProviderExternalAsUser"

    invoke-virtual {v0, v3, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    iput-object v0, p0, Lpenfix/DisconnectPolicyReader;->release:Ljava/lang/reflect/Method;

    .line 21
    const-string v0, "android.content.IContentProvider"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    const-class v2, Ljava/lang/String;

    const-class v3, Ljava/lang/String;

    const-class v4, Ljava/lang/String;

    const-class v5, Landroid/os/Bundle;

    filled-new-array {v1, v2, v3, v4, v5}, [Ljava/lang/Class;

    move-result-object v2

    const-string v3, "call"

    invoke-virtual {v0, v3, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    iput-object v0, p0, Lpenfix/DisconnectPolicyReader;->call:Ljava/lang/reflect/Method;

    .line 23
    const-string v0, "android.app.ActivityManager"

    invoke-static {v0}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v0

    const-string v2, "getService"

    const/4 v3, 0x0

    new-array v4, v3, [Ljava/lang/Class;

    invoke-virtual {v0, v2, v4}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v0

    new-array v2, v3, [Ljava/lang/Object;

    const/4 v4, 0x0

    invoke-virtual {v0, v4, v2}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    iput-object v0, p0, Lpenfix/DisconnectPolicyReader;->manager:Ljava/lang/Object;

    .line 24
    sget-object v0, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    const-class v2, Ljava/lang/String;

    const-class v5, Ljava/lang/String;

    filled-new-array {v0, v2, v5}, [Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/Class;->getConstructor([Ljava/lang/Class;)Ljava/lang/reflect/Constructor;

    move-result-object v0

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v1

    const-string v2, "root"

    filled-new-array {v1, v2, v4}, [Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/reflect/Constructor;->newInstance([Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    iput-object v0, p0, Lpenfix/DisconnectPolicyReader;->attribution:Ljava/lang/Object;

    .line 25
    return-void

    .line 16
    :cond_92
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Unverified settings caller"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
.end method

.method private readKeys([Ljava/lang/String;)[Ljava/lang/String;
    .registers 14
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 36
    const-string v0, "settings"

    new-instance v1, Landroid/os/Binder;

    invoke-direct {v1}, Landroid/os/Binder;-><init>()V

    .line 38
    const/4 v2, 0x0

    :try_start_8
    iget-object v3, p0, Lpenfix/DisconnectPolicyReader;->acquire:Ljava/lang/reflect/Method;

    iget-object v4, p0, Lpenfix/DisconnectPolicyReader;->manager:Ljava/lang/Object;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    const-string v6, "penfix-disconnect-policy"

    filled-new-array {v0, v5, v1, v6}, [Ljava/lang/Object;

    move-result-object v5

    invoke-virtual {v3, v4, v5}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3
    :try_end_1a
    .catchall {:try_start_8 .. :try_end_1a} :catchall_87

    .line 39
    if-eqz v3, :cond_7f

    .line 40
    nop

    .line 41
    const/4 v4, 0x1

    :try_start_1e
    invoke-virtual {v3}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v5

    const-string v6, "provider"

    invoke-virtual {v5, v6}, Ljava/lang/Class;->getField(Ljava/lang/String;)Ljava/lang/reflect/Field;

    move-result-object v5

    invoke-virtual {v5, v3}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    .line 42
    if-eqz v3, :cond_75

    .line 43
    new-instance v5, Landroid/os/Bundle;

    invoke-direct {v5}, Landroid/os/Bundle;-><init>()V

    const-string v6, "_user"

    invoke-virtual {v5, v6, v2}, Landroid/os/Bundle;->putInt(Ljava/lang/String;I)V

    .line 44
    array-length v6, p1

    new-array v6, v6, [Ljava/lang/String;

    .line 45
    move v7, v2

    :goto_3c
    array-length v8, p1

    if-ge v7, v8, :cond_64

    .line 46
    iget-object v8, p0, Lpenfix/DisconnectPolicyReader;->call:Ljava/lang/reflect/Method;

    iget-object v9, p0, Lpenfix/DisconnectPolicyReader;->attribution:Ljava/lang/Object;

    const-string v10, "GET_global"

    aget-object v11, p1, v7

    filled-new-array {v9, v0, v10, v11, v5}, [Ljava/lang/Object;

    move-result-object v9

    invoke-virtual {v8, v3, v9}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v8

    check-cast v8, Landroid/os/Bundle;

    .line 48
    if-nez v8, :cond_55

    const/4 v8, 0x0

    goto :goto_5b

    :cond_55
    const-string v9, "value"

    invoke-virtual {v8, v9}, Landroid/os/Bundle;->getString(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v8

    :goto_5b
    invoke-static {v8}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v8

    aput-object v8, v6, v7
    :try_end_61
    .catchall {:try_start_1e .. :try_end_61} :catchall_7d

    .line 45
    add-int/lit8 v7, v7, 0x1

    goto :goto_3c

    .line 50
    :cond_64
    nop

    .line 52
    iget-object p1, p0, Lpenfix/DisconnectPolicyReader;->release:Ljava/lang/reflect/Method;

    iget-object v3, p0, Lpenfix/DisconnectPolicyReader;->manager:Ljava/lang/Object;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    filled-new-array {v0, v1, v2}, [Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {p1, v3, v0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    .line 50
    return-object v6

    .line 42
    :cond_75
    :try_start_75
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v3, "Settings provider endpoint absent"

    invoke-direct {p1, v3}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_7d
    .catchall {:try_start_75 .. :try_end_7d} :catchall_7d

    .line 52
    :catchall_7d
    move-exception p1

    goto :goto_89

    .line 39
    :cond_7f
    :try_start_7f
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v3, "Settings provider unavailable"

    invoke-direct {p1, v3}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
    :try_end_87
    .catchall {:try_start_7f .. :try_end_87} :catchall_87

    .line 52
    :catchall_87
    move-exception p1

    move v4, v2

    :goto_89
    if-eqz v4, :cond_9a

    iget-object v3, p0, Lpenfix/DisconnectPolicyReader;->release:Ljava/lang/reflect/Method;

    iget-object v4, p0, Lpenfix/DisconnectPolicyReader;->manager:Ljava/lang/Object;

    invoke-static {v2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    filled-new-array {v0, v1, v2}, [Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {v3, v4, v0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    .line 53
    :cond_9a
    throw p1
.end method


# virtual methods
.method factoryDfu()Ljava/lang/String;
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 32
    const-string v0, "pen_firmware_dfu"

    filled-new-array {v0}, [Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lpenfix/DisconnectPolicyReader;->readKeys([Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    const/4 v1, 0x0

    aget-object v0, v0, v1

    return-object v0
.end method

.method read()[Ljava/lang/String;
    .registers 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 28
    sget-object v0, Lpenfix/DisconnectPolicyReader;->KEYS:[Ljava/lang/String;

    invoke-direct {p0, v0}, Lpenfix/DisconnectPolicyReader;->readKeys([Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
