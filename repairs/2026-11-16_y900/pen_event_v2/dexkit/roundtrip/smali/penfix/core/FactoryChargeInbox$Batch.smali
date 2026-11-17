.class public final Lpenfix/core/FactoryChargeInbox$Batch;
.super Ljava/lang/Object;
.source "FactoryChargeInbox.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryChargeInbox;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Batch"
.end annotation


# instance fields
.field public final events:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Lpenfix/core/FactoryChargeEvent;",
            ">;"
        }
    .end annotation
.end field

.field public final invalidated:Z


# direct methods
.method constructor <init>(ZLjava/util/List;)V
    .registers 3
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(Z",
            "Ljava/util/List<",
            "Lpenfix/core/FactoryChargeEvent;",
            ">;)V"
        }
    .end annotation

    .line 10
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-boolean p1, p0, Lpenfix/core/FactoryChargeInbox$Batch;->invalidated:Z

    iput-object p2, p0, Lpenfix/core/FactoryChargeInbox$Batch;->events:Ljava/util/List;

    return-void
.end method
