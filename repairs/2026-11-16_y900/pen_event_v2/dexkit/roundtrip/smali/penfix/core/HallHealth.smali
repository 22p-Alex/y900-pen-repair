.class public final Lpenfix/core/HallHealth;
.super Ljava/lang/Object;
.source "HallHealth.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/HallHealth$Action;
    }
.end annotation


# instance fields
.field private bad:I

.field private good:I


# direct methods
.method public constructor <init>()V
    .registers 1

    .line 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public sample(ZZ)Lpenfix/core/HallHealth$Action;
    .registers 5

    .line 8
    const/4 v0, 0x0

    const/4 v1, 0x2

    if-eqz p1, :cond_11

    iget p1, p0, Lpenfix/core/HallHealth;->good:I

    add-int/lit8 p1, p1, 0x1

    invoke-static {v1, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    iput p1, p0, Lpenfix/core/HallHealth;->good:I

    iput v0, p0, Lpenfix/core/HallHealth;->bad:I

    goto :goto_1d

    .line 9
    :cond_11
    iget p1, p0, Lpenfix/core/HallHealth;->bad:I

    add-int/lit8 p1, p1, 0x1

    invoke-static {v1, p1}, Ljava/lang/Math;->min(II)I

    move-result p1

    iput p1, p0, Lpenfix/core/HallHealth;->bad:I

    iput v0, p0, Lpenfix/core/HallHealth;->good:I

    .line 10
    :goto_1d
    if-eqz p2, :cond_26

    iget p1, p0, Lpenfix/core/HallHealth;->bad:I

    if-ne p1, v1, :cond_26

    sget-object p1, Lpenfix/core/HallHealth$Action;->RESTORE:Lpenfix/core/HallHealth$Action;

    return-object p1

    .line 11
    :cond_26
    if-nez p2, :cond_2f

    iget p1, p0, Lpenfix/core/HallHealth;->good:I

    if-ne p1, v1, :cond_2f

    sget-object p1, Lpenfix/core/HallHealth$Action;->RETIRE:Lpenfix/core/HallHealth$Action;

    return-object p1

    .line 12
    :cond_2f
    sget-object p1, Lpenfix/core/HallHealth$Action;->NONE:Lpenfix/core/HallHealth$Action;

    return-object p1
.end method
