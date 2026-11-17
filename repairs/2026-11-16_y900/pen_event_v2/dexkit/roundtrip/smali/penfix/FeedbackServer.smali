.class final Lpenfix/FeedbackServer;
.super Ljava/lang/Object;
.source "FeedbackServer.java"

# interfaces
.implements Ljava/lang/AutoCloseable;


# instance fields
.field private final clients:Ljava/util/concurrent/ThreadPoolExecutor;

.field private volatile closed:Z

.field private final feedback:Lpenfix/PenFeedback;

.field private final server:Landroid/net/LocalServerSocket;

.field private final settingsChanged:Ljava/lang/Runnable;

.field private final settingsUid:I


# direct methods
.method constructor <init>(Lpenfix/PenFeedback;ILjava/lang/Runnable;)V
    .registers 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 18
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 15
    new-instance v8, Ljava/util/concurrent/ThreadPoolExecutor;

    sget-object v5, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    new-instance v6, Ljava/util/concurrent/ArrayBlockingQueue;

    const/16 v0, 0x8

    invoke-direct {v6, v0}, Ljava/util/concurrent/ArrayBlockingQueue;-><init>(I)V

    new-instance v7, Lpenfix/FeedbackServer$$ExternalSyntheticLambda1;

    invoke-direct {v7}, Lpenfix/FeedbackServer$$ExternalSyntheticLambda1;-><init>()V

    const/4 v1, 0x2

    const/4 v2, 0x2

    const-wide/16 v3, 0x1e

    move-object v0, v8

    invoke-direct/range {v0 .. v7}, Ljava/util/concurrent/ThreadPoolExecutor;-><init>(IIJLjava/util/concurrent/TimeUnit;Ljava/util/concurrent/BlockingQueue;Ljava/util/concurrent/ThreadFactory;)V

    iput-object v8, p0, Lpenfix/FeedbackServer;->clients:Ljava/util/concurrent/ThreadPoolExecutor;

    .line 19
    iput-object p1, p0, Lpenfix/FeedbackServer;->feedback:Lpenfix/PenFeedback;

    iput p2, p0, Lpenfix/FeedbackServer;->settingsUid:I

    iput-object p3, p0, Lpenfix/FeedbackServer;->settingsChanged:Ljava/lang/Runnable;

    .line 20
    new-instance p3, Landroid/net/LocalServerSocket;

    const-string v0, "penfix.feedback.v1"

    invoke-direct {p3, v0}, Landroid/net/LocalServerSocket;-><init>(Ljava/lang/String;)V

    iput-object p3, p0, Lpenfix/FeedbackServer;->server:Landroid/net/LocalServerSocket;

    iget-object p3, p0, Lpenfix/FeedbackServer;->clients:Ljava/util/concurrent/ThreadPoolExecutor;

    const/4 v0, 0x1

    invoke-virtual {p3, v0}, Ljava/util/concurrent/ThreadPoolExecutor;->allowCoreThreadTimeOut(Z)V

    .line 21
    new-instance p3, Ljava/lang/Thread;

    new-instance v1, Lpenfix/FeedbackServer$$ExternalSyntheticLambda2;

    invoke-direct {v1, p0, p2, p1}, Lpenfix/FeedbackServer$$ExternalSyntheticLambda2;-><init>(Lpenfix/FeedbackServer;ILpenfix/PenFeedback;)V

    const-string p2, "pen-ipc-accept"

    invoke-direct {p3, v1, p2}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 28
    invoke-virtual {p3, v0}, Ljava/lang/Thread;->setDaemon(Z)V

    invoke-virtual {p3}, Ljava/lang/Thread;->start()V

    .line 29
    const-string p2, "IPC_READY socket=penfix.feedback.v1 credentials=SO_PEERCRED"

    invoke-virtual {p1, p2}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 30
    return-void
.end method

.method static synthetic lambda$new$0(Ljava/lang/Runnable;)Ljava/lang/Thread;
    .registers 3

    .line 16
    new-instance v0, Ljava/lang/Thread;

    const-string v1, "pen-ipc-client"

    invoke-direct {v0, p0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    const/4 p0, 0x1

    invoke-virtual {v0, p0}, Ljava/lang/Thread;->setDaemon(Z)V

    return-object v0
.end method

.method private receive(Landroid/net/LocalSocket;I)V
    .registers 8

    .line 32
    nop

    .line 33
    const/16 v0, 0x2bc

    :try_start_3
    invoke-virtual {p1, v0}, Landroid/net/LocalSocket;->setSoTimeout(I)V

    .line 34
    new-instance v0, Ljava/io/DataInputStream;

    invoke-virtual {p1}, Landroid/net/LocalSocket;->getInputStream()Ljava/io/InputStream;

    move-result-object v1

    invoke-direct {v0, v1}, Ljava/io/DataInputStream;-><init>(Ljava/io/InputStream;)V

    invoke-static {v0}, Lpenfix/protocol/FeedbackWire$Request;->read(Ljava/io/DataInputStream;)Lpenfix/protocol/FeedbackWire$Request;

    move-result-object v0

    .line 35
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Lpenfix/protocol/FeedbackWire$Request;->valid(J)Z

    move-result v1

    const/4 v2, 0x0

    if-nez v1, :cond_30

    new-instance p2, Ljava/io/DataOutputStream;

    invoke-virtual {p1}, Landroid/net/LocalSocket;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v0

    invoke-direct {p2, v0}, Ljava/io/DataOutputStream;-><init>(Ljava/io/OutputStream;)V

    invoke-static {p2, v2}, Lpenfix/protocol/FeedbackWire;->reply(Ljava/io/DataOutputStream;Z)V
    :try_end_2a
    .catchall {:try_start_3 .. :try_end_2a} :catchall_93

    .line 48
    if-eqz p1, :cond_2f

    :try_start_2c
    invoke-virtual {p1}, Landroid/net/LocalSocket;->close()V
    :try_end_2f
    .catch Ljava/lang/Exception; {:try_start_2c .. :try_end_2f} :catch_9f

    .line 35
    :cond_2f
    return-void

    .line 38
    :cond_30
    :try_start_30
    iget v1, v0, Lpenfix/protocol/FeedbackWire$Request;->op:I

    const/16 v3, 0x8

    if-eq v1, v3, :cond_71

    iget v1, p0, Lpenfix/FeedbackServer;->settingsUid:I

    if-ne p2, v1, :cond_3b

    goto :goto_71

    .line 43
    :cond_3b
    new-instance v1, Ljava/util/concurrent/FutureTask;

    new-instance v3, Lpenfix/FeedbackServer$$ExternalSyntheticLambda3;

    invoke-direct {v3, p0, p2, v0}, Lpenfix/FeedbackServer$$ExternalSyntheticLambda3;-><init>(Lpenfix/FeedbackServer;ILpenfix/protocol/FeedbackWire$Request;)V

    invoke-direct {v1, v3}, Ljava/util/concurrent/FutureTask;-><init>(Ljava/util/concurrent/Callable;)V

    .line 44
    iget-object p2, p0, Lpenfix/FeedbackServer;->feedback:Lpenfix/PenFeedback;

    iget-object p2, p2, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    invoke-virtual {p2, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_4c
    .catchall {:try_start_30 .. :try_end_4c} :catchall_93

    .line 46
    :try_start_4c
    sget-object p2, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v3, 0x258

    invoke-virtual {v1, v3, v4, p2}, Ljava/util/concurrent/FutureTask;->get(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/Boolean;

    invoke-virtual {p2}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v2
    :try_end_5a
    .catch Ljava/lang/Exception; {:try_start_4c .. :try_end_5a} :catch_5b
    .catchall {:try_start_4c .. :try_end_5a} :catchall_93

    goto :goto_5f

    :catch_5b
    move-exception p2

    :try_start_5c
    invoke-virtual {v1, v2}, Ljava/util/concurrent/FutureTask;->cancel(Z)Z

    .line 47
    :goto_5f
    new-instance p2, Ljava/io/DataOutputStream;

    invoke-virtual {p1}, Landroid/net/LocalSocket;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v0

    invoke-direct {p2, v0}, Ljava/io/DataOutputStream;-><init>(Ljava/io/OutputStream;)V

    invoke-static {p2, v2}, Lpenfix/protocol/FeedbackWire;->reply(Ljava/io/DataOutputStream;Z)V
    :try_end_6b
    .catchall {:try_start_5c .. :try_end_6b} :catchall_93

    .line 48
    if-eqz p1, :cond_a0

    :try_start_6d
    invoke-virtual {p1}, Landroid/net/LocalSocket;->close()V
    :try_end_70
    .catch Ljava/lang/Exception; {:try_start_6d .. :try_end_70} :catch_9f

    goto :goto_a0

    .line 39
    :cond_71
    :goto_71
    :try_start_71
    iget v1, p0, Lpenfix/FeedbackServer;->settingsUid:I

    if-ne p2, v1, :cond_7a

    iget p2, v0, Lpenfix/protocol/FeedbackWire$Request;->op:I

    if-ne p2, v3, :cond_7a

    const/4 v2, 0x1

    .line 40
    :cond_7a
    if-eqz v2, :cond_81

    iget-object p2, p0, Lpenfix/FeedbackServer;->settingsChanged:Ljava/lang/Runnable;

    invoke-interface {p2}, Ljava/lang/Runnable;->run()V

    .line 41
    :cond_81
    new-instance p2, Ljava/io/DataOutputStream;

    invoke-virtual {p1}, Landroid/net/LocalSocket;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v0

    invoke-direct {p2, v0}, Ljava/io/DataOutputStream;-><init>(Ljava/io/OutputStream;)V

    invoke-static {p2, v2}, Lpenfix/protocol/FeedbackWire;->reply(Ljava/io/DataOutputStream;Z)V
    :try_end_8d
    .catchall {:try_start_71 .. :try_end_8d} :catchall_93

    .line 48
    if-eqz p1, :cond_92

    :try_start_8f
    invoke-virtual {p1}, Landroid/net/LocalSocket;->close()V
    :try_end_92
    .catch Ljava/lang/Exception; {:try_start_8f .. :try_end_92} :catch_9f

    .line 41
    :cond_92
    return-void

    .line 32
    :catchall_93
    move-exception p2

    if-eqz p1, :cond_9e

    :try_start_96
    invoke-virtual {p1}, Landroid/net/LocalSocket;->close()V
    :try_end_99
    .catchall {:try_start_96 .. :try_end_99} :catchall_9a

    goto :goto_9e

    :catchall_9a
    move-exception p1

    :try_start_9b
    invoke-virtual {p2, p1}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_9e
    :goto_9e
    throw p2
    :try_end_9f
    .catch Ljava/lang/Exception; {:try_start_9b .. :try_end_9f} :catch_9f

    .line 48
    :catch_9f
    move-exception p1

    .line 49
    :cond_a0
    :goto_a0
    return-void
.end method


# virtual methods
.method public close()V
    .registers 2

    .line 50
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/FeedbackServer;->closed:Z

    :try_start_3
    iget-object v0, p0, Lpenfix/FeedbackServer;->server:Landroid/net/LocalServerSocket;

    invoke-virtual {v0}, Landroid/net/LocalServerSocket;->close()V
    :try_end_8
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_8} :catch_9

    goto :goto_a

    :catch_9
    move-exception v0

    :goto_a
    iget-object v0, p0, Lpenfix/FeedbackServer;->clients:Ljava/util/concurrent/ThreadPoolExecutor;

    invoke-virtual {v0}, Ljava/util/concurrent/ThreadPoolExecutor;->shutdownNow()Ljava/util/List;

    return-void
.end method

.method synthetic lambda$new$1$penfix-FeedbackServer(Landroid/net/LocalSocket;I)V
    .registers 3

    .line 26
    invoke-direct {p0, p1, p2}, Lpenfix/FeedbackServer;->receive(Landroid/net/LocalSocket;I)V

    return-void
.end method

.method synthetic lambda$new$2$penfix-FeedbackServer(ILpenfix/PenFeedback;)V
    .registers 7

    .line 22
    nop

    :goto_1
    iget-boolean v0, p0, Lpenfix/FeedbackServer;->closed:Z

    if-nez v0, :cond_52

    .line 23
    :try_start_5
    iget-object v0, p0, Lpenfix/FeedbackServer;->server:Landroid/net/LocalServerSocket;

    invoke-virtual {v0}, Landroid/net/LocalServerSocket;->accept()Landroid/net/LocalSocket;

    move-result-object v0

    .line 24
    invoke-virtual {v0}, Landroid/net/LocalSocket;->getPeerCredentials()Landroid/net/Credentials;

    move-result-object v1

    invoke-virtual {v1}, Landroid/net/Credentials;->getUid()I

    move-result v1

    .line 25
    if-eq v1, p1, :cond_1f

    invoke-virtual {p2, v1}, Lpenfix/PenFeedback;->allowedUid(I)Z

    move-result v2

    if-nez v2, :cond_1f

    invoke-virtual {v0}, Landroid/net/LocalSocket;->close()V
    :try_end_1e
    .catch Ljava/io/IOException; {:try_start_5 .. :try_end_1e} :catch_2f

    goto :goto_1

    .line 26
    :cond_1f
    :try_start_1f
    iget-object v2, p0, Lpenfix/FeedbackServer;->clients:Ljava/util/concurrent/ThreadPoolExecutor;

    new-instance v3, Lpenfix/FeedbackServer$$ExternalSyntheticLambda0;

    invoke-direct {v3, p0, v0, v1}, Lpenfix/FeedbackServer$$ExternalSyntheticLambda0;-><init>(Lpenfix/FeedbackServer;Landroid/net/LocalSocket;I)V

    invoke-virtual {v2, v3}, Ljava/util/concurrent/ThreadPoolExecutor;->execute(Ljava/lang/Runnable;)V
    :try_end_29
    .catch Ljava/util/concurrent/RejectedExecutionException; {:try_start_1f .. :try_end_29} :catch_2a
    .catch Ljava/io/IOException; {:try_start_1f .. :try_end_29} :catch_2f

    goto :goto_2e

    :catch_2a
    move-exception v1

    :try_start_2b
    invoke-virtual {v0}, Landroid/net/LocalSocket;->close()V
    :try_end_2e
    .catch Ljava/io/IOException; {:try_start_2b .. :try_end_2e} :catch_2f

    .line 27
    :goto_2e
    goto :goto_1

    :catch_2f
    move-exception p1

    iget-boolean v0, p0, Lpenfix/FeedbackServer;->closed:Z

    if-nez v0, :cond_52

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "IPC_ACCEPT_ERROR "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 28
    :cond_52
    return-void
.end method

.method synthetic lambda$receive$3$penfix-FeedbackServer(ILpenfix/protocol/FeedbackWire$Request;)Ljava/lang/Boolean;
    .registers 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 43
    iget-object v0, p0, Lpenfix/FeedbackServer;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {v0, p1, p2}, Lpenfix/PenFeedback;->receive(ILpenfix/protocol/FeedbackWire$Request;)Z

    move-result p1

    invoke-static {p1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object p1

    return-object p1
.end method
