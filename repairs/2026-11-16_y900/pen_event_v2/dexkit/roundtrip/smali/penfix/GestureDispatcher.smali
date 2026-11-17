.class final Lpenfix/GestureDispatcher;
.super Ljava/lang/Object;
.source "GestureDispatcher.java"

# interfaces
.implements Ljava/lang/AutoCloseable;


# instance fields
.field private final bt:Lpenfix/RomBluetooth;

.field private final config:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/String;",
            ">;"
        }
    .end annotation
.end field

.field private final feedback:Lpenfix/PenFeedback;

.field private fired:J

.field private last:Ljava/lang/String;

.field private squeeze:J

.field private final worker:Ljava/util/concurrent/ThreadPoolExecutor;


# direct methods
.method constructor <init>(Lpenfix/RomBluetooth;Lpenfix/PenFeedback;Ljava/nio/file/Path;)V
    .registers 13

    .line 13
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 9
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lpenfix/GestureDispatcher;->config:Ljava/util/Map;

    .line 10
    new-instance v0, Ljava/util/concurrent/ThreadPoolExecutor;

    sget-object v6, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    new-instance v7, Ljava/util/concurrent/ArrayBlockingQueue;

    const/16 v1, 0x8

    invoke-direct {v7, v1}, Ljava/util/concurrent/ArrayBlockingQueue;-><init>(I)V

    new-instance v8, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda0;

    invoke-direct {v8}, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda0;-><init>()V

    const/4 v2, 0x1

    const/4 v3, 0x1

    const-wide/16 v4, 0x1e

    move-object v1, v0

    invoke-direct/range {v1 .. v8}, Ljava/util/concurrent/ThreadPoolExecutor;-><init>(IIJLjava/util/concurrent/TimeUnit;Ljava/util/concurrent/BlockingQueue;Ljava/util/concurrent/ThreadFactory;)V

    iput-object v0, p0, Lpenfix/GestureDispatcher;->worker:Ljava/util/concurrent/ThreadPoolExecutor;

    .line 12
    const-string v0, ""

    iput-object v0, p0, Lpenfix/GestureDispatcher;->last:Ljava/lang/String;

    .line 14
    iput-object p1, p0, Lpenfix/GestureDispatcher;->bt:Lpenfix/RomBluetooth;

    iput-object p2, p0, Lpenfix/GestureDispatcher;->feedback:Lpenfix/PenFeedback;

    iget-object p1, p0, Lpenfix/GestureDispatcher;->worker:Ljava/util/concurrent/ThreadPoolExecutor;

    const/4 p2, 0x1

    invoke-virtual {p1, p2}, Ljava/util/concurrent/ThreadPoolExecutor;->allowCoreThreadTimeOut(Z)V

    .line 15
    :try_start_32
    const-string p1, "gestures.conf"

    invoke-interface {p3, p1}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object p1

    invoke-static {p1}, Ljava/nio/file/Files;->readAllLines(Ljava/nio/file/Path;)Ljava/util/List;

    move-result-object p1

    invoke-interface {p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object p1

    :cond_40
    :goto_40
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    move-result p2

    if-eqz p2, :cond_7b

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/String;

    const-string p3, "#"

    const/4 v0, 0x2

    invoke-virtual {p2, p3, v0}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object p2

    const/4 p3, 0x0

    aget-object p2, p2, p3

    invoke-virtual {p2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    const/16 v0, 0x3d

    invoke-virtual {p2, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v0

    if-lez v0, :cond_40

    iget-object v1, p0, Lpenfix/GestureDispatcher;->config:Ljava/util/Map;

    invoke-virtual {p2, p3, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p3}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p3

    add-int/lit8 v0, v0, 0x1

    invoke-virtual {p2, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p2

    invoke-interface {v1, p3, p2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_79
    .catch Ljava/lang/Exception; {:try_start_32 .. :try_end_79} :catch_7a

    goto :goto_40

    :catch_7a
    move-exception p1

    .line 16
    :cond_7b
    return-void
.end method

.method private broadcast(Ljava/lang/String;Ljava/lang/String;I)V
    .registers 16
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 83
    const-string v10, "action"

    invoke-static {p3}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v11

    const-string v0, "am"

    const-string v1, "broadcast"

    const-string v2, "--user"

    const-string v3, "0"

    const-string v4, "--receiver-foreground"

    const-string v5, "-a"

    const-string v7, "-p"

    const-string v9, "--ei"

    move-object v6, p1

    move-object v8, p2

    filled-new-array/range {v0 .. v11}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    return-void
.end method

.method private dispatch(IZ)V
    .registers 9
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 66
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "com.oplus.ipemanager.action.PENCIL_"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    if-eqz p2, :cond_10

    const-string p2, "DOUBLE"

    goto :goto_12

    :cond_10
    const-string p2, "SINGLE"

    :goto_12
    invoke-virtual {v0, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v0, "_CLICK"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    .line 67
    const/4 v0, 0x1

    if-lt p1, v0, :cond_32

    const/4 v0, 0x3

    if-gt p1, v0, :cond_32

    const-string v0, "com.coloros.note"

    invoke-direct {p0, p2, v0, p1}, Lpenfix/GestureDispatcher;->broadcast(Ljava/lang/String;Ljava/lang/String;I)V

    const-string v0, "com.oplus.screenshot"

    invoke-direct {p0, p2, v0, p1}, Lpenfix/GestureDispatcher;->broadcast(Ljava/lang/String;Ljava/lang/String;I)V

    goto/16 :goto_15e

    .line 68
    :cond_32
    const/4 p2, 0x4

    if-eq p1, p2, :cond_157

    const/4 v0, 0x5

    if-eq p1, v0, :cond_157

    const/4 v0, -0x1

    if-eq p1, v0, :cond_157

    const/16 v0, 0x71

    if-ne p1, v0, :cond_41

    goto/16 :goto_157

    .line 69
    :cond_41
    const/16 p2, 0x64

    if-lt p1, p2, :cond_15e

    iget-object p2, p0, Lpenfix/GestureDispatcher;->config:Ljava/util/Map;

    const-string v0, "PENPOT_CUSTOM_ACTIONS"

    const-string v1, "1"

    invoke-interface {p2, v0, v1}, Ljava/util/Map;->getOrDefault(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/String;

    invoke-virtual {p2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_15e

    const-string p2, "-n"

    const-string v0, "start"

    const-string v1, "am"

    const-string v2, "keyevent"

    const-string v3, "input"

    packed-switch p1, :pswitch_data_160

    .line 80
    :pswitch_64
    iget-object p2, p0, Lpenfix/GestureDispatcher;->feedback:Lpenfix/PenFeedback;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "GESTURE_UNSUPPORTED value="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    goto/16 :goto_15e

    .line 79
    :pswitch_7e
    const-string p1, "com.coloros.translate/.ui.main.NewMainActivity"

    filled-new-array {v1, v0, p2, p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    goto/16 :goto_15e

    .line 78
    :pswitch_89
    const-string p1, "com.coloros.note/com.nearme.note.paint.QuickPaintActivity"

    filled-new-array {v1, v0, p2, p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    goto/16 :goto_15e

    .line 77
    :pswitch_94
    const-string p1, "286"

    filled-new-array {v3, v2, p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    goto/16 :goto_15e

    .line 76
    :pswitch_9f
    const-string p1, "285"

    filled-new-array {v3, v2, p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    goto/16 :goto_15e

    .line 75
    :pswitch_aa
    const-string p1, "187"

    filled-new-array {v3, v2, p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    goto/16 :goto_15e

    .line 74
    :pswitch_b5
    const-string p1, "3"

    filled-new-array {v3, v2, p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    goto/16 :goto_15e

    .line 73
    :pswitch_c0
    const-string p1, "4"

    filled-new-array {v3, v2, p1}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    goto/16 :goto_15e

    .line 72
    :pswitch_cb
    const-string p1, "statusbar"

    const-string p2, "expand-notifications"

    const-string v0, "cmd"

    filled-new-array {v0, p1, p2}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    goto/16 :goto_15e

    .line 70
    :pswitch_da
    const-string p1, "/sdcard/Pictures/Screenshots"

    const/4 p2, 0x0

    new-array v0, p2, [Ljava/lang/String;

    invoke-static {p1, v0}, Ljava/nio/file/Paths;->get(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object p1

    new-array v0, p2, [Ljava/nio/file/attribute/FileAttribute;

    invoke-static {p1, v0}, Ljava/nio/file/Files;->createDirectories(Ljava/nio/file/Path;[Ljava/nio/file/attribute/FileAttribute;)Ljava/nio/file/Path;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "penbridge-"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, ".png"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {p1, v0}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object p1

    .line 71
    const-string v0, "-p"

    invoke-interface {p1}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object v1

    const-string v2, "screencap"

    filled-new-array {v2, v0, v1}, [Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    new-array p2, p2, [Ljava/nio/file/LinkOption;

    invoke-static {p1, p2}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result p2

    if-eqz p2, :cond_14f

    invoke-static {p1}, Ljava/nio/file/Files;->size(Ljava/nio/file/Path;)J

    move-result-wide v0

    const-wide/16 v2, 0x0

    cmp-long p2, v0, v2

    if-eqz p2, :cond_14f

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "file://"

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    const-string v0, "am"

    const-string v1, "broadcast"

    const-string v2, "-a"

    const-string v3, "android.intent.action.MEDIA_SCANNER_SCAN_FILE"

    const-string v4, "-d"

    filled-new-array/range {v0 .. v5}, [Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/GestureDispatcher;->run([Ljava/lang/String;)V

    goto :goto_15e

    :cond_14f
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string p2, "Screenshot empty"

    invoke-direct {p1, p2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1

    .line 68
    :cond_157
    :goto_157
    const-string p1, "com.oplus.ipemanager.action.PENCIL_SINGLE_CLICK"

    const-string v0, "com.oplus.healthservice"

    invoke-direct {p0, p1, v0, p2}, Lpenfix/GestureDispatcher;->broadcast(Ljava/lang/String;Ljava/lang/String;I)V

    .line 82
    :cond_15e
    :goto_15e
    return-void

    nop

    :pswitch_data_160
    .packed-switch 0x65
        :pswitch_da
        :pswitch_cb
        :pswitch_c0
        :pswitch_b5
        :pswitch_aa
        :pswitch_64
        :pswitch_9f
        :pswitch_94
        :pswitch_89
        :pswitch_7e
        :pswitch_89
    .end packed-switch
.end method

.method private douyin(IJ)I
    .registers 21
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 50
    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v0

    move-wide/from16 v2, p2

    invoke-static {v0, v1, v2, v3}, Lpenfix/protocol/VideoNavigationPolicy;->fresh(JJ)Z

    move-result v0

    const/4 v1, 0x2

    if-nez v0, :cond_e

    return v1

    .line 51
    :cond_e
    new-instance v0, Ljava/lang/ProcessBuilder;

    .line 53
    invoke-static/range {p1 .. p1}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v13

    const-string v15, "event_time"

    invoke-static/range {p2 .. p3}, Ljava/lang/Long;->toString(J)Ljava/lang/String;

    move-result-object v16

    const-string v2, "/system/bin/am"

    const-string v3, "broadcast"

    const-string v4, "--user"

    const-string v5, "0"

    const-string v6, "--receiver-foreground"

    const-string v7, "-a"

    const-string v8, "local.penfix.action.DOUYIN_NAVIGATE"

    const-string v9, "-p"

    const-string v10, "com.ss.android.ugc.aweme"

    const-string v11, "--ei"

    const-string v12, "direction"

    const-string v14, "--el"

    filled-new-array/range {v2 .. v16}, [Ljava/lang/String;

    move-result-object v2

    invoke-direct {v0, v2}, Ljava/lang/ProcessBuilder;-><init>([Ljava/lang/String;)V

    .line 54
    const/4 v2, 0x1

    invoke-virtual {v0, v2}, Ljava/lang/ProcessBuilder;->redirectErrorStream(Z)Ljava/lang/ProcessBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object v3

    .line 55
    invoke-virtual {v3}, Ljava/lang/Process;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/OutputStream;->close()V

    .line 57
    :try_start_49
    sget-object v0, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v4, 0x5dc

    invoke-virtual {v3, v4, v5, v0}, Ljava/lang/Process;->waitFor(JLjava/util/concurrent/TimeUnit;)Z

    move-result v0
    :try_end_51
    .catchall {:try_start_49 .. :try_end_51} :catchall_97

    if-nez v0, :cond_57

    .line 63
    invoke-virtual {v3}, Ljava/lang/Process;->destroy()V

    .line 57
    return v1

    .line 58
    :cond_57
    :try_start_57
    invoke-virtual {v3}, Ljava/lang/Process;->exitValue()I

    move-result v0
    :try_end_5b
    .catchall {:try_start_57 .. :try_end_5b} :catchall_97

    if-eqz v0, :cond_61

    .line 63
    invoke-virtual {v3}, Ljava/lang/Process;->destroy()V

    .line 58
    return v1

    .line 59
    :cond_61
    const/16 v0, 0x1000

    :try_start_63
    new-array v0, v0, [B

    invoke-virtual {v3}, Ljava/lang/Process;->getInputStream()Ljava/io/InputStream;

    move-result-object v4

    invoke-virtual {v4, v0}, Ljava/io/InputStream;->read([B)I

    move-result v4

    .line 60
    if-gez v4, :cond_72

    const-string v0, ""

    goto :goto_7b

    :cond_72
    new-instance v5, Ljava/lang/String;

    sget-object v6, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    const/4 v7, 0x0

    invoke-direct {v5, v0, v7, v4, v6}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    move-object v0, v5

    .line 61
    :goto_7b
    const-string v4, "Broadcast completed: result=(-?[0-9]+)"

    invoke-static {v4}, Ljava/util/regex/Pattern;->compile(Ljava/lang/String;)Ljava/util/regex/Pattern;

    move-result-object v4

    invoke-virtual {v4, v0}, Ljava/util/regex/Pattern;->matcher(Ljava/lang/CharSequence;)Ljava/util/regex/Matcher;

    move-result-object v0

    .line 62
    invoke-virtual {v0}, Ljava/util/regex/Matcher;->find()Z

    move-result v4

    if-eqz v4, :cond_93

    invoke-virtual {v0, v2}, Ljava/util/regex/Matcher;->group(I)Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v1
    :try_end_93
    .catchall {:try_start_63 .. :try_end_93} :catchall_97

    .line 63
    :cond_93
    invoke-virtual {v3}, Ljava/lang/Process;->destroy()V

    .line 62
    return v1

    .line 63
    :catchall_97
    move-exception v0

    invoke-virtual {v3}, Ljava/lang/Process;->destroy()V

    throw v0
.end method

.method private static integer(Ljava/lang/String;I)I
    .registers 2

    .line 88
    :try_start_0
    invoke-static {p0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p0
    :try_end_4
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_4} :catch_5

    return p0

    :catch_5
    move-exception p0

    return p1
.end method

.method static synthetic lambda$new$0(Ljava/lang/Runnable;)Ljava/lang/Thread;
    .registers 3

    .line 11
    new-instance v0, Ljava/lang/Thread;

    const-string v1, "pen-gestures"

    invoke-direct {v0, p0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    const/4 p0, 0x1

    invoke-virtual {v0, p0}, Ljava/lang/Thread;->setDaemon(Z)V

    return-object v0
.end method

.method private varargs run([Ljava/lang/String;)V
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 85
    new-instance v0, Ljava/lang/ProcessBuilder;

    invoke-direct {v0, p1}, Ljava/lang/ProcessBuilder;-><init>([Ljava/lang/String;)V

    new-instance p1, Ljava/io/File;

    const-string v1, "/dev/null"

    invoke-direct {p1, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0, p1}, Ljava/lang/ProcessBuilder;->redirectOutput(Ljava/io/File;)Ljava/lang/ProcessBuilder;

    move-result-object p1

    new-instance v0, Ljava/io/File;

    invoke-direct {v0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    invoke-virtual {p1, v0}, Ljava/lang/ProcessBuilder;->redirectError(Ljava/io/File;)Ljava/lang/ProcessBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Process;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/OutputStream;->close()V

    .line 86
    :try_start_24
    sget-object v0, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v1, 0x4

    invoke-virtual {p1, v1, v2, v0}, Ljava/lang/Process;->waitFor(JLjava/util/concurrent/TimeUnit;)Z

    move-result v0

    if-eqz v0, :cond_40

    invoke-virtual {p1}, Ljava/lang/Process;->exitValue()I

    move-result v0
    :try_end_32
    .catchall {:try_start_24 .. :try_end_32} :catchall_48

    if-nez v0, :cond_38

    invoke-virtual {p1}, Ljava/lang/Process;->destroy()V

    .line 87
    return-void

    .line 86
    :cond_38
    :try_start_38
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Gesture command failed"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    :goto_3f
    throw v0

    :cond_40
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "Gesture timeout"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V
    :try_end_47
    .catchall {:try_start_38 .. :try_end_47} :catchall_48

    goto :goto_3f

    :catchall_48
    move-exception v0

    invoke-virtual {p1}, Ljava/lang/Process;->destroy()V

    throw v0
.end method


# virtual methods
.method public close()V
    .registers 2

    .line 89
    iget-object v0, p0, Lpenfix/GestureDispatcher;->worker:Ljava/util/concurrent/ThreadPoolExecutor;

    invoke-virtual {v0}, Ljava/util/concurrent/ThreadPoolExecutor;->shutdownNow()Ljava/util/List;

    return-void
.end method

.method input(Ljava/lang/String;)V
    .registers 14

    .line 18
    const-string v0, "EV_MSC MSC_SCAN "

    invoke-virtual {p1, v0}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_f3

    iget-object v0, p0, Lpenfix/GestureDispatcher;->config:Ljava/util/Map;

    const-string v1, "PENPOT_NATIVE_GESTURES"

    const-string v2, "1"

    invoke-interface {v0, v1, v2}, Ljava/util/Map;->getOrDefault(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    const-string v1, "0"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1e

    goto/16 :goto_f3

    .line 19
    :cond_1e
    const/16 v0, 0x10

    invoke-virtual {p1, v0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p1

    const-string v1, "000c06[0-9a-f]{2}"

    invoke-virtual {p1, v1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_31

    return-void

    .line 20
    :cond_31
    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v6

    iget-object v1, p0, Lpenfix/GestureDispatcher;->config:Ljava/util/Map;

    const-string v2, "GESTURE_DEDUP_MS"

    invoke-interface {v1, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    const/16 v2, 0x190

    invoke-static {v1, v2}, Lpenfix/GestureDispatcher;->integer(Ljava/lang/String;I)I

    move-result v1

    .line 21
    iget-object v2, p0, Lpenfix/GestureDispatcher;->last:Ljava/lang/String;

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_57

    iget-wide v2, p0, Lpenfix/GestureDispatcher;->fired:J

    sub-long v2, v6, v2

    int-to-long v4, v1

    cmp-long v1, v2, v4

    if-gez v1, :cond_57

    return-void

    :cond_57
    iput-object p1, p0, Lpenfix/GestureDispatcher;->last:Ljava/lang/String;

    iput-wide v6, p0, Lpenfix/GestureDispatcher;->fired:J

    .line 22
    const/4 v1, 0x4

    invoke-virtual {p1, v1}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p1

    invoke-static {p1, v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;I)I

    move-result v5

    .line 23
    const/4 p1, -0x1

    const/4 v0, 0x1

    const/4 v1, 0x0

    sparse-switch v5, :sswitch_data_f4

    .line 32
    return-void

    .line 31
    :sswitch_6b
    const-string p1, "ipe_pencil_wb_click_pen_cap_air"

    const-string v2, "PENPOT_CAP_AIR"

    move-object v8, p1

    move p1, v1

    move v10, p1

    move-object v9, v2

    goto/16 :goto_c8

    .line 30
    :sswitch_75
    iget-wide v2, p0, Lpenfix/GestureDispatcher;->squeeze:J

    const-wide/16 v8, 0x0

    cmp-long v2, v2, v8

    if-eqz v2, :cond_93

    iget-wide v2, p0, Lpenfix/GestureDispatcher;->squeeze:J

    sub-long v2, v6, v2

    const-wide/16 v10, 0xbb8

    cmp-long v2, v2, v10

    if-lez v2, :cond_88

    goto :goto_93

    :cond_88
    iput-wide v8, p0, Lpenfix/GestureDispatcher;->squeeze:J

    const-string v2, "ipe_pencil_wb_click_squeeze"

    const-string v3, "PENPOT_SQUEEZE"

    move v10, p1

    move p1, v0

    move-object v8, v2

    move-object v9, v3

    goto :goto_c8

    :cond_93
    :goto_93
    iput-wide v8, p0, Lpenfix/GestureDispatcher;->squeeze:J

    return-void

    .line 29
    :sswitch_96
    iput-wide v6, p0, Lpenfix/GestureDispatcher;->squeeze:J

    return-void

    .line 24
    :sswitch_99
    const-string p1, "ipe_pencil_single_click"

    const-string v2, "PENPOT_CLICK_SINGLE"

    move-object v8, p1

    move p1, v0

    move v10, p1

    move-object v9, v2

    goto :goto_c8

    .line 27
    :sswitch_a2
    const-string p1, "ipe_pencil_slide_up"

    const-string v2, "PENPOT_SLIDE_UP"

    const/4 v3, 0x5

    move-object v8, p1

    move p1, v0

    move-object v9, v2

    move v10, v3

    goto :goto_c8

    .line 28
    :sswitch_ac
    const-string p1, "ipe_pencil_slide_down"

    const-string v2, "PENPOT_SLIDE_DOWN"

    const/4 v3, 0x3

    move-object v8, p1

    move p1, v0

    move-object v9, v2

    move v10, v3

    goto :goto_c8

    .line 26
    :sswitch_b6
    const-string v2, "ipe_pencil_long_click_v2"

    const-string v3, "PENPOT_LONG_PRESS"

    move v10, p1

    move p1, v0

    move-object v8, v2

    move-object v9, v3

    goto :goto_c8

    .line 25
    :sswitch_bf
    const-string p1, "ipe_pencil_double_click"

    const-string v2, "PENPOT_CLICK_DOUBLE"

    const/4 v3, 0x2

    move-object v8, p1

    move p1, v0

    move-object v9, v2

    move v10, v3

    .line 34
    :goto_c8
    const/16 v2, 0x612

    if-eq v5, v2, :cond_d3

    const/16 v2, 0x613

    if-ne v5, v2, :cond_d1

    goto :goto_d3

    :cond_d1
    move v4, v1

    goto :goto_d4

    :cond_d3
    :goto_d3
    move v4, v0

    .line 35
    :goto_d4
    if-eqz p1, :cond_dd

    if-nez v4, :cond_dd

    iget-object p1, p0, Lpenfix/GestureDispatcher;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {p1}, Lpenfix/PenFeedback;->pulse()V

    .line 36
    :cond_dd
    :try_start_dd
    iget-object p1, p0, Lpenfix/GestureDispatcher;->worker:Ljava/util/concurrent/ThreadPoolExecutor;

    new-instance v0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;

    move-object v2, v0

    move-object v3, p0

    invoke-direct/range {v2 .. v10}, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;-><init>(Lpenfix/GestureDispatcher;ZIJLjava/lang/String;Ljava/lang/String;I)V

    invoke-virtual {p1, v0}, Ljava/util/concurrent/ThreadPoolExecutor;->execute(Ljava/lang/Runnable;)V
    :try_end_e9
    .catch Ljava/util/concurrent/RejectedExecutionException; {:try_start_dd .. :try_end_e9} :catch_ea

    .line 47
    goto :goto_f2

    :catch_ea
    move-exception p1

    iget-object p1, p0, Lpenfix/GestureDispatcher;->feedback:Lpenfix/PenFeedback;

    const-string v0, "GESTURE_QUEUE_FULL"

    invoke-virtual {p1, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 48
    :goto_f2
    return-void

    .line 18
    :cond_f3
    :goto_f3
    return-void

    :sswitch_data_f4
    .sparse-switch
        0x601 -> :sswitch_bf
        0x611 -> :sswitch_b6
        0x612 -> :sswitch_ac
        0x613 -> :sswitch_a2
        0x614 -> :sswitch_99
        0x619 -> :sswitch_96
        0x620 -> :sswitch_75
        0x623 -> :sswitch_6b
    .end sparse-switch
.end method

.method synthetic lambda$input$1$penfix-GestureDispatcher(ZIJLjava/lang/String;Ljava/lang/String;I)V
    .registers 10

    .line 37
    const-string v0, "1"

    if-eqz p1, :cond_5e

    .line 38
    :try_start_4
    iget-object p1, p0, Lpenfix/GestureDispatcher;->bt:Lpenfix/RomBluetooth;

    const-string v1, "penfix_douyin_navigation"

    invoke-virtual {p1, v1}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_59

    .line 39
    iget-object p1, p0, Lpenfix/GestureDispatcher;->bt:Lpenfix/RomBluetooth;

    const-string v1, "penfix_douyin_reverse"

    invoke-virtual {p1, v1}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    invoke-static {p2, p1}, Lpenfix/protocol/VideoNavigationPolicy;->direction(IZ)I

    move-result p1

    .line 40
    invoke-direct {p0, p1, p3, p4}, Lpenfix/GestureDispatcher;->douyin(IJ)I

    move-result p3

    .line 41
    iget-object p4, p0, Lpenfix/GestureDispatcher;->feedback:Lpenfix/PenFeedback;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "DOUYIN_GESTURE usage="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-static {p2}, Ljava/lang/Integer;->toHexString(I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " direction="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " result="

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p4, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 42
    if-eqz p3, :cond_59

    return-void

    .line 44
    :cond_59
    iget-object p1, p0, Lpenfix/GestureDispatcher;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {p1}, Lpenfix/PenFeedback;->pulse()V

    .line 46
    :cond_5e
    iget-object p1, p0, Lpenfix/GestureDispatcher;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {p1, p5}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    iget-object p3, p0, Lpenfix/GestureDispatcher;->config:Ljava/util/Map;

    invoke-interface {p3, p6}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p3

    check-cast p3, Ljava/lang/String;

    invoke-static {p3, p7}, Lpenfix/GestureDispatcher;->integer(Ljava/lang/String;I)I

    move-result p3

    invoke-static {p1, p3}, Lpenfix/GestureDispatcher;->integer(Ljava/lang/String;I)I

    move-result p1

    const/16 p3, 0x601

    if-ne p2, p3, :cond_7a

    const/4 p3, 0x1

    goto :goto_7b

    :cond_7a
    const/4 p3, 0x0

    :goto_7b
    invoke-direct {p0, p1, p3}, Lpenfix/GestureDispatcher;->dispatch(IZ)V

    iget-object p3, p0, Lpenfix/GestureDispatcher;->feedback:Lpenfix/PenFeedback;

    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    const-string p5, "GESTURE usage="

    invoke-virtual {p4, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p4

    invoke-static {p2}, Ljava/lang/Integer;->toHexString(I)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p4, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p4, " value="

    invoke-virtual {p2, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V
    :try_end_a4
    .catch Ljava/lang/Exception; {:try_start_4 .. :try_end_a4} :catch_a5

    .line 47
    goto :goto_c6

    :catch_a5
    move-exception p1

    iget-object p2, p0, Lpenfix/GestureDispatcher;->feedback:Lpenfix/PenFeedback;

    new-instance p3, Ljava/lang/StringBuilder;

    invoke-direct {p3}, Ljava/lang/StringBuilder;-><init>()V

    const-string p4, "GESTURE_ERROR "

    invoke-virtual {p3, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p3

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    :goto_c6
    return-void
.end method
