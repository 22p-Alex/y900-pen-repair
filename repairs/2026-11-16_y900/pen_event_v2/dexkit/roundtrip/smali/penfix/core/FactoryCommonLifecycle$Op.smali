.class public final enum Lpenfix/core/FactoryCommonLifecycle$Op;
.super Ljava/lang/Enum;
.source "FactoryCommonLifecycle.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryCommonLifecycle;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x4019
    name = "Op"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/FactoryCommonLifecycle$Op;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/FactoryCommonLifecycle$Op;

.field public static final enum ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

.field public static final enum READ_BASE:Lpenfix/core/FactoryCommonLifecycle$Op;

.field public static final enum RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Op;

.field public static final enum RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

.field public static final enum RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

.field public static final enum SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

.field public static final enum VERIFY_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

.field public static final enum VERIFY_RESTORE:Lpenfix/core/FactoryCommonLifecycle$Op;


# direct methods
.method private static synthetic $values()[Lpenfix/core/FactoryCommonLifecycle$Op;
    .registers 8

    .line 12
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->READ_BASE:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Op;->ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Op;->VERIFY_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v3, Lpenfix/core/FactoryCommonLifecycle$Op;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v5, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v6, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v7, Lpenfix/core/FactoryCommonLifecycle$Op;->VERIFY_RESTORE:Lpenfix/core/FactoryCommonLifecycle$Op;

    filled-new-array/range {v0 .. v7}, [Lpenfix/core/FactoryCommonLifecycle$Op;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 12
    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Op;

    const-string v1, "READ_BASE"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Op;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->READ_BASE:Lpenfix/core/FactoryCommonLifecycle$Op;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Op;

    const-string v1, "ENABLE"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Op;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Op;

    const-string v1, "VERIFY_ENABLE"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Op;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->VERIFY_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Op;

    const-string v1, "SCREEN"

    const/4 v2, 0x3

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Op;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Op;

    const-string v1, "RESTORE_ENABLE"

    const/4 v2, 0x4

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Op;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Op;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Op;

    const-string v1, "RESTORE_SCREEN"

    const/4 v2, 0x5

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Op;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Op;

    const-string v1, "RESTORE_CCCD"

    const/4 v2, 0x6

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Op;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Op;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Op;

    const-string v1, "VERIFY_RESTORE"

    const/4 v2, 0x7

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Op;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->VERIFY_RESTORE:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-static {}, Lpenfix/core/FactoryCommonLifecycle$Op;->$values()[Lpenfix/core/FactoryCommonLifecycle$Op;

    move-result-object v0

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->$VALUES:[Lpenfix/core/FactoryCommonLifecycle$Op;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 12
    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/FactoryCommonLifecycle$Op;
    .registers 2

    .line 12
    const-class v0, Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/FactoryCommonLifecycle$Op;

    return-object p0
.end method

.method public static values()[Lpenfix/core/FactoryCommonLifecycle$Op;
    .registers 1

    .line 12
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Op;->$VALUES:[Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-virtual {v0}, [Lpenfix/core/FactoryCommonLifecycle$Op;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/FactoryCommonLifecycle$Op;

    return-object v0
.end method
