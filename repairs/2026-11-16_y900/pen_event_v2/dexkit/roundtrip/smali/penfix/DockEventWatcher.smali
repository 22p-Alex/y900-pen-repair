.class final Lpenfix/DockEventWatcher;
.super Ljava/lang/Object;
.source "DockEventWatcher.java"

# interfaces
.implements Ljava/lang/AutoCloseable;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/DockEventWatcher$Notice;
    }
.end annotation


# instance fields
.field private volatile closed:Z

.field private volatile healthy:Z

.field private final journal:Lpenfix/core/FactoryIdentityJournal;

.field private final notice:Lpenfix/DockEventWatcher$Notice;

.field private final socket:Ljava/io/FileDescriptor;

.field private final stop:[Ljava/io/FileDescriptor;

.field private final thread:Ljava/lang/Thread;


# direct methods
.method constructor <init>(Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;)V
    .registers 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 24
    new-instance v0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda2;

    invoke-direct {v0}, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda2;-><init>()V

    invoke-direct {p0, p1, p2, v0}, Lpenfix/DockEventWatcher;-><init>(Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;Ljava/util/function/Consumer;)V

    .line 25
    return-void
.end method

.method constructor <init>(Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;Ljava/util/function/Consumer;)V
    .registers 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/Runnable;",
            "Lpenfix/DockEventWatcher$Notice;",
            "Ljava/util/function/Consumer<",
            "Lpenfix/core/FactoryChargeEvent;",
            ">;)V"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 27
    new-instance v0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda1;

    invoke-direct {v0}, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda1;-><init>()V

    invoke-direct {p0, p1, p2, p3, v0}, Lpenfix/DockEventWatcher;-><init>(Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;Ljava/util/function/Consumer;Ljava/util/function/Consumer;)V

    .line 28
    return-void
.end method

.method constructor <init>(Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;Ljava/util/function/Consumer;Ljava/util/function/Consumer;)V
    .registers 16
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/lang/Runnable;",
            "Lpenfix/DockEventWatcher$Notice;",
            "Ljava/util/function/Consumer<",
            "Lpenfix/core/FactoryChargeEvent;",
            ">;",
            "Ljava/util/function/Consumer<",
            "Lpenfix/core/FactoryTpEvent;",
            ">;)V"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 29
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 21
    new-instance v0, Lpenfix/core/FactoryIdentityJournal;

    invoke-direct {v0}, Lpenfix/core/FactoryIdentityJournal;-><init>()V

    iput-object v0, p0, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    .line 30
    iput-object p2, p0, Lpenfix/DockEventWatcher;->notice:Lpenfix/DockEventWatcher$Notice;

    .line 31
    sget v0, Landroid/system/OsConstants;->AF_NETLINK:I

    sget v1, Landroid/system/OsConstants;->SOCK_DGRAM:I

    const/16 v2, 0xf

    invoke-static {v0, v1, v2}, Landroid/system/Os;->socket(III)Ljava/io/FileDescriptor;

    move-result-object v0

    iput-object v0, p0, Lpenfix/DockEventWatcher;->socket:Ljava/io/FileDescriptor;

    .line 32
    nop

    .line 34
    const/4 v0, 0x0

    const/4 v1, 0x0

    :try_start_1b
    const-string v2, "android.system.NetlinkSocketAddress"

    invoke-static {v2}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object v2

    sget-object v3, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    sget-object v4, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    filled-new-array {v3, v4}, [Ljava/lang/Class;

    move-result-object v3

    .line 35
    invoke-virtual {v2, v3}, Ljava/lang/Class;->getConstructor([Ljava/lang/Class;)Ljava/lang/reflect/Constructor;

    move-result-object v2

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    const/4 v4, 0x1

    invoke-static {v4}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v5

    filled-new-array {v3, v5}, [Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v2, v3}, Ljava/lang/reflect/Constructor;->newInstance([Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/net/SocketAddress;

    .line 36
    iget-object v3, p0, Lpenfix/DockEventWatcher;->socket:Ljava/io/FileDescriptor;

    invoke-static {v3, v2}, Landroid/system/Os;->bind(Ljava/io/FileDescriptor;Ljava/net/SocketAddress;)V

    .line 37
    invoke-static {}, Landroid/system/Os;->pipe()[Ljava/io/FileDescriptor;

    move-result-object v1

    .line 38
    iget-object v2, p0, Lpenfix/DockEventWatcher;->socket:Ljava/io/FileDescriptor;

    aget-object v3, v1, v0

    aget-object v5, v1, v4

    filled-new-array {v2, v3, v5}, [Ljava/io/FileDescriptor;

    move-result-object v2

    move v3, v0

    :goto_54
    const/4 v5, 0x3

    if-ge v3, v5, :cond_63

    aget-object v5, v2, v3

    .line 39
    sget v6, Landroid/system/OsConstants;->F_SETFD:I

    sget v7, Landroid/system/OsConstants;->FD_CLOEXEC:I

    invoke-static {v5, v6, v7}, Landroid/system/Os;->fcntlInt(Ljava/io/FileDescriptor;II)I
    :try_end_60
    .catch Ljava/lang/Exception; {:try_start_1b .. :try_end_60} :catch_8c

    .line 38
    add-int/lit8 v3, v3, 0x1

    goto :goto_54

    .line 42
    :cond_63
    nop

    .line 43
    iput-object v1, p0, Lpenfix/DockEventWatcher;->stop:[Ljava/io/FileDescriptor;

    iput-boolean v4, p0, Lpenfix/DockEventWatcher;->healthy:Z

    .line 44
    new-instance v0, Ljava/lang/Thread;

    new-instance v1, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;

    move-object v5, v1

    move-object v6, p0

    move-object v7, p3

    move-object v8, p4

    move-object v9, p1

    move-object v10, p2

    invoke-direct/range {v5 .. v10}, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;-><init>(Lpenfix/DockEventWatcher;Ljava/util/function/Consumer;Ljava/util/function/Consumer;Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;)V

    const-string p1, "pen-dock-events"

    invoke-direct {v0, v1, p1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    iput-object v0, p0, Lpenfix/DockEventWatcher;->thread:Ljava/lang/Thread;

    .line 67
    iget-object p1, p0, Lpenfix/DockEventWatcher;->thread:Ljava/lang/Thread;

    invoke-virtual {p1, v4}, Ljava/lang/Thread;->setDaemon(Z)V

    iget-object p1, p0, Lpenfix/DockEventWatcher;->thread:Ljava/lang/Thread;

    invoke-virtual {p1}, Ljava/lang/Thread;->start()V

    const-string p1, "DOCK_EVENTS_READY blocking=1"

    invoke-interface {p2, p1}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V

    .line 68
    return-void

    .line 40
    :catch_8c
    move-exception p1

    :try_start_8d
    iget-object p2, p0, Lpenfix/DockEventWatcher;->socket:Ljava/io/FileDescriptor;

    invoke-static {p2}, Landroid/system/Os;->close(Ljava/io/FileDescriptor;)V
    :try_end_92
    .catch Ljava/lang/Exception; {:try_start_8d .. :try_end_92} :catch_93

    goto :goto_94

    :catch_93
    move-exception p2

    .line 41
    :goto_94
    if-eqz v1, :cond_a3

    array-length p2, v1

    :goto_97
    if-ge v0, p2, :cond_a3

    aget-object p3, v1, v0

    :try_start_9b
    invoke-static {p3}, Landroid/system/Os;->close(Ljava/io/FileDescriptor;)V
    :try_end_9e
    .catch Ljava/lang/Exception; {:try_start_9b .. :try_end_9e} :catch_9f

    goto :goto_a0

    :catch_9f
    move-exception p3

    :goto_a0
    add-int/lit8 v0, v0, 0x1

    goto :goto_97

    .line 42
    :cond_a3
    throw p1
.end method

.method private static kernelSequence()J
    .registers 2

    .line 70
    :try_start_0
    const-string v0, "/sys/kernel/uevent_seqnum"

    invoke-static {v0}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v0
    :try_end_a
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_a} :catch_b

    return-wide v0

    :catch_b
    move-exception v0

    const-wide/16 v0, -0x1

    return-wide v0
.end method

.method static synthetic lambda$new$0(Lpenfix/core/FactoryChargeEvent;)V
    .registers 1

    .line 24
    return-void
.end method

.method static synthetic lambda$new$1(Lpenfix/core/FactoryTpEvent;)V
    .registers 1

    .line 27
    return-void
.end method


# virtual methods
.method declared-synchronized checkpoint(Ljava/nio/file/Path;)V
    .registers 13

    monitor-enter p0

    .line 90
    :try_start_1
    const-string v0, "factory-identity.checkpoint"

    invoke-interface {p1, v0}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v0

    const-string v1, "factory-identity.checkpoint.tmp"

    invoke-interface {p1, v1}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object p1
    :try_end_d
    .catchall {:try_start_1 .. :try_end_d} :catchall_ec

    .line 92
    :try_start_d
    invoke-static {}, Lpenfix/DockEventWatcher;->kernelSequence()J

    move-result-wide v7

    const-string v1, "/proc/sys/kernel/random/boot_id"

    invoke-static {v1}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    .line 93
    iget-object v1, p0, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    .line 94
    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v3

    iget-object v3, v3, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v4, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    const/4 v9, 0x1

    const/4 v10, 0x0

    if-ne v3, v4, :cond_27

    move v5, v9

    goto :goto_28

    :cond_27
    move v5, v10

    :goto_28
    iget-boolean v3, p0, Lpenfix/DockEventWatcher;->healthy:Z

    if-eqz v3, :cond_32

    iget-boolean v3, p0, Lpenfix/DockEventWatcher;->closed:Z

    if-nez v3, :cond_32

    move v6, v9

    goto :goto_33

    :cond_32
    move v6, v10

    .line 93
    :goto_33
    move-wide v3, v7

    invoke-virtual/range {v1 .. v6}, Lpenfix/core/FactoryIdentityJournal;->snapshot(Ljava/lang/String;JZZ)Lpenfix/core/FactoryIdentityJournal$Snapshot;

    move-result-object v1

    .line 95
    if-nez v1, :cond_4b

    invoke-static {v0}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z

    iget-object v1, p0, Lpenfix/DockEventWatcher;->notice:Lpenfix/DockEventWatcher$Notice;

    const-string v2, "FACTORY_IDENTITY_CHECKPOINT_SKIP proof_missing=1"

    invoke-interface {v1, v2}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V
    :try_end_44
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_44} :catch_bb
    .catchall {:try_start_d .. :try_end_44} :catchall_b9

    .line 102
    :try_start_44
    invoke-static {p1}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z
    :try_end_47
    .catch Ljava/lang/Exception; {:try_start_44 .. :try_end_47} :catch_48
    .catchall {:try_start_44 .. :try_end_47} :catchall_ec

    goto :goto_49

    :catch_48
    move-exception p1

    .line 95
    :goto_49
    monitor-exit p0

    return-void

    .line 96
    :cond_4b
    :try_start_4b
    invoke-virtual {v1}, Lpenfix/core/FactoryIdentityJournal$Snapshot;->encode()Ljava/lang/String;

    move-result-object v1

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v1, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v1

    new-array v2, v10, [Ljava/nio/file/OpenOption;

    invoke-static {p1, v1, v2}, Ljava/nio/file/Files;->write(Ljava/nio/file/Path;[B[Ljava/nio/file/OpenOption;)Ljava/nio/file/Path;

    .line 97
    invoke-interface {p1}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0x180

    invoke-static {v1, v2}, Landroid/system/Os;->chmod(Ljava/lang/String;I)V

    .line 98
    invoke-static {}, Lpenfix/DockEventWatcher;->kernelSequence()J

    move-result-wide v1

    cmp-long v1, v1, v7

    if-nez v1, :cond_a8

    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v1

    iget-object v1, v1, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v2, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-eq v1, v2, :cond_76

    goto :goto_a8

    .line 99
    :cond_76
    const/4 v1, 0x2

    new-array v1, v1, [Ljava/nio/file/CopyOption;

    sget-object v2, Ljava/nio/file/StandardCopyOption;->ATOMIC_MOVE:Ljava/nio/file/StandardCopyOption;

    aput-object v2, v1, v10

    sget-object v2, Ljava/nio/file/StandardCopyOption;->REPLACE_EXISTING:Ljava/nio/file/StandardCopyOption;

    aput-object v2, v1, v9

    invoke-static {p1, v0, v1}, Ljava/nio/file/Files;->move(Ljava/nio/file/Path;Ljava/nio/file/Path;[Ljava/nio/file/CopyOption;)Ljava/nio/file/Path;

    .line 100
    iget-object v1, p0, Lpenfix/DockEventWatcher;->notice:Lpenfix/DockEventWatcher$Notice;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "FACTORY_IDENTITY_CHECKPOINT_SAVED seq="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v7, v8}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " per_event_writes=0"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-interface {v1, v2}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V
    :try_end_a2
    .catch Ljava/lang/Exception; {:try_start_4b .. :try_end_a2} :catch_bb
    .catchall {:try_start_4b .. :try_end_a2} :catchall_b9

    .line 102
    :try_start_a2
    invoke-static {p1}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z
    :try_end_a5
    .catch Ljava/lang/Exception; {:try_start_a2 .. :try_end_a5} :catch_a6
    .catchall {:try_start_a2 .. :try_end_a5} :catchall_ec

    goto :goto_e4

    :catch_a6
    move-exception p1

    goto :goto_e4

    .line 98
    :cond_a8
    :goto_a8
    :try_start_a8
    invoke-static {v0}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z

    iget-object v1, p0, Lpenfix/DockEventWatcher;->notice:Lpenfix/DockEventWatcher$Notice;

    const-string v2, "FACTORY_IDENTITY_CHECKPOINT_SKIP changed=1"

    invoke-interface {v1, v2}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V
    :try_end_b2
    .catch Ljava/lang/Exception; {:try_start_a8 .. :try_end_b2} :catch_bb
    .catchall {:try_start_a8 .. :try_end_b2} :catchall_b9

    .line 102
    :try_start_b2
    invoke-static {p1}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z
    :try_end_b5
    .catch Ljava/lang/Exception; {:try_start_b2 .. :try_end_b5} :catch_b6
    .catchall {:try_start_b2 .. :try_end_b5} :catchall_ec

    goto :goto_b7

    :catch_b6
    move-exception p1

    .line 98
    :goto_b7
    monitor-exit p0

    return-void

    .line 102
    :catchall_b9
    move-exception v0

    goto :goto_e6

    .line 101
    :catch_bb
    move-exception v1

    :try_start_bc
    invoke-static {v0}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z
    :try_end_bf
    .catch Ljava/lang/Exception; {:try_start_bc .. :try_end_bf} :catch_c0
    .catchall {:try_start_bc .. :try_end_bf} :catchall_b9

    goto :goto_c1

    :catch_c0
    move-exception v0

    :goto_c1
    :try_start_c1
    iget-object v0, p0, Lpenfix/DockEventWatcher;->notice:Lpenfix/DockEventWatcher$Notice;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "FACTORY_IDENTITY_CHECKPOINT_FAILED "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-interface {v0, v1}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V
    :try_end_e1
    .catchall {:try_start_c1 .. :try_end_e1} :catchall_b9

    .line 102
    :try_start_e1
    invoke-static {p1}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z
    :try_end_e4
    .catch Ljava/lang/Exception; {:try_start_e1 .. :try_end_e4} :catch_a6
    .catchall {:try_start_e1 .. :try_end_e4} :catchall_ec

    .line 103
    :goto_e4
    monitor-exit p0

    return-void

    .line 102
    :goto_e6
    :try_start_e6
    invoke-static {p1}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z
    :try_end_e9
    .catch Ljava/lang/Exception; {:try_start_e6 .. :try_end_e9} :catch_ea
    .catchall {:try_start_e6 .. :try_end_e9} :catchall_ec

    goto :goto_eb

    :catch_ea
    move-exception p1

    :goto_eb
    :try_start_eb
    throw v0
    :try_end_ec
    .catchall {:try_start_eb .. :try_end_ec} :catchall_ec

    .line 89
    :catchall_ec
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method public close()V
    .registers 5

    .line 105
    monitor-enter p0

    :try_start_1
    iget-boolean v0, p0, Lpenfix/DockEventWatcher;->closed:Z

    if-eqz v0, :cond_7

    monitor-exit p0

    return-void

    :cond_7
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/DockEventWatcher;->closed:Z

    monitor-exit p0
    :try_end_b
    .catchall {:try_start_1 .. :try_end_b} :catchall_2a

    .line 106
    :try_start_b
    iget-object v1, p0, Lpenfix/DockEventWatcher;->stop:[Ljava/io/FileDescriptor;

    aget-object v1, v1, v0

    new-array v2, v0, [B

    const/4 v3, 0x0

    aput-byte v0, v2, v3

    invoke-static {v1, v2, v3, v0}, Landroid/system/Os;->write(Ljava/io/FileDescriptor;[BII)I
    :try_end_17
    .catch Ljava/lang/Exception; {:try_start_b .. :try_end_17} :catch_18

    goto :goto_19

    :catch_18
    move-exception v0

    .line 107
    :goto_19
    :try_start_19
    iget-object v0, p0, Lpenfix/DockEventWatcher;->thread:Ljava/lang/Thread;

    const-wide/16 v1, 0x1f4

    invoke-virtual {v0, v1, v2}, Ljava/lang/Thread;->join(J)V
    :try_end_20
    .catch Ljava/lang/InterruptedException; {:try_start_19 .. :try_end_20} :catch_21

    goto :goto_29

    :catch_21
    move-exception v0

    invoke-static {}, Ljava/lang/Thread;->currentThread()Ljava/lang/Thread;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Thread;->interrupt()V

    .line 108
    :goto_29
    return-void

    .line 105
    :catchall_2a
    move-exception v0

    :try_start_2b
    monitor-exit p0
    :try_end_2c
    .catchall {:try_start_2b .. :try_end_2c} :catchall_2a

    throw v0
.end method

.method healthy()Z
    .registers 2

    .line 69
    iget-boolean v0, p0, Lpenfix/DockEventWatcher;->healthy:Z

    return v0
.end method

.method synthetic lambda$new$2$penfix-DockEventWatcher(Ljava/util/function/Consumer;Ljava/util/function/Consumer;Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;)V
    .registers 23

    .line 45
    move-object/from16 v1, p0

    move-object/from16 v2, p1

    move-object/from16 v3, p2

    new-instance v0, Lpenfix/core/DockEventFilter;

    invoke-direct {v0}, Lpenfix/core/DockEventFilter;-><init>()V

    const/high16 v10, 0x10000

    new-array v11, v10, [B

    .line 46
    new-instance v12, Landroid/system/StructPollfd;

    invoke-direct {v12}, Landroid/system/StructPollfd;-><init>()V

    iget-object v4, v1, Lpenfix/DockEventWatcher;->socket:Ljava/io/FileDescriptor;

    iput-object v4, v12, Landroid/system/StructPollfd;->fd:Ljava/io/FileDescriptor;

    sget v4, Landroid/system/OsConstants;->POLLIN:I

    int-to-short v4, v4

    iput-short v4, v12, Landroid/system/StructPollfd;->events:S

    .line 47
    new-instance v13, Landroid/system/StructPollfd;

    invoke-direct {v13}, Landroid/system/StructPollfd;-><init>()V

    iget-object v4, v1, Lpenfix/DockEventWatcher;->stop:[Ljava/io/FileDescriptor;

    const/4 v14, 0x0

    aget-object v4, v4, v14

    iput-object v4, v13, Landroid/system/StructPollfd;->fd:Ljava/io/FileDescriptor;

    sget v4, Landroid/system/OsConstants;->POLLIN:I

    int-to-short v4, v4

    iput-short v4, v13, Landroid/system/StructPollfd;->events:S

    .line 49
    :goto_2e
    const/4 v15, 0x3

    const/16 v16, 0x1

    const/4 v9, 0x0

    :try_start_32
    iget-boolean v4, v1, Lpenfix/DockEventWatcher;->closed:Z

    if-nez v4, :cond_b9

    .line 50
    filled-new-array {v12, v13}, [Landroid/system/StructPollfd;

    move-result-object v4

    const/4 v5, -0x1

    invoke-static {v4, v5}, Landroid/system/Os;->poll([Landroid/system/StructPollfd;I)I

    .line 51
    iget-boolean v4, v1, Lpenfix/DockEventWatcher;->closed:Z

    if-nez v4, :cond_b7

    iget-short v4, v13, Landroid/system/StructPollfd;->revents:S

    if-eqz v4, :cond_49

    move-object v10, v9

    goto/16 :goto_ba

    .line 52
    :cond_49
    iget-short v4, v12, Landroid/system/StructPollfd;->revents:S

    sget v5, Landroid/system/OsConstants;->POLLIN:I

    and-int/2addr v4, v5

    if-eqz v4, :cond_ac

    .line 53
    iget-object v4, v1, Lpenfix/DockEventWatcher;->socket:Ljava/io/FileDescriptor;
    :try_end_52
    .catch Ljava/lang/Exception; {:try_start_32 .. :try_end_52} :catch_e9
    .catchall {:try_start_32 .. :try_end_52} :catchall_e5

    const/4 v8, 0x0

    const/16 v17, 0x0

    const/4 v6, 0x0

    move-object v5, v11

    move v7, v10

    move-object v10, v9

    move-object/from16 v9, v17

    :try_start_5b
    invoke-static/range {v4 .. v9}, Landroid/system/Os;->recvfrom(Ljava/io/FileDescriptor;[BIIILjava/net/InetSocketAddress;)I

    move-result v4

    .line 54
    monitor-enter p0
    :try_end_60
    .catch Ljava/lang/Exception; {:try_start_5b .. :try_end_60} :catch_b5
    .catchall {:try_start_5b .. :try_end_60} :catchall_131

    .line 55
    :try_start_60
    invoke-static {v11, v4}, Lpenfix/core/KernelPenFrame;->parse([BI)Lpenfix/core/KernelPenFrame;

    move-result-object v5

    .line 56
    invoke-static {v11, v4}, Lpenfix/core/FactoryChargeEvent;->parse([BI)Lpenfix/core/FactoryChargeEvent;

    move-result-object v6

    .line 57
    if-eqz v6, :cond_72

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v7

    invoke-virtual {v6, v7, v8}, Lpenfix/core/FactoryChargeEvent;->received(J)Lpenfix/core/FactoryChargeEvent;

    move-result-object v6

    .line 58
    :cond_72
    iget-object v7, v1, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    invoke-virtual {v7, v5, v6}, Lpenfix/core/FactoryIdentityJournal;->observe(Lpenfix/core/KernelPenFrame;Lpenfix/core/FactoryChargeEvent;)Z

    move-result v7

    if-eqz v7, :cond_80

    invoke-interface {v2, v10}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    invoke-interface {v3, v10}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 59
    :cond_80
    if-nez v6, :cond_88

    invoke-static {v11, v4}, Lpenfix/core/FactoryChargeEvent;->chargerFrame([BI)Z

    move-result v7

    if-eqz v7, :cond_8b

    :cond_88
    invoke-interface {v2, v6}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 60
    :cond_8b
    invoke-static {v5}, Lpenfix/core/FactoryTpEvent;->source(Lpenfix/core/KernelPenFrame;)Z

    move-result v6

    if-eqz v6, :cond_9c

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v6

    invoke-static {v5, v6, v7}, Lpenfix/core/FactoryTpEvent;->parse(Lpenfix/core/KernelPenFrame;J)Lpenfix/core/FactoryTpEvent;

    move-result-object v5

    invoke-interface {v3, v5}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 61
    :cond_9c
    invoke-virtual {v0, v11, v4}, Lpenfix/core/DockEventFilter;->accept([BI)Z

    move-result v4

    if-eqz v4, :cond_a5

    invoke-interface/range {p3 .. p3}, Ljava/lang/Runnable;->run()V

    .line 62
    :cond_a5
    monitor-exit p0

    .line 63
    const/high16 v10, 0x10000

    goto :goto_2e

    .line 62
    :catchall_a9
    move-exception v0

    monitor-exit p0
    :try_end_ab
    .catchall {:try_start_60 .. :try_end_ab} :catchall_a9

    :try_start_ab
    throw v0

    .line 52
    :cond_ac
    move-object v10, v9

    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v4, "netlink poll failed"

    invoke-direct {v0, v4}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_b5
    .catch Ljava/lang/Exception; {:try_start_ab .. :try_end_b5} :catch_b5
    .catchall {:try_start_ab .. :try_end_b5} :catchall_131

    .line 64
    :catch_b5
    move-exception v0

    goto :goto_eb

    .line 51
    :cond_b7
    move-object v10, v9

    goto :goto_ba

    .line 49
    :cond_b9
    move-object v10, v9

    .line 65
    :goto_ba
    iput-boolean v14, v1, Lpenfix/DockEventWatcher;->healthy:Z

    iget-object v0, v1, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    invoke-virtual {v0}, Lpenfix/core/FactoryIdentityJournal;->invalidate()V

    iget-object v0, v1, Lpenfix/DockEventWatcher;->socket:Ljava/io/FileDescriptor;

    iget-object v4, v1, Lpenfix/DockEventWatcher;->stop:[Ljava/io/FileDescriptor;

    aget-object v4, v4, v14

    iget-object v5, v1, Lpenfix/DockEventWatcher;->stop:[Ljava/io/FileDescriptor;

    aget-object v5, v5, v16

    filled-new-array {v0, v4, v5}, [Ljava/io/FileDescriptor;

    move-result-object v4

    :goto_cf
    if-ge v14, v15, :cond_db

    aget-object v0, v4, v14

    :try_start_d3
    invoke-static {v0}, Landroid/system/Os;->close(Ljava/io/FileDescriptor;)V
    :try_end_d6
    .catch Ljava/lang/Exception; {:try_start_d3 .. :try_end_d6} :catch_d7

    goto :goto_d8

    :catch_d7
    move-exception v0

    :goto_d8
    add-int/lit8 v14, v14, 0x1

    goto :goto_cf

    :cond_db
    invoke-interface {v2, v10}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    invoke-interface {v3, v10}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    invoke-interface/range {p3 .. p3}, Ljava/lang/Runnable;->run()V

    goto :goto_130

    :catchall_e5
    move-exception v0

    move-object v10, v9

    :goto_e7
    move-object v4, v0

    goto :goto_133

    .line 64
    :catch_e9
    move-exception v0

    move-object v10, v9

    :goto_eb
    :try_start_eb
    iget-boolean v4, v1, Lpenfix/DockEventWatcher;->closed:Z

    if-nez v4, :cond_10f

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "DOCK_EVENTS_FAILED "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    move-object/from16 v4, p4

    invoke-interface {v4, v0}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V
    :try_end_10f
    .catchall {:try_start_eb .. :try_end_10f} :catchall_131

    .line 65
    :cond_10f
    iput-boolean v14, v1, Lpenfix/DockEventWatcher;->healthy:Z

    iget-object v0, v1, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    invoke-virtual {v0}, Lpenfix/core/FactoryIdentityJournal;->invalidate()V

    iget-object v0, v1, Lpenfix/DockEventWatcher;->socket:Ljava/io/FileDescriptor;

    iget-object v4, v1, Lpenfix/DockEventWatcher;->stop:[Ljava/io/FileDescriptor;

    aget-object v4, v4, v14

    iget-object v5, v1, Lpenfix/DockEventWatcher;->stop:[Ljava/io/FileDescriptor;

    aget-object v5, v5, v16

    filled-new-array {v0, v4, v5}, [Ljava/io/FileDescriptor;

    move-result-object v4

    :goto_124
    if-ge v14, v15, :cond_db

    aget-object v0, v4, v14

    :try_start_128
    invoke-static {v0}, Landroid/system/Os;->close(Ljava/io/FileDescriptor;)V
    :try_end_12b
    .catch Ljava/lang/Exception; {:try_start_128 .. :try_end_12b} :catch_12c

    goto :goto_12d

    :catch_12c
    move-exception v0

    :goto_12d
    add-int/lit8 v14, v14, 0x1

    goto :goto_124

    .line 66
    :goto_130
    return-void

    .line 65
    :catchall_131
    move-exception v0

    goto :goto_e7

    :goto_133
    iput-boolean v14, v1, Lpenfix/DockEventWatcher;->healthy:Z

    iget-object v0, v1, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    invoke-virtual {v0}, Lpenfix/core/FactoryIdentityJournal;->invalidate()V

    iget-object v0, v1, Lpenfix/DockEventWatcher;->socket:Ljava/io/FileDescriptor;

    iget-object v5, v1, Lpenfix/DockEventWatcher;->stop:[Ljava/io/FileDescriptor;

    aget-object v5, v5, v14

    iget-object v6, v1, Lpenfix/DockEventWatcher;->stop:[Ljava/io/FileDescriptor;

    aget-object v6, v6, v16

    filled-new-array {v0, v5, v6}, [Ljava/io/FileDescriptor;

    move-result-object v5

    :goto_148
    if-ge v14, v15, :cond_154

    aget-object v0, v5, v14

    :try_start_14c
    invoke-static {v0}, Landroid/system/Os;->close(Ljava/io/FileDescriptor;)V
    :try_end_14f
    .catch Ljava/lang/Exception; {:try_start_14c .. :try_end_14f} :catch_150

    goto :goto_151

    :catch_150
    move-exception v0

    :goto_151
    add-int/lit8 v14, v14, 0x1

    goto :goto_148

    :cond_154
    invoke-interface {v2, v10}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    invoke-interface {v3, v10}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    invoke-interface/range {p3 .. p3}, Ljava/lang/Runnable;->run()V

    throw v4
.end method

.method declared-synchronized restore(Ljava/nio/file/Path;)Lpenfix/core/FactoryIdentityJournal$Snapshot;
    .registers 18

    move-object/from16 v1, p0

    monitor-enter p0

    .line 73
    :try_start_3
    const-string v0, "factory-identity.checkpoint"

    move-object/from16 v2, p1

    invoke-interface {v2, v0}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v0
    :try_end_b
    .catchall {:try_start_3 .. :try_end_b} :catchall_12e

    .line 75
    const/4 v2, 0x0

    :try_start_c
    sget-object v3, Ljava/nio/file/LinkOption;->NOFOLLOW_LINKS:Ljava/nio/file/LinkOption;

    filled-new-array {v3}, [Ljava/nio/file/LinkOption;

    move-result-object v3

    invoke-static {v0, v3}, Ljava/nio/file/Files;->isRegularFile(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v3

    if-eqz v3, :cond_32

    invoke-static {v0}, Ljava/nio/file/Files;->size(Ljava/nio/file/Path;)J

    move-result-wide v3

    const-wide/16 v5, 0x400

    cmp-long v3, v3, v5

    if-gtz v3, :cond_32

    .line 76
    new-instance v3, Ljava/lang/String;

    invoke-static {v0}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B

    move-result-object v4

    sget-object v5, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v3, v4, v5}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-static {v3}, Lpenfix/core/FactoryIdentityJournal;->decode(Ljava/lang/String;)Lpenfix/core/FactoryIdentityJournal$Snapshot;

    move-result-object v3

    goto :goto_33

    :cond_32
    move-object v3, v2

    .line 77
    :goto_33
    invoke-static {v0}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z

    .line 78
    invoke-static {}, Lpenfix/DockEventWatcher;->kernelSequence()J

    move-result-wide v11

    const-string v0, "/proc/sys/kernel/random/boot_id"

    invoke-static {v0}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 79
    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v4

    iget-object v4, v4, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v5, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    const/4 v13, 0x1

    const/4 v14, 0x0

    if-ne v4, v5, :cond_4e

    move v15, v13

    goto :goto_4f

    :cond_4e
    move v15, v14

    .line 80
    :goto_4f
    const-wide/16 v4, 0x1

    cmp-long v4, v11, v4

    if-gez v4, :cond_59

    const-string v4, "KERNEL_SEQUENCE_UNAVAILABLE"

    :goto_57
    move-object v10, v4

    goto :goto_6f

    :cond_59
    iget-object v4, v1, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    iget-boolean v5, v1, Lpenfix/DockEventWatcher;->healthy:Z

    if-eqz v5, :cond_65

    iget-boolean v5, v1, Lpenfix/DockEventWatcher;->closed:Z

    if-nez v5, :cond_65

    move v10, v13

    goto :goto_66

    :cond_65
    move v10, v14

    :goto_66
    move-object v5, v3

    move-object v6, v0

    move-wide v7, v11

    move v9, v15

    invoke-virtual/range {v4 .. v10}, Lpenfix/core/FactoryIdentityJournal;->restoreReason(Lpenfix/core/FactoryIdentityJournal$Snapshot;Ljava/lang/String;JZZ)Ljava/lang/String;

    move-result-object v4

    goto :goto_57

    .line 81
    :goto_6f
    const-string v4, "ACCEPT"

    invoke-virtual {v4, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    if-eqz v4, :cond_d0

    iget-object v4, v1, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    iget-boolean v5, v1, Lpenfix/DockEventWatcher;->healthy:Z

    if-eqz v5, :cond_82

    iget-boolean v5, v1, Lpenfix/DockEventWatcher;->closed:Z

    if-nez v5, :cond_82

    move v14, v13

    :cond_82
    move-object v5, v3

    move-object v6, v0

    move-wide v7, v11

    move v9, v15

    move-object v0, v10

    move v10, v14

    invoke-virtual/range {v4 .. v10}, Lpenfix/core/FactoryIdentityJournal;->restore(Lpenfix/core/FactoryIdentityJournal$Snapshot;Ljava/lang/String;JZZ)Z

    move-result v4

    if-nez v4, :cond_8f

    goto :goto_d1

    .line 84
    :cond_8f
    invoke-static {}, Lpenfix/DockEventWatcher;->kernelSequence()J

    move-result-wide v4

    cmp-long v0, v4, v11

    if-nez v0, :cond_c2

    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v0

    iget-object v0, v0, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v4, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-eq v0, v4, :cond_a2

    goto :goto_c2

    .line 85
    :cond_a2
    iget-object v0, v1, Lpenfix/DockEventWatcher;->notice:Lpenfix/DockEventWatcher$Notice;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "FACTORY_IDENTITY_RESTORED seq="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, " actions=0 fresh=0"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-interface {v0, v4}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V
    :try_end_c0
    .catch Ljava/lang/Exception; {:try_start_c .. :try_end_c0} :catch_106
    .catchall {:try_start_c .. :try_end_c0} :catchall_12e

    monitor-exit p0

    return-object v3

    .line 84
    :cond_c2
    :goto_c2
    :try_start_c2
    iget-object v0, v1, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    invoke-virtual {v0}, Lpenfix/core/FactoryIdentityJournal;->invalidate()V

    iget-object v0, v1, Lpenfix/DockEventWatcher;->notice:Lpenfix/DockEventWatcher$Notice;

    const-string v3, "FACTORY_IDENTITY_RESTORE_REJECTED reason=STATE_CHANGED_DURING_RESTORE"

    invoke-interface {v0, v3}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V
    :try_end_ce
    .catch Ljava/lang/Exception; {:try_start_c2 .. :try_end_ce} :catch_106
    .catchall {:try_start_c2 .. :try_end_ce} :catchall_12e

    monitor-exit p0

    return-object v2

    .line 81
    :cond_d0
    move-object v0, v10

    .line 82
    :goto_d1
    :try_start_d1
    iget-object v4, v1, Lpenfix/DockEventWatcher;->notice:Lpenfix/DockEventWatcher$Notice;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "FACTORY_IDENTITY_RESTORE_REJECTED reason="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v5, " checkpoint_seq="

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    if-nez v3, :cond_ed

    const-wide/16 v5, -0x1

    goto :goto_ef

    :cond_ed
    iget-wide v5, v3, Lpenfix/core/FactoryIdentityJournal$Snapshot;->sequence:J

    :goto_ef
    invoke-virtual {v0, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v3, " kernel_seq="

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v4, v0}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V
    :try_end_104
    .catch Ljava/lang/Exception; {:try_start_d1 .. :try_end_104} :catch_106
    .catchall {:try_start_d1 .. :try_end_104} :catchall_12e

    monitor-exit p0

    return-object v2

    .line 86
    :catch_106
    move-exception v0

    :try_start_107
    iget-object v3, v1, Lpenfix/DockEventWatcher;->journal:Lpenfix/core/FactoryIdentityJournal;

    invoke-virtual {v3}, Lpenfix/core/FactoryIdentityJournal;->invalidate()V

    iget-object v3, v1, Lpenfix/DockEventWatcher;->notice:Lpenfix/DockEventWatcher$Notice;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "FACTORY_IDENTITY_RESTORE_REJECTED "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v3, v0}, Lpenfix/DockEventWatcher$Notice;->send(Ljava/lang/String;)V
    :try_end_12c
    .catchall {:try_start_107 .. :try_end_12c} :catchall_12e

    monitor-exit p0

    return-object v2

    .line 72
    :catchall_12e
    move-exception v0

    monitor-exit p0

    throw v0
.end method
