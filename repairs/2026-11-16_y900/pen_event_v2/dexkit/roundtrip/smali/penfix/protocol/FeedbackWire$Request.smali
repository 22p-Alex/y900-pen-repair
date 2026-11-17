.class public final Lpenfix/protocol/FeedbackWire$Request;
.super Ljava/lang/Object;
.source "FeedbackWire.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lpenfix/protocol/FeedbackWire;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x19
    name = "Request"
.end annotation


# instance fields
.field public final flags:I

.field public final kind:I

.field public final op:I

.field public final sent:J

.field public final sequence:J

.field public final session:J


# direct methods
.method public constructor <init>(IIIJJJ)V
    .registers 10

    .line 15
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 16
    iput p1, p0, Lpenfix/protocol/FeedbackWire$Request;->op:I

    iput p2, p0, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    iput p3, p0, Lpenfix/protocol/FeedbackWire$Request;->flags:I

    iput-wide p4, p0, Lpenfix/protocol/FeedbackWire$Request;->session:J

    iput-wide p6, p0, Lpenfix/protocol/FeedbackWire$Request;->sequence:J

    iput-wide p8, p0, Lpenfix/protocol/FeedbackWire$Request;->sent:J

    .line 17
    return-void
.end method

.method public static read(Ljava/io/DataInputStream;)Lpenfix/protocol/FeedbackWire$Request;
    .registers 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 29
    invoke-virtual {p0}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    const v1, 0x50454e31

    if-ne v0, v1, :cond_2f

    invoke-virtual {p0}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    const/4 v1, 0x1

    if-ne v0, v1, :cond_2f

    .line 30
    new-instance v0, Lpenfix/protocol/FeedbackWire$Request;

    invoke-virtual {p0}, Ljava/io/DataInputStream;->readInt()I

    move-result v3

    invoke-virtual {p0}, Ljava/io/DataInputStream;->readInt()I

    move-result v4

    invoke-virtual {p0}, Ljava/io/DataInputStream;->readInt()I

    move-result v5

    invoke-virtual {p0}, Ljava/io/DataInputStream;->readLong()J

    move-result-wide v6

    invoke-virtual {p0}, Ljava/io/DataInputStream;->readLong()J

    move-result-wide v8

    invoke-virtual {p0}, Ljava/io/DataInputStream;->readLong()J

    move-result-wide v10

    move-object v2, v0

    invoke-direct/range {v2 .. v11}, Lpenfix/protocol/FeedbackWire$Request;-><init>(IIIJJJ)V

    return-object v0

    .line 29
    :cond_2f
    new-instance p0, Ljava/io/IOException;

    const-string v0, "Protocol mismatch"

    invoke-direct {p0, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method


# virtual methods
.method public valid(J)Z
    .registers 10

    .line 19
    iget v0, p0, Lpenfix/protocol/FeedbackWire$Request;->op:I

    const/4 v1, 0x1

    if-lt v0, v1, :cond_53

    iget v0, p0, Lpenfix/protocol/FeedbackWire$Request;->op:I

    const/16 v2, 0x8

    if-gt v0, v2, :cond_53

    iget v0, p0, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    const/4 v3, -0x1

    if-lt v0, v3, :cond_53

    iget v0, p0, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    if-gt v0, v2, :cond_53

    iget v0, p0, Lpenfix/protocol/FeedbackWire$Request;->flags:I

    and-int/lit8 v0, v0, -0x8

    if-nez v0, :cond_53

    iget-wide v3, p0, Lpenfix/protocol/FeedbackWire$Request;->session:J

    const-wide/16 v5, 0x0

    cmp-long v0, v3, v5

    if-lez v0, :cond_53

    iget-wide v3, p0, Lpenfix/protocol/FeedbackWire$Request;->sequence:J

    cmp-long v0, v3, v5

    if-lez v0, :cond_53

    iget-wide v3, p0, Lpenfix/protocol/FeedbackWire$Request;->sent:J

    cmp-long v0, v3, v5

    if-ltz v0, :cond_53

    iget-wide v3, p0, Lpenfix/protocol/FeedbackWire$Request;->sent:J

    cmp-long v0, v3, p1

    if-gtz v0, :cond_53

    iget-wide v3, p0, Lpenfix/protocol/FeedbackWire$Request;->sent:J

    sub-long/2addr p1, v3

    const-wide/16 v3, 0x3e8

    cmp-long p1, p1, v3

    if-gtz p1, :cond_53

    iget p1, p0, Lpenfix/protocol/FeedbackWire$Request;->op:I

    const/4 p2, 0x3

    if-ne p1, p2, :cond_46

    iget p1, p0, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    if-ltz p1, :cond_53

    :cond_46
    iget p1, p0, Lpenfix/protocol/FeedbackWire$Request;->op:I

    if-ne p1, v2, :cond_52

    iget p1, p0, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    if-nez p1, :cond_53

    iget p1, p0, Lpenfix/protocol/FeedbackWire$Request;->flags:I

    if-nez p1, :cond_53

    :cond_52
    goto :goto_54

    :cond_53
    const/4 v1, 0x0

    :goto_54
    return v1
.end method

.method public write(Ljava/io/DataOutputStream;)V
    .registers 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 25
    const v0, 0x50454e31

    invoke-virtual {p1, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    const/4 v0, 0x1

    invoke-virtual {p1, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    iget v0, p0, Lpenfix/protocol/FeedbackWire$Request;->op:I

    invoke-virtual {p1, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    iget v0, p0, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    invoke-virtual {p1, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    iget v0, p0, Lpenfix/protocol/FeedbackWire$Request;->flags:I

    invoke-virtual {p1, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    .line 26
    iget-wide v0, p0, Lpenfix/protocol/FeedbackWire$Request;->session:J

    invoke-virtual {p1, v0, v1}, Ljava/io/DataOutputStream;->writeLong(J)V

    iget-wide v0, p0, Lpenfix/protocol/FeedbackWire$Request;->sequence:J

    invoke-virtual {p1, v0, v1}, Ljava/io/DataOutputStream;->writeLong(J)V

    iget-wide v0, p0, Lpenfix/protocol/FeedbackWire$Request;->sent:J

    invoke-virtual {p1, v0, v1}, Ljava/io/DataOutputStream;->writeLong(J)V

    invoke-virtual {p1}, Ljava/io/DataOutputStream;->flush()V

    .line 27
    return-void
.end method
