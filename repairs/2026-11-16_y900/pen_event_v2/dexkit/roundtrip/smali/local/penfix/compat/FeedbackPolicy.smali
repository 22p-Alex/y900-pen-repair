.class public final Llocal/penfix/compat/FeedbackPolicy;
.super Ljava/lang/Object;
.source "FeedbackPolicy.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Llocal/penfix/compat/FeedbackPolicy$Owners;,
        Llocal/penfix/compat/FeedbackPolicy$Lease;
    }
.end annotation


# static fields
.field private static final WAVES:[I


# direct methods
.method static constructor <clinit>()V
    .registers 1

    .line 8
    const/16 v0, 0x9

    new-array v0, v0, [I

    fill-array-data v0, :array_a

    sput-object v0, Llocal/penfix/compat/FeedbackPolicy;->WAVES:[I

    return-void

    :array_a
    .array-data 4
        0x24
        0x21
        0x22
        0x23
        0x21
        0x21
        0x20
        0x22
        0x20
    .end array-data
.end method

.method public constructor <init>()V
    .registers 1

    .line 7
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static frame(IZIZ)[B
    .registers 7

    .line 14
    const/4 v0, 0x1

    if-lt p2, v0, :cond_21

    const/4 v1, 0x5

    if-gt p2, v1, :cond_21

    .line 15
    const/4 v1, 0x3

    if-eqz p3, :cond_a

    move p0, v1

    :cond_a
    invoke-static {p0, p1}, Llocal/penfix/compat/FeedbackPolicy;->wave(IZ)I

    move-result p0

    int-to-byte p0, p0

    int-to-byte p1, p2

    xor-int/lit8 p2, p3, 0x1

    int-to-byte p2, p2

    const/4 p3, 0x4

    new-array p3, p3, [B

    const/4 v2, 0x0

    aput-byte p0, p3, v2

    aput-byte p1, p3, v0

    const/4 p0, 0x2

    aput-byte v0, p3, p0

    aput-byte p2, p3, v1

    return-object p3

    .line 14
    :cond_21
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string p1, "Unverified level"

    invoke-direct {p0, p1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method public static notesFrame(IZIZ)[B
    .registers 7

    .line 22
    invoke-static {p0, p3}, Llocal/penfix/compat/FeedbackPolicy;->notesStartAllowed(IZ)Z

    move-result v0

    if-eqz v0, :cond_37

    .line 23
    const/4 v0, 0x1

    if-lt p2, v0, :cond_2f

    const/4 v1, 0x5

    if-gt p2, v1, :cond_2f

    .line 24
    const/4 v1, 0x6

    const/4 v2, 0x0

    if-ne p0, v1, :cond_2a

    if-eqz p1, :cond_15

    const/16 p0, 0x20

    goto :goto_17

    :cond_15
    const/16 p0, 0x25

    :goto_17
    int-to-byte p0, p0

    int-to-byte p1, p2

    xor-int/lit8 p2, p3, 0x1

    int-to-byte p2, p2

    const/4 p3, 0x4

    new-array p3, p3, [B

    aput-byte p0, p3, v2

    aput-byte p1, p3, v0

    const/4 p0, 0x2

    aput-byte v0, p3, p0

    const/4 p0, 0x3

    aput-byte p2, p3, p0

    return-object p3

    .line 25
    :cond_2a
    invoke-static {p0, p1, p2, v2}, Llocal/penfix/compat/FeedbackPolicy;->frame(IZIZ)[B

    move-result-object p0

    return-object p0

    .line 23
    :cond_2f
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string p1, "Unverified level"

    invoke-direct {p0, p1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 22
    :cond_37
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string p1, "Unverified Notes tool"

    invoke-direct {p0, p1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method public static notesStartAllowed(IZ)Z
    .registers 5

    .line 19
    const/4 v0, 0x6

    const/4 v1, 0x1

    if-eqz p0, :cond_b

    if-eq p0, v1, :cond_b

    const/4 v2, 0x2

    if-eq p0, v2, :cond_b

    if-ne p0, v0, :cond_10

    :cond_b
    if-eqz p1, :cond_11

    if-ne p0, v0, :cond_10

    goto :goto_11

    :cond_10
    const/4 v1, 0x0

    :cond_11
    :goto_11
    return v1
.end method

.method public static wave(IZ)I
    .registers 3

    .line 10
    if-ltz p0, :cond_12

    sget-object v0, Llocal/penfix/compat/FeedbackPolicy;->WAVES:[I

    array-length v0, v0

    if-ge p0, v0, :cond_12

    .line 11
    sget-object v0, Llocal/penfix/compat/FeedbackPolicy;->WAVES:[I

    aget p0, v0, p0

    if-eqz p1, :cond_f

    const/4 p1, 0x0

    goto :goto_10

    :cond_f
    const/4 p1, 0x5

    :goto_10
    add-int/2addr p0, p1

    return p0

    .line 10
    :cond_12
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string p1, "Unverified tool kind"

    invoke-direct {p0, p1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
.end method
