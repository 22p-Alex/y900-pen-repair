.class public final Lpenfix/core/FactoryCommonJournal;
.super Ljava/lang/Object;
.source "FactoryCommonJournal.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/FactoryCommonJournal$Loaded;,
        Lpenfix/core/FactoryCommonJournal$Kind;
    }
.end annotation


# instance fields
.field private final path:Ljava/nio/file/Path;


# direct methods
.method public constructor <init>(Ljava/nio/file/Path;)V
    .registers 2

    .line 17
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    return-void
.end method

.method private static privateMode(Ljava/nio/file/Path;)V
    .registers 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 47
    :try_start_0
    const-string v0, "rw-------"

    invoke-static {v0}, Ljava/nio/file/attribute/PosixFilePermissions;->fromString(Ljava/lang/String;)Ljava/util/Set;

    move-result-object v0

    invoke-static {p0, v0}, Ljava/nio/file/Files;->setPosixFilePermissions(Ljava/nio/file/Path;Ljava/util/Set;)Ljava/nio/file/Path;
    :try_end_9
    .catch Ljava/lang/UnsupportedOperationException; {:try_start_0 .. :try_end_9} :catch_a

    goto :goto_b

    .line 48
    :catch_a
    move-exception p0

    :goto_b
    nop

    .line 49
    return-void
.end method


# virtual methods
.method public clear(Lpenfix/core/FactoryCommonLifecycle$Pending;)Z
    .registers 6

    .line 42
    const/4 v0, 0x0

    :try_start_1
    invoke-virtual {p0}, Lpenfix/core/FactoryCommonJournal;->load()Lpenfix/core/FactoryCommonJournal$Loaded;

    move-result-object v1

    if-eqz p1, :cond_32

    iget-object v2, v1, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    sget-object v3, Lpenfix/core/FactoryCommonJournal$Kind;->VALID:Lpenfix/core/FactoryCommonJournal$Kind;

    if-ne v2, v3, :cond_32

    iget-object v1, v1, Lpenfix/core/FactoryCommonJournal$Loaded;->value:Lpenfix/core/FactoryCommonLifecycle$Pending;

    invoke-virtual {v1}, Lpenfix/core/FactoryCommonLifecycle$Pending;->encode()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p1}, Lpenfix/core/FactoryCommonLifecycle$Pending;->encode()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v1, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_1e

    goto :goto_32

    .line 43
    :cond_1e
    iget-object p1, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    invoke-static {p1}, Ljava/nio/file/Files;->delete(Ljava/nio/file/Path;)V

    iget-object p1, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    sget-object v1, Ljava/nio/file/LinkOption;->NOFOLLOW_LINKS:Ljava/nio/file/LinkOption;

    filled-new-array {v1}, [Ljava/nio/file/LinkOption;

    move-result-object v1

    invoke-static {p1, v1}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result p1
    :try_end_2f
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_2f} :catch_33

    xor-int/lit8 p1, p1, 0x1

    return p1

    .line 42
    :cond_32
    :goto_32
    return v0

    .line 44
    :catch_33
    move-exception p1

    return v0
.end method

.method public load()Lpenfix/core/FactoryCommonJournal$Loaded;
    .registers 6

    .line 20
    const/4 v0, 0x0

    :try_start_1
    iget-object v1, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    sget-object v2, Ljava/nio/file/LinkOption;->NOFOLLOW_LINKS:Ljava/nio/file/LinkOption;

    filled-new-array {v2}, [Ljava/nio/file/LinkOption;

    move-result-object v2

    invoke-static {v1, v2}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v1

    if-nez v1, :cond_17

    new-instance v1, Lpenfix/core/FactoryCommonJournal$Loaded;

    sget-object v2, Lpenfix/core/FactoryCommonJournal$Kind;->MISSING:Lpenfix/core/FactoryCommonJournal$Kind;

    invoke-direct {v1, v2, v0}, Lpenfix/core/FactoryCommonJournal$Loaded;-><init>(Lpenfix/core/FactoryCommonJournal$Kind;Lpenfix/core/FactoryCommonLifecycle$Pending;)V

    return-object v1

    .line 21
    :cond_17
    iget-object v1, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    sget-object v2, Ljava/nio/file/LinkOption;->NOFOLLOW_LINKS:Ljava/nio/file/LinkOption;

    filled-new-array {v2}, [Ljava/nio/file/LinkOption;

    move-result-object v2

    invoke-static {v1, v2}, Ljava/nio/file/Files;->isRegularFile(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v1

    if-eqz v1, :cond_50

    iget-object v1, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    invoke-static {v1}, Ljava/nio/file/Files;->size(Ljava/nio/file/Path;)J

    move-result-wide v1

    const-wide/16 v3, 0x100

    cmp-long v1, v1, v3

    if-lez v1, :cond_32

    goto :goto_50

    .line 22
    :cond_32
    new-instance v1, Ljava/lang/String;

    iget-object v2, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    invoke-static {v2}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B

    move-result-object v2

    sget-object v3, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v1, v2, v3}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-static {v1}, Lpenfix/core/FactoryCommonLifecycle$Pending;->decode(Ljava/lang/String;)Lpenfix/core/FactoryCommonLifecycle$Pending;

    move-result-object v1

    .line 23
    new-instance v2, Lpenfix/core/FactoryCommonJournal$Loaded;

    if-nez v1, :cond_4a

    sget-object v3, Lpenfix/core/FactoryCommonJournal$Kind;->INVALID:Lpenfix/core/FactoryCommonJournal$Kind;

    goto :goto_4c

    :cond_4a
    sget-object v3, Lpenfix/core/FactoryCommonJournal$Kind;->VALID:Lpenfix/core/FactoryCommonJournal$Kind;

    :goto_4c
    invoke-direct {v2, v3, v1}, Lpenfix/core/FactoryCommonJournal$Loaded;-><init>(Lpenfix/core/FactoryCommonJournal$Kind;Lpenfix/core/FactoryCommonLifecycle$Pending;)V

    return-object v2

    .line 21
    :cond_50
    :goto_50
    new-instance v1, Lpenfix/core/FactoryCommonJournal$Loaded;

    sget-object v2, Lpenfix/core/FactoryCommonJournal$Kind;->INVALID:Lpenfix/core/FactoryCommonJournal$Kind;

    invoke-direct {v1, v2, v0}, Lpenfix/core/FactoryCommonJournal$Loaded;-><init>(Lpenfix/core/FactoryCommonJournal$Kind;Lpenfix/core/FactoryCommonLifecycle$Pending;)V
    :try_end_57
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_57} :catch_58

    return-object v1

    .line 24
    :catch_58
    move-exception v1

    new-instance v1, Lpenfix/core/FactoryCommonJournal$Loaded;

    sget-object v2, Lpenfix/core/FactoryCommonJournal$Kind;->INVALID:Lpenfix/core/FactoryCommonJournal$Kind;

    invoke-direct {v1, v2, v0}, Lpenfix/core/FactoryCommonJournal$Loaded;-><init>(Lpenfix/core/FactoryCommonJournal$Kind;Lpenfix/core/FactoryCommonLifecycle$Pending;)V

    return-object v1
.end method

.method public store(Lpenfix/core/FactoryCommonLifecycle$Pending;)Z
    .registers 9

    .line 27
    nop

    .line 29
    const/4 v0, 0x0

    const/4 v1, 0x0

    :try_start_3
    invoke-virtual {p0}, Lpenfix/core/FactoryCommonJournal;->load()Lpenfix/core/FactoryCommonJournal$Loaded;

    move-result-object v2

    iget-object v3, v2, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    sget-object v4, Lpenfix/core/FactoryCommonJournal$Kind;->INVALID:Lpenfix/core/FactoryCommonJournal$Kind;

    if-ne v3, v4, :cond_f

    .line 39
    nop

    .line 29
    return v0

    .line 30
    :cond_f
    iget-object v3, v2, Lpenfix/core/FactoryCommonJournal$Loaded;->value:Lpenfix/core/FactoryCommonLifecycle$Pending;

    if-eqz v3, :cond_31

    iget-object v3, v2, Lpenfix/core/FactoryCommonJournal$Loaded;->value:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object v3, v3, Lpenfix/core/FactoryCommonLifecycle$Pending;->cccd:[B

    iget-object v4, p1, Lpenfix/core/FactoryCommonLifecycle$Pending;->cccd:[B

    invoke-static {v3, v4}, Ljava/util/Arrays;->equals([B[B)Z

    move-result v3

    if-eqz v3, :cond_2f

    iget-object v3, v2, Lpenfix/core/FactoryCommonJournal$Loaded;->value:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object v3, v3, Lpenfix/core/FactoryCommonLifecycle$Pending;->screen:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-eq v3, v4, :cond_31

    iget-object v2, v2, Lpenfix/core/FactoryCommonJournal$Loaded;->value:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object v2, v2, Lpenfix/core/FactoryCommonLifecycle$Pending;->screen:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iget-object v3, p1, Lpenfix/core/FactoryCommonLifecycle$Pending;->screen:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-eq v2, v3, :cond_31

    .line 39
    :cond_2f
    nop

    .line 30
    return v0

    .line 31
    :cond_31
    iget-object v2, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v4, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    invoke-interface {v4}, Ljava/nio/file/Path;->getFileName()Ljava/nio/file/Path;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, ".next-"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-interface {v2, v3}, Ljava/nio/file/Path;->resolveSibling(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v1

    .line 32
    invoke-virtual {p1}, Lpenfix/core/FactoryCommonLifecycle$Pending;->encode()Ljava/lang/String;

    move-result-object v2

    sget-object v3, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v2, v3}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v2

    .line 33
    const/4 v3, 0x2

    new-array v4, v3, [Ljava/nio/file/OpenOption;

    sget-object v5, Ljava/nio/file/StandardOpenOption;->WRITE:Ljava/nio/file/StandardOpenOption;

    aput-object v5, v4, v0

    sget-object v5, Ljava/nio/file/StandardOpenOption;->CREATE_NEW:Ljava/nio/file/StandardOpenOption;

    const/4 v6, 0x1

    aput-object v5, v4, v6

    invoke-static {v1, v4}, Ljava/nio/channels/FileChannel;->open(Ljava/nio/file/Path;[Ljava/nio/file/OpenOption;)Ljava/nio/channels/FileChannel;

    move-result-object v4
    :try_end_72
    .catch Ljava/lang/Exception; {:try_start_3 .. :try_end_72} :catch_d7
    .catchall {:try_start_3 .. :try_end_72} :catchall_ce

    .line 34
    :try_start_72
    invoke-static {v1}, Lpenfix/core/FactoryCommonJournal;->privateMode(Ljava/nio/file/Path;)V

    invoke-static {v2}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object v2

    :goto_79
    invoke-virtual {v2}, Ljava/nio/ByteBuffer;->hasRemaining()Z

    move-result v5

    if-eqz v5, :cond_83

    invoke-virtual {v4, v2}, Ljava/nio/channels/FileChannel;->write(Ljava/nio/ByteBuffer;)I

    goto :goto_79

    :cond_83
    invoke-virtual {v4, v6}, Ljava/nio/channels/FileChannel;->force(Z)V
    :try_end_86
    .catchall {:try_start_72 .. :try_end_86} :catchall_c2

    .line 35
    if-eqz v4, :cond_8b

    :try_start_88
    invoke-virtual {v4}, Ljava/nio/channels/FileChannel;->close()V

    .line 36
    :cond_8b
    iget-object v2, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    new-array v3, v3, [Ljava/nio/file/CopyOption;

    sget-object v4, Ljava/nio/file/StandardCopyOption;->ATOMIC_MOVE:Ljava/nio/file/StandardCopyOption;

    aput-object v4, v3, v0

    sget-object v4, Ljava/nio/file/StandardCopyOption;->REPLACE_EXISTING:Ljava/nio/file/StandardCopyOption;

    aput-object v4, v3, v6

    invoke-static {v1, v2, v3}, Ljava/nio/file/Files;->move(Ljava/nio/file/Path;Ljava/nio/file/Path;[Ljava/nio/file/CopyOption;)Ljava/nio/file/Path;

    iget-object v2, p0, Lpenfix/core/FactoryCommonJournal;->path:Ljava/nio/file/Path;

    invoke-static {v2}, Lpenfix/core/FactoryCommonJournal;->privateMode(Ljava/nio/file/Path;)V

    .line 37
    invoke-virtual {p0}, Lpenfix/core/FactoryCommonJournal;->load()Lpenfix/core/FactoryCommonJournal$Loaded;

    move-result-object v2

    iget-object v3, v2, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    sget-object v4, Lpenfix/core/FactoryCommonJournal$Kind;->VALID:Lpenfix/core/FactoryCommonJournal$Kind;

    if-ne v3, v4, :cond_ba

    iget-object v2, v2, Lpenfix/core/FactoryCommonJournal$Loaded;->value:Lpenfix/core/FactoryCommonLifecycle$Pending;

    invoke-virtual {v2}, Lpenfix/core/FactoryCommonLifecycle$Pending;->encode()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {p1}, Lpenfix/core/FactoryCommonLifecycle$Pending;->encode()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v2, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1
    :try_end_b7
    .catch Ljava/lang/Exception; {:try_start_88 .. :try_end_b7} :catch_d7
    .catchall {:try_start_88 .. :try_end_b7} :catchall_ce

    if-eqz p1, :cond_ba

    move v0, v6

    .line 39
    :cond_ba
    if-eqz v1, :cond_c1

    :try_start_bc
    invoke-static {v1}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z
    :try_end_bf
    .catch Ljava/lang/Exception; {:try_start_bc .. :try_end_bf} :catch_c0

    goto :goto_c1

    :catch_c0
    move-exception p1

    .line 37
    :cond_c1
    :goto_c1
    return v0

    .line 33
    :catchall_c2
    move-exception p1

    if-eqz v4, :cond_cd

    :try_start_c5
    invoke-virtual {v4}, Ljava/nio/channels/FileChannel;->close()V
    :try_end_c8
    .catchall {:try_start_c5 .. :try_end_c8} :catchall_c9

    goto :goto_cd

    :catchall_c9
    move-exception v2

    :try_start_ca
    invoke-virtual {p1, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_cd
    :goto_cd
    throw p1
    :try_end_ce
    .catch Ljava/lang/Exception; {:try_start_ca .. :try_end_ce} :catch_d7
    .catchall {:try_start_ca .. :try_end_ce} :catchall_ce

    .line 39
    :catchall_ce
    move-exception p1

    if-eqz v1, :cond_d6

    :try_start_d1
    invoke-static {v1}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z
    :try_end_d4
    .catch Ljava/lang/Exception; {:try_start_d1 .. :try_end_d4} :catch_d5

    goto :goto_d6

    :catch_d5
    move-exception v0

    :cond_d6
    :goto_d6
    throw p1

    .line 38
    :catch_d7
    move-exception p1

    .line 39
    if-eqz v1, :cond_df

    :try_start_da
    invoke-static {v1}, Ljava/nio/file/Files;->deleteIfExists(Ljava/nio/file/Path;)Z
    :try_end_dd
    .catch Ljava/lang/Exception; {:try_start_da .. :try_end_dd} :catch_de

    goto :goto_df

    :catch_de
    move-exception p1

    .line 38
    :cond_df
    :goto_df
    return v0
.end method
