.class Lpenfix/RomBluetooth$1;
.super Ljava/lang/Object;
.source "RomBluetooth.java"

# interfaces
.implements Lpenfix/core/RecoverableService$Source;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lpenfix/RomBluetooth;-><init>(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Object;",
        "Lpenfix/core/RecoverableService$Source<",
        "Ljava/lang/Object;",
        ">;"
    }
.end annotation


# instance fields
.field final synthetic this$0:Lpenfix/RomBluetooth;


# direct methods
.method constructor <init>(Lpenfix/RomBluetooth;)V
    .registers 2

    .line 57
    iput-object p1, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public alive(Ljava/lang/Object;)Z
    .registers 3

    .line 65
    instance-of v0, p1, Landroid/os/IInterface;

    if-eqz v0, :cond_12

    check-cast p1, Landroid/os/IInterface;

    invoke-interface {p1}, Landroid/os/IInterface;->asBinder()Landroid/os/IBinder;

    move-result-object p1

    invoke-interface {p1}, Landroid/os/IBinder;->isBinderAlive()Z

    move-result p1

    if-eqz p1, :cond_12

    const/4 p1, 0x1

    goto :goto_13

    :cond_12
    const/4 p1, 0x0

    :goto_13
    return p1
.end method

.method public current()Ljava/lang/Object;
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 59
    iget-object v0, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    iget-object v0, v0, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    invoke-virtual {v0}, Landroid/bluetooth/BluetoothAdapter;->isEnabled()Z

    move-result v0

    if-nez v0, :cond_c

    const/4 v0, 0x0

    return-object v0

    .line 60
    :cond_c
    iget-object v0, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    # getter for: Lpenfix/RomBluetooth;->serviceLock:Ljava/util/concurrent/locks/ReadWriteLock;
    invoke-static {v0}, Lpenfix/RomBluetooth;->access$000(Lpenfix/RomBluetooth;)Ljava/util/concurrent/locks/ReadWriteLock;

    move-result-object v0

    if-eqz v0, :cond_21

    iget-object v0, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    # getter for: Lpenfix/RomBluetooth;->serviceLock:Ljava/util/concurrent/locks/ReadWriteLock;
    invoke-static {v0}, Lpenfix/RomBluetooth;->access$000(Lpenfix/RomBluetooth;)Ljava/util/concurrent/locks/ReadWriteLock;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/concurrent/locks/ReadWriteLock;->readLock()Ljava/util/concurrent/locks/Lock;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/concurrent/locks/Lock;->lock()V

    .line 61
    :cond_21
    :try_start_21
    iget-object v0, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    # getter for: Lpenfix/RomBluetooth;->remote:Ljava/lang/reflect/Field;
    invoke-static {v0}, Lpenfix/RomBluetooth;->access$100(Lpenfix/RomBluetooth;)Ljava/lang/reflect/Field;

    move-result-object v0

    iget-object v1, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    iget-object v1, v1, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    invoke-virtual {v0, v1}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0
    :try_end_2f
    .catchall {:try_start_21 .. :try_end_2f} :catchall_45

    .line 62
    iget-object v1, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    # getter for: Lpenfix/RomBluetooth;->serviceLock:Ljava/util/concurrent/locks/ReadWriteLock;
    invoke-static {v1}, Lpenfix/RomBluetooth;->access$000(Lpenfix/RomBluetooth;)Ljava/util/concurrent/locks/ReadWriteLock;

    move-result-object v1

    if-eqz v1, :cond_44

    iget-object v1, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    # getter for: Lpenfix/RomBluetooth;->serviceLock:Ljava/util/concurrent/locks/ReadWriteLock;
    invoke-static {v1}, Lpenfix/RomBluetooth;->access$000(Lpenfix/RomBluetooth;)Ljava/util/concurrent/locks/ReadWriteLock;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/concurrent/locks/ReadWriteLock;->readLock()Ljava/util/concurrent/locks/Lock;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/concurrent/locks/Lock;->unlock()V

    .line 61
    :cond_44
    return-object v0

    .line 62
    :catchall_45
    move-exception v0

    iget-object v1, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    # getter for: Lpenfix/RomBluetooth;->serviceLock:Ljava/util/concurrent/locks/ReadWriteLock;
    invoke-static {v1}, Lpenfix/RomBluetooth;->access$000(Lpenfix/RomBluetooth;)Ljava/util/concurrent/locks/ReadWriteLock;

    move-result-object v1

    if-eqz v1, :cond_5b

    iget-object v1, p0, Lpenfix/RomBluetooth$1;->this$0:Lpenfix/RomBluetooth;

    # getter for: Lpenfix/RomBluetooth;->serviceLock:Ljava/util/concurrent/locks/ReadWriteLock;
    invoke-static {v1}, Lpenfix/RomBluetooth;->access$000(Lpenfix/RomBluetooth;)Ljava/util/concurrent/locks/ReadWriteLock;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/concurrent/locks/ReadWriteLock;->readLock()Ljava/util/concurrent/locks/Lock;

    move-result-object v1

    invoke-interface {v1}, Ljava/util/concurrent/locks/Lock;->unlock()V

    :cond_5b
    throw v0
.end method
