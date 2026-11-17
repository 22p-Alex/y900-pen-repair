.class public final Lpenfix/core/FactoryScreenObservation;
.super Ljava/lang/Object;
.source "FactoryScreenObservation.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/FactoryScreenObservation$State;,
        Lpenfix/core/FactoryScreenObservation$Plan;
    }
.end annotation


# static fields
.field public static final COMMON:Ljava/lang/String; = "0000fe41-cc7a-482a-984a-7f2ed5b3e512"

.field public static final MAX_ARM_MS:J = 0xdbba0L

.field public static final OP_TIMEOUT_MS:J = 0x1f4L

.field public static final QUIET_MS:J = 0x28aL


# instance fields
.field private lastNotification:Lpenfix/core/FactoryScreenObservation$State;

.field private notifications:I

.field private session:J


# direct methods
.method public constructor <init>()V
    .registers 3

    .line 4
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 30
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/FactoryScreenObservation;->session:J

    .line 31
    sget-object v0, Lpenfix/core/FactoryScreenObservation$State;->UNKNOWN:Lpenfix/core/FactoryScreenObservation$State;

    iput-object v0, p0, Lpenfix/core/FactoryScreenObservation;->lastNotification:Lpenfix/core/FactoryScreenObservation$State;

    return-void
.end method

.method public static canBorrow(JJZZZZZZZZ)Z
    .registers 14

    .line 27
    const-wide/16 v0, 0x0

    cmp-long v0, p0, v0

    if-ltz v0, :cond_23

    cmp-long v0, p2, p0

    if-lez v0, :cond_23

    sub-long/2addr p2, p0

    const-wide/16 p0, 0x3e8

    cmp-long p0, p2, p0

    if-ltz p0, :cond_23

    if-eqz p4, :cond_23

    if-eqz p5, :cond_23

    if-eqz p6, :cond_23

    if-eqz p7, :cond_23

    if-nez p8, :cond_23

    if-nez p9, :cond_23

    if-nez p10, :cond_23

    if-nez p11, :cond_23

    const/4 p0, 0x1

    goto :goto_24

    :cond_23
    const/4 p0, 0x0

    :goto_24
    return p0
.end method

.method public static decode(Ljava/lang/String;[B)Lpenfix/core/FactoryScreenObservation$State;
    .registers 4

    .line 20
    if-eqz p0, :cond_32

    const-string v0, "0000fe41-cc7a-482a-984a-7f2ed5b3e512"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_32

    if-eqz p1, :cond_32

    array-length p0, p1

    if-nez p0, :cond_10

    goto :goto_32

    .line 22
    :cond_10
    const/4 p0, 0x0

    aget-byte p0, p1, p0

    and-int/lit16 p0, p0, 0xff

    array-length v0, p1

    const/4 v1, 0x2

    if-lt v0, v1, :cond_21

    const/4 v0, 0x1

    aget-byte p1, p1, v0

    and-int/lit16 p1, p1, 0xff

    shl-int/lit8 p1, p1, 0x8

    or-int/2addr p0, p1

    .line 23
    :cond_21
    const/16 p1, 0x82

    if-ne p0, p1, :cond_28

    sget-object p0, Lpenfix/core/FactoryScreenObservation$State;->ON:Lpenfix/core/FactoryScreenObservation$State;

    goto :goto_31

    :cond_28
    const/16 p1, 0x81

    if-ne p0, p1, :cond_2f

    sget-object p0, Lpenfix/core/FactoryScreenObservation$State;->OFF:Lpenfix/core/FactoryScreenObservation$State;

    goto :goto_31

    :cond_2f
    sget-object p0, Lpenfix/core/FactoryScreenObservation$State;->UNKNOWN:Lpenfix/core/FactoryScreenObservation$State;

    :goto_31
    return-object p0

    .line 20
    :cond_32
    :goto_32
    sget-object p0, Lpenfix/core/FactoryScreenObservation$State;->UNKNOWN:Lpenfix/core/FactoryScreenObservation$State;

    return-object p0
.end method

.method public static plan(Ljava/lang/String;Ljava/lang/String;J)Lpenfix/core/FactoryScreenObservation$Plan;
    .registers 7

    .line 13
    const/4 v0, 0x0

    if-eqz p0, :cond_6d

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0xb4

    if-gt v1, v2, :cond_6d

    if-eqz p1, :cond_6d

    const-string v1, "[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}"

    invoke-virtual {p1, v1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_6d

    const-wide/16 v1, 0x0

    cmp-long v1, p2, v1

    if-gez v1, :cond_1c

    goto :goto_6d

    .line 14
    :cond_1c
    const-string v1, "\n"

    const/4 v2, -0x1

    invoke-virtual {p0, v1, v2}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object p0

    .line 15
    array-length v1, p0

    const/4 v2, 0x4

    if-ne v1, v2, :cond_6c

    const/4 v1, 0x0

    aget-object v1, p0, v1

    const-string v2, "PEN_SCREEN_OBSERVE_V1"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_6c

    const/4 v1, 0x1

    aget-object v1, p0, v1

    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_6c

    const/4 p1, 0x3

    aget-object p1, p0, p1

    invoke-virtual {p1}, Ljava/lang/String;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_6c

    const/4 p1, 0x2

    aget-object v1, p0, p1

    const-string v2, "[0-9]+"

    invoke-virtual {v1, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_50

    goto :goto_6c

    .line 16
    :cond_50
    :try_start_50
    aget-object p0, p0, p1

    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide p0

    cmp-long v1, p0, p2

    if-lez v1, :cond_69

    sub-long p2, p0, p2

    const-wide/32 v1, 0xdbba0

    cmp-long p2, p2, v1

    if-gtz p2, :cond_69

    new-instance p2, Lpenfix/core/FactoryScreenObservation$Plan;

    invoke-direct {p2, p0, p1, v0}, Lpenfix/core/FactoryScreenObservation$Plan;-><init>(JLpenfix/core/FactoryScreenObservation$1;)V
    :try_end_68
    .catch Ljava/lang/NumberFormatException; {:try_start_50 .. :try_end_68} :catch_6a

    move-object v0, p2

    :cond_69
    return-object v0

    .line 17
    :catch_6a
    move-exception p0

    return-object v0

    .line 15
    :cond_6c
    :goto_6c
    return-object v0

    .line 13
    :cond_6d
    :goto_6d
    return-object v0
.end method


# virtual methods
.method public closed()V
    .registers 3

    .line 39
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/FactoryScreenObservation;->session:J

    const/4 v0, 0x0

    iput v0, p0, Lpenfix/core/FactoryScreenObservation;->notifications:I

    sget-object v0, Lpenfix/core/FactoryScreenObservation$State;->UNKNOWN:Lpenfix/core/FactoryScreenObservation$State;

    iput-object v0, p0, Lpenfix/core/FactoryScreenObservation;->lastNotification:Lpenfix/core/FactoryScreenObservation$State;

    return-void
.end method

.method public notification(JLjava/lang/String;[B)Z
    .registers 9

    .line 34
    iget-wide v0, p0, Lpenfix/core/FactoryScreenObservation;->session:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-ltz v0, :cond_26

    iget-wide v0, p0, Lpenfix/core/FactoryScreenObservation;->session:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_26

    if-eqz p3, :cond_26

    const-string p1, "0000fe41-cc7a-482a-984a-7f2ed5b3e512"

    invoke-virtual {p1, p3}, Ljava/lang/String;->equalsIgnoreCase(Ljava/lang/String;)Z

    move-result p1

    if-nez p1, :cond_19

    goto :goto_26

    .line 35
    :cond_19
    iget p1, p0, Lpenfix/core/FactoryScreenObservation;->notifications:I

    const/4 p2, 0x1

    add-int/2addr p1, p2

    iput p1, p0, Lpenfix/core/FactoryScreenObservation;->notifications:I

    invoke-static {p3, p4}, Lpenfix/core/FactoryScreenObservation;->decode(Ljava/lang/String;[B)Lpenfix/core/FactoryScreenObservation$State;

    move-result-object p1

    iput-object p1, p0, Lpenfix/core/FactoryScreenObservation;->lastNotification:Lpenfix/core/FactoryScreenObservation$State;

    return p2

    .line 34
    :cond_26
    :goto_26
    const/4 p1, 0x0

    return p1
.end method

.method public notifications()I
    .registers 2

    .line 38
    iget v0, p0, Lpenfix/core/FactoryScreenObservation;->notifications:I

    return v0
.end method

.method public opened(J)V
    .registers 3

    .line 32
    iput-wide p1, p0, Lpenfix/core/FactoryScreenObservation;->session:J

    const/4 p1, 0x0

    iput p1, p0, Lpenfix/core/FactoryScreenObservation;->notifications:I

    sget-object p1, Lpenfix/core/FactoryScreenObservation$State;->UNKNOWN:Lpenfix/core/FactoryScreenObservation$State;

    iput-object p1, p0, Lpenfix/core/FactoryScreenObservation;->lastNotification:Lpenfix/core/FactoryScreenObservation$State;

    return-void
.end method

.method public state()Lpenfix/core/FactoryScreenObservation$State;
    .registers 2

    .line 37
    iget-object v0, p0, Lpenfix/core/FactoryScreenObservation;->lastNotification:Lpenfix/core/FactoryScreenObservation$State;

    return-object v0
.end method
