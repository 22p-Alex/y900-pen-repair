.class public final synthetic Lpenfix/PenFeedback$$ExternalSyntheticLambda3;
.super Ljava/lang/Object;
.source "D8$$SyntheticClass"

# interfaces
.implements Ljava/util/function/Predicate;


# direct methods
.method public synthetic constructor <init>()V
    .registers 1

    .line 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public final test(Ljava/lang/Object;)Z
    .registers 2

    .line 0
    check-cast p1, Lpenfix/PenFeedback$Write;

    invoke-static {p1}, Lpenfix/PenFeedback;->lambda$pruneEffects$15(Lpenfix/PenFeedback$Write;)Z

    move-result p1

    return p1
.end method
