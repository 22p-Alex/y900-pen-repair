.class public final Lpenfix/core/DockReading;
.super Ljava/lang/Object;
.source "DockReading.java"


# instance fields
.field public final dock:Lpenfix/core/Controller$Dock;

.field public final hall2:I

.field public final hall3:I


# direct methods
.method private constructor <init>(II)V
    .registers 4

    .line 10
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 11
    iput p1, p0, Lpenfix/core/DockReading;->hall2:I

    .line 12
    iput p2, p0, Lpenfix/core/DockReading;->hall3:I

    .line 13
    if-eqz p1, :cond_17

    if-nez p2, :cond_c

    goto :goto_17

    .line 14
    :cond_c
    const/4 v0, 0x1

    if-ne p1, v0, :cond_14

    if-ne p2, v0, :cond_14

    sget-object p1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    goto :goto_19

    :cond_14
    sget-object p1, Lpenfix/core/Controller$Dock;->UNKNOWN:Lpenfix/core/Controller$Dock;

    goto :goto_19

    .line 13
    :cond_17
    :goto_17
    sget-object p1, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    .line 14
    :goto_19
    iput-object p1, p0, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    .line 15
    return-void
.end method

.method public static parse(Ljava/lang/String;Ljava/lang/String;)Lpenfix/core/DockReading;
    .registers 4

    .line 18
    new-instance v0, Lpenfix/core/DockReading;

    const-string v1, "hall2 value = "

    invoke-static {p0, v1}, Lpenfix/core/DockReading;->value(Ljava/lang/String;Ljava/lang/String;)I

    move-result p0

    const-string v1, "hall13 value = "

    invoke-static {p1, v1}, Lpenfix/core/DockReading;->value(Ljava/lang/String;Ljava/lang/String;)I

    move-result p1

    invoke-direct {v0, p0, p1}, Lpenfix/core/DockReading;-><init>(II)V

    return-object v0
.end method

.method private static value(Ljava/lang/String;Ljava/lang/String;)I
    .registers 5

    .line 22
    const/4 v0, -0x1

    if-nez p0, :cond_4

    return v0

    .line 23
    :cond_4
    invoke-virtual {p0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0

    .line 24
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "0"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_23

    const/4 v0, 0x0

    goto :goto_3d

    :cond_23
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, "1"

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_3d

    const/4 v0, 0x1

    :cond_3d
    :goto_3d
    return v0
.end method
