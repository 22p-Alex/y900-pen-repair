.class public final synthetic Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Lpenfix/core/RecoverableService$Call;


# instance fields
.field public final synthetic f$0:Lpenfix/RomBluetooth;

.field public final synthetic f$1:Ljava/lang/reflect/Method;

.field public final synthetic f$2:Ljava/lang/reflect/Method;

.field public final synthetic f$3:[Lpenfix/RomBluetooth$Transport;


# direct methods
.method public synthetic constructor <init>(Lpenfix/RomBluetooth;Ljava/lang/reflect/Method;Ljava/lang/reflect/Method;[Lpenfix/RomBluetooth$Transport;)V
    .registers 5

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;->f$0:Lpenfix/RomBluetooth;

    iput-object p2, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;->f$1:Ljava/lang/reflect/Method;

    iput-object p3, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;->f$2:Ljava/lang/reflect/Method;

    iput-object p4, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;->f$3:[Lpenfix/RomBluetooth$Transport;

    return-void
.end method


# virtual methods
.method public final run(Ljava/lang/Object;)I
    .registers 6

    .line 0
    iget-object v0, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;->f$0:Lpenfix/RomBluetooth;

    iget-object v1, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;->f$1:Ljava/lang/reflect/Method;

    iget-object v2, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;->f$2:Ljava/lang/reflect/Method;

    iget-object v3, p0, Lpenfix/RomBluetooth$$ExternalSyntheticLambda2;->f$3:[Lpenfix/RomBluetooth$Transport;

    invoke-virtual {v0, v1, v2, v3, p1}, Lpenfix/RomBluetooth;->lambda$transport$3$penfix-RomBluetooth(Ljava/lang/reflect/Method;Ljava/lang/reflect/Method;[Lpenfix/RomBluetooth$Transport;Ljava/lang/Object;)I

    move-result p1

    return p1
.end method
