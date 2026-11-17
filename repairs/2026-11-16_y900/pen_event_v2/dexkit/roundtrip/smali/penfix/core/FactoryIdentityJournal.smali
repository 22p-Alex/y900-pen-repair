.class public final Lpenfix/core/FactoryIdentityJournal;
.super Ljava/lang/Object;
.source "FactoryIdentityJournal.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/core/FactoryIdentityJournal$Snapshot;
    }
.end annotation


# instance fields
.field private frames:I

.field private identity:Lpenfix/core/FactoryChargeEvent;

.field private sequence:J


# direct methods
.method public constructor <init>()V
    .registers 3

    .line 7
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 18
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    return-void
.end method

.method static synthetic access$000(Ljava/lang/String;)Ljava/lang/String;
    .registers 1

    .line 7
    invoke-static {p0}, Lpenfix/core/FactoryIdentityJournal;->digest(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method public static decode(Ljava/lang/String;)Lpenfix/core/FactoryIdentityJournal$Snapshot;
    .registers 10

    .line 56
    const/4 v0, 0x0

    if-eqz p0, :cond_e7

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result v1

    const/16 v2, 0x400

    if-le v1, v2, :cond_d

    goto/16 :goto_e7

    .line 58
    :cond_d
    :try_start_d
    const-string v1, "\n"

    const/4 v2, -0x1

    invoke-virtual {p0, v1, v2}, Ljava/lang/String;->split(Ljava/lang/String;I)[Ljava/lang/String;

    move-result-object v1

    .line 59
    array-length v2, v1

    const/16 v3, 0xa

    if-ne v2, v3, :cond_e4

    const-string v2, "PEN_IDENTITY_V1"

    const/4 v3, 0x0

    aget-object v4, v1, v3

    invoke-virtual {v2, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    if-eqz v2, :cond_e4

    const/4 v2, 0x1

    aget-object v4, v1, v2

    invoke-static {v4}, Lpenfix/core/FactoryIdentityJournal;->validBoot(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_e4

    const/16 v4, 0x9

    aget-object v4, v1, v4

    invoke-virtual {v4}, Ljava/lang/String;->isEmpty()Z

    move-result v4

    if-nez v4, :cond_39

    goto/16 :goto_e4

    .line 60
    :cond_39
    const/16 v4, 0x8

    aget-object v5, v1, v4

    invoke-virtual {p0, v5}, Ljava/lang/String;->lastIndexOf(Ljava/lang/String;)I

    move-result v5

    invoke-virtual {p0, v3, v5}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Lpenfix/core/FactoryIdentityJournal;->digest(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    aget-object v3, v1, v4

    invoke-virtual {p0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    if-nez p0, :cond_52

    return-object v0

    .line 61
    :cond_52
    const/4 p0, 0x2

    aget-object p0, v1, p0

    invoke-static {p0}, Lpenfix/core/FactoryIdentityJournal;->positive(Ljava/lang/String;)J

    move-result-wide v3

    const/4 p0, 0x3

    aget-object p0, v1, p0

    invoke-static {p0}, Lpenfix/core/FactoryIdentityJournal;->positive(Ljava/lang/String;)J

    move-result-wide v5

    .line 62
    cmp-long p0, v5, v3

    if-lez p0, :cond_65

    return-object v0

    .line 63
    :cond_65
    const-string p0, "/devices/platform/soc/8c0000.qcom,qupv3_2_geni_se/88c000.i2c/i2c-11/11-0041"

    .line 64
    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "change@"

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, "\u0000ACTION=change\u0000DEVPATH="

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v7, "\u0000SUBSYSTEM=i2c\u0000UEVENT_TO=PEN_FRAMEWORK\u0000TYPE=QI\u0000POS=TOP\u0000ATTACHED=1\u0000LEVEL="

    invoke-virtual {p0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const/4 v7, 0x4

    aget-object v7, v1, v7

    invoke-virtual {p0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v7, "\u0000PEN_TYPE="

    invoke-virtual {p0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const/4 v7, 0x5

    aget-object v7, v1, v7

    invoke-virtual {p0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v7, "\u0000MAC="

    invoke-virtual {p0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const/4 v7, 0x6

    aget-object v7, v1, v7

    invoke-virtual {p0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v7, "\u0000CHARGING_STATE="

    invoke-virtual {p0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const/4 v7, 0x7

    aget-object v7, v1, v7

    invoke-virtual {p0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v7, "\u0000SEQNUM="

    invoke-virtual {p0, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string v5, "\u0000"

    invoke-virtual {p0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    .line 65
    sget-object v5, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v5}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    array-length v5, p0

    invoke-static {p0, v5}, Lpenfix/core/FactoryChargeEvent;->parse([BI)Lpenfix/core/FactoryChargeEvent;

    move-result-object p0

    .line 66
    if-eqz p0, :cond_e3

    invoke-virtual {p0}, Lpenfix/core/FactoryChargeEvent;->owned()Z

    move-result v5

    if-eqz v5, :cond_e3

    new-instance v5, Lpenfix/core/FactoryIdentityJournal$Snapshot;

    aget-object v1, v1, v2

    invoke-direct {v5, v1, v3, v4, p0}, Lpenfix/core/FactoryIdentityJournal$Snapshot;-><init>(Ljava/lang/String;JLpenfix/core/FactoryChargeEvent;)V
    :try_end_e2
    .catch Ljava/lang/Exception; {:try_start_d .. :try_end_e2} :catch_e5

    move-object v0, v5

    :cond_e3
    return-object v0

    .line 59
    :cond_e4
    :goto_e4
    return-object v0

    .line 67
    :catch_e5
    move-exception p0

    return-object v0

    .line 56
    :cond_e7
    :goto_e7
    return-object v0
.end method

.method private static digest(Ljava/lang/String;)Ljava/lang/String;
    .registers 6

    .line 71
    :try_start_0
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "SHA-256"

    invoke-static {v1}, Ljava/security/MessageDigest;->getInstance(Ljava/lang/String;)Ljava/security/MessageDigest;

    move-result-object v1

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p0, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p0

    invoke-virtual {v1, p0}, Ljava/security/MessageDigest;->digest([B)[B

    move-result-object p0

    array-length v1, p0

    const/4 v2, 0x0

    :goto_17
    if-ge v2, v1, :cond_31

    aget-byte v3, p0, v2

    const-string v4, "%02x"

    and-int/lit16 v3, v3, 0xff

    invoke-static {v3}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    filled-new-array {v3}, [Ljava/lang/Object;

    move-result-object v3

    invoke-static {v4, v3}, Ljava/lang/String;->format(Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    add-int/lit8 v2, v2, 0x1

    goto :goto_17

    :cond_31
    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_35
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_35} :catch_36

    return-object p0

    :catch_36
    move-exception p0

    new-instance v0, Ljava/lang/IllegalStateException;

    invoke-direct {v0, p0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/Throwable;)V

    throw v0
.end method

.method private static positive(Ljava/lang/String;)J
    .registers 5

    .line 69
    const-string v0, "[0-9]+"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_19

    invoke-static {p0}, Ljava/lang/Long;->parseLong(Ljava/lang/String;)J

    move-result-wide v0

    const-wide/16 v2, 0x1

    cmp-long p0, v0, v2

    if-ltz p0, :cond_13

    return-wide v0

    :cond_13
    new-instance p0, Ljava/lang/IllegalArgumentException;

    invoke-direct {p0}, Ljava/lang/IllegalArgumentException;-><init>()V

    throw p0

    :cond_19
    new-instance p0, Ljava/lang/IllegalArgumentException;

    invoke-direct {p0}, Ljava/lang/IllegalArgumentException;-><init>()V

    throw p0
.end method

.method private static validBoot(Ljava/lang/String;)Z
    .registers 2

    .line 70
    if-eqz p0, :cond_c

    const-string v0, "[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}"

    invoke-virtual {p0, v0}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_c

    const/4 p0, 0x1

    goto :goto_d

    :cond_c
    const/4 p0, 0x0

    :goto_d
    return p0
.end method


# virtual methods
.method public declared-synchronized invalidate()V
    .registers 2

    monitor-enter p0

    .line 36
    const/4 v0, 0x0

    :try_start_2
    iput-object v0, p0, Lpenfix/core/FactoryIdentityJournal;->identity:Lpenfix/core/FactoryChargeEvent;
    :try_end_4
    .catchall {:try_start_2 .. :try_end_4} :catchall_6

    monitor-exit p0

    return-void

    .line 36
    :catchall_6
    move-exception v0

    monitor-exit p0

    throw v0
.end method

.method public declared-synchronized observe(Lpenfix/core/KernelPenFrame;Lpenfix/core/FactoryChargeEvent;)Z
    .registers 13

    monitor-enter p0

    .line 22
    :try_start_1
    iget v0, p0, Lpenfix/core/FactoryIdentityJournal;->frames:I

    const/4 v1, 0x1

    add-int/2addr v0, v1

    iput v0, p0, Lpenfix/core/FactoryIdentityJournal;->frames:I

    .line 23
    const/4 v0, 0x0

    if-nez p1, :cond_12

    iput-object v0, p0, Lpenfix/core/FactoryIdentityJournal;->identity:Lpenfix/core/FactoryChargeEvent;

    const-wide/16 p1, -0x1

    iput-wide p1, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J
    :try_end_10
    .catchall {:try_start_1 .. :try_end_10} :catchall_68

    monitor-exit p0

    return v1

    .line 24
    :cond_12
    :try_start_12
    iget-wide v2, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    const-wide/16 v4, 0x0

    cmp-long v2, v2, v4

    if-ltz v2, :cond_27

    iget-wide v2, p1, Lpenfix/core/KernelPenFrame;->sequence:J

    iget-wide v6, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    const-wide/16 v8, 0x1

    add-long/2addr v6, v8

    cmp-long v2, v2, v6

    if-eqz v2, :cond_27

    move v2, v1

    goto :goto_28

    :cond_27
    const/4 v2, 0x0

    .line 25
    :goto_28
    iget-wide v6, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    cmp-long v3, v6, v4

    if-ltz v3, :cond_3a

    iget-wide v3, p1, Lpenfix/core/KernelPenFrame;->sequence:J

    iget-wide v5, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    cmp-long v3, v3, v5

    if-gtz v3, :cond_3a

    iput-object v0, p0, Lpenfix/core/FactoryIdentityJournal;->identity:Lpenfix/core/FactoryChargeEvent;
    :try_end_38
    .catchall {:try_start_12 .. :try_end_38} :catchall_68

    monitor-exit p0

    return v1

    .line 26
    :cond_3a
    :try_start_3a
    iget-wide v3, p1, Lpenfix/core/KernelPenFrame;->sequence:J

    iput-wide v3, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    .line 27
    if-eqz v2, :cond_42

    iput-object v0, p0, Lpenfix/core/FactoryIdentityJournal;->identity:Lpenfix/core/FactoryChargeEvent;

    .line 28
    :cond_42
    invoke-virtual {p1}, Lpenfix/core/KernelPenFrame;->charger()Z

    move-result p1

    if-eqz p1, :cond_66

    .line 29
    if-eqz p2, :cond_62

    iget-wide v3, p2, Lpenfix/core/FactoryChargeEvent;->sequence:J

    iget-wide v5, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    cmp-long p1, v3, v5

    if-eqz p1, :cond_53

    goto :goto_62

    .line 32
    :cond_53
    iget p1, p2, Lpenfix/core/FactoryChargeEvent;->attached:I

    if-ne p1, v1, :cond_5e

    invoke-virtual {p2}, Lpenfix/core/FactoryChargeEvent;->owned()Z

    move-result p1

    if-eqz p1, :cond_5e

    goto :goto_5f

    :cond_5e
    move-object p2, v0

    :goto_5f
    iput-object p2, p0, Lpenfix/core/FactoryIdentityJournal;->identity:Lpenfix/core/FactoryChargeEvent;

    goto :goto_66

    .line 29
    :cond_62
    :goto_62
    iput-object v0, p0, Lpenfix/core/FactoryIdentityJournal;->identity:Lpenfix/core/FactoryChargeEvent;
    :try_end_64
    .catchall {:try_start_3a .. :try_end_64} :catchall_68

    monitor-exit p0

    return v1

    .line 34
    :cond_66
    :goto_66
    monitor-exit p0

    return v2

    .line 21
    :catchall_68
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method public declared-synchronized restore(Lpenfix/core/FactoryIdentityJournal$Snapshot;Ljava/lang/String;JZZ)Z
    .registers 8

    monitor-enter p0

    .line 42
    :try_start_1
    const-string v0, "ACCEPT"

    invoke-virtual/range {p0 .. p6}, Lpenfix/core/FactoryIdentityJournal;->restoreReason(Lpenfix/core/FactoryIdentityJournal$Snapshot;Ljava/lang/String;JZZ)Ljava/lang/String;

    move-result-object p2

    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2
    :try_end_b
    .catchall {:try_start_1 .. :try_end_b} :catchall_1b

    if-nez p2, :cond_10

    monitor-exit p0

    const/4 p1, 0x0

    return p1

    .line 43
    :cond_10
    :try_start_10
    iget-wide p2, p1, Lpenfix/core/FactoryIdentityJournal$Snapshot;->sequence:J

    iput-wide p2, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    iget-object p1, p1, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    iput-object p1, p0, Lpenfix/core/FactoryIdentityJournal;->identity:Lpenfix/core/FactoryChargeEvent;
    :try_end_18
    .catchall {:try_start_10 .. :try_end_18} :catchall_1b

    monitor-exit p0

    const/4 p1, 0x1

    return p1

    .line 41
    :catchall_1b
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method public declared-synchronized restoreReason(Lpenfix/core/FactoryIdentityJournal$Snapshot;Ljava/lang/String;JZZ)Ljava/lang/String;
    .registers 11

    monitor-enter p0

    .line 46
    if-nez p1, :cond_7

    :try_start_3
    const-string p1, "NO_VALID_CHECKPOINT"
    :try_end_5
    .catchall {:try_start_3 .. :try_end_5} :catchall_41

    monitor-exit p0

    return-object p1

    .line 47
    :cond_7
    :try_start_7
    iget v0, p0, Lpenfix/core/FactoryIdentityJournal;->frames:I

    if-eqz v0, :cond_f

    const-string p1, "LISTENER_ALREADY_RECEIVED"
    :try_end_d
    .catchall {:try_start_7 .. :try_end_d} :catchall_41

    monitor-exit p0

    return-object p1

    .line 48
    :cond_f
    :try_start_f
    iget-wide v0, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    const-wide/16 v2, -0x1

    cmp-long v0, v0, v2

    if-eqz v0, :cond_1b

    const-string p1, "JOURNAL_ALREADY_INITIALIZED"
    :try_end_19
    .catchall {:try_start_f .. :try_end_19} :catchall_41

    monitor-exit p0

    return-object p1

    .line 49
    :cond_1b
    if-nez p6, :cond_21

    :try_start_1d
    const-string p1, "LISTENER_UNHEALTHY"
    :try_end_1f
    .catchall {:try_start_1d .. :try_end_1f} :catchall_41

    monitor-exit p0

    return-object p1

    .line 50
    :cond_21
    if-nez p5, :cond_27

    :try_start_23
    const-string p1, "NOT_PHYSICALLY_DOCKED"
    :try_end_25
    .catchall {:try_start_23 .. :try_end_25} :catchall_41

    monitor-exit p0

    return-object p1

    .line 51
    :cond_27
    :try_start_27
    iget-object p5, p1, Lpenfix/core/FactoryIdentityJournal$Snapshot;->boot:Ljava/lang/String;

    invoke-virtual {p5, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-nez p2, :cond_33

    const-string p1, "BOOT_CHANGED"
    :try_end_31
    .catchall {:try_start_27 .. :try_end_31} :catchall_41

    monitor-exit p0

    return-object p1

    .line 52
    :cond_33
    :try_start_33
    iget-wide p1, p1, Lpenfix/core/FactoryIdentityJournal$Snapshot;->sequence:J

    cmp-long p1, p1, p3

    if-eqz p1, :cond_3d

    const-string p1, "GLOBAL_SEQUENCE_CHANGED"
    :try_end_3b
    .catchall {:try_start_33 .. :try_end_3b} :catchall_41

    monitor-exit p0

    return-object p1

    .line 53
    :cond_3d
    :try_start_3d
    const-string p1, "ACCEPT"
    :try_end_3f
    .catchall {:try_start_3d .. :try_end_3f} :catchall_41

    monitor-exit p0

    return-object p1

    .line 45
    :catchall_41
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method public declared-synchronized snapshot(Ljava/lang/String;JZZ)Lpenfix/core/FactoryIdentityJournal$Snapshot;
    .registers 8

    monitor-enter p0

    .line 38
    :try_start_1
    invoke-static {p1}, Lpenfix/core/FactoryIdentityJournal;->validBoot(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_27

    if-eqz p5, :cond_27

    if-eqz p4, :cond_27

    iget-object p4, p0, Lpenfix/core/FactoryIdentityJournal;->identity:Lpenfix/core/FactoryChargeEvent;

    if-eqz p4, :cond_27

    iget-wide p4, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    cmp-long p2, p4, p2

    if-eqz p2, :cond_16

    goto :goto_27

    .line 39
    :cond_16
    new-instance p2, Lpenfix/core/FactoryIdentityJournal$Snapshot;

    iget-wide p3, p0, Lpenfix/core/FactoryIdentityJournal;->sequence:J

    iget-object p5, p0, Lpenfix/core/FactoryIdentityJournal;->identity:Lpenfix/core/FactoryChargeEvent;

    const-wide/16 v0, -0x1

    invoke-virtual {p5, v0, v1}, Lpenfix/core/FactoryChargeEvent;->received(J)Lpenfix/core/FactoryChargeEvent;

    move-result-object p5

    invoke-direct {p2, p1, p3, p4, p5}, Lpenfix/core/FactoryIdentityJournal$Snapshot;-><init>(Ljava/lang/String;JLpenfix/core/FactoryChargeEvent;)V
    :try_end_25
    .catchall {:try_start_1 .. :try_end_25} :catchall_2a

    monitor-exit p0

    return-object p2

    .line 38
    :cond_27
    :goto_27
    monitor-exit p0

    const/4 p1, 0x0

    return-object p1

    .line 37
    :catchall_2a
    move-exception p1

    monitor-exit p0

    throw p1
.end method
