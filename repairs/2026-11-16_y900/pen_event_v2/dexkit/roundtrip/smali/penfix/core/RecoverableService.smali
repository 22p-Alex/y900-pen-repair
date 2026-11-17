.class public final Lpenfix/core/RecoverableService;
.super Ljava/lang/Object;
.source "RecoverableService.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/RecoverableService$Source;,
        Lpenfix/core/RecoverableService$RemoteFailure;,
        Lpenfix/core/RecoverableService$Unavailable;,
        Lpenfix/core/RecoverableService$Call;
    }
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "<T:",
        "Ljava/lang/Object;",
        ">",
        "Ljava/lang/Object;"
    }
.end annotation


# instance fields
.field private final failures:Lpenfix/core/RecoverableService$RemoteFailure;

.field private final source:Lpenfix/core/RecoverableService$Source;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Lpenfix/core/RecoverableService$Source<",
            "TT;>;"
        }
    .end annotation
.end field


# direct methods
.method public constructor <init>(Lpenfix/core/RecoverableService$Source;Lpenfix/core/RecoverableService$RemoteFailure;)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lpenfix/core/RecoverableService$Source<",
            "TT;>;",
            "Lpenfix/core/RecoverableService$RemoteFailure;",
            ")V"
        }
    .end annotation

    .line 13
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 14
    iput-object p1, p0, Lpenfix/core/RecoverableService;->source:Lpenfix/core/RecoverableService$Source;

    iput-object p2, p0, Lpenfix/core/RecoverableService;->failures:Lpenfix/core/RecoverableService$RemoteFailure;

    .line 15
    return-void
.end method


# virtual methods
.method public available()Z
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 17
    iget-object v0, p0, Lpenfix/core/RecoverableService;->source:Lpenfix/core/RecoverableService$Source;

    invoke-interface {v0}, Lpenfix/core/RecoverableService$Source;->current()Ljava/lang/Object;

    move-result-object v0

    if-eqz v0, :cond_12

    iget-object v1, p0, Lpenfix/core/RecoverableService;->source:Lpenfix/core/RecoverableService$Source;

    invoke-interface {v1, v0}, Lpenfix/core/RecoverableService$Source;->alive(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_12

    const/4 v0, 0x1

    goto :goto_13

    :cond_12
    const/4 v0, 0x0

    :goto_13
    return v0
.end method

.method public invoke(ZLpenfix/core/RecoverableService$Call;)I
    .registers 6
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(Z",
            "Lpenfix/core/RecoverableService$Call<",
            "TT;>;)I"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 20
    iget-object v0, p0, Lpenfix/core/RecoverableService;->source:Lpenfix/core/RecoverableService$Source;

    invoke-interface {v0}, Lpenfix/core/RecoverableService$Source;->current()Ljava/lang/Object;

    move-result-object v0

    .line 21
    if-eqz v0, :cond_52

    iget-object v1, p0, Lpenfix/core/RecoverableService;->source:Lpenfix/core/RecoverableService$Source;

    invoke-interface {v1, v0}, Lpenfix/core/RecoverableService$Source;->alive(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_52

    .line 22
    :try_start_10
    invoke-interface {p2, v0}, Lpenfix/core/RecoverableService$Call;->run(Ljava/lang/Object;)I

    move-result p1
    :try_end_14
    .catch Ljava/lang/Exception; {:try_start_10 .. :try_end_14} :catch_15

    return p1

    .line 23
    :catch_15
    move-exception v1

    .line 24
    iget-object v2, p0, Lpenfix/core/RecoverableService;->failures:Lpenfix/core/RecoverableService$RemoteFailure;

    invoke-interface {v2, v1}, Lpenfix/core/RecoverableService$RemoteFailure;->matches(Ljava/lang/Throwable;)Z

    move-result v2

    if-eqz v2, :cond_51

    .line 25
    if-eqz p1, :cond_49

    .line 26
    iget-object p1, p0, Lpenfix/core/RecoverableService;->source:Lpenfix/core/RecoverableService$Source;

    invoke-interface {p1}, Lpenfix/core/RecoverableService$Source;->current()Ljava/lang/Object;

    move-result-object p1

    .line 28
    if-eqz p1, :cond_49

    if-eq p1, v0, :cond_49

    iget-object v0, p0, Lpenfix/core/RecoverableService;->source:Lpenfix/core/RecoverableService$Source;

    invoke-interface {v0, p1}, Lpenfix/core/RecoverableService$Source;->alive(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_49

    .line 29
    :try_start_32
    invoke-interface {p2, p1}, Lpenfix/core/RecoverableService$Call;->run(Ljava/lang/Object;)I

    move-result p1
    :try_end_36
    .catch Ljava/lang/Exception; {:try_start_32 .. :try_end_36} :catch_37

    return p1

    .line 30
    :catch_37
    move-exception p1

    .line 31
    iget-object p2, p0, Lpenfix/core/RecoverableService;->failures:Lpenfix/core/RecoverableService$RemoteFailure;

    invoke-interface {p2, p1}, Lpenfix/core/RecoverableService$RemoteFailure;->matches(Ljava/lang/Throwable;)Z

    move-result p2

    if-nez p2, :cond_41

    throw p1

    .line 32
    :cond_41
    new-instance p2, Lpenfix/core/RecoverableService$Unavailable;

    const-string v0, "Replacement Bluetooth service failed"

    invoke-direct {p2, v0, p1}, Lpenfix/core/RecoverableService$Unavailable;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p2

    .line 36
    :cond_49
    new-instance p1, Lpenfix/core/RecoverableService$Unavailable;

    const-string p2, "Bluetooth service failed; mutation not replayed"

    invoke-direct {p1, p2, v1}, Lpenfix/core/RecoverableService$Unavailable;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p1

    .line 24
    :cond_51
    throw v1

    .line 21
    :cond_52
    new-instance p1, Lpenfix/core/RecoverableService$Unavailable;

    const-string p2, "Bluetooth service absent"

    const/4 v0, 0x0

    invoke-direct {p1, p2, v0}, Lpenfix/core/RecoverableService$Unavailable;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw p1
.end method
