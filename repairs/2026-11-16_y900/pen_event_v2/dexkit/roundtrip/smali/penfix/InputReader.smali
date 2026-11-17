.class public final Lpenfix/InputReader;
.super Ljava/lang/Object;
.source "InputReader.java"


# direct methods
.method public constructor <init>()V
    .registers 1

    .line 15
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static main([Ljava/lang/String;)V
    .registers 22

    .line 24
    move-object/from16 v1, p0

    const-string v0, "[0-9]+"

    .line 26
    const/4 v2, 0x0

    :try_start_5
    array-length v3, v1

    const/4 v4, 0x4

    if-ne v3, v4, :cond_190

    const/4 v3, 0x0

    aget-object v4, v1, v3

    const-string v5, "tip|gesture"

    invoke-virtual {v4, v5}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_190

    const/4 v4, 0x1

    aget-object v5, v1, v4

    const-string v6, "/dev/input/event[0-9]+"

    invoke-virtual {v5, v6}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_190

    const/4 v5, 0x2

    aget-object v6, v1, v5

    .line 27
    invoke-virtual {v6, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v6

    if-eqz v6, :cond_190

    const/4 v6, 0x3

    aget-object v7, v1, v6

    invoke-virtual {v7, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_190

    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v7, 0x25

    if-ne v0, v7, :cond_190

    .line 28
    invoke-static {}, Landroid/system/Os;->uname()Landroid/system/StructUtsname;

    move-result-object v0

    iget-object v0, v0, Landroid/system/StructUtsname;->machine:Ljava/lang/String;

    const-string v7, "aarch64"

    invoke-virtual {v0, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_190

    .line 30
    aget-object v0, v1, v5

    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v5

    .line 31
    if-le v5, v4, :cond_188

    aget-object v0, v1, v6

    invoke-static {v5}, Lpenfix/InputReader;->ownerStart(I)Ljava/lang/String;

    move-result-object v7

    invoke-virtual {v0, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_188

    .line 32
    aget-object v0, v1, v4

    sget v7, Landroid/system/OsConstants;->O_RDONLY:I

    sget v8, Landroid/system/OsConstants;->O_NONBLOCK:I

    or-int/2addr v7, v8

    sget v8, Landroid/system/OsConstants;->O_CLOEXEC:I

    or-int/2addr v7, v8

    invoke-static {v0, v7, v3}, Landroid/system/Os;->open(Ljava/lang/String;II)Ljava/io/FileDescriptor;

    move-result-object v2

    .line 33
    invoke-static {v2}, Landroid/system/Os;->fstat(Ljava/io/FileDescriptor;)Landroid/system/StructStat;

    move-result-object v7

    .line 34
    new-instance v8, Landroid/system/StructPollfd;

    invoke-direct {v8}, Landroid/system/StructPollfd;-><init>()V

    iput-object v2, v8, Landroid/system/StructPollfd;->fd:Ljava/io/FileDescriptor;

    sget v0, Landroid/system/OsConstants;->POLLIN:I

    int-to-short v0, v0

    iput-short v0, v8, Landroid/system/StructPollfd;->events:S

    .line 35
    const/16 v9, 0x300

    new-array v10, v9, [B

    .line 36
    const-wide/16 v11, 0x0

    move v13, v3

    .line 37
    :goto_7e
    aget-object v0, v1, v6

    invoke-static {v5}, Lpenfix/InputReader;->ownerStart(I)Ljava/lang/String;

    move-result-object v14

    invoke-virtual {v0, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_180

    .line 38
    filled-new-array {v8}, [Landroid/system/StructPollfd;

    move-result-object v0

    const/16 v14, 0x1388

    invoke-static {v0, v14}, Landroid/system/Os;->poll([Landroid/system/StructPollfd;I)I

    move-result v0

    .line 39
    if-nez v0, :cond_9c

    move v15, v4

    move/from16 v16, v5

    move v5, v3

    goto/16 :goto_177

    .line 40
    :cond_9c
    iget-short v0, v8, Landroid/system/StructPollfd;->revents:S

    sget v14, Landroid/system/OsConstants;->POLLHUP:I

    sget v15, Landroid/system/OsConstants;->POLLERR:I

    or-int/2addr v14, v15

    sget v15, Landroid/system/OsConstants;->POLLNVAL:I

    or-int/2addr v14, v15

    and-int/2addr v0, v14

    if-eqz v0, :cond_ab

    goto/16 :goto_180

    .line 41
    :cond_ab
    aget-object v0, v1, v4

    invoke-static {v0}, Landroid/system/Os;->stat(Ljava/lang/String;)Landroid/system/StructStat;

    move-result-object v0

    .line 42
    iget-wide v14, v0, Landroid/system/StructStat;->st_dev:J

    move/from16 v16, v5

    iget-wide v4, v7, Landroid/system/StructStat;->st_dev:J

    cmp-long v4, v14, v4

    if-nez v4, :cond_180

    iget-wide v4, v0, Landroid/system/StructStat;->st_ino:J

    iget-wide v14, v7, Landroid/system/StructStat;->st_ino:J

    cmp-long v0, v4, v14

    if-eqz v0, :cond_c5

    goto/16 :goto_180

    .line 43
    :cond_c5
    iget-short v0, v8, Landroid/system/StructPollfd;->revents:S

    sget v4, Landroid/system/OsConstants;->POLLIN:I
    :try_end_c9
    .catchall {:try_start_5 .. :try_end_c9} :catchall_198

    and-int/2addr v0, v4

    if-nez v0, :cond_d0

    move v5, v3

    const/4 v15, 0x1

    goto/16 :goto_177

    .line 45
    :cond_d0
    :try_start_d0
    invoke-static {v2, v10, v3, v9}, Landroid/system/Os;->read(Ljava/io/FileDescriptor;[BII)I

    move-result v0
    :try_end_d4
    .catch Landroid/system/ErrnoException; {:try_start_d0 .. :try_end_d4} :catch_16d
    .catchall {:try_start_d0 .. :try_end_d4} :catchall_198

    .line 46
    nop

    .line 47
    if-lez v0, :cond_180

    :try_start_d7
    rem-int/lit8 v4, v0, 0x18

    if-eqz v4, :cond_dd

    goto/16 :goto_180

    .line 48
    :cond_dd
    move v4, v3

    :goto_de
    if-ge v4, v0, :cond_164

    .line 49
    aget-object v5, v1, v3

    const-string v14, "tip"

    invoke-virtual {v5, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    if-eqz v5, :cond_139

    .line 50
    const/16 v5, 0x18

    invoke-static {v10, v4, v5}, Ljava/nio/ByteBuffer;->wrap([BII)Ljava/nio/ByteBuffer;

    move-result-object v5

    invoke-virtual {v5}, Ljava/nio/ByteBuffer;->slice()Ljava/nio/ByteBuffer;

    move-result-object v5

    sget-object v14, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {v5, v14}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object v5

    .line 51
    const/16 v14, 0x10

    invoke-virtual {v5, v14}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result v14

    const v15, 0xffff

    and-int/2addr v14, v15

    const/16 v9, 0x12

    invoke-virtual {v5, v9}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result v9

    and-int/2addr v9, v15

    const/16 v15, 0x14

    invoke-virtual {v5, v15}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result v5

    .line 52
    const/4 v15, 0x1

    if-ne v14, v15, :cond_11d

    const/16 v3, 0x14a

    if-ne v9, v3, :cond_11d

    if-ne v5, v15, :cond_11c

    move v13, v15

    goto :goto_11d

    :cond_11c
    const/4 v13, 0x0

    .line 53
    :cond_11d
    :goto_11d
    if-ne v14, v6, :cond_13a

    if-eqz v13, :cond_13a

    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v17

    sub-long v17, v17, v11

    const-wide/16 v19, 0x190

    cmp-long v3, v17, v19

    if-ltz v3, :cond_13a

    .line 54
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v11

    sget-object v3, Ljava/lang/System;->out:Ljava/io/PrintStream;

    const-string v5, "EV_ACTIVITY"

    invoke-virtual {v3, v5}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V

    goto :goto_13a

    .line 49
    :cond_139
    const/4 v15, 0x1

    .line 57
    :cond_13a
    :goto_13a
    add-int/lit8 v3, v4, 0x18

    invoke-static {v10, v4, v3}, Ljava/util/Arrays;->copyOfRange([BII)[B

    move-result-object v4

    const/4 v5, 0x0

    aget-object v9, v1, v5

    invoke-static {v4, v9}, Lpenfix/core/InputPacket;->describe([BLjava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 58
    if-eqz v4, :cond_15e

    sget-object v9, Ljava/lang/System;->out:Ljava/io/PrintStream;

    invoke-virtual {v9, v4}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V

    sget-object v4, Ljava/lang/System;->out:Ljava/io/PrintStream;

    invoke-virtual {v4}, Ljava/io/PrintStream;->checkError()Z

    move-result v4
    :try_end_154
    .catchall {:try_start_d7 .. :try_end_154} :catchall_198

    if-eqz v4, :cond_15e

    .line 62
    if-eqz v2, :cond_15d

    :try_start_158
    invoke-static {v2}, Landroid/system/Os;->close(Ljava/io/FileDescriptor;)V
    :try_end_15b
    .catch Ljava/lang/Exception; {:try_start_158 .. :try_end_15b} :catch_15c

    goto :goto_15d

    :catch_15c
    move-exception v0

    .line 58
    :cond_15d
    :goto_15d
    return-void

    .line 48
    :cond_15e
    move v4, v3

    move v3, v5

    const/16 v9, 0x300

    goto/16 :goto_de

    .line 60
    :cond_164
    move v5, v3

    const/4 v15, 0x1

    move v4, v15

    move/from16 v5, v16

    const/16 v9, 0x300

    goto/16 :goto_7e

    .line 46
    :catch_16d
    move-exception v0

    move v5, v3

    const/4 v15, 0x1

    move-object v3, v0

    :try_start_171
    iget v0, v3, Landroid/system/ErrnoException;->errno:I

    sget v4, Landroid/system/OsConstants;->EAGAIN:I

    if-ne v0, v4, :cond_17f

    .line 37
    :goto_177
    move v3, v5

    move v4, v15

    move/from16 v5, v16

    const/16 v9, 0x300

    goto/16 :goto_7e

    .line 46
    :cond_17f
    throw v3
    :try_end_180
    .catchall {:try_start_171 .. :try_end_180} :catchall_198

    .line 62
    :cond_180
    :goto_180
    if-eqz v2, :cond_1be

    :try_start_182
    invoke-static {v2}, Landroid/system/Os;->close(Ljava/io/FileDescriptor;)V
    :try_end_185
    .catch Ljava/lang/Exception; {:try_start_182 .. :try_end_185} :catch_186

    goto :goto_1be

    :catch_186
    move-exception v0

    goto :goto_1be

    .line 31
    :cond_188
    :try_start_188
    new-instance v0, Ljava/lang/IllegalArgumentException;

    const-string v1, "Owner unavailable"

    invoke-direct {v0, v1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 29
    :cond_190
    new-instance v0, Ljava/lang/IllegalArgumentException;

    const-string v1, "Unverified input reader contract"

    invoke-direct {v0, v1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_198
    .catchall {:try_start_188 .. :try_end_198} :catchall_198

    .line 61
    :catchall_198
    move-exception v0

    :try_start_199
    sget-object v1, Ljava/lang/System;->err:Ljava/io/PrintStream;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "Input reader exited: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V
    :try_end_1b9
    .catchall {:try_start_199 .. :try_end_1b9} :catchall_1bf

    .line 62
    if-eqz v2, :cond_1be

    :try_start_1bb
    invoke-static {v2}, Landroid/system/Os;->close(Ljava/io/FileDescriptor;)V
    :try_end_1be
    .catch Ljava/lang/Exception; {:try_start_1bb .. :try_end_1be} :catch_186

    .line 63
    :cond_1be
    :goto_1be
    return-void

    .line 62
    :catchall_1bf
    move-exception v0

    move-object v1, v0

    if-eqz v2, :cond_1c8

    :try_start_1c3
    invoke-static {v2}, Landroid/system/Os;->close(Ljava/io/FileDescriptor;)V
    :try_end_1c6
    .catch Ljava/lang/Exception; {:try_start_1c3 .. :try_end_1c6} :catch_1c7

    goto :goto_1c8

    :catch_1c7
    move-exception v0

    :cond_1c8
    :goto_1c8
    throw v1
.end method

.method public static ownerStart(I)Ljava/lang/String;
    .registers 5

    .line 18
    const-string v0, ""

    :try_start_2
    new-instance v1, Ljava/lang/String;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "/proc/"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v2, "/stat"

    invoke-virtual {p0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const/4 v2, 0x0

    new-array v3, v2, [Ljava/lang/String;

    invoke-static {p0, v3}, Ljava/nio/file/Paths;->get(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object p0

    invoke-static {p0}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B

    move-result-object p0

    sget-object v3, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v1, p0, v3}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    .line 19
    const/16 p0, 0x29

    invoke-virtual {v1, p0}, Ljava/lang/String;->lastIndexOf(I)I

    move-result p0

    add-int/lit8 p0, p0, 0x2

    invoke-virtual {v1, p0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    const-string v1, "\\s+"

    invoke-virtual {p0, v1}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p0

    .line 20
    array-length v1, p0

    const/16 v3, 0x13

    if-le v1, v3, :cond_54

    aget-object v1, p0, v2

    const-string v2, "Z"

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_54

    aget-object v0, p0, v3
    :try_end_54
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_54} :catch_55

    :cond_54
    return-object v0

    .line 21
    :catch_55
    move-exception p0

    return-object v0
.end method
