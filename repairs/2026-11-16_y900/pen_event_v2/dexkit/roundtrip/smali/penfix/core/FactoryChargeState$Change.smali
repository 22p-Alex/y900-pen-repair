.class public final Lpenfix/core/FactoryChargeState$Change;
.super Ljava/lang/Object;
.source "FactoryChargeState.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryChargeState;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Change"
.end annotation


# instance fields
.field public final action:Lpenfix/core/FactoryChargeState$Action;

.field public final event:Lpenfix/core/FactoryChargeEvent;

.field public final previousIdentity:Ljava/lang/String;


# direct methods
.method constructor <init>(Lpenfix/core/FactoryChargeEvent;Ljava/lang/String;Lpenfix/core/FactoryChargeState$Action;)V
    .registers 4

    .line 8
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/core/FactoryChargeState$Change;->event:Lpenfix/core/FactoryChargeEvent;

    iput-object p2, p0, Lpenfix/core/FactoryChargeState$Change;->previousIdentity:Ljava/lang/String;

    iput-object p3, p0, Lpenfix/core/FactoryChargeState$Change;->action:Lpenfix/core/FactoryChargeState$Action;

    return-void
.end method
