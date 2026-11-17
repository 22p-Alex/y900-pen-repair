.class final enum Lpenfix/core/FactoryCommonLifecycle$Phase;
.super Ljava/lang/Enum;
.source "FactoryCommonLifecycle.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryCommonLifecycle;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x401a
    name = "Phase"
.end annotation

.annotation system Ldalvik/annotation/Signature;
    value = {
        "Ljava/lang/Enum<",
        "Lpenfix/core/FactoryCommonLifecycle$Phase;",
        ">;"
    }
.end annotation


# static fields
.field private static final synthetic $VALUES:[Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum BASE:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum DONE:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum NEW:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum RESTORE_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum RESTORE_VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum SCREEN_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

.field public static final enum VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;


# direct methods
.method private static synthetic $values()[Lpenfix/core/FactoryCommonLifecycle$Phase;
    .registers 13

    .line 33
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->NEW:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v1, Lpenfix/core/FactoryCommonLifecycle$Phase;->BASE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v2, Lpenfix/core/FactoryCommonLifecycle$Phase;->ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v3, Lpenfix/core/FactoryCommonLifecycle$Phase;->VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v4, Lpenfix/core/FactoryCommonLifecycle$Phase;->READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v5, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v6, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v7, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v8, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v9, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v10, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v11, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    sget-object v12, Lpenfix/core/FactoryCommonLifecycle$Phase;->DONE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    filled-new-array/range {v0 .. v12}, [Lpenfix/core/FactoryCommonLifecycle$Phase;

    move-result-object v0

    return-object v0
.end method

.method static constructor <clinit>()V
    .registers 3

    .line 33
    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "NEW"

    const/4 v2, 0x0

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->NEW:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "BASE"

    const/4 v2, 0x1

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->BASE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "ENABLE"

    const/4 v2, 0x2

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "VERIFY"

    const/4 v2, 0x3

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "READY"

    const/4 v2, 0x4

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->READY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "SCREEN"

    const/4 v2, 0x5

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "SCREEN_REPLY"

    const/4 v2, 0x6

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->SCREEN_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "RESTORE_ENABLE"

    const/4 v2, 0x7

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_ENABLE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "RESTORE_SCREEN"

    const/16 v2, 0x8

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "RESTORE_REPLY"

    const/16 v2, 0x9

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_REPLY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "RESTORE_CCCD"

    const/16 v2, 0xa

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_CCCD:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "RESTORE_VERIFY"

    const/16 v2, 0xb

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->RESTORE_VERIFY:Lpenfix/core/FactoryCommonLifecycle$Phase;

    new-instance v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    const-string v1, "DONE"

    const/16 v2, 0xc

    invoke-direct {v0, v1, v2}, Lpenfix/core/FactoryCommonLifecycle$Phase;-><init>(Ljava/lang/String;I)V

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->DONE:Lpenfix/core/FactoryCommonLifecycle$Phase;

    invoke-static {}, Lpenfix/core/FactoryCommonLifecycle$Phase;->$values()[Lpenfix/core/FactoryCommonLifecycle$Phase;

    move-result-object v0

    sput-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->$VALUES:[Lpenfix/core/FactoryCommonLifecycle$Phase;

    return-void
.end method

.method private constructor <init>(Ljava/lang/String;I)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 33
    invoke-direct {p0, p1, p2}, Ljava/lang/Enum;-><init>(Ljava/lang/String;I)V

    return-void
.end method

.method public static valueOf(Ljava/lang/String;)Lpenfix/core/FactoryCommonLifecycle$Phase;
    .registers 2

    .line 33
    const-class v0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    invoke-static {v0, p0}, Ljava/lang/Enum;->valueOf(Ljava/lang/Class;Ljava/lang/String;)Ljava/lang/Enum;

    move-result-object p0

    check-cast p0, Lpenfix/core/FactoryCommonLifecycle$Phase;

    return-object p0
.end method

.method public static values()[Lpenfix/core/FactoryCommonLifecycle$Phase;
    .registers 1

    .line 33
    sget-object v0, Lpenfix/core/FactoryCommonLifecycle$Phase;->$VALUES:[Lpenfix/core/FactoryCommonLifecycle$Phase;

    invoke-virtual {v0}, [Lpenfix/core/FactoryCommonLifecycle$Phase;->clone()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lpenfix/core/FactoryCommonLifecycle$Phase;

    return-object v0
.end method
