.class public final Lpenfix/protocol/FeedbackWire;
.super Ljava/lang/Object;
.source "FeedbackWire.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/protocol/FeedbackWire$Request;
    }
.end annotation


# static fields
.field public static final CLAIM:I = 0x2

.field public static final MAGIC:I = 0x50454e31

.field public static final MOTION:I = 0x5

.field public static final PROBE:I = 0x1

.field public static final PULSE:I = 0x7

.field public static final RELEASE:I = 0x6

.field public static final SETTINGS_CHANGED:I = 0x8

.field public static final SOCKET:Ljava/lang/String; = "penfix.feedback.v1"

.field public static final SOUND:I = 0x1

.field public static final START:I = 0x3

.field public static final STOP:I = 0x4

.field public static final TAIL:I = 0x4

.field public static final VERSION:I = 0x1

.field public static final VIBRATION:I = 0x2


# direct methods
.method public constructor <init>()V
    .registers 1

    .line 6
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method public static readReply(Ljava/io/DataInputStream;)Z
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 37
    invoke-virtual {p0}, Ljava/io/DataInputStream;->readInt()I

    move-result v0

    const v1, 0x50454e31

    if-ne v0, v1, :cond_13

    invoke-virtual {p0}, Ljava/io/DataInputStream;->readInt()I

    move-result p0

    const/4 v0, 0x1

    if-ne p0, v0, :cond_11

    goto :goto_12

    :cond_11
    const/4 v0, 0x0

    :goto_12
    return v0

    :cond_13
    new-instance p0, Ljava/io/IOException;

    const-string v0, "Reply mismatch"

    invoke-direct {p0, v0}, Ljava/io/IOException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method public static reply(Ljava/io/DataOutputStream;Z)V
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 34
    const v0, 0x50454e31

    invoke-virtual {p0, v0}, Ljava/io/DataOutputStream;->writeInt(I)V

    invoke-virtual {p0, p1}, Ljava/io/DataOutputStream;->writeInt(I)V

    invoke-virtual {p0}, Ljava/io/DataOutputStream;->flush()V

    .line 35
    return-void
.end method
