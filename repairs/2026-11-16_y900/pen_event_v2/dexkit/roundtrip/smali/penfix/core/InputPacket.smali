.class public final Lpenfix/core/InputPacket;
.super Ljava/lang/Object;
.source "InputPacket.java"


# static fields
.field public static final SIZE:I = 0x18


# direct methods
.method public constructor <init>()V
    .registers 1

    .line 7
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static describe([BLjava/lang/String;)Ljava/lang/String;
    .registers 8

    .line 10
    array-length v0, p0

    const/16 v1, 0x18

    if-ne v0, v1, :cond_b8

    .line 11
    invoke-static {p0}, Ljava/nio/ByteBuffer;->wrap([B)Ljava/nio/ByteBuffer;

    move-result-object p0

    sget-object v0, Ljava/nio/ByteOrder;->LITTLE_ENDIAN:Ljava/nio/ByteOrder;

    invoke-virtual {p0, v0}, Ljava/nio/ByteBuffer;->order(Ljava/nio/ByteOrder;)Ljava/nio/ByteBuffer;

    move-result-object p0

    .line 12
    const/16 v0, 0x10

    invoke-virtual {p0, v0}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result v0

    const v1, 0xffff

    and-int/2addr v0, v1

    const/16 v2, 0x12

    invoke-virtual {p0, v2}, Ljava/nio/ByteBuffer;->getShort(I)S

    move-result v2

    and-int/2addr v1, v2

    const/16 v2, 0x14

    invoke-virtual {p0, v2}, Ljava/nio/ByteBuffer;->getInt(I)I

    move-result p0

    .line 13
    const-string v2, "gesture"

    const/4 v3, 0x4

    if-ne v0, v3, :cond_44

    if-ne v1, v3, :cond_44

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_44

    sget-object p1, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string v0, "EV_MSC MSC_SCAN %08x"

    invoke-static {p1, v0, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 14
    :cond_44
    const/4 v3, 0x1

    const/4 v4, 0x0

    if-ne v0, v3, :cond_b7

    if-ltz p0, :cond_b7

    const/4 v0, 0x2

    if-le p0, v0, :cond_4f

    goto/16 :goto_b7

    .line 16
    :cond_4f
    sparse-switch v1, :sswitch_data_c0

    .line 22
    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_68

    return-object v4

    .line 21
    :sswitch_59
    const-string v0, "BTN_STYLUS2"

    goto :goto_78

    .line 20
    :sswitch_5c
    const-string v0, "BTN_STYLUS"

    goto :goto_78

    .line 19
    :sswitch_5f
    const-string v0, "BTN_TOUCH"

    goto :goto_78

    .line 18
    :sswitch_62
    const-string v0, "BTN_TOOL_RUBBER"

    goto :goto_78

    .line 17
    :sswitch_65
    const-string v0, "BTN_TOOL_PEN"

    goto :goto_78

    .line 22
    :cond_68
    sget-object v0, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-static {v1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v2

    filled-new-array {v2}, [Ljava/lang/Object;

    move-result-object v2

    const-string v5, "%04x"

    invoke-static {v0, v5, v2}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    .line 24
    :goto_78
    const-string v2, "tip"

    invoke-virtual {p1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_8d

    const/16 p1, 0x140

    if-eq v1, p1, :cond_8d

    const/16 p1, 0x141

    if-eq v1, p1, :cond_8d

    const/16 p1, 0x14a

    if-eq v1, p1, :cond_8d

    return-object v4

    .line 25
    :cond_8d
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "EV_KEY "

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    if-nez p0, :cond_a7

    const-string p0, "UP"

    goto :goto_ae

    :cond_a7
    if-ne p0, v3, :cond_ac

    const-string p0, "DOWN"

    goto :goto_ae

    :cond_ac
    const-string p0, "REPEAT"

    :goto_ae
    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 14
    :cond_b7
    :goto_b7
    return-object v4

    .line 10
    :cond_b8
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string p1, "input_event size"

    invoke-direct {p0, p1}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0

    :sswitch_data_c0
    .sparse-switch
        0x140 -> :sswitch_65
        0x141 -> :sswitch_62
        0x14a -> :sswitch_5f
        0x14b -> :sswitch_5c
        0x14c -> :sswitch_59
    .end sparse-switch
.end method
