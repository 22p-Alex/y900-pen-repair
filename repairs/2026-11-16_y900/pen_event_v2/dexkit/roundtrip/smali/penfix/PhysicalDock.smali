.class final Lpenfix/PhysicalDock;
.super Ljava/lang/Object;
.source "PhysicalDock.java"


# static fields
.field private static final ROOT:Ljava/lang/String; = "/sys/devices/virtual/hall/och1909/"


# direct methods
.method constructor <init>()V
    .registers 1

    .line 9
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static node(Ljava/lang/String;)Ljava/lang/String;
    .registers 4

    .line 17
    :try_start_0
    new-instance v0, Ljava/lang/String;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "/sys/devices/virtual/hall/och1909/"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const/4 v1, 0x0

    new-array v1, v1, [Ljava/lang/String;

    invoke-static {p0, v1}, Ljava/nio/file/Paths;->get(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object p0

    invoke-static {p0}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B

    move-result-object p0

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v0, p0, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V
    :try_end_25
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_25} :catch_26

    return-object v0

    .line 18
    :catch_26
    move-exception p0

    const-string p0, ""

    return-object p0
.end method

.method static read()Lpenfix/core/DockReading;
    .registers 2

    .line 13
    const-string v0, "hall2"

    invoke-static {v0}, Lpenfix/PhysicalDock;->node(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "hall3"

    invoke-static {v1}, Lpenfix/PhysicalDock;->node(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-static {v0, v1}, Lpenfix/core/DockReading;->parse(Ljava/lang/String;Ljava/lang/String;)Lpenfix/core/DockReading;

    move-result-object v0

    return-object v0
.end method
