.class public final Lpenfix/core/FactoryCommonLifecycle$Pending;
.super Ljava/lang/Object;
.source "FactoryCommonLifecycle.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryCommonLifecycle;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Pending"
.end annotation


# instance fields
.field public final cccd:[B

.field public final screen:Lpenfix/core/FactoryCommonLifecycle$Screen;


# direct methods
.method public constructor <init>([BLpenfix/core/FactoryCommonLifecycle$Screen;)V
    .registers 4

    .line 23
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    invoke-static {p1}, Lpenfix/core/FactoryCommonLifecycle;->validCccd([B)Z

    move-result v0

    if-eqz v0, :cond_16

    if-eqz p2, :cond_16

    invoke-virtual {p1}, [B->clone()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, [B

    iput-object p1, p0, Lpenfix/core/FactoryCommonLifecycle$Pending;->cccd:[B

    iput-object p2, p0, Lpenfix/core/FactoryCommonLifecycle$Pending;->screen:Lpenfix/core/FactoryCommonLifecycle$Screen;

    return-void

    :cond_16
    new-instance p1, Ljava/lang/IllegalArgumentException;

    invoke-direct {p1}, Ljava/lang/IllegalArgumentException;-><init>()V

    throw p1
.end method

.method public static decode(Ljava/lang/String;)Lpenfix/core/FactoryCommonLifecycle$Pending;
    .registers 9

    .line 26
    const-string v0, "\n"

    const/4 v1, 0x0

    if-eqz p0, :cond_9f

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v2

    const/16 v3, 0x100

    if-le v2, v3, :cond_f

    goto/16 :goto_9f

    .line 27
    :cond_f
    const/4 v2, -0x1

    :try_start_10
    invoke-virtual {p0, v0, v2}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object p0

    array-length v2, p0

    const/4 v3, 0x6

    if-ne v2, v3, :cond_9c

    const/4 v2, 0x5

    aget-object v2, p0, v2

    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_9c

    const-string v2, "PEN_COMMON_RESTORE_V1"

    const/4 v3, 0x0

    aget-object v4, p0, v3

    invoke-virtual {v2, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_9c

    const-string v2, "DC:EB:4D:06:AC:79"

    const/4 v4, 0x1

    aget-object v5, p0, v4

    invoke-virtual {v2, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_9c

    const/4 v2, 0x2

    aget-object v5, p0, v2

    const-string v6, "[0-3]"

    invoke-virtual {v5, v6}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v5

    if-nez v5, :cond_43

    goto :goto_9c

    .line 28
    :cond_43
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    aget-object v6, p0, v3

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    aget-object v6, p0, v4

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    aget-object v6, p0, v2

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const/4 v6, 0x3

    aget-object v7, p0, v6

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    # invokes: Lpenfix/core/FactoryCommonLifecycle;->digest(Ljava/lang/String;)Ljava/lang/String;
    invoke-static {v0}, Lpenfix/core/FactoryCommonLifecycle;->access$000(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const/4 v5, 0x4

    aget-object v5, p0, v5

    invoke-virtual {v0, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_83

    return-object v1

    .line 29
    :cond_83
    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Pending;

    aget-object v5, p0, v2

    invoke-static {v5}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v5

    int-to-byte v5, v5

    new-array v2, v2, [B

    aput-byte v5, v2, v3

    aput-byte v3, v2, v4

    aget-object p0, p0, v6

    invoke-static {p0}, Lpenfix/core/FactoryCommonLifecycle$Screen;->valueOf(Ljava/lang/String;)Lpenfix/core/FactoryCommonLifecycle$Screen;

    move-result-object p0

    invoke-direct {v0, v2, p0}, Lpenfix/core/FactoryCommonLifecycle$Pending;-><init>([BLpenfix/core/FactoryCommonLifecycle$Screen;)V
    :try_end_9b
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_9b} :catch_9d

    return-object v0

    .line 27
    :cond_9c
    :goto_9c
    return-object v1

    .line 30
    :catch_9d
    move-exception p0

    return-object v1

    .line 26
    :cond_9f
    :goto_9f
    return-object v1
.end method


# virtual methods
.method public encode()Ljava/lang/String;
    .registers 4

    .line 24
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "PEN_COMMON_RESTORE_V1\nDC:EB:4D:06:AC:79\n"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lpenfix/core/FactoryCommonLifecycle$Pending;->cccd:[B

    const/4 v2, 0x0

    aget-byte v1, v1, v2

    and-int/lit16 v1, v1, 0xff

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "\n"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lpenfix/core/FactoryCommonLifecycle$Pending;->screen:Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    # invokes: Lpenfix/core/FactoryCommonLifecycle;->digest(Ljava/lang/String;)Ljava/lang/String;
    invoke-static {v0}, Lpenfix/core/FactoryCommonLifecycle;->access$000(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
