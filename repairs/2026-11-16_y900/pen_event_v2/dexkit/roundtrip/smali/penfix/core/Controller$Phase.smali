.class public final enum Lpenfix/core/Controller$Phase;
.super Ljava/lang/Enum;
.source "Controller.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/Controller;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Phase"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/Controller$Phase;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/Controller$Phase;

.field public static final enum BLOCKED:Lpenfix/core/Controller$Phase;

.field public static final enum CONNECTING:Lpenfix/core/Controller$Phase;

.field public static final enum GRACE:Lpenfix/core/Controller$Phase;

.field public static final enum IDLE:Lpenfix/core/Controller$Phase;

.field public static final enum TIMED_OUT:Lpenfix/core/Controller$Phase;

.field public static final enum VERIFIED:Lpenfix/core/Controller$Phase;

.field public static final enum WAIT_INPUT:Lpenfix/core/Controller$Phase;

.field public static final enum WAIT_SCREEN:Lpenfix/core/Controller$Phase;

.field public static final enum WAKING:Lpenfix/core/Controller$Phase;


# direct methods
.method private static synthetic $values()[Lpenfix/core/Controller$Phase;
    .registers 9

    .line 6
    sget-object v0, Lpenfix/core/Controller$Phase;->IDLE:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    sget-object v2, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    sget-object v3, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->CONNECTING:Lpenfix/core/Controller$Phase;

    sget-object v5, Lpenfix/core/Controller$Phase;->WAIT_INPUT:Lpenfix/core/Controller$Phase;

    sget-object v6, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    sget-object v7, Lpenfix/core/Controller$Phase;->TIMED_OUT:Lpenfix/core/Controller$Phase;

    sget-object v8, Lpenfix/core/Controller$Phase;->BLOCKED:Lpenfix/core/Controller$Phase;

    filled-new-array/range {v0 .. v8}, [Lpenfix/core/Controller$Phase;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 6
    new-instance v0, Lpenfix/core/Controller$Phase;

    const-string v1, "IDLE"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Phase;->IDLE:Lpenfix/core/Controller$Phase;

    new-instance v0, Lpenfix/core/Controller$Phase;

    const-string v1, "WAIT_SCREEN"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Phase;->WAIT_SCREEN:Lpenfix/core/Controller$Phase;

    new-instance v0, Lpenfix/core/Controller$Phase;

    const-string v1, "GRACE"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    new-instance v0, Lpenfix/core/Controller$Phase;

    const-string v1, "WAKING"

    const/4 v2, 0x3

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    new-instance v0, Lpenfix/core/Controller$Phase;

    const-string v1, "CONNECTING"

    const/4 v2, 0x4

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Phase;->CONNECTING:Lpenfix/core/Controller$Phase;

    new-instance v0, Lpenfix/core/Controller$Phase;

    const-string v1, "WAIT_INPUT"

    const/4 v2, 0x5

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Phase;->WAIT_INPUT:Lpenfix/core/Controller$Phase;

    new-instance v0, Lpenfix/core/Controller$Phase;

    const-string v1, "VERIFIED"

    const/4 v2, 0x6

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    new-instance v0, Lpenfix/core/Controller$Phase;

    const-string v1, "TIMED_OUT"

    const/4 v2, 0x7

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Phase;->TIMED_OUT:Lpenfix/core/Controller$Phase;

    new-instance v0, Lpenfix/core/Controller$Phase;

    const-string v1, "BLOCKED"

    const/16 v2, 0x8

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Phase;->BLOCKED:Lpenfix/core/Controller$Phase;

    invoke-static {}, Lpenfix/core/Controller$Phase;->$values()[Lpenfix/core/Controller$Phase;

    move-result-object v0

    sput-object v0, Lpenfix/core/Controller$Phase;->$VALUES:[Lpenfix/core/Controller$Phase;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 6
    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/Controller$Phase;
    .registers 2

    .line 6
    const-class v0, Lpenfix/core/Controller$Phase;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/Controller$Phase;

    return-object p0
.end method

.method public static values()[Lpenfix/core/Controller$Phase;
    .registers 1

    .line 6
    sget-object v0, Lpenfix/core/Controller$Phase;->$VALUES:[Lpenfix/core/Controller$Phase;

    invoke-virtual {v0}, [Lpenfix/core/Controller$Phase;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/Controller$Phase;

    return-object v0
.end method
