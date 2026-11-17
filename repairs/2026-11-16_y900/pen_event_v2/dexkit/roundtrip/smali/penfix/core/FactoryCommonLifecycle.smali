.class public final Lpenfix/core/FactoryCommonLifecycle;
.super Ljava/lang/Object;
.source "FactoryCommonLifecycle.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/FactoryCommonLifecycle$Phase;,
        Lpenfix/core/FactoryCommonLifecycle$Screen;,
        Lpenfix/core/FactoryCommonLifecycle$Port;,
        Lpenfix/core/FactoryCommonLifecycle$Pending;,
        Lpenfix/core/FactoryCommonLifecycle$Op;
    }
.end annotation


# static fields
.field public static final OP_MS:J = 0x1f4L

.field public static final REPLY_MS:J = 0x15eL

.field public static final RESERVE_MS:J = 0x4b0L

.field public static final SCREEN_RESERVE_MS:J = 0x960L

.field public static final UUID:Ljava/lang/String; = "0000fe41-cc7a-482a-984a-7f2ed5b3e512"


# instance fields
.field private authoritativeHostTarget:Z

.field private base:[B

.field private baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

.field private closing:Z

.field private commandSequence:I

.field private current:Lpenfix/core/FactoryCommonLifecycle$Screen;

.field private deadline:J

.field private dirty:Z

.field private expected:I

.field private finishDelivered:Z

.field private lastHostTarget:Lpenfix/core/FactoryCommonLifecycle$Screen;

.field private lastScreen:J

.field private localComplete:Z

.field private matchedReply:Z

.field private pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

.field private phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field private final port:Lpenfix/core/FactoryCommonLifecycle$Port;

.field private readyDelivered:Z

.field private final recovering:Z

.field private remoteFlags:I

.field private replyToken:J

.field private screenAttempts:I

.field private final session:J

.field private submitted:J

.field private subscription:Z

.field private targetAwake:Z

.field private wakeSequence:I

.field private wakeSubmitted:J


# direct methods
.method public constructor <init>(Lpenfix/core/FactoryCommonLifecycle$Port;JJLpenfix/core/FactoryCommonLifecycle$Pending;)V
    .registers 9

    .line 41
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 35
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->NEW:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    .line 37
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->current:Lpenfix/core/FactoryCommonLifecycle$Screen;

    .line 38
    const/4 v0, -0x1

    iput v0, p0, Lpenfix/core/FactoryCommonLifecycle;->expected:I

    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->submitted:J

    iput-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSubmitted:J

    iput-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->lastScreen:J

    .line 40
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->lastHostTarget:Lpenfix/core/FactoryCommonLifecycle$Screen;

    .line 42
    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    iput-wide p2, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    iput-wide p4, p0, Lpenfix/core/FactoryCommonLifecycle;->deadline:J

    const/4 p1, 0x1

    if-eqz p6, :cond_29

    move p2, p1

    goto :goto_2a

    :cond_29
    const/4 p2, 0x0

    :goto_2a
    iput-boolean p2, p0, Lpenfix/core/FactoryCommonLifecycle;->recovering:Z

    .line 44
    iget-boolean p2, p0, Lpenfix/core/FactoryCommonLifecycle;->recovering:Z

    if-eqz p2, :cond_44

    iput-object p6, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object p2, p6, Lpenfix/core/FactoryCommonLifecycle$Pending;->cccd:[B

    invoke-virtual {p2}, [B->clone()Ljava/lang/Object;

    move-result-object p2

    check-cast p2, [B

    iput-object p2, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    iget-object p2, p6, Lpenfix/core/FactoryCommonLifecycle$Pending;->screen:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-object p2, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    iput-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    .line 45
    :cond_44
    return-void
.end method

.method static synthetic access$000(Ljava/lang/String;)Ljava/lang/String;
    .registers 1

    .line 8
    invoke-static {p0}, Lpenfix/core/FactoryCommonLifecycle;->digest(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public static actualScreenMatches(ZLjava/lang/String;)Z
    .registers 3

    .line 59
    if-eqz p1, :cond_14

    const-string v0, "[0-4]"

    invoke-virtual {p1, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_14

    const-string v0, "0"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-ne p1, p0, :cond_14

    const/4 p0, 0x1

    goto :goto_15

    :cond_14
    const/4 p0, 0x0

    :goto_15
    return p0
.end method

.method private armReply(Z)V
    .registers 6

    .line 157
    iget-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    iget-object v2, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance v3, Lpenfix/core/FactoryCommonLifecycle$$ExternalSyntheticLambda0;

    invoke-direct {v3, p0, v0, v1, p1}, Lpenfix/core/FactoryCommonLifecycle$$ExternalSyntheticLambda0;-><init>(Lpenfix/core/FactoryCommonLifecycle;JZ)V

    const-wide/16 v0, 0x15e

    invoke-interface {v2, v3, v0, v1}, Lpenfix/core/FactoryCommonLifecycle$Port;->later(Ljava/lang/Runnable;J)V

    .line 164
    return-void
.end method

.method private static command(Lpenfix/core/FactoryCommonLifecycle$Screen;)[B
    .registers 5

    .line 49
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    const/4 v1, 0x2

    const/4 v2, 0x1

    if-ne p0, v0, :cond_8

    move p0, v1

    goto :goto_9

    :cond_8
    move p0, v2

    :goto_9
    int-to-byte p0, p0

    new-array v0, v1, [B

    const/4 v1, 0x5

    const/4 v3, 0x0

    aput-byte v1, v0, v3

    aput-byte p0, v0, v2

    return-object v0
.end method

.method private deliverFinish(Z)V
    .registers 3

    .line 187
    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->finishDelivered:Z

    if-nez v0, :cond_c

    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->finishDelivered:Z

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {v0, p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->finished(Z)V

    :cond_c
    return-void
.end method

.method private deliverReady(Z)V
    .registers 3

    .line 186
    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->readyDelivered:Z

    if-nez v0, :cond_c

    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->readyDelivered:Z

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {v0, p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->ready(Z)V

    :cond_c
    return-void
.end method

.method private static digest(Ljava/lang/String;)Ljava/lang/String;
    .registers 6

    .line 189
    :try_start_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "SHA-256"

    invoke-static {v1}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v1

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    array-length v1, p0

    const/4 v2, 0x0

    :goto_17
    if-ge v2, v1, :cond_31

    aget-byte v3, p0, v2

    const-string v4, "%02x"

    and-int/lit16 v3, v3, 0xff

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    filled-new-array {v3}, [Ljava/lang/Object;

    move-result-object v3

    invoke-static {v4, v3}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    add-int/lit8 v2, v2, 0x1

    goto :goto_17

    :cond_31
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_35
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_35} :catch_36

    return-object p0

    :catch_36
    move-exception p0

    new-instance v0, Ljava/lang/IllegalStateException;

    invoke-direct {v0, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/Throwable;)V

    throw v0
.end method

.method private done(ZLjava/lang/String;)V
    .registers 8

    .line 188
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->DONE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    const/4 v0, 0x0

    iput-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->subscription:Z

    iget-wide v1, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    iput-wide v1, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "COMMON_FINISHED session="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-wide v3, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " restored="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " reason="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v2, " pending="

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-boolean v2, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    invoke-virtual {p2, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-interface {v1, p2}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    invoke-direct {p0, v0}, Lpenfix/core/FactoryCommonLifecycle;->deliverReady(Z)V

    iget-boolean p2, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-eqz p2, :cond_52

    invoke-direct {p0, p1}, Lpenfix/core/FactoryCommonLifecycle;->deliverFinish(Z)V

    :cond_52
    return-void
.end method

.method private emitRestoreScreen()V
    .registers 4

    .line 183
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    iget-object v2, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-static {v2}, Lpenfix/core/FactoryCommonLifecycle;->command(Lpenfix/core/FactoryCommonLifecycle$Screen;)[B

    move-result-object v2

    invoke-interface {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    return-void
.end method

.method private restoreCccd()V
    .registers 5

    .line 184
    iget-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    const/4 v0, -0x1

    iput v0, p0, Lpenfix/core/FactoryCommonLifecycle;->expected:I

    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->submitted:J

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Op;

    iget-object v2, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    invoke-virtual {v2}, [B->clone()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, [B

    invoke-interface {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    return-void
.end method

.method public static screen([B)Lpenfix/core/FactoryCommonLifecycle$Screen;
    .registers 2

    .line 48
    invoke-static {p0}, Lpenfix/core/FactoryCommonLifecycle;->value([B)I

    move-result p0

    const/16 v0, 0x82

    if-ne p0, v0, :cond_b

    sget-object p0, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    goto :goto_14

    :cond_b
    const/16 v0, 0x81

    if-ne p0, v0, :cond_12

    sget-object p0, Lpenfix/core/FactoryCommonLifecycle$Screen;->OFF:Lpenfix/core/FactoryCommonLifecycle$Screen;

    goto :goto_14

    :cond_12
    sget-object p0, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    :goto_14
    return-object p0
.end method

.method private screenFinished()V
    .registers 5

    .line 165
    iget-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    const/4 v0, -0x1

    iput v0, p0, Lpenfix/core/FactoryCommonLifecycle;->expected:I

    const/4 v0, 0x0

    iput-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->matchedReply:Z

    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-eqz v0, :cond_18

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->startRestore()V

    :cond_18
    return-void
.end method

.method private startRestore()V
    .registers 7

    .line 173
    iget-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    const/4 v0, -0x1

    iput v0, p0, Lpenfix/core/FactoryCommonLifecycle;->expected:I

    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->submitted:J

    .line 174
    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    const/4 v1, 0x1

    if-nez v0, :cond_19

    const-string v0, "NO_REMOTE_CHANGE"

    invoke-direct {p0, v1, v0}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    .line 175
    :cond_19
    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    const/4 v2, 0x0

    if-nez v0, :cond_24

    const-string v0, "RESTORE_BASE_MISSING"

    invoke-direct {p0, v2, v0}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    .line 176
    :cond_24
    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    if-eqz v0, :cond_6d

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object v0, v0, Lpenfix/core/FactoryCommonLifecycle$Pending;->screen:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v3, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-eq v0, v3, :cond_6d

    .line 177
    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object v0, v0, Lpenfix/core/FactoryCommonLifecycle$Pending;->screen:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    .line 178
    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    iget-object v3, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-ne v3, v4, :cond_40

    move v3, v1

    goto :goto_41

    :cond_40
    move v3, v2

    :goto_41
    invoke-interface {v0, v3, v1}, Lpenfix/core/FactoryCommonLifecycle$Port;->screenPermitted(ZZ)Z

    move-result v0

    if-nez v0, :cond_4d

    const-string v0, "SCREEN_RESTORE_GATE_UNAVAILABLE"

    invoke-direct {p0, v2, v0}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    .line 179
    :cond_4d
    iget v0, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    and-int/2addr v0, v1

    if-nez v0, :cond_69

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object v3, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    iget v4, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    or-int/2addr v4, v1

    int-to-byte v4, v4

    const/4 v5, 0x2

    new-array v5, v5, [B

    aput-byte v4, v5, v2

    aput-byte v2, v5, v1

    invoke-interface {v0, v3, v5}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    goto :goto_70

    .line 180
    :cond_69
    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->emitRestoreScreen()V

    goto :goto_70

    .line 181
    :cond_6d
    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->restoreCccd()V

    .line 182
    :goto_70
    return-void
.end method

.method public static validCccd([B)Z
    .registers 4

    .line 46
    const/4 v0, 0x0

    if-eqz p0, :cond_14

    array-length v1, p0

    const/4 v2, 0x2

    if-ne v1, v2, :cond_14

    const/4 v1, 0x1

    aget-byte v2, p0, v1

    if-nez v2, :cond_14

    aget-byte p0, p0, v0

    and-int/lit16 p0, p0, 0xff

    const/4 v2, 0x3

    if-gt p0, v2, :cond_14

    move v0, v1

    :cond_14
    return v0
.end method

.method public static value([B)I
    .registers 5

    .line 47
    if-eqz p0, :cond_18

    array-length v0, p0

    if-nez v0, :cond_6

    goto :goto_18

    :cond_6
    const/4 v0, 0x0

    aget-byte v1, p0, v0

    and-int/lit16 v1, v1, 0xff

    array-length v2, p0

    const/4 v3, 0x1

    if-le v2, v3, :cond_15

    aget-byte p0, p0, v3

    and-int/lit16 p0, p0, 0xff

    shl-int/lit8 v0, p0, 0x8

    :cond_15
    or-int p0, v1, v0

    goto :goto_19

    :cond_18
    :goto_18
    const/4 p0, -0x1

    :goto_19
    return p0
.end method


# virtual methods
.method public close()V
    .registers 3

    .line 167
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    .line 168
    invoke-virtual {p0}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v1

    if-eqz v1, :cond_10

    iget-boolean v1, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    xor-int/2addr v0, v1

    invoke-direct {p0, v0}, Lpenfix/core/FactoryCommonLifecycle;->deliverFinish(Z)V

    return-void

    .line 169
    :cond_10
    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Phase;->READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-eq v0, v1, :cond_22

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Phase;->NEW:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-eq v0, v1, :cond_22

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v1, :cond_25

    :cond_22
    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->startRestore()V

    .line 171
    :cond_25
    return-void
.end method

.method public completed()Z
    .registers 3

    .line 50
    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Phase;->DONE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v1, :cond_8

    const/4 v0, 0x1

    goto :goto_9

    :cond_8
    const/4 v0, 0x0

    :goto_9
    return v0
.end method

.method public currentScreen()Lpenfix/core/FactoryCommonLifecycle$Screen;
    .registers 2

    .line 54
    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->current:Lpenfix/core/FactoryCommonLifecycle$Screen;

    return-object v0
.end method

.method public deadline(J)V
    .registers 4

    .line 61
    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-nez v0, :cond_c

    invoke-virtual {p0}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v0

    if-nez v0, :cond_c

    iput-wide p1, p0, Lpenfix/core/FactoryCommonLifecycle;->deadline:J

    :cond_c
    return-void
.end method

.method public hostTargetReady()Z
    .registers 3

    .line 56
    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Phase;->READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v1, :cond_10

    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-nez v0, :cond_10

    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->recovering:Z

    if-nez v0, :cond_10

    const/4 v0, 0x1

    goto :goto_11

    :cond_10
    const/4 v0, 0x0

    :goto_11
    return v0
.end method

.method synthetic lambda$armReply$0$penfix-core-FactoryCommonLifecycle(JZ)V
    .registers 8

    .line 158
    iget-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->replyToken:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_68

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-eqz p3, :cond_d

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    goto :goto_f

    :cond_d
    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    :goto_f
    if-eq p1, p2, :cond_12

    goto :goto_68

    .line 159
    :cond_12
    const/4 p1, 0x0

    if-eqz p3, :cond_1b

    const-string p2, "SCREEN_RESTORE_REPLY_MISSING"

    invoke-direct {p0, p1, p2}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    .line 160
    :cond_1b
    iget-boolean p2, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    const/4 p3, 0x1

    if-nez p2, :cond_62

    iget p2, p0, Lpenfix/core/FactoryCommonLifecycle;->screenAttempts:I

    const/4 v0, 0x3

    if-ge p2, v0, :cond_62

    iget-object p2, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {p2}, Lpenfix/core/FactoryCommonLifecycle$Port;->now()J

    move-result-wide v0

    const-wide/16 v2, 0x1f4

    add-long/2addr v0, v2

    const-wide/16 v2, 0x15e

    add-long/2addr v0, v2

    const-wide/16 v2, 0x960

    add-long/2addr v0, v2

    iget-wide v2, p0, Lpenfix/core/FactoryCommonLifecycle;->deadline:J

    cmp-long p2, v0, v2

    if-gez p2, :cond_62

    iget-object p2, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->targetAwake:Z

    invoke-interface {p2, v0, p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->screenPermitted(ZZ)Z

    move-result p1

    if-eqz p1, :cond_62

    .line 161
    iget p1, p0, Lpenfix/core/FactoryCommonLifecycle;->screenAttempts:I

    add-int/2addr p1, p3

    iput p1, p0, Lpenfix/core/FactoryCommonLifecycle;->screenAttempts:I

    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Op;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    iget-boolean p3, p0, Lpenfix/core/FactoryCommonLifecycle;->targetAwake:Z

    if-eqz p3, :cond_58

    sget-object p3, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    goto :goto_5a

    :cond_58
    sget-object p3, Lpenfix/core/FactoryCommonLifecycle$Screen;->OFF:Lpenfix/core/FactoryCommonLifecycle$Screen;

    :goto_5a
    invoke-static {p3}, Lpenfix/core/FactoryCommonLifecycle;->command(Lpenfix/core/FactoryCommonLifecycle$Screen;)[B

    move-result-object p3

    invoke-interface {p1, p2, p3}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    goto :goto_67

    .line 162
    :cond_62
    iput-boolean p3, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->startRestore()V

    .line 163
    :goto_67
    return-void

    .line 158
    :cond_68
    :goto_68
    return-void
.end method

.method public needsRestore()Z
    .registers 2

    .line 52
    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    return v0
.end method

.method public notification(JLjava/lang/String;[B)V
    .registers 14

    .line 119
    iget-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_173

    invoke-virtual {p0}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result p1

    if-nez p1, :cond_173

    if-eqz p3, :cond_173

    const-string p1, "0000fe41-cc7a-482a-984a-7f2ed5b3e512"

    invoke-virtual {p1, p3}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_173

    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->subscription:Z

    if-nez p1, :cond_28

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Phase;->ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-eq p1, p2, :cond_28

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Phase;->VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-eq p1, p2, :cond_28

    goto/16 :goto_173

    .line 120
    :cond_28
    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->now()J

    move-result-wide p1

    invoke-static {p4}, Lpenfix/core/FactoryCommonLifecycle;->value([B)I

    move-result p3

    invoke-static {p4}, Lpenfix/core/FactoryCommonLifecycle;->screen([B)Lpenfix/core/FactoryCommonLifecycle$Screen;

    move-result-object v0

    .line 121
    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "COMMON_NOTIFY session="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-wide v3, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " code="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " bytes="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-static {p4}, Ljava/util/Arrays;->toString([B)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {v2, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p4

    const-string v2, " input=UNVERIFIED"

    invoke-virtual {p4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p4

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p4

    invoke-interface {v1, p4}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    .line 122
    const/16 p4, 0x85

    const-string v1, " delta_ms="

    const-string v2, " sequence="

    const-wide/16 v3, 0x0

    if-ne p3, p4, :cond_c4

    iget-wide v5, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSubmitted:J

    cmp-long p4, v5, v3

    if-ltz p4, :cond_c4

    iget-wide v5, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSubmitted:J

    cmp-long p4, p1, v5

    if-ltz p4, :cond_c4

    iget-wide v5, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSubmitted:J

    sub-long v5, p1, v5

    const-wide/16 v7, 0xbb8

    cmp-long p4, v5, v7

    if-gtz p4, :cond_c4

    .line 123
    iget-object p4, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "COMMON_WAKE_REPLY_CANDIDATE session="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-wide v6, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {v5, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget v6, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSequence:I

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-wide v6, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSubmitted:J

    sub-long v6, p1, v6

    invoke-virtual {v5, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " hardware_ready=UNVERIFIED"

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-interface {p4, v5}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    .line 124
    :cond_c4
    sget-object p4, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-ne v0, p4, :cond_d1

    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->current:Lpenfix/core/FactoryCommonLifecycle$Screen;

    const-wide/16 p1, -0x1

    iput-wide p1, p0, Lpenfix/core/FactoryCommonLifecycle;->lastScreen:J

    return-void

    .line 125
    :cond_d1
    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->current:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-wide p1, p0, Lpenfix/core/FactoryCommonLifecycle;->lastScreen:J

    iget-object p4, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v5, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-ne p4, v5, :cond_e3

    iget-wide v5, p0, Lpenfix/core/FactoryCommonLifecycle;->submitted:J

    cmp-long p4, v5, v3

    if-gez p4, :cond_e3

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    .line 126
    :cond_e3
    iget-object p4, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    const/4 v5, 0x1

    if-eq p4, v0, :cond_ff

    iget-object p4, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-eq p4, v0, :cond_ff

    iget-object p4, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-eq p4, v0, :cond_ff

    iget-object p4, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne p4, v0, :cond_fd

    goto :goto_ff

    :cond_fd
    const/4 p4, 0x0

    goto :goto_100

    :cond_ff
    :goto_ff
    move p4, v5

    .line 127
    :goto_100
    if-eqz p4, :cond_172

    iget p4, p0, Lpenfix/core/FactoryCommonLifecycle;->expected:I

    if-ne p4, p3, :cond_172

    iget-wide p3, p0, Lpenfix/core/FactoryCommonLifecycle;->submitted:J

    cmp-long p3, p3, v3

    if-ltz p3, :cond_172

    iget-wide p3, p0, Lpenfix/core/FactoryCommonLifecycle;->submitted:J

    cmp-long p3, p1, p3

    if-ltz p3, :cond_172

    iget-wide p3, p0, Lpenfix/core/FactoryCommonLifecycle;->submitted:J

    sub-long p3, p1, p3

    const-wide/16 v3, 0x15e

    cmp-long p3, p3, v3

    if-gtz p3, :cond_172

    iget-boolean p3, p0, Lpenfix/core/FactoryCommonLifecycle;->matchedReply:Z

    if-nez p3, :cond_172

    .line 128
    iput-boolean v5, p0, Lpenfix/core/FactoryCommonLifecycle;->matchedReply:Z

    iget-object p3, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "COMMON_SCREEN_REPLY_WINDOW_MATCH session="

    invoke-virtual {p4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p4

    iget-wide v3, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {p4, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p4

    invoke-virtual {p4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p4

    iget v0, p0, Lpenfix/core/FactoryCommonLifecycle;->commandSequence:I

    invoke-virtual {p4, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p4

    invoke-virtual {p4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p4

    iget-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->submitted:J

    sub-long/2addr p1, v0

    invoke-virtual {p4, p1, p2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " peer_transaction_id=ABSENT"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p3, p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    .line 129
    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->localComplete:Z

    if-eqz p1, :cond_165

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne p1, p2, :cond_165

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->screenFinished()V

    goto :goto_172

    :cond_165
    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->localComplete:Z

    if-eqz p1, :cond_172

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne p1, p2, :cond_172

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->restoreCccd()V

    .line 131
    :cond_172
    :goto_172
    return-void

    .line 119
    :cond_173
    :goto_173
    return-void
.end method

.method public read(Lpenfix/core/FactoryCommonLifecycle$Op;I[B)V
    .registers 10

    .line 64
    invoke-virtual {p0}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v0

    if-eqz v0, :cond_7

    return-void

    .line 65
    :cond_7
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->READ_BASE:Lpenfix/core/FactoryCommonLifecycle$Op;

    const-string v1, " bytes="

    const/4 v2, 0x0

    const/4 v3, 0x1

    if-ne p1, v0, :cond_c2

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Phase;->BASE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v4, :cond_c2

    .line 66
    if-nez p2, :cond_b9

    invoke-static {p3}, Lpenfix/core/FactoryCommonLifecycle;->validCccd([B)Z

    move-result p1

    if-nez p1, :cond_1f

    goto/16 :goto_b9

    .line 67
    :cond_1f
    aget-byte p1, p3, v2

    and-int/lit16 p1, p1, 0xff

    iput p1, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "COMMON_BASE session="

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-wide v4, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {p2, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-static {p3}, Ljava/util/Arrays;->toString([B)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-interface {p1, p2}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    .line 68
    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->recovering:Z

    if-eqz p1, :cond_53

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->startRestore()V

    return-void

    .line 69
    :cond_53
    invoke-virtual {p3}, [B->clone()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, [B

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-eqz p1, :cond_65

    const-string p1, "CLOSED_BEFORE_ENABLE"

    invoke-direct {p0, v3, p1}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    .line 70
    :cond_65
    iget p1, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    and-int/2addr p1, v3

    if-eqz p1, :cond_74

    iput-boolean v3, p0, Lpenfix/core/FactoryCommonLifecycle;->subscription:Z

    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    invoke-direct {p0, v3}, Lpenfix/core/FactoryCommonLifecycle;->deliverReady(Z)V

    return-void

    .line 71
    :cond_74
    new-instance p1, Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object p2, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    sget-object p3, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-direct {p1, p2, p3}, Lpenfix/core/FactoryCommonLifecycle$Pending;-><init>([BLpenfix/core/FactoryCommonLifecycle$Screen;)V

    .line 72
    iget-object p2, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {p2}, Lpenfix/core/FactoryCommonLifecycle$Port;->now()J

    move-result-wide p2

    const-wide/16 v0, 0x5dc

    add-long/2addr p2, v0

    const-wide/16 v0, 0x4b0

    add-long/2addr p2, v0

    iget-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->deadline:J

    cmp-long p2, p2, v0

    if-gez p2, :cond_b3

    iget-object p2, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {p2, p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->persist(Lpenfix/core/FactoryCommonLifecycle$Pending;)Z

    move-result p2

    if-nez p2, :cond_98

    goto :goto_b3

    .line 73
    :cond_98
    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iput-boolean v3, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Op;->ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    iget p3, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    or-int/2addr p3, v3

    int-to-byte p3, p3

    const/4 v0, 0x2

    new-array v0, v0, [B

    aput-byte p3, v0, v2

    aput-byte v2, v0, v3

    invoke-interface {p1, p2, v0}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    return-void

    .line 72
    :cond_b3
    :goto_b3
    const-string p1, "NO_ENABLE_BUDGET_OR_JOURNAL"

    invoke-direct {p0, v3, p1}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    .line 66
    :cond_b9
    :goto_b9
    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    xor-int/2addr p1, v3

    const-string p2, "INVALID_BASE"

    invoke-direct {p0, p1, p2}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    .line 75
    :cond_c2
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->VERIFY_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne p1, v0, :cond_120

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Phase;->VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v4, :cond_120

    .line 76
    if-nez p2, :cond_11a

    invoke-static {p3}, Lpenfix/core/FactoryCommonLifecycle;->validCccd([B)Z

    move-result p1

    if-eqz p1, :cond_11a

    aget-byte p1, p3, v2

    and-int/lit16 p1, p1, 0xff

    iget-object p2, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    aget-byte p2, p2, v2

    and-int/lit16 p2, p2, 0xff

    or-int/2addr p2, v3

    if-eq p1, p2, :cond_e2

    goto :goto_11a

    .line 77
    :cond_e2
    aget-byte p1, p3, v2

    and-int/lit16 p1, p1, 0xff

    iput p1, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    iput-boolean v3, p0, Lpenfix/core/FactoryCommonLifecycle;->subscription:Z

    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    .line 78
    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "COMMON_SUBSCRIBED session="

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-wide v0, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {p2, v0, v1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string p3, " verified=1"

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-interface {p1, p2}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-eqz p1, :cond_116

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->startRestore()V

    goto :goto_119

    :cond_116
    invoke-direct {p0, v3}, Lpenfix/core/FactoryCommonLifecycle;->deliverReady(Z)V

    :goto_119
    return-void

    .line 76
    :cond_11a
    :goto_11a
    iput-boolean v3, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->startRestore()V

    return-void

    .line 80
    :cond_120
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->VERIFY_RESTORE:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne p1, v0, :cond_17d

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne p1, v0, :cond_17d

    .line 81
    if-nez p2, :cond_13c

    invoke-static {p3}, Lpenfix/core/FactoryCommonLifecycle;->validCccd([B)Z

    move-result p1

    if-eqz p1, :cond_13c

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    invoke-static {p1, p3}, Ljava/util/Arrays;->equals([B[B)Z

    move-result p1

    if-eqz p1, :cond_13c

    move p1, v3

    goto :goto_13d

    :cond_13c
    move p1, v2

    .line 82
    :goto_13d
    if-eqz p1, :cond_178

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->clearPending()Z

    move-result p1

    if-eqz p1, :cond_178

    iput-boolean v2, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    const/4 p1, 0x0

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "COMMON_RESTORE_VERIFIED session="

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-wide v4, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {p2, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-static {p3}, Ljava/util/Arrays;->toString([B)Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-interface {p1, p2}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    const-string p1, "RESTORED"

    invoke-direct {p0, v3, p1}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    goto :goto_17d

    .line 83
    :cond_178
    const-string p1, "RESTORE_READBACK_FAILED"

    invoke-direct {p0, v2, p1}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    .line 85
    :cond_17d
    :goto_17d
    return-void
.end method

.method public restoreReserveMs()J
    .registers 3

    .line 55
    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->authoritativeHostTarget:Z

    if-eqz v0, :cond_7

    const-wide/16 v0, 0x4b0

    goto :goto_9

    :cond_7
    const-wide/16 v0, 0x960

    :goto_9
    return-wide v0
.end method

.method public restoring()Z
    .registers 2

    .line 53
    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    return v0
.end method

.method public start()V
    .registers 4

    .line 62
    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Phase;->NEW:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v1, :cond_12

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->BASE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Op;->READ_BASE:Lpenfix/core/FactoryCommonLifecycle$Op;

    const/4 v2, 0x0

    invoke-interface {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    :cond_12
    return-void
.end method

.method public submitted(Lpenfix/core/FactoryCommonLifecycle$Op;J)V
    .registers 8

    .line 112
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne p1, v0, :cond_a

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-eq v0, v1, :cond_15

    :cond_a
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne p1, v0, :cond_80

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-eq v0, v1, :cond_15

    goto :goto_80

    .line 113
    :cond_15
    iget v0, p0, Lpenfix/core/FactoryCommonLifecycle;->commandSequence:I

    const/4 v1, 0x1

    add-int/2addr v0, v1

    iput v0, p0, Lpenfix/core/FactoryCommonLifecycle;->commandSequence:I

    iput-wide p2, p0, Lpenfix/core/FactoryCommonLifecycle;->submitted:J

    const/4 p2, 0x0

    iput-boolean p2, p0, Lpenfix/core/FactoryCommonLifecycle;->localComplete:Z

    iput-boolean p2, p0, Lpenfix/core/FactoryCommonLifecycle;->matchedReply:Z

    .line 114
    sget-object p3, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne p1, p3, :cond_29

    iget-object p3, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    goto :goto_32

    :cond_29
    iget-boolean p3, p0, Lpenfix/core/FactoryCommonLifecycle;->targetAwake:Z

    if-eqz p3, :cond_30

    sget-object p3, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    goto :goto_32

    :cond_30
    sget-object p3, Lpenfix/core/FactoryCommonLifecycle$Screen;->OFF:Lpenfix/core/FactoryCommonLifecycle$Screen;

    :goto_32
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-ne p3, v0, :cond_39

    const/16 p3, 0x82

    goto :goto_3b

    :cond_39
    const/16 p3, 0x81

    :goto_3b
    iput p3, p0, Lpenfix/core/FactoryCommonLifecycle;->expected:I

    .line 115
    iget-object p3, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "COMMON_SCREEN_SUBMITTED session="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v2, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " sequence="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget v2, p0, Lpenfix/core/FactoryCommonLifecycle;->commandSequence:I

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " restore="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne p1, v2, :cond_67

    goto :goto_68

    :cond_67
    move v1, p2

    :goto_68
    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " expected="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget p2, p0, Lpenfix/core/FactoryCommonLifecycle;->expected:I

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {p3, p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    .line 116
    return-void

    .line 112
    :cond_80
    :goto_80
    return-void
.end method

.method public subscribed()Z
    .registers 2

    .line 51
    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->subscription:Z

    if-eqz v0, :cond_c

    invoke-virtual {p0}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v0

    if-nez v0, :cond_c

    const/4 v0, 0x1

    goto :goto_d

    :cond_c
    const/4 v0, 0x0

    :goto_d
    return v0
.end method

.method public syncHostTarget(Z)Z
    .registers 8

    .line 134
    if-eqz p1, :cond_5

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    goto :goto_7

    :cond_5
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->OFF:Lpenfix/core/FactoryCommonLifecycle$Screen;

    .line 135
    :goto_7
    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Phase;->READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    const/4 v3, 0x0

    if-ne v1, v2, :cond_aa

    iget-boolean v1, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-nez v1, :cond_aa

    iget-boolean v1, p0, Lpenfix/core/FactoryCommonLifecycle;->recovering:Z

    if-nez v1, :cond_aa

    iget-boolean v1, p0, Lpenfix/core/FactoryCommonLifecycle;->subscription:Z

    if-eqz v1, :cond_aa

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    if-eqz v1, :cond_aa

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->lastHostTarget:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-eq v1, v0, :cond_aa

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    if-eqz v1, :cond_2e

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object v1, v1, Lpenfix/core/FactoryCommonLifecycle$Pending;->screen:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-ne v1, v2, :cond_aa

    :cond_2e
    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    .line 137
    invoke-interface {v1}, Lpenfix/core/FactoryCommonLifecycle$Port;->now()J

    move-result-wide v1

    const-wide/16 v4, 0x1f4

    add-long/2addr v1, v4

    const-wide/16 v4, 0x15e

    add-long/2addr v1, v4

    const-wide/16 v4, 0x4b0

    add-long/2addr v1, v4

    iget-wide v4, p0, Lpenfix/core/FactoryCommonLifecycle;->deadline:J

    cmp-long v1, v1, v4

    if-gez v1, :cond_aa

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {v1, p1, v3}, Lpenfix/core/FactoryCommonLifecycle$Port;->screenPermitted(ZZ)Z

    move-result v1

    if-nez v1, :cond_4c

    goto :goto_aa

    .line 140
    :cond_4c
    new-instance v1, Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object v2, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-direct {v1, v2, v4}, Lpenfix/core/FactoryCommonLifecycle$Pending;-><init>([BLpenfix/core/FactoryCommonLifecycle$Screen;)V

    iget-object v2, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {v2, v1}, Lpenfix/core/FactoryCommonLifecycle$Port;->persist(Lpenfix/core/FactoryCommonLifecycle$Pending;)Z

    move-result v2

    if-nez v2, :cond_5e

    return v3

    .line 141
    :cond_5e
    iput-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    const/4 v1, 0x1

    iput-boolean v1, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-object v2, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    iput-boolean v1, p0, Lpenfix/core/FactoryCommonLifecycle;->authoritativeHostTarget:Z

    iput-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->lastHostTarget:Lpenfix/core/FactoryCommonLifecycle$Screen;

    .line 143
    iput-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->targetAwake:Z

    const/4 p1, 0x3

    iput p1, p0, Lpenfix/core/FactoryCommonLifecycle;->screenAttempts:I

    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    .line 144
    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "COMMON_HOST_TARGET session="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-wide v3, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {v2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " authoritative_host="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " attempts=1 restore_screen=0"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-interface {p1, v2}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    .line 145
    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Op;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-static {v0}, Lpenfix/core/FactoryCommonLifecycle;->command(Lpenfix/core/FactoryCommonLifecycle$Screen;)[B

    move-result-object v0

    invoke-interface {p1, v2, v0}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    return v1

    .line 137
    :cond_aa
    :goto_aa
    return v3
.end method

.method public syncScreen(Z)Z
    .registers 8

    .line 148
    if-eqz p1, :cond_5

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    goto :goto_7

    :cond_5
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->OFF:Lpenfix/core/FactoryCommonLifecycle$Screen;

    .line 149
    :goto_7
    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Phase;->READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    const/4 v3, 0x0

    if-ne v1, v2, :cond_ab

    iget-boolean v1, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-nez v1, :cond_ab

    iget-boolean v1, p0, Lpenfix/core/FactoryCommonLifecycle;->subscription:Z

    if-eqz v1, :cond_ab

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-eq v1, v2, :cond_ab

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->current:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-eq v1, v2, :cond_ab

    iget-wide v1, p0, Lpenfix/core/FactoryCommonLifecycle;->lastScreen:J

    const-wide/16 v4, 0x0

    cmp-long v1, v1, v4

    if-ltz v1, :cond_ab

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {v1}, Lpenfix/core/FactoryCommonLifecycle$Port;->now()J

    move-result-wide v1

    iget-wide v4, p0, Lpenfix/core/FactoryCommonLifecycle;->lastScreen:J

    sub-long/2addr v1, v4

    const-wide/16 v4, 0x7d0

    cmp-long v1, v1, v4

    if-gtz v1, :cond_ab

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {v1}, Lpenfix/core/FactoryCommonLifecycle$Port;->now()J

    move-result-wide v1

    const-wide/16 v4, 0x1f4

    add-long/2addr v1, v4

    const-wide/16 v4, 0x15e

    add-long/2addr v1, v4

    const-wide/16 v4, 0x960

    add-long/2addr v1, v4

    iget-wide v4, p0, Lpenfix/core/FactoryCommonLifecycle;->deadline:J

    cmp-long v1, v1, v4

    if-gez v1, :cond_ab

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {v1, p1, v3}, Lpenfix/core/FactoryCommonLifecycle$Port;->screenPermitted(ZZ)Z

    move-result v1

    if-nez v1, :cond_57

    goto :goto_ab

    .line 152
    :cond_57
    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->current:Lpenfix/core/FactoryCommonLifecycle$Screen;

    const/4 v2, 0x1

    if-ne v1, v0, :cond_81

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "COMMON_SCREEN_ALREADY_SYNCED session="

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-wide v3, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {v1, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, " state="

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {p1, v0}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    return v2

    .line 153
    :cond_81
    new-instance v1, Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object v4, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    iget-object v5, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-direct {v1, v4, v5}, Lpenfix/core/FactoryCommonLifecycle$Pending;-><init>([BLpenfix/core/FactoryCommonLifecycle$Screen;)V

    iget-object v4, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {v4, v1}, Lpenfix/core/FactoryCommonLifecycle$Port;->persist(Lpenfix/core/FactoryCommonLifecycle$Pending;)Z

    move-result v4

    if-nez v4, :cond_93

    return v3

    .line 154
    :cond_93
    iput-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->pending:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iput-boolean v2, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    iput-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->targetAwake:Z

    iput v2, p0, Lpenfix/core/FactoryCommonLifecycle;->screenAttempts:I

    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Op;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-static {v0}, Lpenfix/core/FactoryCommonLifecycle;->command(Lpenfix/core/FactoryCommonLifecycle$Screen;)[B

    move-result-object v0

    invoke-interface {p1, v1, v0}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    return v2

    .line 150
    :cond_ab
    :goto_ab
    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "COMMON_SCREEN_SKIP session="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v1, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {v0, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " original="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->baseline:Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " current="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle;->current:Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " verified_gate=0"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {p1, v0}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    return v3
.end method

.method public transportFailed(Ljava/lang/String;)V
    .registers 5

    .line 185
    invoke-virtual {p0}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v0

    if-nez v0, :cond_20

    iget-boolean v0, p0, Lpenfix/core/FactoryCommonLifecycle;->dirty:Z

    xor-int/lit8 v0, v0, 0x1

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "TRANSPORT_"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, v0, p1}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    :cond_20
    return-void
.end method

.method public wakeSubmitted(J)V
    .registers 7

    .line 117
    invoke-virtual {p0}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v0

    if-nez v0, :cond_44

    iput-wide p1, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSubmitted:J

    iget v0, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSequence:I

    add-int/lit8 v0, v0, 0x1

    iput v0, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSequence:I

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "COMMON_WAKE_CORRELATION session="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-wide v2, p0, Lpenfix/core/FactoryCommonLifecycle;->session:J

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " sequence="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget v2, p0, Lpenfix/core/FactoryCommonLifecycle;->wakeSequence:I

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " submitted_at="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1, p2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " input=UNVERIFIED"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-interface {v0, p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->log(Ljava/lang/String;)V

    :cond_44
    return-void
.end method

.method public written(Lpenfix/core/FactoryCommonLifecycle$Op;I)V
    .registers 8

    .line 87
    invoke-virtual {p0}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v0

    if-eqz v0, :cond_7

    return-void

    .line 88
    :cond_7
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    const/4 v1, 0x0

    const/4 v2, 0x1

    if-ne p1, v0, :cond_39

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v3, Lpenfix/core/FactoryCommonLifecycle$Phase;->ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v3, :cond_39

    .line 89
    if-eqz p2, :cond_1b

    iput-boolean v2, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->startRestore()V

    return-void

    :cond_1b
    iget p1, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    or-int/2addr p1, v2

    iput p1, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    .line 90
    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Op;->VERIFY_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-interface {p1, p2, v1}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    .line 91
    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-nez p1, :cond_38

    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->recovering:Z

    if-nez p1, :cond_38

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    invoke-interface {p1}, Lpenfix/core/FactoryCommonLifecycle$Port;->beforeEnableReadback()V

    .line 92
    :cond_38
    return-void

    .line 94
    :cond_39
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    const/4 v3, 0x0

    if-ne p1, v0, :cond_57

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v4, :cond_57

    .line 95
    if-eqz p2, :cond_4c

    const-string p1, "RESTORE_ENABLE_FAILED"

    invoke-direct {p0, v3, p1}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    :cond_4c
    iget p1, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    or-int/2addr p1, v2

    iput p1, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    iput-boolean v2, p0, Lpenfix/core/FactoryCommonLifecycle;->subscription:Z

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->emitRestoreScreen()V

    return-void

    .line 97
    :cond_57
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne p1, v0, :cond_83

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v4, :cond_83

    .line 98
    if-eqz p2, :cond_69

    iput-boolean v2, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->startRestore()V

    return-void

    :cond_69
    iput-boolean v2, p0, Lpenfix/core/FactoryCommonLifecycle;->localComplete:Z

    .line 99
    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->closing:Z

    if-eqz p1, :cond_73

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->startRestore()V

    return-void

    :cond_73
    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->matchedReply:Z

    if-eqz p1, :cond_7f

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->screenFinished()V

    goto :goto_82

    :cond_7f
    invoke-direct {p0, v3}, Lpenfix/core/FactoryCommonLifecycle;->armReply(Z)V

    :goto_82
    return-void

    .line 101
    :cond_83
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne p1, v0, :cond_a7

    iget-object v0, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne v0, v4, :cond_a7

    .line 102
    if-eqz p2, :cond_95

    const-string p1, "SCREEN_RESTORE_WRITE_FAILED"

    invoke-direct {p0, v3, p1}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    .line 103
    :cond_95
    iput-boolean v2, p0, Lpenfix/core/FactoryCommonLifecycle;->localComplete:Z

    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-boolean p1, p0, Lpenfix/core/FactoryCommonLifecycle;->matchedReply:Z

    if-eqz p1, :cond_a3

    invoke-direct {p0}, Lpenfix/core/FactoryCommonLifecycle;->restoreCccd()V

    goto :goto_a6

    :cond_a3
    invoke-direct {p0, v2}, Lpenfix/core/FactoryCommonLifecycle;->armReply(Z)V

    :goto_a6
    return-void

    .line 105
    :cond_a7
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne p1, v0, :cond_cc

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Phase;

    if-ne p1, v0, :cond_cc

    .line 106
    if-eqz p2, :cond_b9

    const-string p1, "CCCD_RESTORE_WRITE_FAILED"

    invoke-direct {p0, v3, p1}, Lpenfix/core/FactoryCommonLifecycle;->done(ZLjava/lang/String;)V

    return-void

    :cond_b9
    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->base:[B

    aget-byte p1, p1, v3

    and-int/lit16 p1, p1, 0xff

    iput p1, p0, Lpenfix/core/FactoryCommonLifecycle;->remoteFlags:I

    .line 107
    sget-object p1, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->phase:Lpenfix/core/FactoryCommonLifecycle$Phase;

    iget-object p1, p0, Lpenfix/core/FactoryCommonLifecycle;->port:Lpenfix/core/FactoryCommonLifecycle$Port;

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Op;->VERIFY_RESTORE:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-interface {p1, p2, v1}, Lpenfix/core/FactoryCommonLifecycle$Port;->enqueue(Lpenfix/core/FactoryCommonLifecycle$Op;[B)V

    .line 109
    :cond_cc
    return-void
.end method
