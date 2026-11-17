.class public final enum Lpenfix/core/FactoryCommonJournal$Kind;
.super Ljava/lang/Enum;
.source "FactoryCommonJournal.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryCommonJournal;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Kind"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/FactoryCommonJournal$Kind;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/FactoryCommonJournal$Kind;

.field public static final enum INVALID:Lpenfix/core/FactoryCommonJournal$Kind;

.field public static final enum MISSING:Lpenfix/core/FactoryCommonJournal$Kind;

.field public static final enum VALID:Lpenfix/core/FactoryCommonJournal$Kind;


# direct methods
.method private static synthetic $values()[Lpenfix/core/FactoryCommonJournal$Kind;
    .registers 3

    .line 14
    sget-object v0, Lpenfix/core/FactoryCommonJournal$Kind;->MISSING:Lpenfix/core/FactoryCommonJournal$Kind;

    sget-object v1, Lpenfix/core/FactoryCommonJournal$Kind;->VALID:Lpenfix/core/FactoryCommonJournal$Kind;

    sget-object v2, Lpenfix/core/FactoryCommonJournal$Kind;->INVALID:Lpenfix/core/FactoryCommonJournal$Kind;

    filled-new-array {v0, v1, v2}, [Lpenfix/core/FactoryCommonJournal$Kind;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 14
    new-instance v0, Lpenfix/core/FactoryCommonJournal$Kind;

    const-string v1, "MISSING"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonJournal$Kind;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonJournal$Kind;->MISSING:Lpenfix/core/FactoryCommonJournal$Kind;

    new-instance v0, Lpenfix/core/FactoryCommonJournal$Kind;

    const-string v1, "VALID"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonJournal$Kind;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonJournal$Kind;->VALID:Lpenfix/core/FactoryCommonJournal$Kind;

    new-instance v0, Lpenfix/core/FactoryCommonJournal$Kind;

    const-string v1, "INVALID"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonJournal$Kind;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonJournal$Kind;->INVALID:Lpenfix/core/FactoryCommonJournal$Kind;

    invoke-static {}, Lpenfix/core/FactoryCommonJournal$Kind;->$values()[Lpenfix/core/FactoryCommonJournal$Kind;

    move-result-object v0

    sput-object v0, Lpenfix/core/FactoryCommonJournal$Kind;->$VALUES:[Lpenfix/core/FactoryCommonJournal$Kind;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 14
    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/FactoryCommonJournal$Kind;
    .registers 2

    .line 14
    const-class v0, Lpenfix/core/FactoryCommonJournal$Kind;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/FactoryCommonJournal$Kind;

    return-object p0
.end method

.method public static values()[Lpenfix/core/FactoryCommonJournal$Kind;
    .registers 1

    .line 14
    sget-object v0, Lpenfix/core/FactoryCommonJournal$Kind;->$VALUES:[Lpenfix/core/FactoryCommonJournal$Kind;

    invoke-virtual {v0}, [Lpenfix/core/FactoryCommonJournal$Kind;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/FactoryCommonJournal$Kind;

    return-object v0
.end method
