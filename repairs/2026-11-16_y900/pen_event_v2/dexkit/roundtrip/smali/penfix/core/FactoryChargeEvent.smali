.class public final Lpenfix/core/FactoryChargeEvent;
.super Ljava/lang/Object;
.source "FactoryChargeEvent.java"


# static fields
.field public static final EMPTY:Ljava/lang/String; = "00:00:00:00:00:00"

.field public static final PEN:Ljava/lang/String; = "DC:EB:4D:06:AC:79"


# instance fields
.field public final attached:I

.field public final charge:I

.field public final charging:Ljava/lang/String;

.field public final level:I

.field public final mac:Ljava/lang/String;

.field public final receivedAt:J

.field public final sequence:J

.field public final type:I


# direct methods
.method private constructor <init>(JIIIILjava/lang/String;Ljava/lang/String;)V
    .registers 20

    .line 11
    const-wide/16 v9, -0x1

    move-object v0, p0

    move-wide v1, p1

    move v3, p3

    move v4, p4

    move/from16 v5, p5

    move/from16 v6, p6

    move-object/from16 v7, p7

    move-object/from16 v8, p8

    invoke-direct/range {v0 .. v10}, Lpenfix/core/FactoryChargeEvent;-><init>(JIIIILjava/lang/String;Ljava/lang/String;J)V

    .line 12
    return-void
.end method

.method private constructor <init>(JIIIILjava/lang/String;Ljava/lang/String;J)V
    .registers 11

    .line 13
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 14
    iput-wide p1, p0, Lpenfix/core/FactoryChargeEvent;->sequence:J

    iput p3, p0, Lpenfix/core/FactoryChargeEvent;->attached:I

    iput p4, p0, Lpenfix/core/FactoryChargeEvent;->level:I

    iput p5, p0, Lpenfix/core/FactoryChargeEvent;->type:I

    iput p6, p0, Lpenfix/core/FactoryChargeEvent;->charge:I

    iput-object p7, p0, Lpenfix/core/FactoryChargeEvent;->mac:Ljava/lang/String;

    iput-object p8, p0, Lpenfix/core/FactoryChargeEvent;->charging:Ljava/lang/String;

    iput-wide p9, p0, Lpenfix/core/FactoryChargeEvent;->receivedAt:J

    .line 15
    return-void
.end method

.method public static chargerFrame([BI)Z
    .registers 5

    .line 47
    const/4 v0, 0x0

    if-eqz p0, :cond_21

    if-lez p1, :cond_21

    array-length v1, p0

    if-le p1, v1, :cond_9

    goto :goto_21

    .line 48
    :cond_9
    move v1, v0

    :goto_a
    if-ge v1, p1, :cond_13

    aget-byte v2, p0, v1

    if-eqz v2, :cond_13

    add-int/lit8 v1, v1, 0x1

    goto :goto_a

    .line 49
    :cond_13
    new-instance p1, Ljava/lang/String;

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {p1, p0, v0, v1, v2}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    const-string p0, "change@/devices/platform/soc/8c0000.qcom,qupv3_2_geni_se/88c000.i2c/i2c-11/11-0041"

    invoke-virtual {p0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    return p0

    .line 47
    :cond_21
    :goto_21
    return v0
.end method

.method public static code(Ljava/lang/String;)I
    .registers 2

    .line 19
    const-string v0, "Charging"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_a

    const/4 p0, 0x1

    return p0

    :cond_a
    const-string v0, "Notcharging"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_14

    const/4 p0, 0x2

    return p0

    :cond_14
    const-string v0, "Full"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1e

    const/4 p0, 0x3

    return p0

    .line 20
    :cond_1e
    const-string v0, "Hot_Notcharging"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_28

    const/4 p0, 0x4

    return p0

    :cond_28
    const-string v0, "Cold_Notcharging"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_32

    const/4 p0, 0x5

    return p0

    :cond_32
    const-string v0, "BatteryOverLow"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_3c

    const/4 p0, 0x6

    return p0

    :cond_3c
    const/4 p0, 0x0

    return p0
.end method

.method public static parse([BI)Lpenfix/core/FactoryChargeEvent;
    .registers 15

    .line 23
    const-string v0, "[0-9]+"

    const/4 v1, 0x0

    if-eqz p0, :cond_17e

    if-lez p1, :cond_17e

    const/16 v2, 0x2000

    if-ge p1, v2, :cond_17e

    array-length v2, p0

    if-gt p1, v2, :cond_17e

    add-int/lit8 v2, p1, -0x1

    aget-byte v2, p0, v2

    if-eqz v2, :cond_16

    goto/16 :goto_17e

    .line 24
    :cond_16
    new-instance v2, Ljava/lang/String;

    sget-object v3, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    const/4 v4, 0x0

    invoke-direct {v2, p0, v4, p1, v3}, Ljava/lang/String;-><init>([BIILjava/nio/charset/Charset;)V

    const-string p0, "\u0000"

    invoke-virtual {v2, p0}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p0

    .line 25
    new-instance p1, Ljava/util/HashMap;

    invoke-direct {p1}, Ljava/util/HashMap;-><init>()V

    .line 26
    array-length v2, p0

    move v3, v4

    :goto_2b
    if-ge v3, v2, :cond_4b

    aget-object v5, p0, v3

    const/16 v6, 0x3d

    invoke-virtual {v5, v6}, Ljava/lang/String;->indexOf(I)I

    move-result v6

    if-lez v6, :cond_48

    invoke-virtual {v5, v4, v6}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v7

    add-int/lit8 v6, v6, 0x1

    invoke-virtual {v5, v6}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v5

    invoke-interface {p1, v7, v5}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    if-eqz v5, :cond_48

    return-object v1

    :cond_48
    add-int/lit8 v3, v3, 0x1

    goto :goto_2b

    .line 27
    :cond_4b
    const-string v2, "DEVPATH"

    invoke-interface {p1, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    .line 28
    array-length v3, p0

    if-eqz v3, :cond_17d

    aget-object p0, p0, v4

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "change@"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {p0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_17d

    const-string p0, "/devices/platform/soc/8c0000.qcom,qupv3_2_geni_se/88c000.i2c/i2c-11/11-0041"

    invoke-virtual {p0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_17d

    .line 29
    const-string p0, "ACTION"

    invoke-interface {p1, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    const-string v2, "change"

    invoke-virtual {v2, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_17d

    const-string p0, "SUBSYSTEM"

    invoke-interface {p1, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    const-string v2, "i2c"

    invoke-virtual {v2, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_17d

    const-string p0, "UEVENT_TO"

    invoke-interface {p1, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    const-string v2, "PEN_FRAMEWORK"

    invoke-virtual {v2, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_17d

    .line 30
    const-string p0, "TYPE"

    invoke-interface {p1, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    const-string v2, "QI"

    invoke-virtual {v2, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_17d

    const-string p0, "POS"

    invoke-interface {p1, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    const-string v2, "TOP"

    invoke-virtual {v2, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-nez p0, :cond_c1

    goto/16 :goto_17d

    .line 32
    :cond_c1
    :try_start_c1
    const-string p0, "SEQNUM"

    invoke-interface {p1, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/String;

    const-string v2, "LEVEL"

    invoke-interface {p1, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    const-string v3, "PEN_TYPE"

    invoke-interface {p1, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    .line 33
    if-eqz p0, :cond_17a

    if-eqz v2, :cond_17a

    if-eqz v3, :cond_17a

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_17a

    invoke-virtual {v2, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_17a

    invoke-virtual {v3, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_f3

    goto/16 :goto_17a

    .line 34
    :cond_f3
    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v5

    const-wide/16 v7, 0x0

    cmp-long p0, v5, v7

    if-gtz p0, :cond_fe

    return-object v1

    .line 35
    :cond_fe
    const-string p0, "ATTACHED"

    invoke-interface {p1, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Ljava/lang/String;

    const-string v0, "0"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_117

    const-string v0, "1"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_117

    return-object v1

    .line 36
    :cond_117
    invoke-static {p0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v7

    invoke-static {v2}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v8

    invoke-static {v3}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v9

    .line 37
    const-string p0, "MAC"

    invoke-interface {p1, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    move-object v11, p0

    check-cast v11, Ljava/lang/String;

    const-string p0, "CHARGING_STATE"

    invoke-interface {p1, p0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    move-object v12, p0

    check-cast v12, Ljava/lang/String;

    .line 38
    if-ltz v8, :cond_179

    const/16 p0, 0x64

    if-gt v8, p0, :cond_179

    if-eqz v12, :cond_179

    invoke-virtual {v12}, Ljava/lang/String;->length()I

    move-result p0
    :try_end_141
    .catch Ljava/lang/Exception; {:try_start_c1 .. :try_end_141} :catch_17b

    const/16 p1, 0x20

    if-le p0, p1, :cond_146

    goto :goto_179

    .line 41
    :cond_146
    const-string p0, "00:00:00:00:00:00"

    const/4 p1, 0x1

    if-ne v7, p1, :cond_162

    if-eqz v11, :cond_161

    :try_start_14d
    const-string p1, "[0-9A-F]{2}(:[0-9A-F]{2}){5}"

    invoke-virtual {v11, p1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_161

    invoke-virtual {p0, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-nez p0, :cond_161

    if-ltz v9, :cond_161

    const/16 p0, 0xff

    if-le v9, p0, :cond_16d

    :cond_161
    return-object v1

    .line 42
    :cond_162
    invoke-virtual {p0, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_178

    if-nez v8, :cond_178

    if-eqz v9, :cond_16d

    goto :goto_178

    .line 43
    :cond_16d
    new-instance p0, Lpenfix/core/FactoryChargeEvent;

    invoke-static {v12}, Lpenfix/core/FactoryChargeEvent;->code(Ljava/lang/String;)I

    move-result v10

    move-object v4, p0

    invoke-direct/range {v4 .. v12}, Lpenfix/core/FactoryChargeEvent;-><init>(JIIIILjava/lang/String;Ljava/lang/String;)V
    :try_end_177
    .catch Ljava/lang/Exception; {:try_start_14d .. :try_end_177} :catch_17b

    return-object p0

    .line 42
    :cond_178
    :goto_178
    return-object v1

    .line 38
    :cond_179
    :goto_179
    return-object v1

    .line 33
    :cond_17a
    :goto_17a
    return-object v1

    .line 44
    :catch_17b
    move-exception p0

    return-object v1

    .line 30
    :cond_17d
    :goto_17d
    return-object v1

    .line 23
    :cond_17e
    :goto_17e
    return-object v1
.end method


# virtual methods
.method public fresh(J)Z
    .registers 7

    .line 17
    iget-wide v0, p0, Lpenfix/core/FactoryChargeEvent;->receivedAt:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-ltz v0, :cond_19

    iget-wide v0, p0, Lpenfix/core/FactoryChargeEvent;->receivedAt:J

    cmp-long v0, p1, v0

    if-ltz v0, :cond_19

    iget-wide v0, p0, Lpenfix/core/FactoryChargeEvent;->receivedAt:J

    sub-long/2addr p1, v0

    const-wide/16 v0, 0x7d0

    cmp-long p1, p1, v0

    if-gtz p1, :cond_19

    const/4 p1, 0x1

    goto :goto_1a

    :cond_19
    const/4 p1, 0x0

    :goto_1a
    return p1
.end method

.method public owned()Z
    .registers 3

    .line 51
    const-string v0, "DC:EB:4D:06:AC:79"

    iget-object v1, p0, Lpenfix/core/FactoryChargeEvent;->mac:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1a

    iget v0, p0, Lpenfix/core/FactoryChargeEvent;->type:I

    const/4 v1, 0x2

    if-eq v0, v1, :cond_14

    iget v0, p0, Lpenfix/core/FactoryChargeEvent;->type:I

    const/4 v1, 0x4

    if-ne v0, v1, :cond_1a

    :cond_14
    iget v0, p0, Lpenfix/core/FactoryChargeEvent;->charge:I

    if-eqz v0, :cond_1a

    const/4 v0, 0x1

    goto :goto_1b

    :cond_1a
    const/4 v0, 0x0

    :goto_1b
    return v0
.end method

.method public received(J)Lpenfix/core/FactoryChargeEvent;
    .registers 15

    .line 16
    new-instance v11, Lpenfix/core/FactoryChargeEvent;

    iget-wide v1, p0, Lpenfix/core/FactoryChargeEvent;->sequence:J

    iget v3, p0, Lpenfix/core/FactoryChargeEvent;->attached:I

    iget v4, p0, Lpenfix/core/FactoryChargeEvent;->level:I

    iget v5, p0, Lpenfix/core/FactoryChargeEvent;->type:I

    iget v6, p0, Lpenfix/core/FactoryChargeEvent;->charge:I

    iget-object v7, p0, Lpenfix/core/FactoryChargeEvent;->mac:Ljava/lang/String;

    iget-object v8, p0, Lpenfix/core/FactoryChargeEvent;->charging:Ljava/lang/String;

    move-object v0, v11

    move-wide v9, p1

    invoke-direct/range {v0 .. v10}, Lpenfix/core/FactoryChargeEvent;-><init>(JIIIILjava/lang/String;Ljava/lang/String;J)V

    return-object v11
.end method

.method public same(Lpenfix/core/FactoryChargeEvent;)Z
    .registers 4

    .line 52
    if-eqz p1, :cond_2a

    iget v0, p0, Lpenfix/core/FactoryChargeEvent;->attached:I

    iget v1, p1, Lpenfix/core/FactoryChargeEvent;->attached:I

    if-ne v0, v1, :cond_2a

    iget v0, p0, Lpenfix/core/FactoryChargeEvent;->level:I

    iget v1, p1, Lpenfix/core/FactoryChargeEvent;->level:I

    if-ne v0, v1, :cond_2a

    iget v0, p0, Lpenfix/core/FactoryChargeEvent;->type:I

    iget v1, p1, Lpenfix/core/FactoryChargeEvent;->type:I

    if-ne v0, v1, :cond_2a

    iget-object v0, p0, Lpenfix/core/FactoryChargeEvent;->mac:Ljava/lang/String;

    iget-object v1, p1, Lpenfix/core/FactoryChargeEvent;->mac:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_2a

    iget-object v0, p0, Lpenfix/core/FactoryChargeEvent;->charging:Ljava/lang/String;

    iget-object p1, p1, Lpenfix/core/FactoryChargeEvent;->charging:Ljava/lang/String;

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_2a

    const/4 p1, 0x1

    goto :goto_2b

    :cond_2a
    const/4 p1, 0x0

    :goto_2b
    return p1
.end method
