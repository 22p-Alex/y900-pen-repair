.class public final Lpenfix/core/FactoryCommonJournal$Loaded;
.super Ljava/lang/Object;
.source "FactoryCommonJournal.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryCommonJournal;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Loaded"
.end annotation


# instance fields
.field public final kind:Lpenfix/core/FactoryCommonJournal$Kind;

.field public final value:Lpenfix/core/FactoryCommonLifecycle$Pending;


# direct methods
.method constructor <init>(Lpenfix/core/FactoryCommonJournal$Kind;Lpenfix/core/FactoryCommonLifecycle$Pending;)V
    .registers 3

    .line 15
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    iput-object p2, p0, Lpenfix/core/FactoryCommonJournal$Loaded;->value:Lpenfix/core/FactoryCommonLifecycle$Pending;

    return-void
.end method
