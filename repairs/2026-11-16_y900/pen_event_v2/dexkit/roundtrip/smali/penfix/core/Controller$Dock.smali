.class public final enum Lpenfix/core/Controller$Dock;
.super Ljava/lang/Enum;
.source "Controller.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/Controller;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Dock"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/Controller$Dock;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/Controller$Dock;

.field public static final enum DOCKED:Lpenfix/core/Controller$Dock;

.field public static final enum UNDOCKED:Lpenfix/core/Controller$Dock;

.field public static final enum UNKNOWN:Lpenfix/core/Controller$Dock;


# direct methods
.method private static synthetic $values()[Lpenfix/core/Controller$Dock;
    .registers 3

    .line 5
    sget-object v0, Lpenfix/core/Controller$Dock;->UNKNOWN:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    sget-object v2, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    filled-new-array {v0, v1, v2}, [Lpenfix/core/Controller$Dock;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 5
    new-instance v0, Lpenfix/core/Controller$Dock;

    const-string v1, "UNKNOWN"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Dock;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Dock;->UNKNOWN:Lpenfix/core/Controller$Dock;

    new-instance v0, Lpenfix/core/Controller$Dock;

    const-string v1, "DOCKED"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Dock;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    new-instance v0, Lpenfix/core/Controller$Dock;

    const-string v1, "UNDOCKED"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/Controller$Dock;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    invoke-static {}, Lpenfix/core/Controller$Dock;->$values()[Lpenfix/core/Controller$Dock;

    move-result-object v0

    sput-object v0, Lpenfix/core/Controller$Dock;->$VALUES:[Lpenfix/core/Controller$Dock;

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

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/Controller$Dock;
    .registers 2

    .line 5
    const-class v0, Lpenfix/core/Controller$Dock;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/Controller$Dock;

    return-object p0
.end method

.method public static values()[Lpenfix/core/Controller$Dock;
    .registers 1

    .line 5
    sget-object v0, Lpenfix/core/Controller$Dock;->$VALUES:[Lpenfix/core/Controller$Dock;

    invoke-virtual {v0}, [Lpenfix/core/Controller$Dock;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/Controller$Dock;

    return-object v0
.end method
