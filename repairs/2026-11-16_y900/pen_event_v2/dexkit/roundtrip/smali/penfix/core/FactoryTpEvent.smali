.class public final Lpenfix/core/FactoryTpEvent;
.super Ljava/lang/Object;
.source "FactoryTpEvent.java"


# static fields
.field public static final PATH:Ljava/lang/String; = "/devices/platform/novatek_ts"


# instance fields
.field public final info:Ljava/lang/String;

.field public final mac:Ljava/lang/String;

.field public final receivedAt:J

.field public final sequence:J

.field public final touchInformation:Ljava/lang/String;


# direct methods
.method private constructor <init>(Lpenfix/core/KernelPenFrame;J)V
    .registers 6

    .line 8
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iget-wide v0, p1, Lpenfix/core/KernelPenFrame;->sequence:J

    iput-wide v0, p0, Lpenfix/core/FactoryTpEvent;->sequence:J

    iput-wide p2, p0, Lpenfix/core/FactoryTpEvent;->receivedAt:J

    iget-object p2, p1, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string p3, "MAC"

    invoke-interface {p2, p3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/String;

    iput-object p2, p0, Lpenfix/core/FactoryTpEvent;->mac:Ljava/lang/String;

    iget-object p2, p1, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string p3, "INFO"

    invoke-interface {p2, p3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/String;

    iput-object p2, p0, Lpenfix/core/FactoryTpEvent;->info:Ljava/lang/String;

    iget-object p1, p1, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string p2, "TOUCH_INFORMATION"

    invoke-interface {p1, p2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p1

    check-cast p1, Ljava/lang/String;

    iput-object p1, p0, Lpenfix/core/FactoryTpEvent;->touchInformation:Ljava/lang/String;

    return-void
.end method

.method public static parse(Lpenfix/core/KernelPenFrame;J)Lpenfix/core/FactoryTpEvent;
    .registers 10

    .line 13
    invoke-static {p0}, Lpenfix/core/FactoryTpEvent;->source(Lpenfix/core/KernelPenFrame;)Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_f4

    iget-object v0, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string v2, "ACTION"

    invoke-interface {v0, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    const-string v2, "change"

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_f4

    iget-object v0, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string v2, "SUBSYSTEM"

    invoke-interface {v0, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    const-string v2, "platform"

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_f4

    iget-object v0, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    .line 14
    const-string v2, "DEVTYPE"

    invoke-interface {v0, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    const-string v2, "novatek_ts"

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_f4

    iget-object v0, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string v3, "DRIVER"

    invoke-interface {v0, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_f4

    iget-object v0, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string v2, "ATTACHED"

    invoke-interface {v0, v2}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_51

    goto/16 :goto_f4

    .line 16
    :cond_51
    iget-object v0, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string v2, "UEVENT_TO"

    invoke-interface {v0, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    const-string v3, "PEN_FRAMEWORK TYPE=TP"

    invoke-virtual {v3, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    const-string v3, "TYPE"

    const/4 v4, 0x1

    const/4 v5, 0x0

    if-eqz v0, :cond_6f

    iget-object v0, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    invoke-interface {v0, v3}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_6f

    move v0, v4

    goto :goto_70

    :cond_6f
    move v0, v5

    .line 17
    :goto_70
    iget-object v6, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    invoke-interface {v6, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    const-string v6, "PEN_FRAMEWORK"

    invoke-virtual {v6, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_8e

    iget-object v2, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    invoke-interface {v2, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    const-string v3, "TP"

    invoke-virtual {v3, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_8e

    move v2, v4

    goto :goto_8f

    :cond_8e
    move v2, v5

    .line 18
    :goto_8f
    if-nez v0, :cond_94

    if-nez v2, :cond_94

    return-object v1

    .line 19
    :cond_94
    iget-object v0, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string v2, "MAC"

    invoke-interface {v0, v2}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/String;

    iget-object v2, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string v3, "INFO"

    invoke-interface {v2, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/String;

    iget-object v3, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string v6, "TOUCH_INFORMATION"

    invoke-interface {v3, v6}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/String;

    .line 20
    if-eqz v0, :cond_f3

    const-string v6, "[0-9A-F]{2}(:[0-9A-F]{2}){5}"

    invoke-virtual {v0, v6}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_f3

    if-eqz v3, :cond_f3

    const-string v0, "[0-9a-fA-F]{2}"

    invoke-virtual {v3, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_f3

    if-eqz v2, :cond_f3

    const-string v0, "[0-9]{1,3};[0-9]{1,3};0x[0-9a-fA-F]{4};0x[0-9a-fA-F]{4};0x[0-9a-fA-F]{6}"

    invoke-virtual {v2, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-nez v0, :cond_d1

    goto :goto_f3

    .line 21
    :cond_d1
    const-string v0, ";"

    invoke-virtual {v2, v0}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v0

    aget-object v2, v0, v5

    invoke-static {v2}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v2

    const/16 v3, 0xff

    if-gt v2, v3, :cond_f2

    aget-object v0, v0, v4

    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v0

    const/16 v2, 0x64

    if-le v0, v2, :cond_ec

    goto :goto_f2

    .line 22
    :cond_ec
    new-instance v0, Lpenfix/core/FactoryTpEvent;

    invoke-direct {v0, p0, p1, p2}, Lpenfix/core/FactoryTpEvent;-><init>(Lpenfix/core/KernelPenFrame;J)V

    return-object v0

    .line 21
    :cond_f2
    :goto_f2
    return-object v1

    .line 20
    :cond_f3
    :goto_f3
    return-object v1

    .line 14
    :cond_f4
    :goto_f4
    return-object v1
.end method

.method public static source(Lpenfix/core/KernelPenFrame;)Z
    .registers 2

    .line 11
    if-eqz p0, :cond_14

    iget-object p0, p0, Lpenfix/core/KernelPenFrame;->values:Ljava/util/Map;

    const-string v0, "DEVPATH"

    invoke-interface {p0, v0}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p0

    const-string v0, "/devices/platform/novatek_ts"

    invoke-virtual {v0, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-eqz p0, :cond_14

    const/4 p0, 0x1

    goto :goto_15

    :cond_14
    const/4 p0, 0x0

    :goto_15
    return p0
.end method


# virtual methods
.method public fresh(J)Z
    .registers 7

    .line 10
    iget-wide v0, p0, Lpenfix/core/FactoryTpEvent;->receivedAt:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-ltz v0, :cond_19

    iget-wide v0, p0, Lpenfix/core/FactoryTpEvent;->receivedAt:J

    cmp-long v0, p1, v0

    if-ltz v0, :cond_19

    iget-wide v0, p0, Lpenfix/core/FactoryTpEvent;->receivedAt:J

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

    .line 9
    const-string v0, "DC:EB:4D:06:AC:79"

    iget-object v1, p0, Lpenfix/core/FactoryTpEvent;->mac:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    return v0
.end method
