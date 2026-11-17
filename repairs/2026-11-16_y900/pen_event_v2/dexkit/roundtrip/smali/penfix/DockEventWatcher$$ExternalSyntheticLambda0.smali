.class public final synthetic Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/DockEventWatcher;

.field public final synthetic f$1:Ljava/util/function/Consumer;

.field public final synthetic f$2:Ljava/util/function/Consumer;

.field public final synthetic f$3:Ljava/lang/Runnable;

.field public final synthetic f$4:Lpenfix/DockEventWatcher$Notice;


# direct methods
.method public synthetic constructor <init>(Lpenfix/DockEventWatcher;Ljava/util/function/Consumer;Ljava/util/function/Consumer;Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;)V
    .registers 6

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$0:Lpenfix/DockEventWatcher;

    iput-object p2, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$1:Ljava/util/function/Consumer;

    iput-object p3, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$2:Ljava/util/function/Consumer;

    iput-object p4, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$3:Ljava/lang/Runnable;

    iput-object p5, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$4:Lpenfix/DockEventWatcher$Notice;

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 6

    .line 0
    iget-object v0, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$0:Lpenfix/DockEventWatcher;

    iget-object v1, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$1:Ljava/util/function/Consumer;

    iget-object v2, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$2:Ljava/util/function/Consumer;

    iget-object v3, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$3:Ljava/lang/Runnable;

    iget-object v4, p0, Lpenfix/DockEventWatcher$$ExternalSyntheticLambda0;->f$4:Lpenfix/DockEventWatcher$Notice;

    invoke-virtual {v0, v1, v2, v3, v4}, Lpenfix/DockEventWatcher;->lambda$new$2$penfix-DockEventWatcher(Ljava/util/function/Consumer;Ljava/util/function/Consumer;Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;)V

    return-void
.end method
