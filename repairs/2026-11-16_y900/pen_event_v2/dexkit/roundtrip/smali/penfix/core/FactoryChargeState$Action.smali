.class public final enum Lpenfix/core/FactoryChargeState$Action;
.super Ljava/lang/Enum;
.source "FactoryChargeState.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryChargeState;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Action"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/FactoryChargeState$Action;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/FactoryChargeState$Action;

.field public static final enum NONE:Lpenfix/core/FactoryChargeState$Action;

.field public static final enum SLEEP_0503_SPEC:Lpenfix/core/FactoryChargeState$Action;

.field public static final enum WAKE_0505_SPEC:Lpenfix/core/FactoryChargeState$Action;


# direct methods
.method private static synthetic $values()[Lpenfix/core/FactoryChargeState$Action;
    .registers 3

    .line 5
    sget-object v0, Lpenfix/core/FactoryChargeState$Action;->NONE:Lpenfix/core/FactoryChargeState$Action;

    sget-object v1, Lpenfix/core/FactoryChargeState$Action;->WAKE_0505_SPEC:Lpenfix/core/FactoryChargeState$Action;

    sget-object v2, Lpenfix/core/FactoryChargeState$Action;->SLEEP_0503_SPEC:Lpenfix/core/FactoryChargeState$Action;

    filled-new-array {v0, v1, v2}, [Lpenfix/core/FactoryChargeState$Action;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 5
    new-instance v0, Lpenfix/core/FactoryChargeState$Action;

    const-string v1, "NONE"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryChargeState$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryChargeState$Action;->NONE:Lpenfix/core/FactoryChargeState$Action;

    new-instance v0, Lpenfix/core/FactoryChargeState$Action;

    const-string v1, "WAKE_0505_SPEC"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryChargeState$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryChargeState$Action;->WAKE_0505_SPEC:Lpenfix/core/FactoryChargeState$Action;

    new-instance v0, Lpenfix/core/FactoryChargeState$Action;

    const-string v1, "SLEEP_0503_SPEC"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryChargeState$Action;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryChargeState$Action;->SLEEP_0503_SPEC:Lpenfix/core/FactoryChargeState$Action;

    invoke-static {}, Lpenfix/core/FactoryChargeState$Action;->$values()[Lpenfix/core/FactoryChargeState$Action;

    move-result-object v0

    sput-object v0, Lpenfix/core/FactoryChargeState$Action;->$VALUES:[Lpenfix/core/FactoryChargeState$Action;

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

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/FactoryChargeState$Action;
    .registers 2

    .line 5
    const-class v0, Lpenfix/core/FactoryChargeState$Action;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/FactoryChargeState$Action;

    return-object p0
.end method

.method public static values()[Lpenfix/core/FactoryChargeState$Action;
    .registers 1

    .line 5
    sget-object v0, Lpenfix/core/FactoryChargeState$Action;->$VALUES:[Lpenfix/core/FactoryChargeState$Action;

    invoke-virtual {v0}, [Lpenfix/core/FactoryChargeState$Action;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/FactoryChargeState$Action;

    return-object v0
.end method
