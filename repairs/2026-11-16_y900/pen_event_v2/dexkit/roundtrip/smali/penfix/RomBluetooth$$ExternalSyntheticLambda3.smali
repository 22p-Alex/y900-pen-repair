.class public final synthetic Lpenfix/RomBluetooth$$ExternalSyntheticLambda3;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Lpenfix/core/RecoverableService$Call;


# instance fields
.field public final synthetic f$0:Lpenfix/RomBluetooth;

.field public final synthetic f$1:Ljava/lang/reflect/Method;


# direct methods
.method public synthetic constructor <init>(Lpenfix/RomBluetooth;Ljava/lang/reflect/Method;)V
    .registers 3

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda3;->f$0:Lpenfix/RomBluetooth;

    iput-object p2, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda3;->f$1:Ljava/lang/reflect/Method;

    return-void
.end method


# virtual methods
.method public final run(Ljava/lang/Object;)I
    .registers 4

    .line 0
    iget-object v0, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda3;->f$0:Lpenfix/RomBluetooth;

    iget-object v1, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda3;->f$1:Ljava/lang/reflect/Method;

    invoke-virtual {v0, v1, p1}, Lpenfix/RomBluetooth;->lambda$handle$2$penfix-RomBluetooth(Ljava/lang/reflect/Method;Ljava/lang/Object;)I

    move-result p1

    return p1
.end method
