.class final Lpenfix/PenFeedback;
.super Ljava/lang/Object;
.source "PenFeedback.java"

# interfaces
.implements Ljava/lang/AutoCloseable;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/PenFeedback$Wake;,
        Lpenfix/PenFeedback$Write;
    }
.end annotation


# static fields
.field private static final CCC:Ljava/util/UUID;

.field private static final CONT:Ljava/util/UUID;

.field private static final IMPACT:Ljava/util/UUID;

.field private static final INFO:Ljava/util/UUID;

.field private static final REQUEST:Ljava/util/UUID;

.field private static final SERVICE:Ljava/util/UUID;

.field private static final SWITCH:Ljava/util/UUID;

.field private static final WAKE_CHARACTER:Ljava/util/UUID;

.field private static final WAKE_SERVICE:Ljava/util/UUID;

.field private static final ZERO:[B


# instance fields
.field private active:Lpenfix/PenFeedback$Write;

.field private attempts:I

.field private blockedUntil:J

.field private final bt:Lpenfix/RomBluetooth;

.field private final callback:Landroid/bluetooth/BluetoothGattCallback;

.field private closeRevision:J

.field private volatile closed:Z

.field private common:Lpenfix/core/FactoryCommonLifecycle;

.field private commonAttempted:Z

.field private final commonJournal:Lpenfix/core/FactoryCommonJournal;

.field private commonRecovering:Z

.field private commonSession:J

.field private commonTimerRevision:J

.field private connectRevision:J

.field private continuous:Landroid/bluetooth/BluetoothGattCharacteristic;

.field private volatile controlPermitted:Z

.field private desired:[B

.field private volatile factoryDeepSleep:Z

.field private volatile factoryIdentity:Z

.field private feedbackDemand:Z

.field private gatt:Landroid/bluetooth/BluetoothGatt;

.field private gattClosing:Z

.field private globalSound:Z

.field private globalVibration:Z

.field private final goodnotesUid:I

.field final handler:Landroid/os/Handler;

.field private hardClosing:Z

.field private hostTargetOrigin:Ljava/lang/String;

.field private hostTargetPending:Z

.field private idleDeadline:J

.field private idleRevision:J

.field private impact:Landroid/bluetooth/BluetoothGattCharacteristic;

.field private initializing:Z

.field private level:I

.field private nativeAwake:Z

.field private final notesUid:I

.field private ownerDeadline:J

.field private final owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

.field private pendingPulse:[B

.field private pendingRecord:Lpenfix/core/FactoryCommonLifecycle$Pending;

.field private volatile permitted:Z

.field private preparingWake:Lpenfix/PenFeedback$Wake;

.field private pulseUntil:J

.field private final queue:Ljava/util/ArrayDeque;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/ArrayDeque<",
            "Lpenfix/PenFeedback$Write;",
            ">;"
        }
    .end annotation
.end field

.field private ready:Z

.field private final root:Ljava/nio/file/Path;

.field private volatile screenAwake:Z

.field private final selectedHid:Ljava/util/function/BooleanSupplier;

.field private servicesReady:Z

.field private shutdownDone:Ljava/util/concurrent/CountDownLatch;

.field private strokeRevision:J

.field private final thread:Landroid/os/HandlerThread;

.field private wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

.field private wakeHoldDeadline:J

.field private wakeHoldFactory:Z

.field private wakeHoldRevision:J

.field private wakeHoldToken:J

.field private wakeRequest:Lpenfix/PenFeedback$Wake;

.field private final watchdog:Ljava/lang/Runnable;

.field private watching:Z

.field private writeRevision:J


# direct methods
.method static constructor <clinit>()V
    .registers 1

    .line 18
    const/4 v0, 0x0

    invoke-static {v0}, Lpenfix/PenFeedback;->id(I)Ljava/util/UUID;

    move-result-object v0

    sput-object v0, Lpenfix/PenFeedback;->SERVICE:Ljava/util/UUID;

    const/4 v0, 0x6

    invoke-static {v0}, Lpenfix/PenFeedback;->id(I)Ljava/util/UUID;

    move-result-object v0

    sput-object v0, Lpenfix/PenFeedback;->CONT:Ljava/util/UUID;

    const/16 v0, 0x8

    invoke-static {v0}, Lpenfix/PenFeedback;->id(I)Ljava/util/UUID;

    move-result-object v0

    sput-object v0, Lpenfix/PenFeedback;->IMPACT:Ljava/util/UUID;

    const/4 v0, 0x2

    invoke-static {v0}, Lpenfix/PenFeedback;->id(I)Ljava/util/UUID;

    move-result-object v0

    sput-object v0, Lpenfix/PenFeedback;->REQUEST:Ljava/util/UUID;

    const/16 v0, 0xa

    invoke-static {v0}, Lpenfix/PenFeedback;->id(I)Ljava/util/UUID;

    move-result-object v0

    sput-object v0, Lpenfix/PenFeedback;->INFO:Ljava/util/UUID;

    const/16 v0, 0xe

    invoke-static {v0}, Lpenfix/PenFeedback;->id(I)Ljava/util/UUID;

    move-result-object v0

    sput-object v0, Lpenfix/PenFeedback;->SWITCH:Ljava/util/UUID;

    .line 19
    const-string v0, "00002902-0000-1000-8000-00805f9b34fb"

    invoke-static {v0}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;

    move-result-object v0

    sput-object v0, Lpenfix/PenFeedback;->CCC:Ljava/util/UUID;

    .line 20
    const-string v0, "0000fe40-cc7a-482a-984a-7f2ed5b3e512"

    invoke-static {v0}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;

    move-result-object v0

    sput-object v0, Lpenfix/PenFeedback;->WAKE_SERVICE:Ljava/util/UUID;

    .line 21
    const-string v0, "0000fe41-cc7a-482a-984a-7f2ed5b3e512"

    invoke-static {v0}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;

    move-result-object v0

    sput-object v0, Lpenfix/PenFeedback;->WAKE_CHARACTER:Ljava/util/UUID;

    .line 22
    const/4 v0, 0x4

    new-array v0, v0, [B

    fill-array-data v0, :array_4e

    sput-object v0, Lpenfix/PenFeedback;->ZERO:[B

    return-void

    :array_4e
    .array-data 1
        0x0t
        0x0t
        0x0t
        0x0t
    .end array-data
.end method

.method constructor <init>(Lpenfix/RomBluetooth;Ljava/nio/file/Path;Ljava/util/function/BooleanSupplier;)V
    .registers 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 74
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 27
    new-instance v0, Llocal/penfix/compat/FeedbackPolicy$Owners;

    invoke-direct {v0}, Llocal/penfix/compat/FeedbackPolicy$Owners;-><init>()V

    iput-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    .line 29
    new-instance v0, Ljava/util/ArrayDeque;

    invoke-direct {v0}, Ljava/util/ArrayDeque;-><init>()V

    iput-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    .line 35
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    iput-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldDeadline:J

    .line 39
    const/4 v2, 0x1

    iput-boolean v2, p0, Lpenfix/PenFeedback;->permitted:Z

    .line 42
    iput-wide v0, p0, Lpenfix/PenFeedback;->idleDeadline:J

    iput-wide v0, p0, Lpenfix/PenFeedback;->ownerDeadline:J

    .line 49
    const-string v0, "NONE"

    iput-object v0, p0, Lpenfix/PenFeedback;->hostTargetOrigin:Ljava/lang/String;

    .line 53
    iput-boolean v2, p0, Lpenfix/PenFeedback;->globalVibration:Z

    iput-boolean v2, p0, Lpenfix/PenFeedback;->globalSound:Z

    .line 54
    const/4 v0, 0x5

    iput v0, p0, Lpenfix/PenFeedback;->level:I

    .line 55
    new-instance v0, Lpenfix/PenFeedback$$ExternalSyntheticLambda8;

    invoke-direct {v0, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda8;-><init>(Lpenfix/PenFeedback;)V

    iput-object v0, p0, Lpenfix/PenFeedback;->watchdog:Ljava/lang/Runnable;

    .line 302
    new-instance v0, Lpenfix/PenFeedback$1;

    invoke-direct {v0, p0}, Lpenfix/PenFeedback$1;-><init>(Lpenfix/PenFeedback;)V

    iput-object v0, p0, Lpenfix/PenFeedback;->callback:Landroid/bluetooth/BluetoothGattCallback;

    .line 75
    iput-object p1, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    iput-object p2, p0, Lpenfix/PenFeedback;->root:Ljava/nio/file/Path;

    iput-object p3, p0, Lpenfix/PenFeedback;->selectedHid:Ljava/util/function/BooleanSupplier;

    .line 76
    new-instance p3, Lpenfix/core/FactoryCommonJournal;

    const-string v0, "common-restore.pending"

    invoke-interface {p2, v0}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object p2

    invoke-direct {p3, p2}, Lpenfix/core/FactoryCommonJournal;-><init>(Ljava/nio/file/Path;)V

    iput-object p3, p0, Lpenfix/PenFeedback;->commonJournal:Lpenfix/core/FactoryCommonJournal;

    .line 77
    iget-object p2, p1, Lpenfix/RomBluetooth;->context:Landroid/content/Context;

    invoke-virtual {p2}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object p2

    const-string p3, "com.coloros.note"

    const/4 v0, 0x0

    invoke-virtual {p2, p3, v0}, Landroid/content/pm/PackageManager;->getApplicationInfo(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;

    move-result-object p2

    iget p2, p2, Landroid/content/pm/ApplicationInfo;->uid:I

    iput p2, p0, Lpenfix/PenFeedback;->notesUid:I

    .line 78
    iget-object p1, p1, Lpenfix/RomBluetooth;->context:Landroid/content/Context;

    invoke-virtual {p1}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object p1

    const-string p2, "com.goodnotesapp"

    invoke-virtual {p1, p2, v0}, Landroid/content/pm/PackageManager;->getApplicationInfo(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;

    move-result-object p1

    iget p1, p1, Landroid/content/pm/ApplicationInfo;->uid:I

    iput p1, p0, Lpenfix/PenFeedback;->goodnotesUid:I

    .line 79
    new-instance p1, Landroid/os/HandlerThread;

    const-string p2, "pen-gatt-owner"

    invoke-direct {p1, p2}, Landroid/os/HandlerThread;-><init>(Ljava/lang/String;)V

    iput-object p1, p0, Lpenfix/PenFeedback;->thread:Landroid/os/HandlerThread;

    iget-object p1, p0, Lpenfix/PenFeedback;->thread:Landroid/os/HandlerThread;

    invoke-virtual {p1}, Landroid/os/HandlerThread;->start()V

    new-instance p1, Landroid/os/Handler;

    iget-object p2, p0, Lpenfix/PenFeedback;->thread:Landroid/os/HandlerThread;

    invoke-virtual {p2}, Landroid/os/HandlerThread;->getLooper()Landroid/os/Looper;

    move-result-object p2

    invoke-direct {p1, p2}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object p1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    .line 80
    invoke-virtual {p0}, Lpenfix/PenFeedback;->refreshSettings()V

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "START unified=1 common=1 notesUid="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget p2, p0, Lpenfix/PenFeedback;->notesUid:I

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " goodnotesUid="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget p2, p0, Lpenfix/PenFeedback;->goodnotesUid:I

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " pending="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Lpenfix/PenFeedback;->commonJournal:Lpenfix/core/FactoryCommonJournal;

    invoke-virtual {p2}, Lpenfix/core/FactoryCommonJournal;->load()Lpenfix/core/FactoryCommonJournal$Loaded;

    move-result-object p2

    iget-object p2, p2, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 81
    return-void
.end method

.method static synthetic access$000(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGatt;
    .registers 1

    .line 17
    iget-object p0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    return-object p0
.end method

.method static synthetic access$100(Lpenfix/PenFeedback;Ljava/lang/String;)V
    .registers 2

    .line 17
    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$1000(Lpenfix/PenFeedback;I)V
    .registers 2

    .line 17
    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->done(I)V

    return-void
.end method

.method static synthetic access$1100(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V
    .registers 6

    .line 17
    invoke-direct/range {p0 .. p5}, Lpenfix/PenFeedback;->observedRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V

    return-void
.end method

.method static synthetic access$1200(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;[B)V
    .registers 4

    .line 17
    invoke-direct {p0, p1, p2, p3}, Lpenfix/PenFeedback;->observedNotification(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;[B)V

    return-void
.end method

.method static synthetic access$1300(Lpenfix/PenFeedback;)J
    .registers 3

    .line 17
    iget-wide v0, p0, Lpenfix/PenFeedback;->commonSession:J

    return-wide v0
.end method

.method static synthetic access$1400(Lpenfix/PenFeedback;)Landroid/bluetooth/BluetoothGattCharacteristic;
    .registers 1

    .line 17
    iget-object p0, p0, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    return-object p0
.end method

.method static synthetic access$1500(Lpenfix/PenFeedback;)Ljava/util/ArrayDeque;
    .registers 1

    .line 17
    iget-object p0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    return-object p0
.end method

.method static synthetic access$1600(Lpenfix/PenFeedback;)Lpenfix/core/FactoryCommonLifecycle$Pending;
    .registers 1

    .line 17
    iget-object p0, p0, Lpenfix/PenFeedback;->pendingRecord:Lpenfix/core/FactoryCommonLifecycle$Pending;

    return-object p0
.end method

.method static synthetic access$1602(Lpenfix/PenFeedback;Lpenfix/core/FactoryCommonLifecycle$Pending;)Lpenfix/core/FactoryCommonLifecycle$Pending;
    .registers 2

    .line 17
    iput-object p1, p0, Lpenfix/PenFeedback;->pendingRecord:Lpenfix/core/FactoryCommonLifecycle$Pending;

    return-object p1
.end method

.method static synthetic access$1700(Lpenfix/PenFeedback;ZZ)Z
    .registers 3

    .line 17
    invoke-direct {p0, p1, p2}, Lpenfix/PenFeedback;->factoryScreenGate(ZZ)Z

    move-result p0

    return p0
.end method

.method static synthetic access$1800(Lpenfix/PenFeedback;)Z
    .registers 1

    .line 17
    iget-boolean p0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    return p0
.end method

.method static synthetic access$1900(Lpenfix/PenFeedback;)Z
    .registers 1

    .line 17
    iget-boolean p0, p0, Lpenfix/PenFeedback;->hardClosing:Z

    return p0
.end method

.method static synthetic access$2000(Lpenfix/PenFeedback;)Z
    .registers 1

    .line 17
    iget-boolean p0, p0, Lpenfix/PenFeedback;->closed:Z

    return p0
.end method

.method static synthetic access$202(Lpenfix/PenFeedback;Z)Z
    .registers 2

    .line 17
    iput-boolean p1, p0, Lpenfix/PenFeedback;->servicesReady:Z

    return p1
.end method

.method static synthetic access$2100(Lpenfix/PenFeedback;Lpenfix/PenFeedback$Wake;)Z
    .registers 2

    .line 17
    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->wakeGate(Lpenfix/PenFeedback$Wake;)Z

    move-result p0

    return p0
.end method

.method static synthetic access$2200(Lpenfix/PenFeedback;)V
    .registers 1

    .line 17
    invoke-direct {p0}, Lpenfix/PenFeedback;->queueWake()V

    return-void
.end method

.method static synthetic access$2300(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Wake;
    .registers 1

    .line 17
    iget-object p0, p0, Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;

    return-object p0
.end method

.method static synthetic access$2400(Lpenfix/PenFeedback;Ljava/lang/String;)V
    .registers 2

    .line 17
    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->hardCloseGatt(Ljava/lang/String;)V

    return-void
.end method

.method static synthetic access$2502(Lpenfix/PenFeedback;Lpenfix/core/FactoryCommonLifecycle;)Lpenfix/core/FactoryCommonLifecycle;
    .registers 2

    .line 17
    iput-object p1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    return-object p1
.end method

.method static synthetic access$2602(Lpenfix/PenFeedback;Z)Z
    .registers 2

    .line 17
    iput-boolean p1, p0, Lpenfix/PenFeedback;->commonAttempted:Z

    return p1
.end method

.method static synthetic access$2700(Lpenfix/PenFeedback;)V
    .registers 1

    .line 17
    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    return-void
.end method

.method static synthetic access$2800(Lpenfix/PenFeedback;)V
    .registers 1

    .line 17
    invoke-direct {p0}, Lpenfix/PenFeedback;->maybeSyncScreen()V

    return-void
.end method

.method static synthetic access$300(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Wake;
    .registers 1

    .line 17
    iget-object p0, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    return-object p0
.end method

.method static synthetic access$400(Lpenfix/PenFeedback;)Lpenfix/core/FactoryCommonJournal;
    .registers 1

    .line 17
    iget-object p0, p0, Lpenfix/PenFeedback;->commonJournal:Lpenfix/core/FactoryCommonJournal;

    return-object p0
.end method

.method static synthetic access$500(Lpenfix/PenFeedback;)V
    .registers 1

    .line 17
    invoke-direct {p0}, Lpenfix/PenFeedback;->startCommonOrWake()V

    return-void
.end method

.method static synthetic access$600(Lpenfix/PenFeedback;)Z
    .registers 1

    .line 17
    iget-boolean p0, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    return p0
.end method

.method static synthetic access$700(Lpenfix/PenFeedback;)Z
    .registers 1

    .line 17
    iget-boolean p0, p0, Lpenfix/PenFeedback;->commonRecovering:Z

    return p0
.end method

.method static synthetic access$702(Lpenfix/PenFeedback;Z)Z
    .registers 2

    .line 17
    iput-boolean p1, p0, Lpenfix/PenFeedback;->commonRecovering:Z

    return p1
.end method

.method static synthetic access$800(Lpenfix/PenFeedback;)V
    .registers 1

    .line 17
    invoke-direct {p0}, Lpenfix/PenFeedback;->initializeFeedback()V

    return-void
.end method

.method static synthetic access$900(Lpenfix/PenFeedback;)Lpenfix/PenFeedback$Write;
    .registers 1

    .line 17
    iget-object p0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    return-object p0
.end method

.method private armCommonRestore(J)V
    .registers 14

    .line 425
    iget-object v0, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-nez v0, :cond_5

    return-void

    .line 426
    :cond_5
    iget-object v0, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v0, p1, p2}, Lpenfix/core/FactoryCommonLifecycle;->deadline(J)V

    iget-wide v0, p0, Lpenfix/PenFeedback;->commonTimerRevision:J

    const-wide/16 v2, 0x1

    add-long v6, v0, v2

    iput-wide v6, p0, Lpenfix/PenFeedback;->commonTimerRevision:J

    iget-object v8, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    .line 427
    iget-object v0, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v1, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;

    move-object v4, v1

    move-object v5, p0

    move-wide v9, p1

    invoke-direct/range {v4 .. v10}, Lpenfix/PenFeedback$$ExternalSyntheticLambda11;-><init>(Lpenfix/PenFeedback;JLandroid/bluetooth/BluetoothGatt;J)V

    .line 431
    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v4

    sub-long/2addr p1, v4

    iget-object v4, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v4}, Lpenfix/core/FactoryCommonLifecycle;->restoreReserveMs()J

    move-result-wide v4

    sub-long/2addr p1, v4

    invoke-static {v2, v3, p1, p2}, Ljava/lang/Math;->max(JJ)J

    move-result-wide p1

    .line 427
    invoke-virtual {v0, v1, p1, p2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 432
    return-void
.end method

.method private armWatchdog()V
    .registers 5

    .line 563
    iget-boolean v0, p0, Lpenfix/PenFeedback;->watching:Z

    if-nez v0, :cond_10

    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/PenFeedback;->watching:Z

    iget-object v0, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    iget-object v1, p0, Lpenfix/PenFeedback;->watchdog:Ljava/lang/Runnable;

    const-wide/16 v2, 0x1f4

    invoke-virtual {v0, v1, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_10
    return-void
.end method

.method private cancelWake(Ljava/lang/String;)V
    .registers 4

    .line 213
    iget-object v0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    const/4 v1, 0x0

    if-eqz v0, :cond_d

    iget-object v0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-boolean v0, v0, Lpenfix/PenFeedback$Write;->wake:Z

    if-eqz v0, :cond_d

    const/4 v0, 0x1

    goto :goto_e

    :cond_d
    move v0, v1

    .line 214
    :goto_e
    invoke-direct {p0, v1, p1}, Lpenfix/PenFeedback;->finishWake(ZLjava/lang/String;)V

    .line 215
    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->closeWakeHold(Ljava/lang/String;)V

    .line 217
    if-eqz v0, :cond_19

    invoke-direct {p0}, Lpenfix/PenFeedback;->closeGatt()V

    .line 218
    :cond_19
    return-void
.end method

.method private closeGatt()V
    .registers 10

    .line 536
    iget-boolean v0, p0, Lpenfix/PenFeedback;->hardClosing:Z

    if-eqz v0, :cond_a

    const-string v0, "TRANSPORT_FAILURE"

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->hardCloseGatt(Ljava/lang/String;)V

    return-void

    .line 537
    :cond_a
    iget-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-nez v0, :cond_18

    iget-object v0, p0, Lpenfix/PenFeedback;->shutdownDone:Ljava/util/concurrent/CountDownLatch;

    if-eqz v0, :cond_17

    iget-object v0, p0, Lpenfix/PenFeedback;->shutdownDone:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {v0}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    :cond_17
    return-void

    .line 538
    :cond_18
    iget-boolean v0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-eqz v0, :cond_1d

    return-void

    .line 539
    :cond_1d
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    iget-wide v0, p0, Lpenfix/PenFeedback;->commonTimerRevision:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->commonTimerRevision:J

    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v1, Lpenfix/PenFeedback$$ExternalSyntheticLambda1;

    invoke-direct {v1}, Lpenfix/PenFeedback$$ExternalSyntheticLambda1;-><init>()V

    invoke-virtual {v0, v1}, Ljava/util/ArrayDeque;->removeIf(Ljava/util/function/Predicate;)Z

    .line 540
    iget-wide v0, p0, Lpenfix/PenFeedback;->closeRevision:J

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->closeRevision:J

    iget-object v4, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    .line 541
    iget-object v5, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-eqz v5, :cond_7c

    iget-object v5, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v5}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v5

    if-eqz v5, :cond_4d

    iget-object v5, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v5}, Lpenfix/core/FactoryCommonLifecycle;->needsRestore()Z

    move-result v5

    if-nez v5, :cond_4d

    goto :goto_7c

    .line 544
    :cond_4d
    iget-wide v5, p0, Lpenfix/PenFeedback;->ownerDeadline:J

    const-wide/16 v7, 0x0

    cmp-long v5, v5, v7

    if-ltz v5, :cond_5d

    iget-wide v5, p0, Lpenfix/PenFeedback;->ownerDeadline:J

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v7

    sub-long/2addr v5, v7

    goto :goto_5f

    :cond_5d
    const-wide/16 v5, 0x4b0

    :goto_5f
    const-wide/16 v7, 0x960

    invoke-static {v7, v8, v5, v6}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v5

    invoke-static {v2, v3, v5, v6}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v2

    .line 545
    iget-object v5, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v6, Lpenfix/PenFeedback$$ExternalSyntheticLambda2;

    invoke-direct {v6, p0, v4, v0, v1}, Lpenfix/PenFeedback$$ExternalSyntheticLambda2;-><init>(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;J)V

    invoke-virtual {v5, v6, v2, v3}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 546
    iget-object v0, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v0}, Lpenfix/core/FactoryCommonLifecycle;->close()V

    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    .line 547
    return-void

    .line 541
    :cond_7c
    :goto_7c
    const-string v0, "NO_RESTORE"

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->hardCloseGatt(Ljava/lang/String;)V

    return-void
.end method

.method private closeWakeHold(Ljava/lang/String;)V
    .registers 6

    .line 202
    iget-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-gez v0, :cond_9

    return-void

    :cond_9
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    const/4 v2, 0x0

    iput-boolean v2, p0, Lpenfix/PenFeedback;->wakeHoldFactory:Z

    iput-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldDeadline:J

    iget-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    .line 203
    iget-boolean v0, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-nez v0, :cond_37

    invoke-direct {p0}, Lpenfix/PenFeedback;->closeGatt()V

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "NATIVE_WAKE_ONLY_CLOSE reason="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    goto :goto_4d

    .line 204
    :cond_37
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "NATIVE_WAKE_HOLD_RELEASE_TO_CANVAS reason="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 205
    :goto_4d
    return-void
.end method

.method private done(I)V
    .registers 8

    .line 510
    iget-object v0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    const-string v1, " bytes="

    const-wide/16 v2, 0x1

    const/4 v4, 0x0

    if-eqz v0, :cond_57

    iget-object v0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-object v0, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-eqz v0, :cond_57

    .line 511
    iget-object v0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iput-object v4, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-wide v4, p0, Lpenfix/PenFeedback;->writeRevision:J

    add-long/2addr v4, v2

    iput-wide v4, p0, Lpenfix/PenFeedback;->writeRevision:J

    .line 512
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "COMMON_WRITE op="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v3, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " status="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, v0, Lpenfix/PenFeedback$Write;->bytes:[B

    invoke-static {v2}, Ljava/util/Arrays;->toString([B)Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, v1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 513
    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-eqz v1, :cond_53

    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iget-object v0, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-virtual {v1, v0, p1}, Lpenfix/core/FactoryCommonLifecycle;->written(Lpenfix/core/FactoryCommonLifecycle$Op;I)V

    :cond_53
    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    return-void

    .line 515
    :cond_57
    if-eqz p1, :cond_70

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "WRITE_STATUS "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V

    return-void

    .line 516
    :cond_70
    iget-object p1, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iput-object v4, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-wide v4, p0, Lpenfix/PenFeedback;->writeRevision:J

    add-long/2addr v4, v2

    iput-wide v4, p0, Lpenfix/PenFeedback;->writeRevision:J

    .line 517
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "WRITE_OK target="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p1, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    if-eqz v2, :cond_8b

    const-string v2, "CCCD"

    goto :goto_91

    :cond_8b
    iget-object v2, p1, Lpenfix/PenFeedback$Write;->ch:Landroid/bluetooth/BluetoothGattCharacteristic;

    invoke-virtual {v2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getUuid()Ljava/util/UUID;

    move-result-object v2

    :goto_91
    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " type="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget v2, p1, Lpenfix/PenFeedback$Write;->type:I

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p1, Lpenfix/PenFeedback$Write;->bytes:[B

    invoke-static {v1}, Ljava/util/Arrays;->toString([B)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 518
    iget-boolean p1, p1, Lpenfix/PenFeedback$Write;->wake:Z

    if-eqz p1, :cond_c0

    const/4 p1, 0x1

    const-string v0, "WRITE_CALLBACK_SUCCESS"

    invoke-direct {p0, p1, v0}, Lpenfix/PenFeedback;->finishWake(ZLjava/lang/String;)V

    .line 519
    :cond_c0
    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    .line 520
    return-void
.end method

.method private drain()V
    .registers 11

    .line 467
    iget-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz v0, :cond_26d

    iget-object v0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    if-eqz v0, :cond_a

    goto/16 :goto_26d

    .line 468
    :cond_a
    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->isEmpty()Z

    move-result v0

    const/4 v1, 0x2

    const-wide/16 v2, 0x1

    const/4 v4, 0x0

    const/4 v5, 0x1

    const/4 v6, 0x0

    if-eqz v0, :cond_e1

    .line 469
    iget-boolean v0, p0, Lpenfix/PenFeedback;->initializing:Z

    if-eqz v0, :cond_ab

    .line 470
    iput-boolean v4, p0, Lpenfix/PenFeedback;->initializing:Z

    iput-boolean v5, p0, Lpenfix/PenFeedback;->ready:Z

    iput v4, p0, Lpenfix/PenFeedback;->attempts:I

    iget-wide v7, p0, Lpenfix/PenFeedback;->connectRevision:J

    add-long/2addr v7, v2

    iput-wide v7, p0, Lpenfix/PenFeedback;->connectRevision:J

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "READY initAcknowledged=1 preparation="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v2, p0, Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;

    if-eqz v2, :cond_37

    move v4, v5

    :cond_37
    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    iput-object v6, p0, Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;

    .line 471
    iget-object v0, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    if-eqz v0, :cond_60

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v2

    iget-wide v7, p0, Lpenfix/PenFeedback;->pulseUntil:J

    cmp-long v0, v2, v7

    if-gez v0, :cond_60

    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v2, Lpenfix/PenFeedback$Write;

    iget-object v3, p0, Lpenfix/PenFeedback;->impact:Landroid/bluetooth/BluetoothGattCharacteristic;

    iget-object v4, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    invoke-direct {v2, v3, v4, v1, v5}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZ)V

    invoke-virtual {v0, v2}, Ljava/util/ArrayDeque;->add(Ljava/lang/Object;)Z

    :cond_60
    iput-object v6, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    .line 472
    iget-object v0, p0, Lpenfix/PenFeedback;->desired:[B

    if-eqz v0, :cond_98

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v0, v0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-eqz v0, :cond_98

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Llocal/penfix/compat/FeedbackPolicy$Lease;->owns(J)Z

    move-result v0

    if-eqz v0, :cond_98

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Llocal/penfix/compat/FeedbackPolicy$Lease;->expiredStroke(J)Z

    move-result v0

    if-nez v0, :cond_98

    .line 473
    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v1, Lpenfix/PenFeedback$Write;

    iget-object v2, p0, Lpenfix/PenFeedback;->continuous:Landroid/bluetooth/BluetoothGattCharacteristic;

    iget-object v3, p0, Lpenfix/PenFeedback;->desired:[B

    invoke-direct {v1, v2, v3, v5, v5}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZ)V

    invoke-virtual {v0, v1}, Ljava/util/ArrayDeque;->add(Ljava/lang/Object;)Z

    .line 474
    :cond_98
    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_a4

    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    return-void

    :cond_a4
    iget-boolean v0, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-eqz v0, :cond_ab

    invoke-direct {p0}, Lpenfix/PenFeedback;->scheduleIdle()V

    .line 476
    :cond_ab
    iget-boolean v0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-nez v0, :cond_ce

    iget-boolean v0, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-eqz v0, :cond_ce

    iget-boolean v0, p0, Lpenfix/PenFeedback;->ready:Z

    if-eqz v0, :cond_ce

    iget-boolean v0, p0, Lpenfix/PenFeedback;->commonAttempted:Z

    if-nez v0, :cond_ce

    iget-object v0, p0, Lpenfix/PenFeedback;->desired:[B

    if-nez v0, :cond_ce

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v0, v0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-nez v0, :cond_ce

    iget-object v0, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    if-nez v0, :cond_ce

    invoke-direct {p0}, Lpenfix/PenFeedback;->startCommonOrWake()V

    .line 477
    :cond_ce
    iget-boolean v0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-nez v0, :cond_e0

    iget-boolean v0, p0, Lpenfix/PenFeedback;->hostTargetPending:Z

    if-eqz v0, :cond_e0

    iget-object v0, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v1, Lpenfix/PenFeedback$$ExternalSyntheticLambda17;

    invoke-direct {v1, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda17;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 478
    :cond_e0
    return-void

    .line 480
    :cond_e1
    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->removeFirst()Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Lpenfix/PenFeedback$Write;

    iput-object v0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-object v0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    .line 481
    iget-object v7, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-eqz v7, :cond_103

    iget-object v7, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-eqz v7, :cond_fd

    iget-object v7, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v7}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v7

    if-eqz v7, :cond_103

    :cond_fd
    iput-object v6, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    return-void

    .line 482
    :cond_103
    iget-boolean v7, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-eqz v7, :cond_111

    iget-object v7, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-nez v7, :cond_111

    iput-object v6, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    return-void

    .line 483
    :cond_111
    iget-object v7, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v8, Lpenfix/core/FactoryCommonLifecycle$Op;->SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    const/4 v9, -0x1

    if-eq v7, v8, :cond_11e

    iget-object v7, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v8, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne v7, v8, :cond_142

    .line 484
    :cond_11e
    iget-object v7, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    sget-object v8, Lpenfix/core/FactoryCommonLifecycle$Op;->RESTORE_SCREEN:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-ne v7, v8, :cond_126

    move v7, v5

    goto :goto_127

    :cond_126
    move v7, v4

    .line 485
    :goto_127
    iget-object v8, v0, Lpenfix/PenFeedback$Write;->bytes:[B

    aget-byte v8, v8, v5

    if-ne v8, v1, :cond_12e

    goto :goto_12f

    :cond_12e
    move v5, v4

    :goto_12f
    invoke-direct {p0, v5, v7}, Lpenfix/PenFeedback;->factoryScreenGate(ZZ)Z

    move-result v1

    if-nez v1, :cond_142

    .line 486
    iput-object v6, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iget-object v0, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-virtual {v1, v0, v9}, Lpenfix/core/FactoryCommonLifecycle;->written(Lpenfix/core/FactoryCommonLifecycle$Op;I)V

    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    return-void

    .line 489
    :cond_142
    iget-boolean v1, v0, Lpenfix/PenFeedback$Write;->preparation:Z

    if-eqz v1, :cond_15a

    iget-boolean v1, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-nez v1, :cond_15a

    iget-object v1, p0, Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;

    invoke-direct {p0, v1}, Lpenfix/PenFeedback;->preparationGate(Lpenfix/PenFeedback$Wake;)Z

    move-result v1

    if-nez v1, :cond_15a

    iput-object v6, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    const-string v0, "PREPARATION_GATE_CHANGED"

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->closeWakeHold(Ljava/lang/String;)V

    return-void

    .line 490
    :cond_15a
    iget-boolean v1, v0, Lpenfix/PenFeedback$Write;->wake:Z

    if-eqz v1, :cond_175

    iget-object v1, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    if-eqz v1, :cond_16a

    iget-object v1, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    invoke-direct {p0, v1}, Lpenfix/PenFeedback;->wakeGate(Lpenfix/PenFeedback$Wake;)Z

    move-result v1

    if-nez v1, :cond_175

    :cond_16a
    iput-object v6, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    const-string v0, "SUBMIT_GATE_REJECTED"

    invoke-direct {p0, v4, v0}, Lpenfix/PenFeedback;->finishWake(ZLjava/lang/String;)V

    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    return-void

    .line 492
    :cond_175
    :try_start_175
    iget-boolean v1, v0, Lpenfix/PenFeedback$Write;->read:Z

    if-eqz v1, :cond_195

    iget-object v1, v0, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    if-eqz v1, :cond_188

    iget-object v1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    iget-object v5, v0, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    invoke-virtual {v1, v5}, Landroid/bluetooth/BluetoothGatt;->readDescriptor(Landroid/bluetooth/BluetoothGattDescriptor;)Z

    move-result v1

    if-eqz v1, :cond_193

    goto :goto_192

    :cond_188
    iget-object v1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    iget-object v5, v0, Lpenfix/PenFeedback$Write;->ch:Landroid/bluetooth/BluetoothGattCharacteristic;

    invoke-virtual {v1, v5}, Landroid/bluetooth/BluetoothGatt;->readCharacteristic(Landroid/bluetooth/BluetoothGattCharacteristic;)Z

    move-result v1

    if-eqz v1, :cond_193

    :goto_192
    goto :goto_1b0

    :cond_193
    move v4, v9

    goto :goto_1b0

    .line 493
    :cond_195
    iget-object v1, v0, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    if-eqz v1, :cond_1a4

    iget-object v1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    iget-object v4, v0, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    iget-object v5, v0, Lpenfix/PenFeedback$Write;->bytes:[B

    invoke-virtual {v1, v4, v5}, Landroid/bluetooth/BluetoothGatt;->writeDescriptor(Landroid/bluetooth/BluetoothGattDescriptor;[B)I

    move-result v4

    goto :goto_1b0

    :cond_1a4
    iget-object v1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    iget-object v4, v0, Lpenfix/PenFeedback$Write;->ch:Landroid/bluetooth/BluetoothGattCharacteristic;

    iget-object v5, v0, Lpenfix/PenFeedback$Write;->bytes:[B

    iget v7, v0, Lpenfix/PenFeedback$Write;->type:I

    invoke-virtual {v1, v4, v5, v7}, Landroid/bluetooth/BluetoothGatt;->writeCharacteristic(Landroid/bluetooth/BluetoothGattCharacteristic;[BI)I

    move-result v4

    .line 494
    :goto_1b0
    iget-boolean v1, v0, Lpenfix/PenFeedback$Write;->wake:Z

    if-eqz v1, :cond_1de

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "NATIVE_WAKE_WRITE_SUBMITTED generation="

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v5, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    iget-wide v7, v5, Lpenfix/PenFeedback$Wake;->token:J

    invoke-virtual {v1, v7, v8}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v5, " result="

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v5, " bytes=0505"

    invoke-virtual {v1, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, v1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 495
    :cond_1de
    if-eqz v4, :cond_214

    .line 496
    iget-object v1, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-eqz v1, :cond_1fd

    iput-object v6, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-boolean v1, v0, Lpenfix/PenFeedback$Write;->read:Z

    if-eqz v1, :cond_1f2

    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iget-object v0, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-virtual {v1, v0, v4, v6}, Lpenfix/core/FactoryCommonLifecycle;->read(Lpenfix/core/FactoryCommonLifecycle$Op;I[B)V

    goto :goto_1f9

    :cond_1f2
    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iget-object v0, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-virtual {v1, v0, v4}, Lpenfix/core/FactoryCommonLifecycle;->written(Lpenfix/core/FactoryCommonLifecycle$Op;I)V

    :goto_1f9
    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    goto :goto_213

    .line 497
    :cond_1fd
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "WRITE_REJECTED "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V

    :goto_213
    return-void

    .line 499
    :cond_214
    iget-object v1, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-eqz v1, :cond_223

    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iget-object v4, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v5

    invoke-virtual {v1, v4, v5, v6}, Lpenfix/core/FactoryCommonLifecycle;->submitted(Lpenfix/core/FactoryCommonLifecycle$Op;J)V

    .line 500
    :cond_223
    iget-boolean v1, v0, Lpenfix/PenFeedback$Write;->wake:Z

    if-eqz v1, :cond_234

    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-eqz v1, :cond_234

    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v4

    invoke-virtual {v1, v4, v5}, Lpenfix/core/FactoryCommonLifecycle;->wakeSubmitted(J)V

    .line 501
    :cond_234
    iget-wide v4, p0, Lpenfix/PenFeedback;->writeRevision:J

    add-long/2addr v4, v2

    iput-wide v4, p0, Lpenfix/PenFeedback;->writeRevision:J

    .line 502
    iget-object v1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v2, Lpenfix/PenFeedback$$ExternalSyntheticLambda18;

    invoke-direct {v2, p0, v4, v5, v0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda18;-><init>(Lpenfix/PenFeedback;JLpenfix/PenFeedback$Write;)V

    .line 506
    iget-object v0, v0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-eqz v0, :cond_247

    const-wide/16 v3, 0x1f4

    goto :goto_249

    :cond_247
    const-wide/16 v3, 0x7d0

    .line 502
    :goto_249
    invoke-virtual {v1, v2, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z
    :try_end_24c
    .catch Ljava/lang/Exception; {:try_start_175 .. :try_end_24c} :catch_24d

    .line 507
    goto :goto_26c

    :catch_24d
    move-exception v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "ATT_EXCEPTION "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V

    .line 508
    :goto_26c
    return-void

    .line 467
    :cond_26d
    :goto_26d
    return-void
.end method

.method private enqueue(Lpenfix/PenFeedback$Write;)V
    .registers 4

    .line 465
    iget-object v0, p1, Lpenfix/PenFeedback$Write;->ch:Landroid/bluetooth/BluetoothGattCharacteristic;

    if-eqz v0, :cond_1b

    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->size()I

    move-result v0

    const/16 v1, 0xc

    if-ge v0, v1, :cond_1b

    iget-boolean v0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-eqz v0, :cond_13

    goto :goto_1b

    :cond_13
    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    invoke-virtual {v0, p1}, Ljava/util/ArrayDeque;->add(Ljava/lang/Object;)Z

    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    :cond_1b
    :goto_1b
    return-void
.end method

.method private ensure()V
    .registers 9

    .line 277
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    .line 278
    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    const-wide/16 v2, 0x1

    if-eqz v1, :cond_1a

    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v4

    const-wide/16 v6, 0x1388

    add-long/2addr v4, v6

    invoke-virtual {v1, v4, v5}, Lpenfix/core/FactoryCommonLifecycle;->deadline(J)V

    iget-wide v4, p0, Lpenfix/PenFeedback;->commonTimerRevision:J

    add-long/2addr v4, v2

    iput-wide v4, p0, Lpenfix/PenFeedback;->commonTimerRevision:J

    .line 279
    :cond_1a
    iget-wide v4, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    const-wide/16 v6, 0x0

    cmp-long v1, v4, v6

    if-ltz v1, :cond_4c

    .line 282
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "NATIVE_WAKE_HOLD_RELEASE_TO_CANVAS reuse_existing_gatt="

    invoke-virtual {v1, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v4, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    const/4 v5, 0x0

    if-eqz v4, :cond_33

    goto :goto_34

    :cond_33
    move v0, v5

    :goto_34
    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 283
    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    iput-boolean v5, p0, Lpenfix/PenFeedback;->wakeHoldFactory:Z

    iput-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldDeadline:J

    iget-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    .line 285
    :cond_4c
    invoke-direct {p0}, Lpenfix/PenFeedback;->ensureConnection()V

    .line 286
    iget-boolean v0, p0, Lpenfix/PenFeedback;->servicesReady:Z

    if-eqz v0, :cond_66

    iget-boolean v0, p0, Lpenfix/PenFeedback;->ready:Z

    if-nez v0, :cond_66

    iget-boolean v0, p0, Lpenfix/PenFeedback;->initializing:Z

    if-nez v0, :cond_66

    iget-boolean v0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-nez v0, :cond_66

    iget-boolean v0, p0, Lpenfix/PenFeedback;->commonRecovering:Z

    if-nez v0, :cond_66

    invoke-direct {p0}, Lpenfix/PenFeedback;->initializeFeedback()V

    .line 287
    :cond_66
    return-void
.end method

.method private ensureConnection()V
    .registers 12

    .line 289
    iget-wide v0, p0, Lpenfix/PenFeedback;->idleRevision:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->idleRevision:J

    .line 290
    iget-object v0, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    const/4 v1, 0x0

    if-eqz v0, :cond_18

    iget-object v0, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    iget-boolean v0, v0, Lpenfix/PenFeedback$Wake;->factory:Z

    if-eqz v0, :cond_18

    iget-boolean v0, p0, Lpenfix/PenFeedback;->controlPermitted:Z

    if-eqz v0, :cond_18

    const/4 v0, 0x1

    goto :goto_19

    :cond_18
    move v0, v1

    .line 291
    :goto_19
    iget-object v4, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-nez v4, :cond_a5

    iget-boolean v4, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-nez v4, :cond_a5

    iget-boolean v4, p0, Lpenfix/PenFeedback;->closed:Z

    if-nez v4, :cond_a5

    iget-boolean v4, p0, Lpenfix/PenFeedback;->permitted:Z

    if-nez v4, :cond_2b

    if-eqz v0, :cond_a5

    :cond_2b
    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v4

    iget-wide v6, p0, Lpenfix/PenFeedback;->blockedUntil:J

    cmp-long v0, v4, v6

    if-gez v0, :cond_36

    goto :goto_a5

    .line 293
    :cond_36
    :try_start_36
    iget-object v0, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    iget-object v0, v0, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    invoke-virtual {v0}, Landroid/bluetooth/BluetoothAdapter;->isEnabled()Z

    move-result v0

    if-nez v0, :cond_41

    return-void

    .line 294
    :cond_41
    iget-object v0, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    iget-object v4, v0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    iget-object v0, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    iget-object v5, v0, Lpenfix/RomBluetooth;->context:Landroid/content/Context;

    iget-object v7, p0, Lpenfix/PenFeedback;->callback:Landroid/bluetooth/BluetoothGattCallback;

    iget-object v10, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    const/4 v6, 0x0

    const/4 v8, 0x2

    const/4 v9, 0x1

    invoke-virtual/range {v4 .. v10}, Landroid/bluetooth/BluetoothDevice;->connectGatt(Landroid/content/Context;ZLandroid/bluetooth/BluetoothGattCallback;IILandroid/os/Handler;)Landroid/bluetooth/BluetoothGatt;

    move-result-object v0

    iput-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    .line 295
    iget-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz v0, :cond_7d

    .line 296
    iget-wide v4, p0, Lpenfix/PenFeedback;->commonSession:J

    add-long/2addr v4, v2

    iput-wide v4, p0, Lpenfix/PenFeedback;->commonSession:J

    iput-boolean v1, p0, Lpenfix/PenFeedback;->commonAttempted:Z

    const/4 v0, 0x0

    iput-object v0, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iput-boolean v1, p0, Lpenfix/PenFeedback;->commonRecovering:Z

    .line 297
    iget-wide v0, p0, Lpenfix/PenFeedback;->connectRevision:J

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->connectRevision:J

    .line 298
    iget-object v2, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v3, Lpenfix/PenFeedback$$ExternalSyntheticLambda19;

    invoke-direct {v3, p0, v0, v1}, Lpenfix/PenFeedback$$ExternalSyntheticLambda19;-><init>(Lpenfix/PenFeedback;J)V

    const-wide/16 v0, 0x1f40

    invoke-virtual {v2, v3, v0, v1}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 299
    const-string v0, "CONNECT"

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 300
    goto :goto_a4

    .line 295
    :cond_7d
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "connectGatt null"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_85
    .catch Ljava/lang/Exception; {:try_start_36 .. :try_end_85} :catch_85

    .line 300
    :catch_85
    move-exception v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "CONNECT_EXCEPTION "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V

    .line 301
    :goto_a4
    return-void

    .line 291
    :cond_a5
    :goto_a5
    return-void
.end method

.method private factoryScreenGate(ZZ)Z
    .registers 6

    .line 405
    const/4 v0, 0x0

    :try_start_1
    iget-boolean v1, p0, Lpenfix/PenFeedback;->factoryIdentity:Z

    if-eqz v1, :cond_88

    iget-boolean v1, p0, Lpenfix/PenFeedback;->controlPermitted:Z

    if-eqz v1, :cond_88

    iget-boolean v1, p0, Lpenfix/PenFeedback;->factoryDeepSleep:Z

    if-eqz v1, :cond_11

    iget-boolean v1, p0, Lpenfix/PenFeedback;->nativeAwake:Z

    if-eqz v1, :cond_88

    :cond_11
    iget-object v1, p0, Lpenfix/PenFeedback;->selectedHid:Ljava/util/function/BooleanSupplier;

    if-eqz v1, :cond_88

    iget-object v1, p0, Lpenfix/PenFeedback;->selectedHid:Ljava/util/function/BooleanSupplier;

    invoke-interface {v1}, Ljava/util/function/BooleanSupplier;->getAsBoolean()Z

    move-result v1

    if-eqz v1, :cond_88

    .line 406
    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v1

    iget-object v1, v1, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v2, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v1, v2, :cond_88

    iget-object v1, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v1}, Lpenfix/RomBluetooth;->permitsControl()Z

    move-result v1

    if-nez v1, :cond_30

    goto :goto_88

    .line 407
    :cond_30
    if-nez p2, :cond_37

    iget-boolean v1, p0, Lpenfix/PenFeedback;->screenAwake:Z

    if-eq v1, p1, :cond_37

    return v0

    .line 408
    :cond_37
    if-nez p2, :cond_46

    const-string p2, "/sys/class/backlight/panel0-backlight/bl_power"

    .line 409
    invoke-static {p2}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    .line 408
    invoke-static {p1, p2}, Lpenfix/core/FactoryCommonLifecycle;->actualScreenMatches(ZLjava/lang/String;)Z

    move-result p2

    if-nez p2, :cond_46

    .line 409
    return v0

    .line 410
    :cond_46
    iget-object p2, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {p2}, Lpenfix/RomBluetooth;->factoryDfu()Ljava/lang/String;

    move-result-object p2

    const-string v1, "null"

    invoke-virtual {v1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_5d

    const-string v1, "0"

    invoke-virtual {v1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-nez p2, :cond_5d

    return v0

    .line 411
    :cond_5d
    const-string p2, "android.os.SystemProperties"

    invoke-static {p2}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object p2

    const-string v1, "get"

    const-class v2, Ljava/lang/String;

    filled-new-array {v2}, [Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {p2, v1, v2}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object p2

    const-string v1, "sys.scaler.dpin.state"

    filled-new-array {v1}, [Ljava/lang/Object;

    move-result-object v1

    const/4 v2, 0x0

    invoke-virtual {p2, v2, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/String;

    .line 412
    if-nez p1, :cond_86

    const-string p1, "CONNECTED"

    invoke-virtual {p1, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1
    :try_end_84
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_84} :catch_89

    if-nez p1, :cond_87

    :cond_86
    const/4 v0, 0x1

    :cond_87
    return v0

    .line 406
    :cond_88
    :goto_88
    return v0

    .line 413
    :catch_89
    move-exception p1

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "COMMON_SCREEN_GATE_UNAVAILABLE "

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    return v0
.end method

.method private fail(Ljava/lang/String;)V
    .registers 7

    .line 522
    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/PenFeedback;->hardClosing:Z

    const/4 v1, 0x0

    invoke-direct {p0, v1, p1}, Lpenfix/PenFeedback;->finishWake(ZLjava/lang/String;)V

    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->hardCloseGatt(Ljava/lang/String;)V

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v1

    const-wide/16 v3, 0x1f4

    add-long/2addr v1, v3

    iput-wide v1, p0, Lpenfix/PenFeedback;->blockedUntil:J

    .line 524
    iget-object p1, p0, Lpenfix/PenFeedback;->desired:[B

    if-eqz p1, :cond_2e

    iget p1, p0, Lpenfix/PenFeedback;->attempts:I

    add-int/lit8 v1, p1, 0x1

    iput v1, p0, Lpenfix/PenFeedback;->attempts:I

    if-ge p1, v0, :cond_2e

    iget-object p1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v0, Lpenfix/PenFeedback$$ExternalSyntheticLambda24;

    invoke-direct {v0, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda24;-><init>(Lpenfix/PenFeedback;)V

    const-wide/16 v1, 0x226

    invoke-virtual {p1, v0, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 527
    :cond_2e
    return-void
.end method

.method private finishWake(ZLjava/lang/String;)V
    .registers 12

    .line 174
    iget-object v0, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    if-nez v0, :cond_5

    return-void

    :cond_5
    const/4 v1, 0x0

    iput-object v1, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    .line 175
    iget-object v1, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v2, Lpenfix/PenFeedback$$ExternalSyntheticLambda5;

    invoke-direct {v2}, Lpenfix/PenFeedback$$ExternalSyntheticLambda5;-><init>()V

    invoke-virtual {v1, v2}, Ljava/util/ArrayDeque;->removeIf(Ljava/util/function/Predicate;)Z

    .line 176
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "NATIVE_WAKE_RESULT generation="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-wide v2, v0, Lpenfix/PenFeedback$Wake;->token:J

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " completed="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " reason="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v1, " input=UNVERIFIED"

    invoke-virtual {p2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p0, p2}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 177
    iget-object p2, v0, Lpenfix/PenFeedback$Wake;->result:Ljava/util/function/Consumer;

    invoke-static {p1}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    invoke-interface {p2, v1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    .line 178
    if-eqz p1, :cond_60

    iget-boolean p2, v0, Lpenfix/PenFeedback$Wake;->factory:Z

    if-eqz p2, :cond_60

    .line 179
    const/4 p2, 0x1

    iput-boolean p2, p0, Lpenfix/PenFeedback;->nativeAwake:Z

    .line 182
    iget-boolean v1, p0, Lpenfix/PenFeedback;->screenAwake:Z

    if-eqz v1, :cond_60

    iput-boolean p2, p0, Lpenfix/PenFeedback;->hostTargetPending:Z

    const-string p2, "FACTORY_PICKUP"

    iput-object p2, p0, Lpenfix/PenFeedback;->hostTargetOrigin:Ljava/lang/String;

    .line 184
    :cond_60
    iget-boolean p2, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-nez p2, :cond_d1

    .line 185
    if-eqz p1, :cond_c9

    .line 188
    iget-wide v1, v0, Lpenfix/PenFeedback$Wake;->token:J

    iput-wide v1, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    iget-boolean p2, v0, Lpenfix/PenFeedback$Wake;->factory:Z

    iput-boolean p2, p0, Lpenfix/PenFeedback;->wakeHoldFactory:Z

    iget-wide v1, v0, Lpenfix/PenFeedback$Wake;->deadline:J

    iput-wide v1, p0, Lpenfix/PenFeedback;->wakeHoldDeadline:J

    iget-wide v1, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    iput-wide v1, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    .line 189
    iget-wide v5, v0, Lpenfix/PenFeedback$Wake;->deadline:J

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v7

    sub-long/2addr v5, v7

    invoke-static {v3, v4, v5, v6}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v3

    .line 190
    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "NATIVE_WAKE_HOLD generation="

    invoke-virtual {p2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    iget-wide v5, v0, Lpenfix/PenFeedback$Wake;->token:J

    invoke-virtual {p2, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v5, " maximum_ms="

    invoke-virtual {p2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p2

    const-string v5, " keepalive_writes=0"

    invoke-virtual {p2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p0, p2}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 191
    iget-object p2, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v5, Lpenfix/PenFeedback$$ExternalSyntheticLambda6;

    invoke-direct {v5, p0, v1, v2, v0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda6;-><init>(Lpenfix/PenFeedback;JLpenfix/PenFeedback$Wake;)V

    invoke-virtual {p2, v5, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 193
    iget-boolean p2, p0, Lpenfix/PenFeedback;->hostTargetPending:Z

    if-eqz p2, :cond_bd

    invoke-direct {p0}, Lpenfix/PenFeedback;->maybeSyncScreen()V

    .line 196
    :cond_bd
    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->preparationGate(Lpenfix/PenFeedback$Wake;)Z

    move-result p2

    if-eqz p2, :cond_c8

    iput-object v0, p0, Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;

    invoke-direct {p0}, Lpenfix/PenFeedback;->initializeFeedback()V

    .line 197
    :cond_c8
    goto :goto_d1

    :cond_c9
    invoke-direct {p0}, Lpenfix/PenFeedback;->closeGatt()V

    const-string p2, "NATIVE_WAKE_ONLY_CLOSE"

    invoke-virtual {p0, p2}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 199
    :cond_d1
    :goto_d1
    if-eqz p1, :cond_e9

    iget-boolean p1, v0, Lpenfix/PenFeedback$Wake;->factory:Z

    if-eqz p1, :cond_e9

    iget-boolean p1, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-eqz p1, :cond_e9

    iget-boolean p1, p0, Lpenfix/PenFeedback;->hostTargetPending:Z

    if-eqz p1, :cond_e9

    iget-object p1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance p2, Lpenfix/PenFeedback$$ExternalSyntheticLambda7;

    invoke-direct {p2, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda7;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {p1, p2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 200
    :cond_e9
    return-void
.end method

.method private hardCloseGatt(Ljava/lang/String;)V
    .registers 11

    .line 549
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/PenFeedback;->hardClosing:Z

    iget-object v1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    .line 550
    if-eqz v1, :cond_10

    invoke-virtual {v1}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v2

    if-nez v2, :cond_10

    invoke-virtual {v1, p1}, Lpenfix/core/FactoryCommonLifecycle;->transportFailed(Ljava/lang/String;)V

    .line 551
    :cond_10
    const-wide/16 v1, -0x1

    iput-wide v1, p0, Lpenfix/PenFeedback;->idleDeadline:J

    iget-wide v3, p0, Lpenfix/PenFeedback;->commonTimerRevision:J

    const-wide/16 v5, 0x1

    add-long/2addr v3, v5

    iput-wide v3, p0, Lpenfix/PenFeedback;->commonTimerRevision:J

    iget-wide v3, p0, Lpenfix/PenFeedback;->closeRevision:J

    add-long/2addr v3, v5

    iput-wide v3, p0, Lpenfix/PenFeedback;->closeRevision:J

    .line 552
    iget-boolean v3, p0, Lpenfix/PenFeedback;->gattClosing:Z

    const/4 v4, 0x0

    if-eqz v3, :cond_3a

    iget-boolean v3, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-eqz v3, :cond_3a

    iget-object v3, p0, Lpenfix/PenFeedback;->desired:[B

    if-eqz v3, :cond_3a

    iget-object v3, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v3, v3, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v3, v3, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-eqz v3, :cond_3a

    iget-boolean v3, p0, Lpenfix/PenFeedback;->closed:Z

    if-nez v3, :cond_3a

    goto :goto_3b

    :cond_3a
    move v0, v4

    .line 553
    :goto_3b
    iget-object v3, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    const/4 v7, 0x0

    iput-object v7, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    iput-boolean v4, p0, Lpenfix/PenFeedback;->ready:Z

    iput-boolean v4, p0, Lpenfix/PenFeedback;->initializing:Z

    iput-boolean v4, p0, Lpenfix/PenFeedback;->servicesReady:Z

    iput-boolean v4, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    iput-object v7, p0, Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;

    iput-object v7, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-object v8, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    invoke-virtual {v8}, Ljava/util/ArrayDeque;->clear()V

    iput-object v7, p0, Lpenfix/PenFeedback;->continuous:Landroid/bluetooth/BluetoothGattCharacteristic;

    iput-object v7, p0, Lpenfix/PenFeedback;->impact:Landroid/bluetooth/BluetoothGattCharacteristic;

    iput-object v7, p0, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    .line 554
    iput-object v7, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iput-boolean v4, p0, Lpenfix/PenFeedback;->commonAttempted:Z

    iput-boolean v4, p0, Lpenfix/PenFeedback;->commonRecovering:Z

    iput-boolean v4, p0, Lpenfix/PenFeedback;->gattClosing:Z

    iput-boolean v4, p0, Lpenfix/PenFeedback;->hardClosing:Z

    .line 555
    iput-boolean v4, p0, Lpenfix/PenFeedback;->hostTargetPending:Z

    const-string v7, "NONE"

    iput-object v7, p0, Lpenfix/PenFeedback;->hostTargetOrigin:Ljava/lang/String;

    .line 556
    iput-wide v1, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    iput-boolean v4, p0, Lpenfix/PenFeedback;->wakeHoldFactory:Z

    iput-wide v1, p0, Lpenfix/PenFeedback;->wakeHoldDeadline:J

    iget-wide v1, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    add-long/2addr v1, v5

    iput-wide v1, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    .line 557
    iget-wide v1, p0, Lpenfix/PenFeedback;->writeRevision:J

    add-long/2addr v1, v5

    iput-wide v1, p0, Lpenfix/PenFeedback;->writeRevision:J

    iget-wide v1, p0, Lpenfix/PenFeedback;->connectRevision:J

    add-long/2addr v1, v5

    iput-wide v1, p0, Lpenfix/PenFeedback;->connectRevision:J

    .line 558
    if-eqz v3, :cond_88

    :try_start_7e
    invoke-virtual {v3}, Landroid/bluetooth/BluetoothGatt;->disconnect()V
    :try_end_81
    .catch Ljava/lang/Exception; {:try_start_7e .. :try_end_81} :catch_82

    goto :goto_83

    :catch_82
    move-exception v1

    :goto_83
    :try_start_83
    invoke-virtual {v3}, Landroid/bluetooth/BluetoothGatt;->close()V
    :try_end_86
    .catch Ljava/lang/Exception; {:try_start_83 .. :try_end_86} :catch_87

    goto :goto_88

    :catch_87
    move-exception v1

    .line 559
    :cond_88
    :goto_88
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "CLIENT_CLOSED reason="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v1, " pending="

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object v1, p0, Lpenfix/PenFeedback;->commonJournal:Lpenfix/core/FactoryCommonJournal;

    invoke-virtual {v1}, Lpenfix/core/FactoryCommonJournal;->load()Lpenfix/core/FactoryCommonJournal$Loaded;

    move-result-object v1

    iget-object v1, v1, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 560
    iget-object p1, p0, Lpenfix/PenFeedback;->shutdownDone:Ljava/util/concurrent/CountDownLatch;

    if-eqz p1, :cond_b9

    iget-object p1, p0, Lpenfix/PenFeedback;->shutdownDone:Ljava/util/concurrent/CountDownLatch;

    invoke-virtual {p1}, Ljava/util/concurrent/CountDownLatch;->countDown()V

    .line 561
    :cond_b9
    if-eqz v0, :cond_c7

    iget-object p1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v0, Lpenfix/PenFeedback$$ExternalSyntheticLambda25;

    invoke-direct {v0, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda25;-><init>(Lpenfix/PenFeedback;)V

    const-wide/16 v1, 0x64

    invoke-virtual {p1, v0, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 562
    :cond_c7
    return-void
.end method

.method static id(I)Ljava/util/UUID;
    .registers 3

    .line 82
    sget-object v0, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    invoke-static {p0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string v1, "000000%02x-000f-11e1-9ab4-0002a5d5c51b"

    invoke-static {v0, v1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Ljava/util/UUID;->fromString(Ljava/lang/String;)Ljava/util/UUID;

    move-result-object p0

    return-object p0
.end method

.method private initializeFeedback()V
    .registers 16

    .line 434
    iget-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz v0, :cond_137

    iget-boolean v0, p0, Lpenfix/PenFeedback;->ready:Z

    if-nez v0, :cond_137

    iget-boolean v0, p0, Lpenfix/PenFeedback;->initializing:Z

    if-nez v0, :cond_137

    iget-boolean v0, p0, Lpenfix/PenFeedback;->servicesReady:Z

    if-eqz v0, :cond_137

    iget-boolean v0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-nez v0, :cond_137

    iget-boolean v0, p0, Lpenfix/PenFeedback;->commonRecovering:Z

    if-eqz v0, :cond_1a

    goto/16 :goto_137

    .line 437
    :cond_1a
    iget-boolean v0, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    iget-object v1, p0, Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;

    const/4 v2, 0x0

    const/4 v3, 0x1

    if-eqz v1, :cond_24

    move v1, v3

    goto :goto_25

    :cond_24
    move v1, v2

    :goto_25
    iget-object v4, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-eqz v4, :cond_3b

    iget-object v4, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    .line 438
    invoke-virtual {v4}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v4

    if-nez v4, :cond_3b

    iget-object v4, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v4}, Lpenfix/core/FactoryCommonLifecycle;->subscribed()Z

    move-result v4

    if-nez v4, :cond_3b

    move v4, v3

    goto :goto_3c

    :cond_3b
    move v4, v2

    .line 437
    :goto_3c
    invoke-static {v0, v1, v4}, Lpenfix/core/WakePreparationOrder;->defer(ZZZ)Z

    move-result v0

    if-eqz v0, :cond_48

    .line 439
    const-string v0, "FACTORY_FEEDBACK_PREPARE_DEFER reason=COMMON_READBACK"

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    return-void

    .line 442
    :cond_48
    :try_start_48
    iget-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    .line 443
    sget-object v1, Lpenfix/PenFeedback;->SERVICE:Ljava/util/UUID;

    invoke-virtual {v0, v1}, Landroid/bluetooth/BluetoothGatt;->getService(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattService;

    move-result-object v1

    if-eqz v1, :cond_113

    .line 444
    sget-object v4, Lpenfix/PenFeedback;->CONT:Ljava/util/UUID;

    const/4 v5, 0x4

    invoke-static {v1, v4, v5}, Lpenfix/PenFeedback;->required(Landroid/bluetooth/BluetoothGattService;Ljava/util/UUID;I)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v4

    iput-object v4, p0, Lpenfix/PenFeedback;->continuous:Landroid/bluetooth/BluetoothGattCharacteristic;

    .line 445
    sget-object v4, Lpenfix/PenFeedback;->IMPACT:Ljava/util/UUID;

    const/16 v5, 0x8

    invoke-static {v1, v4, v5}, Lpenfix/PenFeedback;->required(Landroid/bluetooth/BluetoothGattService;Ljava/util/UUID;I)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v4

    iput-object v4, p0, Lpenfix/PenFeedback;->impact:Landroid/bluetooth/BluetoothGattCharacteristic;

    .line 446
    sget-object v4, Lpenfix/PenFeedback;->SWITCH:Ljava/util/UUID;

    invoke-static {v1, v4, v5}, Lpenfix/PenFeedback;->required(Landroid/bluetooth/BluetoothGattService;Ljava/util/UUID;I)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v7

    .line 447
    sget-object v4, Lpenfix/PenFeedback;->REQUEST:Ljava/util/UUID;

    invoke-static {v1, v4, v5}, Lpenfix/PenFeedback;->required(Landroid/bluetooth/BluetoothGattService;Ljava/util/UUID;I)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v4

    .line 448
    sget-object v5, Lpenfix/PenFeedback;->INFO:Ljava/util/UUID;

    const/16 v6, 0x10

    invoke-static {v1, v5, v6}, Lpenfix/PenFeedback;->required(Landroid/bluetooth/BluetoothGattService;Ljava/util/UUID;I)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v1

    .line 449
    sget-object v5, Lpenfix/PenFeedback;->CCC:Ljava/util/UUID;

    invoke-virtual {v1, v5}, Landroid/bluetooth/BluetoothGattCharacteristic;->getDescriptor(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattDescriptor;

    move-result-object v5

    .line 450
    if-eqz v5, :cond_10b

    invoke-virtual {v0, v1, v3}, Landroid/bluetooth/BluetoothGatt;->setCharacteristicNotification(Landroid/bluetooth/BluetoothGattCharacteristic;Z)Z

    move-result v0

    if-eqz v0, :cond_10b

    .line 451
    iget-object v0, p0, Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;

    if-eqz v0, :cond_91

    iget-boolean v0, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-nez v0, :cond_91

    move v0, v3

    goto :goto_92

    :cond_91
    move v0, v2

    .line 452
    :goto_92
    iget-object v1, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v6, Lpenfix/PenFeedback$Write;

    sget-object v8, Landroid/bluetooth/BluetoothGattDescriptor;->ENABLE_NOTIFICATION_VALUE:[B

    invoke-direct {v6, v5, v8, v0}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattDescriptor;[BZ)V

    invoke-virtual {v1, v6}, Ljava/util/ArrayDeque;->add(Ljava/lang/Object;)Z

    .line 453
    iget-object v1, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v5, Lpenfix/PenFeedback$Write;

    new-array v8, v3, [B

    aput-byte v3, v8, v2

    const/4 v10, 0x0

    const/4 v11, 0x0

    const/4 v9, 0x2

    move-object v6, v5

    move v12, v0

    invoke-direct/range {v6 .. v12}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZZZ)V

    invoke-virtual {v1, v5}, Ljava/util/ArrayDeque;->add(Ljava/lang/Object;)Z

    .line 454
    iget-object v1, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v5, Lpenfix/PenFeedback$Write;

    new-array v10, v3, [B

    aput-byte v3, v10, v2

    const/4 v12, 0x0

    const/4 v13, 0x0

    const/4 v11, 0x2

    move-object v8, v5

    move-object v9, v4

    move v14, v0

    invoke-direct/range {v8 .. v14}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZZZ)V

    invoke-virtual {v1, v5}, Ljava/util/ArrayDeque;->add(Ljava/lang/Object;)Z

    .line 456
    if-eqz v0, :cond_100

    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v1, Lpenfix/PenFeedback$Write;

    iget-object v5, p0, Lpenfix/PenFeedback;->continuous:Landroid/bluetooth/BluetoothGattCharacteristic;

    sget-object v6, Lpenfix/PenFeedback;->ZERO:[B

    const/4 v9, 0x0

    const/4 v10, 0x1

    const/4 v7, 0x1

    const/4 v8, 0x0

    move-object v4, v1

    invoke-direct/range {v4 .. v10}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZZZ)V

    invoke-virtual {v0, v1}, Ljava/util/ArrayDeque;->add(Ljava/lang/Object;)Z

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "FACTORY_FEEDBACK_PREPARE generation="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lpenfix/PenFeedback;->preparingWake:Lpenfix/PenFeedback$Wake;

    iget-wide v1, v1, Lpenfix/PenFeedback$Wake;->token:J

    invoke-virtual {v0, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " lease=0 waveform=ZERO deadline="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v1, p0, Lpenfix/PenFeedback;->wakeHoldDeadline:J

    invoke-virtual {v0, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 457
    :cond_100
    iput-boolean v3, p0, Lpenfix/PenFeedback;->initializing:Z

    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    const-string v0, "DISCOVERED initialization queued"

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 458
    goto :goto_136

    .line 450
    :cond_10b
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "notification missing"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 443
    :cond_113
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "service missing"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_11b
    .catch Ljava/lang/Exception; {:try_start_48 .. :try_end_11b} :catch_11b

    .line 458
    :catch_11b
    move-exception v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "CONTRACT "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V

    .line 459
    :goto_136
    return-void

    .line 434
    :cond_137
    :goto_137
    return-void
.end method

.method static synthetic lambda$closeGatt$24(Lpenfix/PenFeedback$Write;)Z
    .registers 1

    .line 539
    iget-object p0, p0, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-nez p0, :cond_6

    const/4 p0, 0x1

    goto :goto_7

    :cond_6
    const/4 p0, 0x0

    :goto_7
    return p0
.end method

.method static synthetic lambda$finishWake$9(Lpenfix/PenFeedback$Write;)Z
    .registers 1

    .line 175
    iget-boolean p0, p0, Lpenfix/PenFeedback$Write;->wake:Z

    return p0
.end method

.method static synthetic lambda$pruneEffects$15(Lpenfix/PenFeedback$Write;)Z
    .registers 1

    .line 275
    iget-boolean p0, p0, Lpenfix/PenFeedback$Write;->effect:Z

    return p0
.end method

.method private maybeSyncScreen()V
    .registers 4

    .line 416
    iget-object v0, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-eqz v0, :cond_95

    iget-object v0, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v0}, Lpenfix/core/FactoryCommonLifecycle;->subscribed()Z

    move-result v0

    if-eqz v0, :cond_95

    iget-object v0, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v0}, Lpenfix/core/FactoryCommonLifecycle;->restoring()Z

    move-result v0

    if-nez v0, :cond_95

    iget-boolean v0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-nez v0, :cond_95

    iget-object v0, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    if-nez v0, :cond_95

    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_95

    iget-object v0, p0, Lpenfix/PenFeedback;->desired:[B

    if-nez v0, :cond_95

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v0, v0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-nez v0, :cond_95

    iget-object v0, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    if-eqz v0, :cond_35

    goto :goto_95

    .line 418
    :cond_35
    iget-boolean v0, p0, Lpenfix/PenFeedback;->hostTargetPending:Z

    if-eqz v0, :cond_94

    iget-boolean v0, p0, Lpenfix/PenFeedback;->nativeAwake:Z

    if-eqz v0, :cond_94

    iget-object v0, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v0}, Lpenfix/core/FactoryCommonLifecycle;->hostTargetReady()Z

    move-result v0

    if-nez v0, :cond_46

    goto :goto_94

    .line 419
    :cond_46
    const/4 v0, 0x0

    iput-boolean v0, p0, Lpenfix/PenFeedback;->hostTargetPending:Z

    .line 420
    iget-object v0, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iget-boolean v1, p0, Lpenfix/PenFeedback;->screenAwake:Z

    invoke-virtual {v0, v1}, Lpenfix/core/FactoryCommonLifecycle;->syncHostTarget(Z)Z

    move-result v0

    .line 421
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "HOST_TARGET_BEGIN target="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-boolean v2, p0, Lpenfix/PenFeedback;->screenAwake:Z

    if-eqz v2, :cond_63

    const-string v2, "ON"

    goto :goto_65

    :cond_63
    const-string v2, "OFF"

    :goto_65
    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " origin="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-object v2, p0, Lpenfix/PenFeedback;->hostTargetOrigin:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " accepted="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " restore_screen=0"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p0, v1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 422
    if-eqz v0, :cond_93

    iget-wide v0, p0, Lpenfix/PenFeedback;->ownerDeadline:J

    invoke-direct {p0, v0, v1}, Lpenfix/PenFeedback;->armCommonRestore(J)V

    .line 423
    :cond_93
    return-void

    .line 418
    :cond_94
    :goto_94
    return-void

    .line 417
    :cond_95
    :goto_95
    return-void
.end method

.method static now()J
    .registers 2

    .line 573
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    return-wide v0
.end method

.method private observedNotification(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;[B)V
    .registers 6

    .line 326
    iget-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-ne p1, v0, :cond_43

    if-eqz p2, :cond_43

    iget-object p1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-eqz p1, :cond_43

    sget-object p1, Lpenfix/PenFeedback;->WAKE_CHARACTER:Ljava/util/UUID;

    invoke-virtual {p2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getUuid()Ljava/util/UUID;

    move-result-object v0

    invoke-virtual {p1, v0}, Ljava/util/UUID;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_17

    goto :goto_43

    .line 327
    :cond_17
    if-nez p3, :cond_1b

    const/4 p1, 0x0

    goto :goto_21

    :cond_1b
    invoke-virtual {p3}, [B->clone()Ljava/lang/Object;

    move-result-object p1

    check-cast p1, [B

    .line 328
    :goto_21
    iget-object p3, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iget-wide v0, p0, Lpenfix/PenFeedback;->commonSession:J

    invoke-virtual {p2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getUuid()Ljava/util/UUID;

    move-result-object p2

    invoke-virtual {p2}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-virtual {p3, v0, v1, p2, p1}, Lpenfix/core/FactoryCommonLifecycle;->notification(JLjava/lang/String;[B)V

    .line 329
    invoke-static {p1}, Lpenfix/core/FactoryCommonLifecycle;->screen([B)Lpenfix/core/FactoryCommonLifecycle$Screen;

    move-result-object p1

    sget-object p2, Lpenfix/core/FactoryCommonLifecycle$Screen;->UNKNOWN:Lpenfix/core/FactoryCommonLifecycle$Screen;

    if-eq p1, p2, :cond_42

    iget-object p1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance p2, Lpenfix/PenFeedback$$ExternalSyntheticLambda27;

    invoke-direct {p2, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda27;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {p1, p2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 330
    :cond_42
    return-void

    .line 326
    :cond_43
    :goto_43
    return-void
.end method

.method private observedRead(Landroid/bluetooth/BluetoothGatt;Landroid/bluetooth/BluetoothGattCharacteristic;Landroid/bluetooth/BluetoothGattDescriptor;[BI)V
    .registers 10

    .line 332
    iget-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-ne p1, v0, :cond_76

    iget-object p1, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    if-eqz p1, :cond_76

    iget-object p1, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-object p1, p1, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-eqz p1, :cond_76

    iget-object p1, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-boolean p1, p1, Lpenfix/PenFeedback$Write;->read:Z

    if-eqz p1, :cond_76

    iget-object p1, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-object p1, p1, Lpenfix/PenFeedback$Write;->ch:Landroid/bluetooth/BluetoothGattCharacteristic;

    if-ne p1, p2, :cond_76

    iget-object p1, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-object p1, p1, Lpenfix/PenFeedback$Write;->descriptor:Landroid/bluetooth/BluetoothGattDescriptor;

    if-ne p1, p3, :cond_76

    iget-object p1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-nez p1, :cond_25

    goto :goto_76

    .line 333
    :cond_25
    const/4 p1, 0x0

    if-nez p4, :cond_2a

    move-object p2, p1

    goto :goto_30

    :cond_2a
    invoke-virtual {p4}, [B->clone()Ljava/lang/Object;

    move-result-object p2

    check-cast p2, [B

    :goto_30
    iget-object p3, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iput-object p1, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    iget-wide v0, p0, Lpenfix/PenFeedback;->writeRevision:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->writeRevision:J

    .line 334
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p4, "COMMON_READ op="

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p4, p3, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p4, " status="

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p4, " bytes="

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-static {p2}, Ljava/util/Arrays;->toString([B)Ljava/lang/String;

    move-result-object p4

    invoke-virtual {p1, p4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 335
    iget-object p1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    iget-object p3, p3, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    invoke-virtual {p1, p3, p5, p2}, Lpenfix/core/FactoryCommonLifecycle;->read(Lpenfix/core/FactoryCommonLifecycle$Op;I[B)V

    .line 336
    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    .line 337
    return-void

    .line 332
    :cond_76
    :goto_76
    return-void
.end method

.method private preparationGate(Lpenfix/PenFeedback$Wake;)Z
    .registers 16

    .line 207
    const/4 v0, 0x0

    if-eqz p1, :cond_4f

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v1

    iget-wide v3, p0, Lpenfix/PenFeedback;->wakeHoldDeadline:J

    iget-boolean v5, p1, Lpenfix/PenFeedback$Wake;->factory:Z

    iget-wide v6, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    iget-wide v8, p1, Lpenfix/PenFeedback$Wake;->token:J

    cmp-long v6, v6, v8

    const/4 v13, 0x1

    if-nez v6, :cond_16

    move v6, v13

    goto :goto_17

    :cond_16
    move v6, v0

    :goto_17
    iget-object v7, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz v7, :cond_1d

    move v7, v13

    goto :goto_1e

    :cond_1d
    move v7, v0

    :goto_1e
    iget-boolean v8, p0, Lpenfix/PenFeedback;->permitted:Z

    if-eqz v8, :cond_28

    iget-boolean v8, p0, Lpenfix/PenFeedback;->controlPermitted:Z

    if-eqz v8, :cond_28

    move v8, v13

    goto :goto_29

    :cond_28
    move v8, v0

    .line 209
    :goto_29
    const-string v9, "/sys/class/backlight/panel0-backlight/bl_power"

    invoke-static {v9}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v9

    const-string v10, "0"

    invoke-virtual {v9, v10}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v9

    .line 210
    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v10

    iget-object v10, v10, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v11, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v10, v11, :cond_41

    move v10, v13

    goto :goto_42

    :cond_41
    move v10, v0

    :goto_42
    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->wakeGate(Lpenfix/PenFeedback$Wake;)Z

    move-result v11

    iget-boolean v12, p0, Lpenfix/PenFeedback;->feedbackDemand:Z

    .line 207
    invoke-static/range {v1 .. v12}, Lpenfix/core/WakePreparationPolicy;->allows(JJZZZZZZZZ)Z

    move-result p1

    if-eqz p1, :cond_4f

    move v0, v13

    :cond_4f
    return v0
.end method

.method private pruneEffects()V
    .registers 3

    .line 275
    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v1, Lpenfix/PenFeedback$$ExternalSyntheticLambda3;

    invoke-direct {v1}, Lpenfix/PenFeedback$$ExternalSyntheticLambda3;-><init>()V

    invoke-virtual {v0, v1}, Ljava/util/ArrayDeque;->removeIf(Ljava/util/function/Predicate;)Z

    return-void
.end method

.method private queueWake()V
    .registers 10

    .line 158
    iget-object v0, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    if-eqz v0, :cond_9c

    iget-boolean v1, v0, Lpenfix/PenFeedback$Wake;->queued:Z

    if-eqz v1, :cond_a

    goto/16 :goto_9c

    .line 159
    :cond_a
    iget-boolean v1, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-nez v1, :cond_9b

    iget-boolean v1, p0, Lpenfix/PenFeedback;->hardClosing:Z

    if-nez v1, :cond_9b

    iget-object v1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-nez v1, :cond_18

    goto/16 :goto_9b

    .line 160
    :cond_18
    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->wakeGate(Lpenfix/PenFeedback$Wake;)Z

    move-result v1

    const/4 v2, 0x0

    if-nez v1, :cond_25

    const-string v0, "WRITE_GATE_REJECTED"

    invoke-direct {p0, v2, v0}, Lpenfix/PenFeedback;->finishWake(ZLjava/lang/String;)V

    return-void

    .line 162
    :cond_25
    :try_start_25
    iget-object v1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    sget-object v3, Lpenfix/PenFeedback;->WAKE_SERVICE:Ljava/util/UUID;

    invoke-virtual {v1, v3}, Landroid/bluetooth/BluetoothGatt;->getService(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattService;

    move-result-object v1

    .line 163
    if-nez v1, :cond_31

    const/4 v1, 0x0

    goto :goto_39

    :cond_31
    sget-object v3, Lpenfix/PenFeedback;->WAKE_CHARACTER:Ljava/util/UUID;

    const/16 v4, 0x8

    invoke-static {v1, v3, v4}, Lpenfix/PenFeedback;->required(Landroid/bluetooth/BluetoothGattService;Ljava/util/UUID;I)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v1

    :goto_39
    iput-object v1, p0, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    .line 164
    iget-object v1, p0, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    if-eqz v1, :cond_77

    .line 165
    const/4 v1, 0x1

    iput-boolean v1, v0, Lpenfix/PenFeedback$Wake;->queued:Z

    .line 167
    iget-object v0, p0, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    invoke-virtual {v0}, Landroid/bluetooth/BluetoothGattCharacteristic;->getWriteType()I

    move-result v6

    .line 168
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "NATIVE_WAKE_FACTORY_WRITE_TYPE="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 169
    iget-object v0, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    new-instance v1, Lpenfix/PenFeedback$Write;

    iget-object v4, p0, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    const/4 v3, 0x2

    new-array v5, v3, [B

    fill-array-data v5, :array_9e

    const/4 v7, 0x0

    const/4 v8, 0x1

    move-object v3, v1

    invoke-direct/range {v3 .. v8}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZZ)V

    invoke-virtual {v0, v1}, Ljava/util/ArrayDeque;->addFirst(Ljava/lang/Object;)V

    .line 170
    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    .line 171
    goto :goto_9a

    .line 164
    :cond_77
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "native wake service missing"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_7f
    .catch Ljava/lang/Exception; {:try_start_25 .. :try_end_7f} :catch_7f

    .line 171
    :catch_7f
    move-exception v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "CONTRACT "

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v2, v0}, Lpenfix/PenFeedback;->finishWake(ZLjava/lang/String;)V

    .line 172
    :goto_9a
    return-void

    .line 159
    :cond_9b
    :goto_9b
    return-void

    .line 158
    :cond_9c
    :goto_9c
    return-void

    nop

    :array_9e
    .array-data 1
        0x5t
        0x5t
    .end array-data
.end method

.method private static required(Landroid/bluetooth/BluetoothGattService;Ljava/util/UUID;I)Landroid/bluetooth/BluetoothGattCharacteristic;
    .registers 4

    .line 462
    invoke-virtual {p0, p1}, Landroid/bluetooth/BluetoothGattService;->getCharacteristic(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object p0

    .line 463
    if-eqz p0, :cond_e

    invoke-virtual {p0}, Landroid/bluetooth/BluetoothGattCharacteristic;->getProperties()I

    move-result v0

    and-int/2addr p2, v0

    if-eqz p2, :cond_e

    return-object p0

    :cond_e
    new-instance p0, Ljava/lang/IllegalStateException;

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "characteristic "

    invoke-virtual {p2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
.end method

.method private scheduleIdle()V
    .registers 9

    .line 529
    iget-wide v0, p0, Lpenfix/PenFeedback;->idleRevision:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->idleRevision:J

    .line 530
    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v2

    const-wide/16 v4, 0x1388

    add-long/2addr v2, v4

    iput-wide v2, p0, Lpenfix/PenFeedback;->idleDeadline:J

    .line 531
    iget-wide v2, p0, Lpenfix/PenFeedback;->idleDeadline:J

    iput-wide v2, p0, Lpenfix/PenFeedback;->ownerDeadline:J

    iget-wide v2, p0, Lpenfix/PenFeedback;->idleDeadline:J

    invoke-direct {p0, v2, v3}, Lpenfix/PenFeedback;->armCommonRestore(J)V

    .line 532
    iget-boolean v2, p0, Lpenfix/PenFeedback;->commonAttempted:Z

    if-nez v2, :cond_29

    iget-object v2, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v3, Lpenfix/PenFeedback$$ExternalSyntheticLambda13;

    invoke-direct {v3, p0, v0, v1}, Lpenfix/PenFeedback$$ExternalSyntheticLambda13;-><init>(Lpenfix/PenFeedback;J)V

    const-wide/16 v6, 0x28a

    invoke-virtual {v2, v3, v6, v7}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 533
    :cond_29
    iget-object v2, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v3, Lpenfix/PenFeedback$$ExternalSyntheticLambda14;

    invoke-direct {v3, p0, v0, v1}, Lpenfix/PenFeedback$$ExternalSyntheticLambda14;-><init>(Lpenfix/PenFeedback;J)V

    invoke-virtual {v2, v3, v4, v5}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 534
    return-void
.end method

.method private startCommonOrWake()V
    .registers 18

    .line 339
    move-object/from16 v7, p0

    iget-object v0, v7, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz v0, :cond_15a

    iget-boolean v0, v7, Lpenfix/PenFeedback;->servicesReady:Z

    if-eqz v0, :cond_15a

    iget-boolean v0, v7, Lpenfix/PenFeedback;->gattClosing:Z

    if-nez v0, :cond_15a

    iget-boolean v0, v7, Lpenfix/PenFeedback;->closed:Z

    if-eqz v0, :cond_14

    goto/16 :goto_15a

    .line 340
    :cond_14
    iget-boolean v0, v7, Lpenfix/PenFeedback;->commonAttempted:Z

    if-eqz v0, :cond_30

    iget-object v0, v7, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-eqz v0, :cond_2c

    iget-object v0, v7, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v0}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result v0

    if-nez v0, :cond_2c

    iget-object v0, v7, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v0}, Lpenfix/core/FactoryCommonLifecycle;->subscribed()Z

    move-result v0

    if-eqz v0, :cond_2f

    :cond_2c
    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->queueWake()V

    :cond_2f
    return-void

    .line 341
    :cond_30
    iget-object v0, v7, Lpenfix/PenFeedback;->commonJournal:Lpenfix/core/FactoryCommonJournal;

    invoke-virtual {v0}, Lpenfix/core/FactoryCommonJournal;->load()Lpenfix/core/FactoryCommonJournal$Loaded;

    move-result-object v8

    .line 343
    iget-object v0, v8, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    sget-object v1, Lpenfix/core/FactoryCommonJournal$Kind;->MISSING:Lpenfix/core/FactoryCommonJournal$Kind;

    if-ne v0, v1, :cond_51

    iget-object v0, v7, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    if-nez v0, :cond_51

    iget-boolean v0, v7, Lpenfix/PenFeedback;->ready:Z

    if-eqz v0, :cond_50

    iget-object v0, v7, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    if-nez v0, :cond_50

    iget-object v0, v7, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    invoke-virtual {v0}, Ljava/util/ArrayDeque;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_51

    :cond_50
    return-void

    .line 344
    :cond_51
    const/4 v0, 0x1

    iput-boolean v0, v7, Lpenfix/PenFeedback;->commonAttempted:Z

    .line 345
    iget-object v1, v8, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    sget-object v2, Lpenfix/core/FactoryCommonJournal$Kind;->INVALID:Lpenfix/core/FactoryCommonJournal$Kind;

    if-ne v1, v2, :cond_63

    const-string v0, "COMMON_JOURNAL_INVALID retained=1 no_common_mutation=1"

    invoke-virtual {v7, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->queueWake()V

    return-void

    .line 347
    :cond_63
    const/4 v9, 0x0

    :try_start_64
    iget-object v1, v7, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    sget-object v2, Lpenfix/PenFeedback;->WAKE_SERVICE:Ljava/util/UUID;

    invoke-virtual {v1, v2}, Landroid/bluetooth/BluetoothGatt;->getService(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattService;

    move-result-object v1

    .line 348
    sget-object v2, Lpenfix/PenFeedback;->WAKE_CHARACTER:Ljava/util/UUID;

    const/16 v3, 0x1a

    invoke-static {v1, v2, v3}, Lpenfix/PenFeedback;->required(Landroid/bluetooth/BluetoothGattService;Ljava/util/UUID;I)Landroid/bluetooth/BluetoothGattCharacteristic;

    move-result-object v1

    iput-object v1, v7, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    .line 349
    nop

    .line 350
    iget-object v1, v7, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    invoke-virtual {v1}, Landroid/bluetooth/BluetoothGattCharacteristic;->getProperties()I

    move-result v1

    and-int/2addr v1, v3

    if-ne v1, v3, :cond_118

    .line 351
    iget-object v1, v7, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    sget-object v2, Lpenfix/PenFeedback;->CCC:Ljava/util/UUID;

    invoke-virtual {v1, v2}, Landroid/bluetooth/BluetoothGattCharacteristic;->getDescriptor(Ljava/util/UUID;)Landroid/bluetooth/BluetoothGattDescriptor;

    move-result-object v6

    .line 352
    if-eqz v6, :cond_110

    iget-object v1, v7, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    iget-object v2, v7, Lpenfix/PenFeedback;->wakeCharacter:Landroid/bluetooth/BluetoothGattCharacteristic;

    invoke-virtual {v1, v2, v0}, Landroid/bluetooth/BluetoothGatt;->setCharacteristicNotification(Landroid/bluetooth/BluetoothGattCharacteristic;Z)Z

    move-result v1

    if-eqz v1, :cond_110

    .line 353
    iget-object v3, v7, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    iget-wide v14, v7, Lpenfix/PenFeedback;->commonSession:J

    .line 354
    iget-object v1, v7, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    if-nez v1, :cond_a4

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v1

    const-wide/16 v4, 0x1388

    add-long/2addr v1, v4

    goto :goto_a8

    :cond_a4
    iget-object v1, v7, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    iget-wide v1, v1, Lpenfix/PenFeedback$Wake;->deadline:J

    :goto_a8
    move-wide v12, v1

    .line 355
    iput-wide v12, v7, Lpenfix/PenFeedback;->ownerDeadline:J

    iget-object v1, v8, Lpenfix/core/FactoryCommonJournal$Loaded;->value:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iput-object v1, v7, Lpenfix/PenFeedback;->pendingRecord:Lpenfix/core/FactoryCommonLifecycle$Pending;

    iget-object v1, v8, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    sget-object v2, Lpenfix/core/FactoryCommonJournal$Kind;->VALID:Lpenfix/core/FactoryCommonJournal$Kind;

    if-ne v1, v2, :cond_b6

    goto :goto_b7

    :cond_b6
    move v0, v9

    :goto_b7
    iput-boolean v0, v7, Lpenfix/PenFeedback;->commonRecovering:Z

    .line 356
    new-instance v0, Lpenfix/core/FactoryCommonLifecycle;

    new-instance v11, Lpenfix/PenFeedback$2;

    move-object v1, v11

    move-object/from16 v2, p0

    move-wide v4, v14

    invoke-direct/range {v1 .. v6}, Lpenfix/PenFeedback$2;-><init>(Lpenfix/PenFeedback;Landroid/bluetooth/BluetoothGatt;JLandroid/bluetooth/BluetoothGattDescriptor;)V

    iget-object v1, v8, Lpenfix/core/FactoryCommonJournal$Loaded;->value:Lpenfix/core/FactoryCommonLifecycle$Pending;

    move-object v10, v0

    move-wide v2, v12

    move-wide v12, v14

    move-wide v4, v14

    move-wide v14, v2

    move-object/from16 v16, v1

    invoke-direct/range {v10 .. v16}, Lpenfix/core/FactoryCommonLifecycle;-><init>(Lpenfix/core/FactoryCommonLifecycle$Port;JJLpenfix/core/FactoryCommonLifecycle$Pending;)V

    iput-object v0, v7, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    .line 399
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "COMMON_BEGIN session="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " recovery="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-boolean v1, v7, Lpenfix/PenFeedback;->commonRecovering:Z

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " deadline="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " new_client=0"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v7, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 400
    iget-object v0, v7, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {v0}, Lpenfix/core/FactoryCommonLifecycle;->start()V

    invoke-direct {v7, v2, v3}, Lpenfix/PenFeedback;->armCommonRestore(J)V

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->drain()V

    goto :goto_158

    .line 352
    :cond_110
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "common local notification unavailable"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0

    .line 350
    :cond_118
    new-instance v0, Ljava/lang/IllegalStateException;

    const-string v1, "common properties changed"

    invoke-direct {v0, v1}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw v0
    :try_end_120
    .catch Ljava/lang/Exception; {:try_start_64 .. :try_end_120} :catch_120

    .line 401
    :catch_120
    move-exception v0

    iput-boolean v9, v7, Lpenfix/PenFeedback;->commonRecovering:Z

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "COMMON_SETUP_FAILED "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " pending="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, v8, Lpenfix/core/FactoryCommonJournal$Loaded;->kind:Lpenfix/core/FactoryCommonJournal$Kind;

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v7, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->queueWake()V

    iget-boolean v0, v7, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-eqz v0, :cond_158

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->initializeFeedback()V

    goto :goto_159

    :cond_158
    :goto_158
    nop

    .line 402
    :goto_159
    return-void

    .line 339
    :cond_15a
    :goto_15a
    return-void
.end method

.method private startEffect([B)V
    .registers 6

    .line 267
    iget-wide v0, p0, Lpenfix/PenFeedback;->strokeRevision:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->strokeRevision:J

    iget-wide v0, p0, Lpenfix/PenFeedback;->idleRevision:J

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->idleRevision:J

    iput-object p1, p0, Lpenfix/PenFeedback;->desired:[B

    invoke-direct {p0}, Lpenfix/PenFeedback;->pruneEffects()V

    invoke-direct {p0}, Lpenfix/PenFeedback;->ensure()V

    .line 268
    iget-boolean v0, p0, Lpenfix/PenFeedback;->ready:Z

    if-eqz v0, :cond_23

    new-instance v0, Lpenfix/PenFeedback$Write;

    iget-object v1, p0, Lpenfix/PenFeedback;->continuous:Landroid/bluetooth/BluetoothGattCharacteristic;

    const/4 v2, 0x1

    invoke-direct {v0, v1, p1, v2, v2}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZ)V

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->enqueue(Lpenfix/PenFeedback$Write;)V

    .line 269
    :cond_23
    return-void
.end method

.method private stopEffect()V
    .registers 5

    .line 271
    iget-wide v0, p0, Lpenfix/PenFeedback;->strokeRevision:J

    const-wide/16 v2, 0x1

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->strokeRevision:J

    const/4 v0, 0x0

    iput-object v0, p0, Lpenfix/PenFeedback;->desired:[B

    iput-object v0, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    invoke-direct {p0}, Lpenfix/PenFeedback;->pruneEffects()V

    .line 272
    iget-boolean v0, p0, Lpenfix/PenFeedback;->ready:Z

    if-eqz v0, :cond_20

    new-instance v0, Lpenfix/PenFeedback$Write;

    iget-object v1, p0, Lpenfix/PenFeedback;->continuous:Landroid/bluetooth/BluetoothGattCharacteristic;

    sget-object v2, Lpenfix/PenFeedback;->ZERO:[B

    const/4 v3, 0x1

    invoke-direct {v0, v1, v2, v3, v3}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZ)V

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->enqueue(Lpenfix/PenFeedback$Write;)V

    .line 273
    :cond_20
    invoke-direct {p0}, Lpenfix/PenFeedback;->scheduleIdle()V

    .line 274
    return-void
.end method

.method private tick()V
    .registers 5

    .line 565
    const/4 v0, 0x0

    iput-boolean v0, p0, Lpenfix/PenFeedback;->watching:Z

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v1

    .line 566
    iget-object v3, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v3, v3, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v3, v1, v2}, Llocal/penfix/compat/FeedbackPolicy$Lease;->expiredStroke(J)Z

    move-result v3

    if-eqz v3, :cond_20

    iget-object v3, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v3, v3, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v3}, Llocal/penfix/compat/FeedbackPolicy$Lease;->stop()V

    invoke-direct {p0}, Lpenfix/PenFeedback;->stopEffect()V

    const-string v3, "STROKE_EXPIRED"

    invoke-virtual {p0, v3}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 567
    :cond_20
    iget-object v3, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v3, v3, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v3, v3, Llocal/penfix/compat/FeedbackPolicy$Lease;->active:Z

    if-eqz v3, :cond_50

    iget-object v3, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v3, v3, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v3, v1, v2}, Llocal/penfix/compat/FeedbackPolicy$Lease;->owns(J)Z

    move-result v1

    if-nez v1, :cond_50

    .line 568
    iget-object v1, p0, Lpenfix/PenFeedback;->desired:[B

    if-nez v1, :cond_3e

    iget-object v1, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v1, v1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v1, v1, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-eqz v1, :cond_3f

    :cond_3e
    const/4 v0, 0x1

    :cond_3f
    iget-object v1, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v1, v1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v1}, Llocal/penfix/compat/FeedbackPolicy$Lease;->release()V

    .line 569
    if-eqz v0, :cond_4b

    invoke-direct {p0}, Lpenfix/PenFeedback;->stopEffect()V

    :cond_4b
    const-string v0, "LEASE_EXPIRED"

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 571
    :cond_50
    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v0, v0, Llocal/penfix/compat/FeedbackPolicy$Lease;->active:Z

    if-eqz v0, :cond_5b

    invoke-direct {p0}, Lpenfix/PenFeedback;->armWatchdog()V

    .line 572
    :cond_5b
    return-void
.end method

.method private wakeGate(Lpenfix/PenFeedback$Wake;)Z
    .registers 8

    .line 147
    iget-boolean v0, p0, Lpenfix/PenFeedback;->closed:Z

    const/4 v1, 0x0

    if-nez v0, :cond_a5

    iget-boolean v0, p1, Lpenfix/PenFeedback$Wake;->factory:Z

    if-eqz v0, :cond_e

    iget-boolean v0, p0, Lpenfix/PenFeedback;->controlPermitted:Z

    if-eqz v0, :cond_a5

    goto :goto_12

    :cond_e
    iget-boolean v0, p0, Lpenfix/PenFeedback;->permitted:Z

    if-eqz v0, :cond_a5

    :goto_12
    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v2

    iget-wide v4, p1, Lpenfix/PenFeedback$Wake;->deadline:J

    cmp-long v0, v2, v4

    if-ltz v0, :cond_1e

    goto/16 :goto_a5

    .line 149
    :cond_1e
    :try_start_1e
    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v0

    iget-object v0, v0, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v2, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v2, :cond_84

    iget-boolean v0, p1, Lpenfix/PenFeedback$Wake;->factory:Z

    if-nez v0, :cond_3a

    const-string v0, "/sys/class/backlight/panel0-backlight/bl_power"

    .line 150
    invoke-static {v0}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v2, "0"

    invoke-virtual {v0, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_84

    :cond_3a
    iget-object v0, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    iget-object v0, v0, Lpenfix/RomBluetooth;->adapter:Landroid/bluetooth/BluetoothAdapter;

    .line 151
    invoke-virtual {v0}, Landroid/bluetooth/BluetoothAdapter;->isEnabled()Z

    move-result v0

    if-eqz v0, :cond_84

    iget-object v0, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    iget-object v0, v0, Lpenfix/RomBluetooth;->device:Landroid/bluetooth/BluetoothDevice;

    invoke-virtual {v0}, Landroid/bluetooth/BluetoothDevice;->getBondState()I

    move-result v0

    const/16 v2, 0xc

    if-eq v0, v2, :cond_51

    goto :goto_84

    .line 152
    :cond_51
    iget-boolean v0, p1, Lpenfix/PenFeedback$Wake;->factory:Z

    if-eqz v0, :cond_6a

    iget-object v0, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0}, Lpenfix/RomBluetooth;->permitsControl()Z

    move-result v0

    if-eqz v0, :cond_69

    iget-object v0, p1, Lpenfix/PenFeedback$Wake;->hidGate:Ljava/util/function/BooleanSupplier;

    if-eqz v0, :cond_69

    iget-object v0, p1, Lpenfix/PenFeedback$Wake;->hidGate:Ljava/util/function/BooleanSupplier;

    invoke-interface {v0}, Ljava/util/function/BooleanSupplier;->getAsBoolean()Z

    move-result v0

    if-nez v0, :cond_6a

    :cond_69
    return v1

    .line 153
    :cond_6a
    iget-object v0, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0}, Lpenfix/RomBluetooth;->transport()Lpenfix/RomBluetooth$Transport;

    move-result-object v0

    .line 154
    iget v2, v0, Lpenfix/RomBluetooth$Transport;->state:I

    if-lez v2, :cond_83

    iget-wide v2, v0, Lpenfix/RomBluetooth$Transport;->epoch:J

    iget-wide v4, p1, Lpenfix/PenFeedback$Wake;->epoch:J

    cmp-long v2, v2, v4

    if-nez v2, :cond_83

    iget v0, v0, Lpenfix/RomBluetooth$Transport;->handle:I

    iget p1, p1, Lpenfix/PenFeedback$Wake;->handle:I
    :try_end_80
    .catch Ljava/lang/Exception; {:try_start_1e .. :try_end_80} :catch_85

    if-ne v0, p1, :cond_83

    const/4 v1, 0x1

    :cond_83
    return v1

    .line 151
    :cond_84
    :goto_84
    return v1

    .line 155
    :catch_85
    move-exception p1

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "NATIVE_WAKE_GATE_ERROR "

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    return v1

    .line 147
    :cond_a5
    :goto_a5
    return v1
.end method


# virtual methods
.method allowedUid(I)Z
    .registers 3

    .line 83
    iget v0, p0, Lpenfix/PenFeedback;->notesUid:I

    if-eq p1, v0, :cond_d

    iget v0, p0, Lpenfix/PenFeedback;->goodnotesUid:I

    if-eq p1, v0, :cond_d

    if-nez p1, :cond_b

    goto :goto_d

    :cond_b
    const/4 p1, 0x0

    goto :goto_e

    :cond_d
    :goto_d
    const/4 p1, 0x1

    :goto_e
    return p1
.end method

.method cancelNativeWake(JZ)V
    .registers 6

    .line 131
    iget-object v0, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v1, Lpenfix/PenFeedback$$ExternalSyntheticLambda26;

    invoke-direct {v1, p0, p1, p2, p3}, Lpenfix/PenFeedback$$ExternalSyntheticLambda26;-><init>(Lpenfix/PenFeedback;JZ)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 145
    return-void
.end method

.method public close()V
    .registers 5

    .line 580
    monitor-enter p0

    :try_start_1
    iget-boolean v0, p0, Lpenfix/PenFeedback;->closed:Z

    if-eqz v0, :cond_7

    monitor-exit p0

    return-void

    :cond_7
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/PenFeedback;->closed:Z

    monitor-exit p0
    :try_end_b
    .catchall {:try_start_1 .. :try_end_b} :catchall_2b

    .line 581
    new-instance v1, Ljava/util/concurrent/CountDownLatch;

    invoke-direct {v1, v0}, Ljava/util/concurrent/CountDownLatch;-><init>(I)V

    iput-object v1, p0, Lpenfix/PenFeedback;->shutdownDone:Ljava/util/concurrent/CountDownLatch;

    .line 582
    iget-object v0, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v2, Lpenfix/PenFeedback$$ExternalSyntheticLambda12;

    invoke-direct {v2, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda12;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {v0, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 583
    :try_start_1c
    sget-object v0, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v2, 0xb54

    invoke-virtual {v1, v2, v3, v0}, Ljava/util/concurrent/CountDownLatch;->await(JLjava/util/concurrent/TimeUnit;)Z
    :try_end_23
    .catch Ljava/lang/InterruptedException; {:try_start_1c .. :try_end_23} :catch_24

    goto :goto_25

    :catch_24
    move-exception v0

    .line 584
    :goto_25
    iget-object v0, p0, Lpenfix/PenFeedback;->thread:Landroid/os/HandlerThread;

    invoke-virtual {v0}, Landroid/os/HandlerThread;->quitSafely()Z

    .line 585
    return-void

    .line 580
    :catchall_2b
    move-exception v0

    :try_start_2c
    monitor-exit p0
    :try_end_2d
    .catchall {:try_start_2c .. :try_end_2d} :catchall_2b

    throw v0
.end method

.method factoryContext(ZZ)V
    .registers 4

    .line 115
    if-eqz p1, :cond_b

    if-eqz p2, :cond_9

    iget-boolean v0, p0, Lpenfix/PenFeedback;->factoryDeepSleep:Z

    if-nez v0, :cond_9

    goto :goto_b

    :cond_9
    const/4 v0, 0x0

    goto :goto_c

    :cond_b
    :goto_b
    const/4 v0, 0x1

    :goto_c
    iput-boolean p1, p0, Lpenfix/PenFeedback;->factoryIdentity:Z

    iput-boolean p2, p0, Lpenfix/PenFeedback;->factoryDeepSleep:Z

    .line 116
    if-eqz v0, :cond_1c

    iget-object p1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance p2, Lpenfix/PenFeedback$$ExternalSyntheticLambda20;

    invoke-direct {p2, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda20;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {p1, p2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 117
    :cond_1c
    return-void
.end method

.method input(Ljava/lang/String;)V
    .registers 3

    .line 250
    const-string v0, "BTN_TOUCH"

    invoke-virtual {p1, v0}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-eqz v0, :cond_1c

    const-string v0, "UP"

    invoke-virtual {p1, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result p1

    if-nez p1, :cond_11

    goto :goto_1c

    .line 251
    :cond_11
    iget-object p1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v0, Lpenfix/PenFeedback$$ExternalSyntheticLambda9;

    invoke-direct {v0, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda9;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {p1, v0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 254
    return-void

    .line 250
    :cond_1c
    :goto_1c
    return-void
.end method

.method synthetic lambda$armCommonRestore$18$penfix-PenFeedback(JLandroid/bluetooth/BluetoothGatt;J)V
    .registers 8

    .line 428
    iget-wide v0, p0, Lpenfix/PenFeedback;->commonTimerRevision:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_52

    iget-object p1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-ne p1, p3, :cond_52

    iget-object p1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    if-eqz p1, :cond_52

    iget-object p1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {p1}, Lpenfix/core/FactoryCommonLifecycle;->completed()Z

    move-result p1

    if-nez p1, :cond_52

    iget-boolean p1, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-eqz p1, :cond_1b

    goto :goto_52

    .line 429
    :cond_1b
    iget-object p1, p0, Lpenfix/PenFeedback;->desired:[B

    if-nez p1, :cond_51

    iget-object p1, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object p1, p1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean p1, p1, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-nez p1, :cond_51

    iget-object p1, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    if-eqz p1, :cond_2c

    goto :goto_51

    .line 430
    :cond_2c
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "COMMON_RESTORE_RESERVE deadline="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p4, p5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " lease_extension=0"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    iget-object p1, p0, Lpenfix/PenFeedback;->common:Lpenfix/core/FactoryCommonLifecycle;

    invoke-virtual {p1}, Lpenfix/core/FactoryCommonLifecycle;->close()V

    invoke-direct {p0}, Lpenfix/PenFeedback;->drain()V

    .line 431
    return-void

    .line 429
    :cond_51
    :goto_51
    return-void

    .line 428
    :cond_52
    :goto_52
    return-void
.end method

.method synthetic lambda$cancelNativeWake$7$penfix-PenFeedback(JJ)V
    .registers 7

    .line 142
    iget-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_11

    iget-wide p1, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    cmp-long p1, p1, p3

    if-nez p1, :cond_11

    const-string p1, "CANVAS_HANDOFF_EXPIRED"

    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->closeWakeHold(Ljava/lang/String;)V

    :cond_11
    return-void
.end method

.method synthetic lambda$cancelNativeWake$8$penfix-PenFeedback(JZ)V
    .registers 17

    .line 132
    move-object v6, p0

    move-wide v4, p1

    iget-object v0, v6, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    if-eqz v0, :cond_13

    iget-object v0, v6, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    iget-wide v0, v0, Lpenfix/PenFeedback$Wake;->token:J

    cmp-long v0, v0, v4

    if-nez v0, :cond_13

    const-string v0, "GENERATION_OR_INPUT_CANCEL"

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->cancelWake(Ljava/lang/String;)V

    .line 133
    :cond_13
    iget-wide v0, v6, Lpenfix/PenFeedback;->wakeHoldToken:J

    cmp-long v0, v0, v4

    if-nez v0, :cond_8b

    .line 134
    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v0

    .line 135
    iget-wide v2, v6, Lpenfix/PenFeedback;->wakeHoldDeadline:J

    if-eqz p3, :cond_37

    iget-boolean v7, v6, Lpenfix/PenFeedback;->wakeHoldFactory:Z

    if-eqz v7, :cond_37

    iget-boolean v7, v6, Lpenfix/PenFeedback;->permitted:Z

    if-eqz v7, :cond_37

    iget-boolean v7, v6, Lpenfix/PenFeedback;->controlPermitted:Z

    if-eqz v7, :cond_37

    iget-object v7, v6, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz v7, :cond_37

    iget-boolean v7, v6, Lpenfix/PenFeedback;->feedbackDemand:Z

    if-nez v7, :cond_37

    const/4 v7, 0x1

    goto :goto_38

    :cond_37
    const/4 v7, 0x0

    :goto_38
    invoke-static {v0, v1, v2, v3, v7}, Lpenfix/core/WakeHandoffPolicy;->deadline(JJZ)J

    move-result-wide v2

    .line 137
    cmp-long v7, v2, v0

    if-lez v7, :cond_86

    .line 140
    iput-wide v2, v6, Lpenfix/PenFeedback;->wakeHoldDeadline:J

    iget-wide v7, v6, Lpenfix/PenFeedback;->wakeHoldRevision:J

    const-wide/16 v9, 0x1

    add-long/2addr v7, v9

    iput-wide v7, v6, Lpenfix/PenFeedback;->wakeHoldRevision:J

    .line 141
    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "NATIVE_WAKE_CANVAS_HANDOFF generation="

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, p1, p2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v9

    const-string v10, " maximum_ms="

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    sub-long v10, v2, v0

    invoke-virtual {v9, v10, v11}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " feedback_ready="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-boolean v1, v6, Lpenfix/PenFeedback;->ready:Z

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 142
    iget-object v9, v6, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v12, Lpenfix/PenFeedback$$ExternalSyntheticLambda10;

    move-object v0, v12

    move-object v1, p0

    move-wide v2, v7

    move-wide v4, p1

    invoke-direct/range {v0 .. v5}, Lpenfix/PenFeedback$$ExternalSyntheticLambda10;-><init>(Lpenfix/PenFeedback;JJ)V

    invoke-virtual {v9, v12, v10, v11}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 143
    goto :goto_8b

    :cond_86
    const-string v0, "INPUT_OR_GENERATION_COMPLETE"

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->closeWakeHold(Ljava/lang/String;)V

    .line 145
    :cond_8b
    :goto_8b
    return-void
.end method

.method synthetic lambda$close$27$penfix-PenFeedback()V
    .registers 5

    .line 582
    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v0}, Llocal/penfix/compat/FeedbackPolicy$Lease;->release()V

    invoke-direct {p0}, Lpenfix/PenFeedback;->stopEffect()V

    const-string v0, "OWNER_CLOSED"

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->cancelWake(Ljava/lang/String;)V

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v0

    const-wide/16 v2, 0x960

    add-long/2addr v0, v2

    iput-wide v0, p0, Lpenfix/PenFeedback;->ownerDeadline:J

    invoke-direct {p0}, Lpenfix/PenFeedback;->closeGatt()V

    return-void
.end method

.method synthetic lambda$closeGatt$25$penfix-PenFeedback(Landroid/bluetooth/BluetoothGatt;J)V
    .registers 6

    .line 545
    iget-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-ne v0, p1, :cond_13

    iget-boolean p1, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-eqz p1, :cond_13

    iget-wide v0, p0, Lpenfix/PenFeedback;->closeRevision:J

    cmp-long p1, p2, v0

    if-nez p1, :cond_13

    const-string p1, "RESTORE_CLOSE_DEADLINE"

    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->hardCloseGatt(Ljava/lang/String;)V

    :cond_13
    return-void
.end method

.method synthetic lambda$drain$19$penfix-PenFeedback()V
    .registers 1

    .line 477
    invoke-direct {p0}, Lpenfix/PenFeedback;->maybeSyncScreen()V

    return-void
.end method

.method synthetic lambda$drain$20$penfix-PenFeedback(JLpenfix/PenFeedback$Write;)V
    .registers 6

    .line 502
    iget-wide v0, p0, Lpenfix/PenFeedback;->writeRevision:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_16

    iget-object p1, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    if-ne p1, p3, :cond_16

    .line 505
    iget-object p1, p3, Lpenfix/PenFeedback$Write;->commonOp:Lpenfix/core/FactoryCommonLifecycle$Op;

    if-eqz p1, :cond_11

    const-string p1, "COMMON_ATT_TIMEOUT"

    goto :goto_13

    :cond_11
    const-string p1, "WRITE_TIMEOUT"

    :goto_13
    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V

    .line 506
    :cond_16
    return-void
.end method

.method synthetic lambda$ensureConnection$16$penfix-PenFeedback(J)V
    .registers 5

    .line 298
    iget-wide v0, p0, Lpenfix/PenFeedback;->connectRevision:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_13

    iget-boolean p1, p0, Lpenfix/PenFeedback;->ready:Z

    if-nez p1, :cond_13

    iget-object p1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz p1, :cond_13

    const-string p1, "CONNECT_TIMEOUT"

    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->fail(Ljava/lang/String;)V

    :cond_13
    return-void
.end method

.method synthetic lambda$factoryContext$4$penfix-PenFeedback()V
    .registers 2

    .line 116
    const/4 v0, 0x0

    iput-boolean v0, p0, Lpenfix/PenFeedback;->nativeAwake:Z

    iput-boolean v0, p0, Lpenfix/PenFeedback;->hostTargetPending:Z

    return-void
.end method

.method synthetic lambda$fail$21$penfix-PenFeedback()V
    .registers 4

    .line 525
    iget-boolean v0, p0, Lpenfix/PenFeedback;->permitted:Z

    if-eqz v0, :cond_21

    iget-object v0, p0, Lpenfix/PenFeedback;->desired:[B

    if-eqz v0, :cond_21

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v0, v0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-eqz v0, :cond_21

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Llocal/penfix/compat/FeedbackPolicy$Lease;->expiredStroke(J)Z

    move-result v0

    if-nez v0, :cond_21

    invoke-direct {p0}, Lpenfix/PenFeedback;->ensure()V

    .line 526
    :cond_21
    return-void
.end method

.method synthetic lambda$finishWake$10$penfix-PenFeedback(JLpenfix/PenFeedback$Wake;)V
    .registers 6

    .line 191
    iget-wide v0, p0, Lpenfix/PenFeedback;->wakeHoldRevision:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_13

    iget-wide p1, p0, Lpenfix/PenFeedback;->wakeHoldToken:J

    iget-wide v0, p3, Lpenfix/PenFeedback$Wake;->token:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_13

    const-string p1, "DEADLINE"

    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->closeWakeHold(Ljava/lang/String;)V

    :cond_13
    return-void
.end method

.method synthetic lambda$finishWake$11$penfix-PenFeedback()V
    .registers 1

    .line 199
    invoke-direct {p0}, Lpenfix/PenFeedback;->maybeSyncScreen()V

    return-void
.end method

.method synthetic lambda$hardCloseGatt$26$penfix-PenFeedback()V
    .registers 4

    .line 561
    iget-boolean v0, p0, Lpenfix/PenFeedback;->permitted:Z

    if-eqz v0, :cond_21

    iget-object v0, p0, Lpenfix/PenFeedback;->desired:[B

    if-eqz v0, :cond_21

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v0, v0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-eqz v0, :cond_21

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Llocal/penfix/compat/FeedbackPolicy$Lease;->expiredStroke(J)Z

    move-result v0

    if-nez v0, :cond_21

    invoke-direct {p0}, Lpenfix/PenFeedback;->ensure()V

    :cond_21
    return-void
.end method

.method synthetic lambda$input$12$penfix-PenFeedback()V
    .registers 2

    .line 252
    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v0, v0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-eqz v0, :cond_17

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v0}, Llocal/penfix/compat/FeedbackPolicy$Lease;->stop()V

    invoke-direct {p0}, Lpenfix/PenFeedback;->stopEffect()V

    const-string v0, "INPUT_STOP"

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 253
    :cond_17
    return-void
.end method

.method synthetic lambda$nativeWake$5$penfix-PenFeedback(Lpenfix/PenFeedback$Wake;)V
    .registers 3

    .line 128
    iget-object v0, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    if-ne v0, p1, :cond_9

    const-string p1, "TIMEOUT"

    invoke-direct {p0, p1}, Lpenfix/PenFeedback;->cancelWake(Ljava/lang/String;)V

    :cond_9
    return-void
.end method

.method synthetic lambda$nativeWake$6$penfix-PenFeedback(Ljava/util/function/Consumer;JJIJZLjava/util/function/BooleanSupplier;)V
    .registers 27

    .line 120
    move-object/from16 v0, p0

    move-wide/from16 v12, p7

    iget-object v1, v0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    const/4 v14, 0x0

    if-eqz v1, :cond_13

    invoke-static {v14}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v1

    move-object/from16 v11, p1

    invoke-interface {v11, v1}, Ljava/util/function/Consumer;->accept(Ljava/lang/Object;)V

    return-void

    .line 121
    :cond_13
    move-object/from16 v11, p1

    new-instance v15, Lpenfix/PenFeedback$Wake;

    move-object v1, v15

    move-wide/from16 v2, p2

    move-wide/from16 v4, p4

    move/from16 v6, p6

    move-wide/from16 v7, p7

    move/from16 v9, p9

    move-object/from16 v10, p10

    invoke-direct/range {v1 .. v11}, Lpenfix/PenFeedback$Wake;-><init>(JJIJZLjava/util/function/BooleanSupplier;Ljava/util/function/Consumer;)V

    iput-object v15, v0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    .line 122
    invoke-direct {v0, v15}, Lpenfix/PenFeedback;->wakeGate(Lpenfix/PenFeedback$Wake;)Z

    move-result v1

    if-nez v1, :cond_35

    const-string v1, "GATE_REJECTED"

    invoke-direct {v0, v14, v1}, Lpenfix/PenFeedback;->finishWake(ZLjava/lang/String;)V

    return-void

    .line 123
    :cond_35
    iput-boolean v14, v0, Lpenfix/PenFeedback;->hostTargetPending:Z

    .line 124
    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "NATIVE_WAKE_BEGIN generation="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    move-wide/from16 v2, p2

    invoke-virtual {v1, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " handle="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    move/from16 v2, p6

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " factory_event="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    move/from16 v2, p9

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, " no_feedback_initialization="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    iget-boolean v2, v0, Lpenfix/PenFeedback;->feedbackDemand:Z

    xor-int/lit8 v2, v2, 0x1

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 125
    iput-wide v12, v0, Lpenfix/PenFeedback;->ownerDeadline:J

    .line 126
    iget-wide v1, v0, Lpenfix/PenFeedback;->idleRevision:J

    const-wide/16 v3, 0x1

    add-long/2addr v1, v3

    iput-wide v1, v0, Lpenfix/PenFeedback;->idleRevision:J

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->ensureConnection()V

    .line 127
    iget-boolean v1, v0, Lpenfix/PenFeedback;->servicesReady:Z

    if-eqz v1, :cond_88

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->startCommonOrWake()V

    .line 128
    :cond_88
    iget-object v1, v0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v2, Lpenfix/PenFeedback$$ExternalSyntheticLambda21;

    invoke-direct {v2, v0, v15}, Lpenfix/PenFeedback$$ExternalSyntheticLambda21;-><init>(Lpenfix/PenFeedback;Lpenfix/PenFeedback$Wake;)V

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v5

    sub-long v5, v12, v5

    invoke-static {v3, v4, v5, v6}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v3

    invoke-virtual {v1, v2, v3, v4}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    .line 129
    return-void
.end method

.method synthetic lambda$new$0$penfix-PenFeedback()V
    .registers 1

    .line 55
    invoke-direct {p0}, Lpenfix/PenFeedback;->tick()V

    return-void
.end method

.method synthetic lambda$observedNotification$17$penfix-PenFeedback()V
    .registers 1

    .line 329
    invoke-direct {p0}, Lpenfix/PenFeedback;->maybeSyncScreen()V

    return-void
.end method

.method synthetic lambda$policy$2$penfix-PenFeedback()V
    .registers 2

    .line 103
    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v0}, Llocal/penfix/compat/FeedbackPolicy$Lease;->release()V

    invoke-direct {p0}, Lpenfix/PenFeedback;->stopEffect()V

    .line 104
    iget-boolean v0, p0, Lpenfix/PenFeedback;->controlPermitted:Z

    if-eqz v0, :cond_1c

    iget-object v0, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    if-eqz v0, :cond_18

    iget-object v0, p0, Lpenfix/PenFeedback;->wakeRequest:Lpenfix/PenFeedback$Wake;

    iget-boolean v0, v0, Lpenfix/PenFeedback$Wake;->factory:Z

    if-nez v0, :cond_21

    :cond_18
    iget-boolean v0, p0, Lpenfix/PenFeedback;->wakeHoldFactory:Z

    if-nez v0, :cond_21

    :cond_1c
    const-string v0, "POLICY_CANCEL"

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->cancelWake(Ljava/lang/String;)V

    .line 105
    :cond_21
    return-void
.end method

.method synthetic lambda$policy$3$penfix-PenFeedback()V
    .registers 2

    .line 109
    iget-object v0, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz v0, :cond_1a

    iget-boolean v0, p0, Lpenfix/PenFeedback;->gattClosing:Z

    if-nez v0, :cond_1a

    iget-boolean v0, p0, Lpenfix/PenFeedback;->factoryIdentity:Z

    if-eqz v0, :cond_1a

    iget-boolean v0, p0, Lpenfix/PenFeedback;->nativeAwake:Z

    if-eqz v0, :cond_1a

    .line 110
    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/PenFeedback;->hostTargetPending:Z

    const-string v0, "SCREEN_EVENT"

    iput-object v0, p0, Lpenfix/PenFeedback;->hostTargetOrigin:Ljava/lang/String;

    invoke-direct {p0}, Lpenfix/PenFeedback;->maybeSyncScreen()V

    .line 112
    :cond_1a
    return-void
.end method

.method synthetic lambda$pulse$14$penfix-PenFeedback()V
    .registers 6

    .line 259
    iget-boolean v0, p0, Lpenfix/PenFeedback;->permitted:Z

    if-eqz v0, :cond_36

    iget-boolean v0, p0, Lpenfix/PenFeedback;->closed:Z

    if-eqz v0, :cond_9

    goto :goto_36

    .line 260
    :cond_9
    invoke-direct {p0}, Lpenfix/PenFeedback;->ensure()V

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v0

    const-wide/16 v2, 0x5dc

    add-long/2addr v0, v2

    .line 261
    const/4 v2, 0x6

    new-array v2, v2, [B

    fill-array-data v2, :array_38

    iput-object v2, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    iput-wide v0, p0, Lpenfix/PenFeedback;->pulseUntil:J

    .line 262
    iget-boolean v0, p0, Lpenfix/PenFeedback;->ready:Z

    if-eqz v0, :cond_32

    new-instance v0, Lpenfix/PenFeedback$Write;

    iget-object v1, p0, Lpenfix/PenFeedback;->impact:Landroid/bluetooth/BluetoothGattCharacteristic;

    iget-object v2, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    const/4 v3, 0x2

    const/4 v4, 0x1

    invoke-direct {v0, v1, v2, v3, v4}, Lpenfix/PenFeedback$Write;-><init>(Landroid/bluetooth/BluetoothGattCharacteristic;[BIZ)V

    invoke-direct {p0, v0}, Lpenfix/PenFeedback;->enqueue(Lpenfix/PenFeedback$Write;)V

    const/4 v0, 0x0

    iput-object v0, p0, Lpenfix/PenFeedback;->pendingPulse:[B

    .line 263
    :cond_32
    invoke-direct {p0}, Lpenfix/PenFeedback;->scheduleIdle()V

    .line 264
    return-void

    .line 259
    :cond_36
    :goto_36
    return-void

    nop

    :array_38
    .array-data 1
        0x1t
        0x5t
        0x1t
        0x0t
        0x0t
        0x0t
    .end array-data
.end method

.method synthetic lambda$readerEnded$13$penfix-PenFeedback()V
    .registers 2

    .line 256
    iget-object v0, p0, Lpenfix/PenFeedback;->desired:[B

    if-nez v0, :cond_c

    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean v0, v0, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-eqz v0, :cond_1b

    :cond_c
    iget-object v0, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v0, v0, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v0}, Llocal/penfix/compat/FeedbackPolicy$Lease;->release()V

    invoke-direct {p0}, Lpenfix/PenFeedback;->stopEffect()V

    const-string v0, "INPUT_READER_ENDED"

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 257
    :cond_1b
    return-void
.end method

.method synthetic lambda$refreshSettings$1$penfix-PenFeedback(ZZI)V
    .registers 8

    .line 91
    iget-boolean v0, p0, Lpenfix/PenFeedback;->globalVibration:Z

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eq v0, p1, :cond_8

    move v0, v1

    goto :goto_9

    :cond_8
    move v0, v2

    .line 92
    :goto_9
    if-nez v0, :cond_15

    iget-boolean v3, p0, Lpenfix/PenFeedback;->globalSound:Z

    if-ne v3, p2, :cond_15

    iget v3, p0, Lpenfix/PenFeedback;->level:I

    if-eq v3, p3, :cond_14

    goto :goto_15

    :cond_14
    move v1, v2

    .line 93
    :cond_15
    :goto_15
    iput-boolean p1, p0, Lpenfix/PenFeedback;->globalVibration:Z

    iput-boolean p2, p0, Lpenfix/PenFeedback;->globalSound:Z

    iput p3, p0, Lpenfix/PenFeedback;->level:I

    if-eqz v0, :cond_22

    if-nez p1, :cond_22

    invoke-direct {p0}, Lpenfix/PenFeedback;->stopEffect()V

    .line 94
    :cond_22
    if-eqz v1, :cond_4e

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "SETTINGS_APPLIED vibration="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " sound="

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " level="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 95
    :cond_4e
    return-void
.end method

.method synthetic lambda$scheduleIdle$22$penfix-PenFeedback(J)V
    .registers 5

    .line 532
    iget-wide v0, p0, Lpenfix/PenFeedback;->idleRevision:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz p1, :cond_29

    iget-boolean p1, p0, Lpenfix/PenFeedback;->ready:Z

    if-eqz p1, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback;->active:Lpenfix/PenFeedback$Write;

    if-nez p1, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback;->queue:Ljava/util/ArrayDeque;

    invoke-virtual {p1}, Ljava/util/ArrayDeque;->isEmpty()Z

    move-result p1

    if-eqz p1, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback;->desired:[B

    if-nez p1, :cond_29

    iget-object p1, p0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object p1, p1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-boolean p1, p1, Llocal/penfix/compat/FeedbackPolicy$Lease;->writing:Z

    if-nez p1, :cond_29

    invoke-direct {p0}, Lpenfix/PenFeedback;->startCommonOrWake()V

    :cond_29
    return-void
.end method

.method synthetic lambda$scheduleIdle$23$penfix-PenFeedback(J)V
    .registers 5

    .line 533
    iget-wide v0, p0, Lpenfix/PenFeedback;->idleRevision:J

    cmp-long p1, p1, v0

    if-nez p1, :cond_16

    iget-object p1, p0, Lpenfix/PenFeedback;->desired:[B

    if-nez p1, :cond_16

    iget-object p1, p0, Lpenfix/PenFeedback;->gatt:Landroid/bluetooth/BluetoothGatt;

    if-eqz p1, :cond_16

    invoke-direct {p0}, Lpenfix/PenFeedback;->closeGatt()V

    const-string p1, "IDLE_CLOSE"

    invoke-virtual {p0, p1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    :cond_16
    return-void
.end method

.method declared-synchronized log(Ljava/lang/String;)V
    .registers 10

    monitor-enter p0

    .line 575
    :try_start_1
    iget-object v0, p0, Lpenfix/PenFeedback;->root:Ljava/nio/file/Path;

    const-string v1, "feedback.log"

    invoke-interface {v0, v1}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v0

    const/4 v1, 0x0

    new-array v2, v1, [Ljava/nio/file/LinkOption;

    invoke-static {v0, v2}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v2

    const/4 v3, 0x1

    if-eqz v2, :cond_2f

    invoke-static {v0}, Ljava/nio/file/Files;->size(Ljava/nio/file/Path;)J

    move-result-wide v4

    const-wide/32 v6, 0x40000

    cmp-long v2, v4, v6

    if-lez v2, :cond_2f

    iget-object v2, p0, Lpenfix/PenFeedback;->root:Ljava/nio/file/Path;

    const-string v4, "feedback.log.1"

    invoke-interface {v2, v4}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v2

    new-array v4, v3, [Ljava/nio/file/CopyOption;

    sget-object v5, Ljava/nio/file/StandardCopyOption;->REPLACE_EXISTING:Ljava/nio/file/StandardCopyOption;

    aput-object v5, v4, v1

    invoke-static {v0, v2, v4}, Ljava/nio/file/Files;->move(Ljava/nio/file/Path;Ljava/nio/file/Path;[Ljava/nio/file/CopyOption;)Ljava/nio/file/Path;

    .line 576
    :cond_2f
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v4

    invoke-virtual {v2, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v4, " "

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v2, "\n"

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {p1, v2}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object p1

    const/4 v2, 0x2

    new-array v2, v2, [Ljava/nio/file/OpenOption;

    sget-object v4, Ljava/nio/file/StandardOpenOption;->CREATE:Ljava/nio/file/StandardOpenOption;

    aput-object v4, v2, v1

    sget-object v1, Ljava/nio/file/StandardOpenOption;->APPEND:Ljava/nio/file/StandardOpenOption;

    aput-object v1, v2, v3

    invoke-static {v0, p1, v2}, Ljava/nio/file/Files;->write(Ljava/nio/file/Path;[B[Ljava/nio/file/OpenOption;)Ljava/nio/file/Path;
    :try_end_64
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_64} :catch_68
    .catchall {:try_start_1 .. :try_end_64} :catchall_65

    goto :goto_69

    .line 574
    :catchall_65
    move-exception p1

    monitor-exit p0

    throw p1

    .line 577
    :catch_68
    move-exception p1

    :goto_69
    nop

    .line 578
    monitor-exit p0

    return-void
.end method

.method nativeWake(JJIJZLjava/util/function/BooleanSupplier;Ljava/util/function/Consumer;)V
    .registers 26
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(JJIJZ",
            "Ljava/util/function/BooleanSupplier;",
            "Ljava/util/function/Consumer<",
            "Ljava/lang/Boolean;",
            ">;)V"
        }
    .end annotation

    .line 119
    move-object v12, p0

    iget-object v13, v12, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v14, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;

    move-object v0, v14

    move-object v1, p0

    move-object/from16 v2, p10

    move-wide/from16 v3, p1

    move-wide/from16 v5, p3

    move/from16 v7, p5

    move-wide/from16 v8, p6

    move/from16 v10, p8

    move-object/from16 v11, p9

    invoke-direct/range {v0 .. v11}, Lpenfix/PenFeedback$$ExternalSyntheticLambda0;-><init>(Lpenfix/PenFeedback;Ljava/util/function/Consumer;JJIJZLjava/util/function/BooleanSupplier;)V

    invoke-virtual {v13, v14}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 130
    return-void
.end method

.method policy(ZZZ)V
    .registers 7

    .line 99
    iget-boolean v0, p0, Lpenfix/PenFeedback;->screenAwake:Z

    const/4 v1, 0x1

    const/4 v2, 0x0

    if-eq v0, p2, :cond_8

    move v0, v1

    goto :goto_9

    :cond_8
    move v0, v2

    :goto_9
    iput-boolean p2, p0, Lpenfix/PenFeedback;->screenAwake:Z

    .line 100
    if-eqz p1, :cond_11

    if-nez p3, :cond_11

    move p1, v1

    goto :goto_12

    :cond_11
    move p1, v2

    :goto_12
    iget-boolean p3, p0, Lpenfix/PenFeedback;->controlPermitted:Z

    .line 101
    if-eqz p1, :cond_19

    if-eqz p2, :cond_19

    goto :goto_1a

    :cond_19
    move v1, v2

    :goto_1a
    iget-boolean p2, p0, Lpenfix/PenFeedback;->permitted:Z

    iput-boolean p1, p0, Lpenfix/PenFeedback;->controlPermitted:Z

    iput-boolean v1, p0, Lpenfix/PenFeedback;->permitted:Z

    .line 102
    if-eqz p2, :cond_24

    if-eqz v1, :cond_28

    :cond_24
    if-eqz p3, :cond_32

    if-nez p1, :cond_32

    :cond_28
    iget-object p1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance p2, Lpenfix/PenFeedback$$ExternalSyntheticLambda22;

    invoke-direct {p2, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda22;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {p1, p2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 106
    :cond_32
    if-eqz v0, :cond_3e

    iget-object p1, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance p2, Lpenfix/PenFeedback$$ExternalSyntheticLambda23;

    invoke-direct {p2, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda23;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {p1, p2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 113
    :cond_3e
    return-void
.end method

.method pulse()V
    .registers 3

    .line 258
    iget-object v0, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v1, Lpenfix/PenFeedback$$ExternalSyntheticLambda15;

    invoke-direct {v1, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda15;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 264
    return-void
.end method

.method readerEnded()V
    .registers 3

    .line 255
    iget-object v0, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v1, Lpenfix/PenFeedback$$ExternalSyntheticLambda16;

    invoke-direct {v1, p0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda16;-><init>(Lpenfix/PenFeedback;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    .line 257
    return-void
.end method

.method receive(ILpenfix/protocol/FeedbackWire$Request;)Z
    .registers 28

    .line 220
    move-object/from16 v0, p0

    move/from16 v12, p1

    move-object/from16 v13, p2

    invoke-static {}, Lpenfix/PenFeedback;->now()J

    move-result-wide v14

    .line 221
    iget-boolean v1, v0, Lpenfix/PenFeedback;->closed:Z

    const/16 v16, 0x0

    if-nez v1, :cond_19f

    invoke-virtual {v13, v14, v15}, Lpenfix/protocol/FeedbackWire$Request;->valid(J)Z

    move-result v1

    if-eqz v1, :cond_19f

    invoke-virtual/range {p0 .. p1}, Lpenfix/PenFeedback;->allowedUid(I)Z

    move-result v1

    if-nez v1, :cond_1e

    goto/16 :goto_19f

    .line 222
    :cond_1e
    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    const/4 v11, 0x1

    if-ne v1, v11, :cond_26

    iget-boolean v1, v0, Lpenfix/PenFeedback;->permitted:Z

    return v1

    .line 223
    :cond_26
    const/4 v1, 0x7

    if-nez v12, :cond_37

    iget v2, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    if-ne v2, v1, :cond_36

    iget-boolean v1, v0, Lpenfix/PenFeedback;->permitted:Z

    if-nez v1, :cond_32

    goto :goto_36

    :cond_32
    invoke-virtual/range {p0 .. p0}, Lpenfix/PenFeedback;->pulse()V

    return v11

    :cond_36
    :goto_36
    return v16

    .line 224
    :cond_37
    iget v2, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    if-ne v2, v1, :cond_3c

    return v16

    .line 225
    :cond_3c
    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->flags:I

    const/4 v9, 0x4

    and-int/2addr v1, v9

    if-eqz v1, :cond_44

    move v10, v11

    goto :goto_46

    :cond_44
    move/from16 v10, v16

    .line 226
    :goto_46
    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    const/4 v7, 0x3

    if-ne v1, v7, :cond_58

    iget v1, v0, Lpenfix/PenFeedback;->notesUid:I

    if-ne v12, v1, :cond_58

    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    invoke-static {v1, v10}, Llocal/penfix/compat/FeedbackPolicy;->notesStartAllowed(IZ)Z

    move-result v1

    if-nez v1, :cond_58

    return v16

    .line 227
    :cond_58
    iget-boolean v1, v0, Lpenfix/PenFeedback;->permitted:Z

    const/4 v8, 0x6

    if-nez v1, :cond_66

    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    if-eq v1, v9, :cond_66

    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    if-eq v1, v8, :cond_66

    return v16

    .line 228
    :cond_66
    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    const/4 v5, 0x2

    if-ne v1, v5, :cond_6e

    move/from16 v17, v11

    goto :goto_70

    :cond_6e
    move/from16 v17, v16

    .line 229
    :goto_70
    iget-object v1, v0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget v1, v1, Llocal/penfix/compat/FeedbackPolicy$Owners;->uid:I

    if-ne v1, v12, :cond_90

    iget-object v1, v0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v1, v1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    iget-wide v1, v1, Llocal/penfix/compat/FeedbackPolicy$Lease;->session:J

    iget-wide v3, v13, Lpenfix/protocol/FeedbackWire$Request;->session:J

    cmp-long v1, v1, v3

    if-nez v1, :cond_90

    iget-object v1, v0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v1, v1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v1, v14, v15}, Llocal/penfix/compat/FeedbackPolicy$Lease;->owns(J)Z

    move-result v1

    if-nez v1, :cond_8d

    goto :goto_90

    :cond_8d
    move/from16 v18, v16

    goto :goto_92

    :cond_90
    :goto_90
    move/from16 v18, v11

    .line 230
    :goto_92
    iget-object v1, v0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-wide v3, v13, Lpenfix/protocol/FeedbackWire$Request;->sent:J

    iget-wide v7, v13, Lpenfix/protocol/FeedbackWire$Request;->session:J

    move/from16 v20, v10

    iget-wide v9, v13, Lpenfix/protocol/FeedbackWire$Request;->sequence:J

    move/from16 v2, p1

    move-wide/from16 v21, v3

    move-wide v3, v14

    move/from16 v23, v5

    move-wide/from16 v5, v21

    move-wide/from16 v21, v14

    const/4 v14, 0x6

    const/4 v15, 0x3

    move/from16 v24, v20

    const/4 v15, 0x4

    move/from16 v19, v11

    move/from16 v11, v17

    invoke-virtual/range {v1 .. v11}, Llocal/penfix/compat/FeedbackPolicy$Owners;->accept(IJJJJZ)Z

    move-result v1

    if-nez v1, :cond_b7

    return v16

    .line 231
    :cond_b7
    if-eqz v17, :cond_d9

    .line 232
    if-eqz v18, :cond_d4

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->stopEffect()V

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "CLAIM uid="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 233
    :cond_d4
    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->ensure()V

    goto/16 :goto_19b

    .line 234
    :cond_d9
    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    if-ne v1, v14, :cond_ff

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->stopEffect()V

    iget-object v1, v0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v1, v1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v1}, Llocal/penfix/compat/FeedbackPolicy$Lease;->release()V

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "RELEASE uid="

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    goto/16 :goto_19b

    .line 235
    :cond_ff
    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    if-ne v1, v15, :cond_10f

    iget-object v1, v0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v1, v1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v1}, Llocal/penfix/compat/FeedbackPolicy$Lease;->stop()V

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->stopEffect()V

    goto/16 :goto_19b

    .line 236
    :cond_10f
    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    const/4 v2, 0x5

    if-ne v1, v2, :cond_11f

    iget-object v1, v0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v1, v1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    move-wide/from16 v2, v21

    invoke-virtual {v1, v2, v3}, Llocal/penfix/compat/FeedbackPolicy$Lease;->motion(J)V

    goto/16 :goto_19b

    .line 237
    :cond_11f
    move-wide/from16 v2, v21

    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->op:I

    const/4 v4, 0x3

    if-ne v1, v4, :cond_19b

    .line 238
    iget-boolean v1, v0, Lpenfix/PenFeedback;->globalVibration:Z

    if-eqz v1, :cond_190

    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->flags:I

    and-int/lit8 v1, v1, 0x2

    if-nez v1, :cond_131

    goto :goto_190

    .line 239
    :cond_131
    iget v1, v13, Lpenfix/protocol/FeedbackWire$Request;->flags:I

    and-int/lit8 v1, v1, 0x1

    if-eqz v1, :cond_13a

    move/from16 v1, v19

    goto :goto_13c

    :cond_13a
    move/from16 v1, v16

    .line 240
    :goto_13c
    iget v4, v0, Lpenfix/PenFeedback;->notesUid:I

    if-ne v12, v4, :cond_14b

    iget v4, v13, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    iget v5, v0, Lpenfix/PenFeedback;->level:I

    move/from16 v11, v24

    invoke-static {v4, v1, v5, v11}, Llocal/penfix/compat/FeedbackPolicy;->notesFrame(IZIZ)[B

    move-result-object v1

    goto :goto_155

    .line 241
    :cond_14b
    move/from16 v11, v24

    iget v4, v13, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    iget v5, v0, Lpenfix/PenFeedback;->level:I

    invoke-static {v4, v1, v5, v11}, Llocal/penfix/compat/FeedbackPolicy;->frame(IZIZ)[B

    move-result-object v1

    .line 242
    :goto_155
    iget-object v4, v0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v4, v4, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v4, v2, v3}, Llocal/penfix/compat/FeedbackPolicy$Lease;->start(J)V

    .line 243
    invoke-direct {v0, v1}, Lpenfix/PenFeedback;->startEffect([B)V

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "START uid="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " kind="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget v3, v13, Lpenfix/protocol/FeedbackWire$Request;->kind:I

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " frame="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-static {v1}, Ljava/util/Arrays;->toString([B)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    goto :goto_19b

    .line 238
    :cond_190
    :goto_190
    iget-object v1, v0, Lpenfix/PenFeedback;->owners:Llocal/penfix/compat/FeedbackPolicy$Owners;

    iget-object v1, v1, Llocal/penfix/compat/FeedbackPolicy$Owners;->current:Llocal/penfix/compat/FeedbackPolicy$Lease;

    invoke-virtual {v1}, Llocal/penfix/compat/FeedbackPolicy$Lease;->stop()V

    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->stopEffect()V

    return v19

    .line 245
    :cond_19b
    :goto_19b
    invoke-direct/range {p0 .. p0}, Lpenfix/PenFeedback;->armWatchdog()V

    return v19

    .line 221
    :cond_19f
    :goto_19f
    return v16
.end method

.method refreshSettings()V
    .registers 7

    .line 87
    const-string v0, "0"

    :try_start_2
    iget-object v1, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    const-string v2, "lenovo_pen_global_writing_haptic"

    invoke-virtual {v1, v2}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x0

    const/4 v3, 0x1

    if-nez v1, :cond_14

    move v1, v3

    goto :goto_15

    :cond_14
    move v1, v2

    .line 88
    :goto_15
    iget-object v4, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    const-string v5, "ipe_pencil_write_sound"

    invoke-virtual {v4, v5}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v4, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_24

    move v2, v3

    .line 89
    :cond_24
    iget-object v0, p0, Lpenfix/PenFeedback;->bt:Lpenfix/RomBluetooth;

    const-string v4, "lenovo_pen_writing_haptic_level"

    invoke-virtual {v0, v4}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 90
    const-string v4, "[0-4]"

    invoke-virtual {v0, v4}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v4

    if-eqz v4, :cond_3a

    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v0

    add-int/2addr v0, v3

    goto :goto_3b

    :cond_3a
    const/4 v0, 0x5

    .line 91
    :goto_3b
    iget-object v3, p0, Lpenfix/PenFeedback;->handler:Landroid/os/Handler;

    new-instance v4, Lpenfix/PenFeedback$$ExternalSyntheticLambda4;

    invoke-direct {v4, p0, v1, v2, v0}, Lpenfix/PenFeedback$$ExternalSyntheticLambda4;-><init>(Lpenfix/PenFeedback;ZZI)V

    invoke-virtual {v3, v4}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_45
    .catch Ljava/lang/Exception; {:try_start_2 .. :try_end_45} :catch_46

    .line 96
    goto :goto_65

    :catch_46
    move-exception v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "SETTINGS_ERROR "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0}, Lpenfix/PenFeedback;->log(Ljava/lang/String;)V

    .line 97
    :goto_65
    return-void
.end method
