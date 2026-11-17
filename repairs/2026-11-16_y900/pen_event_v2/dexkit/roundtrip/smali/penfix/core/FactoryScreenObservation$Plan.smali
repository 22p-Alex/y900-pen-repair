.class public final Lpenfix/core/FactoryScreenObservation$Plan;
.super Ljava/lang/Object;
.source "FactoryScreenObservation.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryScreenObservation;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Plan"
.end annotation


# instance fields
.field public final expiry:J


# direct methods
.method private constructor <init>(J)V
    .registers 3

    .line 10
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-wide p1, p0, Lpenfix/core/FactoryScreenObservation$Plan;->expiry:J

    return-void
.end method

.method synthetic constructor <init>(JLpenfix/core/FactoryScreenObservation$1;)V
    .registers 4

    .line 8
    invoke-direct {p0, p1, p2}, Lpenfix/core/FactoryScreenObservation$Plan;-><init>(J)V

    return-void
.end method
