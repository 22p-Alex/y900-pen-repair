.class public final enum Lpenfix/core/HallHealth$Action;
.super Ljava/lang/Enum;
.source "HallHealth.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/HallHealth;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Action"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/HallHealth$Action;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/HallHealth$Action;

.field public static final enum NONE:Lpenfix/core/HallHealth$Action;

.field public static final enum RESTORE:Lpenfix/core/HallHealth$Action;

.field public static final enum RETIRE:Lpenfix/core/HallHealth$Action;


# direct methods
.method private static synthetic $values()[Lpenfix/core/HallHealth$Action;
    .registers 3

    .line 5
    sget-object v0, Lpenfix/core/HallHealth$Action;->NONE:Lpenfix/core/HallHealth$Action;

    sget-object v1, Lpenfix/core/HallHealth$Action;->RESTORE:Lpenfix/core/HallHealth$Action;

    sget-object v2, Lpenfix/core/HallHealth$Action;->RETIRE:Lpenfix/core/HallHealth$Action;

    filled-new-array {v0, v1, v2}, [Lpenfix/core/HallHealth$Action;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 5
    new-instance v0, Lpenfix/core/HallHealth$Action;

    const-string v1, "NONE"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/HallHealth$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/HallHealth$Action;->NONE:Lpenfix/core/HallHealth$Action;

    new-instance v0, Lpenfix/core/HallHealth$Action;

    const-string v1, "RESTORE"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/HallHealth$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/HallHealth$Action;->RESTORE:Lpenfix/core/HallHealth$Action;

    new-instance v0, Lpenfix/core/HallHealth$Action;

    const-string v1, "RETIRE"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/HallHealth$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/HallHealth$Action;->RETIRE:Lpenfix/core/HallHealth$Action;

    invoke-static {}, Lpenfix/core/HallHealth$Action;->$values()[Lpenfix/core/HallHealth$Action;

    move-result-object v0

    sput-object v0, Lpenfix/core/HallHealth$Action;->$VALUES:[Lpenfix/core/HallHealth$Action;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 5
    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/HallHealth$Action;
    .registers 2

    .line 5
    const-class v0, Lpenfix/core/HallHealth$Action;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/HallHealth$Action;

    return-object p0
.end method

.method public static values()[Lpenfix/core/HallHealth$Action;
    .registers 1

    .line 5
    sget-object v0, Lpenfix/core/HallHealth$Action;->$VALUES:[Lpenfix/core/HallHealth$Action;

    invoke-virtual {v0}, [Lpenfix/core/HallHealth$Action;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/HallHealth$Action;

    return-object v0
.end method
