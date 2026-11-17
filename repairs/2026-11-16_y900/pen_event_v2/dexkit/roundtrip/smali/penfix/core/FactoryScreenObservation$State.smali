.class public final enum Lpenfix/core/FactoryScreenObservation$State;
.super Ljava/lang/Enum;
.source "FactoryScreenObservation.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryScreenObservation;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "State"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/FactoryScreenObservation$State;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/FactoryScreenObservation$State;

.field public static final enum OFF:Lpenfix/core/FactoryScreenObservation$State;

.field public static final enum ON:Lpenfix/core/FactoryScreenObservation$State;

.field public static final enum UNKNOWN:Lpenfix/core/FactoryScreenObservation$State;


# direct methods
.method private static synthetic $values()[Lpenfix/core/FactoryScreenObservation$State;
    .registers 3

    .line 7
    sget-object v0, Lpenfix/core/FactoryScreenObservation$State;->UNKNOWN:Lpenfix/core/FactoryScreenObservation$State;

    sget-object v1, Lpenfix/core/FactoryScreenObservation$State;->ON:Lpenfix/core/FactoryScreenObservation$State;

    sget-object v2, Lpenfix/core/FactoryScreenObservation$State;->OFF:Lpenfix/core/FactoryScreenObservation$State;

    filled-new-array {v0, v1, v2}, [Lpenfix/core/FactoryScreenObservation$State;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 7
    new-instance v0, Lpenfix/core/FactoryScreenObservation$State;

    const-string v1, "UNKNOWN"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryScreenObservation$State;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryScreenObservation$State;->UNKNOWN:Lpenfix/core/FactoryScreenObservation$State;

    new-instance v0, Lpenfix/core/FactoryScreenObservation$State;

    const-string v1, "ON"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryScreenObservation$State;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryScreenObservation$State;->ON:Lpenfix/core/FactoryScreenObservation$State;

    new-instance v0, Lpenfix/core/FactoryScreenObservation$State;

    const-string v1, "OFF"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryScreenObservation$State;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryScreenObservation$State;->OFF:Lpenfix/core/FactoryScreenObservation$State;

    invoke-static {}, Lpenfix/core/FactoryScreenObservation$State;->$values()[Lpenfix/core/FactoryScreenObservation$State;

    move-result-object v0

    sput-object v0, Lpenfix/core/FactoryScreenObservation$State;->$VALUES:[Lpenfix/core/FactoryScreenObservation$State;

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

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/FactoryScreenObservation$State;
    .registers 2

    .line 7
    const-class v0, Lpenfix/core/FactoryScreenObservation$State;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/FactoryScreenObservation$State;

    return-object p0
.end method

.method public static values()[Lpenfix/core/FactoryScreenObservation$State;
    .registers 1

    .line 7
    sget-object v0, Lpenfix/core/FactoryScreenObservation$State;->$VALUES:[Lpenfix/core/FactoryScreenObservation$State;

    invoke-virtual {v0}, [Lpenfix/core/FactoryScreenObservation$State;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/FactoryScreenObservation$State;

    return-object v0
.end method
