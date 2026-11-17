.class public final Lpenfix/core/DockEventFilter;
.super Ljava/lang/Object;
.source "DockEventFilter.java"


# static fields
.field public static final CHARGER:Ljava/lang/String; = "/devices/platform/soc/8c0000.qcom,qupv3_2_geni_se/88c000.i2c/i2c-11/11-0041"

.field public static final HALL:Ljava/lang/String; = "/devices/virtual/hall/och1909"


# instance fields
.field private attached:I

.field private sequence:J


# direct methods
.method public constructor <init>()V
    .registers 3

    .line 8
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 11
    const/4 v0, -0x1

    iput v0, p0, Lpenfix/core/DockEventFilter;->attached:I

    .line 12
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/DockEventFilter;->sequence:J

    return-void
.end method


# virtual methods
.method public accept([BI)Z
    .registers 12

    .line 14
    const/4 v0, 0x0

    if-lez p2, :cond_15b

    const/16 v1, 0x2000

    if-ge p2, v1, :cond_15b

    array-length v1, p1

    if-gt p2, v1, :cond_15b

    add-int/lit8 v1, p2, -0x1

    aget-byte v1, p1, v1

    if-eqz v1, :cond_12

    goto/16 :goto_15b

    .line 15
    :cond_12
    new-instance v1, Ljava/lang/String;

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v1, p1, v0, p2, v2}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    const-string p1, "\u0000"

    invoke-virtual {v1, p1}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p1

    .line 16
    new-instance p2, Ljava/util/HashMap;

    invoke-direct {p2}, Ljava/util/HashMap;-><init>()V

    .line 17
    array-length v1, p1

    move v2, v0

    :goto_26
    if-ge v2, v1, :cond_46

    aget-object v3, p1, v2

    .line 18
    const/16 v4, 0x3d

    invoke-virtual {v3, v4}, Ljava/lang/String;->indexOf(I)I

    move-result v4

    .line 19
    if-lez v4, :cond_43

    invoke-virtual {v3, v0, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v5

    add-int/lit8 v4, v4, 0x1

    invoke-virtual {v3, v4}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v3

    invoke-interface {p2, v5, v3}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    if-eqz v3, :cond_43

    return v0

    .line 17
    :cond_43
    add-int/lit8 v2, v2, 0x1

    goto :goto_26

    .line 21
    :cond_46
    const-string v1, "DEVPATH"

    invoke-interface {p2, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    .line 22
    const-string v2, "ACTION"

    invoke-interface {p2, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    const-string v3, "change"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_15a

    const-string v2, "UEVENT_TO"

    invoke-interface {p2, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    const-string v3, "PEN_FRAMEWORK"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_15a

    array-length v2, p1

    if-eqz v2, :cond_15a

    aget-object p1, p1, v0

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "change@"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 23
    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_8a

    goto/16 :goto_15a

    .line 24
    :cond_8a
    const-string p1, "/devices/virtual/hall/och1909"

    invoke-virtual {p1, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    const-string v2, "TYPE"

    const-string v3, "SUBSYSTEM"

    const/4 v4, 0x1

    if-eqz p1, :cond_b1

    const-string p1, "hall"

    invoke-interface {p2, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    invoke-virtual {p1, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_b1

    const-string p1, "HALL"

    invoke-interface {p2, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    invoke-virtual {p1, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_b1

    move p1, v4

    goto :goto_b2

    :cond_b1
    move p1, v0

    .line 25
    :goto_b2
    const-string v5, "/devices/platform/soc/8c0000.qcom,qupv3_2_geni_se/88c000.i2c/i2c-11/11-0041"

    invoke-virtual {v5, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const-string v5, "ATTACHED"

    const-string v6, "0"

    if-eqz v1, :cond_114

    const-string v1, "i2c"

    invoke-interface {p2, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v1, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_114

    .line 26
    invoke-interface {p2, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    const-string v2, "QI"

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_114

    const-string v1, "DC:EB:4D:06:AC:79"

    const-string v2, "MAC"

    invoke-interface {p2, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    invoke-virtual {v1, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_112

    .line 28
    invoke-interface {p2, v5}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {v6, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_114

    const-string v1, "00:00:00:00:00:00"

    invoke-interface {p2, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_114

    .line 29
    const-string v1, "LEVEL"

    invoke-interface {p2, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {v6, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_114

    const-string v1, "PEN_TYPE"

    invoke-interface {p2, v1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {v6, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_114

    :cond_112
    move v1, v4

    goto :goto_115

    :cond_114
    move v1, v0

    .line 30
    :goto_115
    if-nez p1, :cond_11a

    if-nez v1, :cond_11a

    return v0

    .line 32
    :cond_11a
    :try_start_11a
    const-string v2, "SEQNUM"

    invoke-interface {p2, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    invoke-static {v2}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v2
    :try_end_126
    .catch Ljava/lang/Exception; {:try_start_11a .. :try_end_126} :catch_158

    .line 33
    iget-wide v7, p0, Lpenfix/core/DockEventFilter;->sequence:J

    cmp-long v7, v2, v7

    if-gtz v7, :cond_12d

    return v0

    .line 34
    :cond_12d
    nop

    .line 35
    if-eqz v1, :cond_14a

    invoke-interface {p2, v5}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/String;

    .line 36
    invoke-virtual {v6, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_145

    const-string v1, "1"

    invoke-virtual {v1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_145

    return v0

    .line 37
    :cond_145
    invoke-static {p2}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p2

    goto :goto_14b

    .line 35
    :cond_14a
    const/4 p2, -0x1

    .line 39
    :goto_14b
    iput-wide v2, p0, Lpenfix/core/DockEventFilter;->sequence:J

    .line 40
    if-eqz p1, :cond_150

    return v4

    .line 41
    :cond_150
    iget p1, p0, Lpenfix/core/DockEventFilter;->attached:I

    if-ne p2, p1, :cond_155

    return v0

    .line 42
    :cond_155
    iput p2, p0, Lpenfix/core/DockEventFilter;->attached:I

    return v4

    .line 32
    :catch_158
    move-exception p1

    return v0

    .line 23
    :cond_15a
    :goto_15a
    return v0

    .line 14
    :cond_15b
    :goto_15b
    return v0
.end method
