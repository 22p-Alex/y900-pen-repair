.class public final synthetic Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/lang/Runnable;


# instance fields
.field public final synthetic f$0:Lpenfix/GestureDispatcher;

.field public final synthetic f$1:Z

.field public final synthetic f$2:I

.field public final synthetic f$3:J

.field public final synthetic f$4:Ljava/lang/String;

.field public final synthetic f$5:Ljava/lang/String;

.field public final synthetic f$6:I


# direct methods
.method public synthetic constructor <init>(Lpenfix/GestureDispatcher;ZIJLjava/lang/String;Ljava/lang/String;I)V
    .registers 9

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$0:Lpenfix/GestureDispatcher;

    iput-boolean p2, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$1:Z

    iput p3, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$2:I

    iput-wide p4, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$3:J

    iput-object p6, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$4:Ljava/lang/String;

    iput-object p7, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$5:Ljava/lang/String;

    iput p8, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$6:I

    return-void
.end method


# virtual methods
.method public final run()V
    .registers 9

    .line 0
    iget-object v0, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$0:Lpenfix/GestureDispatcher;

    iget-boolean v1, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$1:Z

    iget v2, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$2:I

    iget-wide v3, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$3:J

    iget-object v5, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$4:Ljava/lang/String;

    iget-object v6, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$5:Ljava/lang/String;

    iget v7, p0, Lpenfix/GestureDispatcher$$ExternalSyntheticLambda1;->f$6:I

    invoke-virtual/range {v0 .. v7}, Lpenfix/GestureDispatcher;->lambda$input$1$penfix-GestureDispatcher(ZIJLjava/lang/String;Ljava/lang/String;I)V

    return-void
.end method
