.class public final enum Lpenfix/core/Controller$Action;
.super Ljava/lang/Enum;
.source "Controller.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/Controller;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Action"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/Controller$Action;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/Controller$Action;

.field public static final enum CONNECT:Lpenfix/core/Controller$Action;

.field public static final enum CYCLE_ACL:Lpenfix/core/Controller$Action;

.field public static final enum NATIVE_WAKE:Lpenfix/core/Controller$Action;

.field public static final enum NONE:Lpenfix/core/Controller$Action;


# direct methods
.method private static synthetic $values()[Lpenfix/core/Controller$Action;
    .registers 4

    .line 7
    sget-object v0, Lpenfix/core/Controller$Action;->NONE:Lpenfix/core/Controller$Action;

    sget-object v1, Lpenfix/core/Controller$Action;->CONNECT:Lpenfix/core/Controller$Action;

    sget-object v2, Lpenfix/core/Controller$Action;->CYCLE_ACL:Lpenfix/core/Controller$Action;

    sget-object v3, Lpenfix/core/Controller$Action;->NATIVE_WAKE:Lpenfix/core/Controller$Action;

    filled-new-array {v0, v1, v2, v3}, [Lpenfix/core/Controller$Action;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 7
    new-instance v0, Lpenfix/core/Controller$Action;

    const-string v1, "NONE"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Action;->NONE:Lpenfix/core/Controller$Action;

    new-instance v0, Lpenfix/core/Controller$Action;

    const-string v1, "CONNECT"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Action;->CONNECT:Lpenfix/core/Controller$Action;

    new-instance v0, Lpenfix/core/Controller$Action;

    const-string v1, "CYCLE_ACL"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Action;->CYCLE_ACL:Lpenfix/core/Controller$Action;

    new-instance v0, Lpenfix/core/Controller$Action;

    const-string v1, "NATIVE_WAKE"

    const/4 v2, 0x3

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Action;->NATIVE_WAKE:Lpenfix/core/Controller$Action;

    invoke-static {}, Lpenfix/core/Controller$Action;->$values()[Lpenfix/core/Controller$Action;

    move-result-object v0

    sput-object v0, Lpenfix/core/Controller$Action;->$VALUES:[Lpenfix/core/Controller$Action;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 7
    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/Controller$Action;
    .registers 2

    .line 7
    const-class v0, Lpenfix/core/Controller$Action;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/Controller$Action;

    return-object p0
.end method

.method public static values()[Lpenfix/core/Controller$Action;
    .registers 1

    .line 7
    sget-object v0, Lpenfix/core/Controller$Action;->$VALUES:[Lpenfix/core/Controller$Action;

    invoke-virtual {v0}, [Lpenfix/core/Controller$Action;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/Controller$Action;

    return-object v0
.end method
