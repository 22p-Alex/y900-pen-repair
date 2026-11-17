.class public final enum Lpenfix/core/FactoryCommonLifecycle$Screen;
.super Ljava/lang/Enum;
.source "FactoryCommonLifecycle.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryCommonLifecycle;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Screen"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/FactoryCommonLifecycle$Screen;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/FactoryCommonLifecycle$Screen;

.field public static final enum OFF:Lpenfix/core/FactoryCommonLifecycle$Screen;

.field public static final enum ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

.field public static final enum UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;


# direct methods
.method private static synthetic $values()[Lpenfix/core/FactoryCommonLifecycle$Screen;
    .registers 3

    .line 11
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Screen;->OFF:Lpenfix/core/FactoryCommonLifecycle$Screen;

    filled-new-array {v0, v1, v2}, [Lpenfix/core/FactoryCommonLifecycle$Screen;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 11
    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Screen;

    const-string v1, "UNKNOWN"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Screen;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Screen;

    const-string v1, "ON"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Screen;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->ON:Lpenfix/core/FactoryCommonLifecycle$Screen;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Screen;

    const-string v1, "OFF"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Screen;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->OFF:Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-static {}, Lpenfix/core/FactoryCommonLifecycle$Screen;->$values()[Lpenfix/core/FactoryCommonLifecycle$Screen;

    move-result-object v0

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->$VALUES:[Lpenfix/core/FactoryCommonLifecycle$Screen;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 11
    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/FactoryCommonLifecycle$Screen;
    .registers 2

    .line 11
    const-class v0, Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/FactoryCommonLifecycle$Screen;

    return-object p0
.end method

.method public static values()[Lpenfix/core/FactoryCommonLifecycle$Screen;
    .registers 1

    .line 11
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Screen;->$VALUES:[Lpenfix/core/FactoryCommonLifecycle$Screen;

    invoke-virtual {v0}, [Lpenfix/core/FactoryCommonLifecycle$Screen;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/FactoryCommonLifecycle$Screen;

    return-object v0
.end method
