.class public final Llocal/penfix/compat/FeedbackPolicy$Owners;
.super Ljava/lang/Object;
.source "FeedbackPolicy.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Llocal/penfix/compat/FeedbackPolicy;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Owners"
.end annotation


# instance fields
.field private final clients:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/Integer;",
            "Llocal/penfix/compat/FeedbackPolicy$Lease;",
            ">;"
        }
    .end annotation
.end field

.field public current:Llocal/penfix/compat/FeedbackPolicy$Lease;

.field public uid:I


# direct methods
.method public constructor <init>()V
    .registers 2

    .line 46
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 47
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Llocal/penfix/compat/FeedbackPolicy$Owners;->clients:Ljava/util/Map;

    .line 48
    new-instance v0, Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-direct {v0}, Llocal/penfix/compat/FeedbackPolicy$Lease;-><init>()V

    iput-object v0, p0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    .line 49
    const/4 v0, -0x1

    iput v0, p0, Llocal/penfix/compat/FeedbackPolicy$Owners;->uid:I

    return-void
.end method


# virtual methods
.method public accept(IJJJJZ)Z
    .registers 25

    .line 51
    move-object v0, p0

    move v1, p1

    const/4 v12, 0x0

    if-ltz v1, :cond_59

    if-nez p10, :cond_c

    iget v2, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->uid:I

    if-eq v1, v2, :cond_c

    goto :goto_59

    .line 52
    :cond_c
    iget-object v2, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->clients:Ljava/util/Map;

    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-interface {v2, v3}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Llocal/penfix/compat/FeedbackPolicy$Lease;

    .line 53
    if-nez v2, :cond_2e

    .line 54
    if-eqz p10, :cond_2d

    iget-object v2, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->clients:Ljava/util/Map;

    invoke-interface {v2}, Ljava/util/Map;->size()I

    move-result v2

    const/4 v3, 0x2

    if-lt v2, v3, :cond_26

    goto :goto_2d

    .line 55
    :cond_26
    new-instance v2, Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-direct {v2}, Llocal/penfix/compat/FeedbackPolicy$Lease;-><init>()V

    move-object v13, v2

    goto :goto_2f

    .line 54
    :cond_2d
    :goto_2d
    return v12

    .line 53
    :cond_2e
    move-object v13, v2

    .line 57
    :goto_2f
    move-object v2, v13

    move-wide/from16 v3, p2

    move-wide/from16 v5, p4

    move-wide/from16 v7, p6

    move-wide/from16 v9, p8

    move/from16 v11, p10

    invoke-virtual/range {v2 .. v11}, Llocal/penfix/compat/FeedbackPolicy$Lease;->accept(JJJJZ)Z

    move-result v2

    if-nez v2, :cond_41

    return v12

    .line 58
    :cond_41
    iget-object v2, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->clients:Ljava/util/Map;

    invoke-static {p1}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v3

    invoke-interface {v2, v3, v13}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 59
    iget v2, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->uid:I

    if-eq v1, v2, :cond_57

    iget-object v2, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v2}, Llocal/penfix/compat/FeedbackPolicy$Lease;->release()V

    iput-object v13, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iput v1, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->uid:I

    .line 60
    :cond_57
    const/4 v1, 0x1

    return v1

    .line 51
    :cond_59
    :goto_59
    return v12
.end method
