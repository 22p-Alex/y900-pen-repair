.class public final Lpenfix/core/FactoryIdentityJournal$Snapshot;
.super Ljava/lang/Object;
.source "FactoryIdentityJournal.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/core/FactoryIdentityJournal;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Snapshot"
.end annotation


# instance fields
.field public final boot:Ljava/lang/String;

.field public final event:Lpenfix/core/FactoryChargeEvent;

.field public final sequence:J


# direct methods
.method constructor <init>(Ljava/lang/String;JLpenfix/core/FactoryChargeEvent;)V
    .registers 5

    .line 12
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->boot:Ljava/lang/String;

    iput-wide p2, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->sequence:J

    iput-object p4, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    return-void
.end method


# virtual methods
.method public encode()Ljava/lang/String;
    .registers 5

    .line 14
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "PEN_IDENTITY_V1\n"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->boot:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "\n"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v2, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->sequence:J

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    iget-wide v2, v2, Lpenfix/core/FactoryChargeEvent;->sequence:J

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    iget v2, v2, Lpenfix/core/FactoryChargeEvent;->level:I

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    iget v2, v2, Lpenfix/core/FactoryChargeEvent;->type:I

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    iget-object v2, v2, Lpenfix/core/FactoryChargeEvent;->mac:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lpenfix/core/FactoryIdentityJournal$Snapshot;->event:Lpenfix/core/FactoryChargeEvent;

    iget-object v2, v2, Lpenfix/core/FactoryChargeEvent;->charging:Ljava/lang/String;

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 15
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    # invokes: Lpenfix/core/FactoryIdentityJournal;->digest(Ljava/lang/String;)Ljava/lang/String;
    invoke-static {v0}, Lpenfix/core/FactoryIdentityJournal;->access$000(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    return-object v0
.end method
