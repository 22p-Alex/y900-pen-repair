.class public final Lpenfix/ControllerDaemon;
.super Ljava/lang/Object;
.source "ControllerDaemon.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lpenfix/ControllerDaemon$WakeResult;
    }
.end annotation


# static fields
.field private static final COIL:Ljava/lang/String; = "/sys/bus/i2c/devices/11-0041/tx_status"

.field private static final SCREEN:Ljava/lang/String; = "/sys/class/backlight/panel0-backlight/bl_power"


# instance fields
.field private actionToken:J

.field private actionUntil:J

.field private allowed:Z

.field private bluetoothUnavailable:Z

.field private bt:Lpenfix/RomBluetooth;

.field private final chargeEvents:Lpenfix/core/FactoryChargeInbox;

.field private final chargeState:Lpenfix/core/FactoryChargeState;

.field private final childProcesses:Ljava/util/List;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/List<",
            "Ljava/lang/Process;",
            ">;"
        }
    .end annotation
.end field

.field private connectAt:J

.field private final core:Lpenfix/core/Controller;

.field private final dockCueAt:Ljava/util/concurrent/atomic/AtomicLong;

.field private dockEvents:Lpenfix/DockEventWatcher;

.field private dockPublisher:Lpenfix/core/OrderedDockPublisher;

.field private feedback:Lpenfix/PenFeedback;

.field private feedbackServer:Lpenfix/FeedbackServer;

.field private feedbackSettingsAt:J

.field private final feedbackSettingsDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

.field private gestures:Lpenfix/GestureDispatcher;

.field private final hallHealth:Lpenfix/core/HallHealth;

.field private hallHealthAt:J

.field private hid:Lpenfix/HidHostMonitor;

.field private hidAt:J

.field private final hidDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

.field private hidEpoch:J

.field private hidError:Ljava/lang/String;

.field private hidInputsUntil:J

.field private final hidRecovery:Lpenfix/core/HidRecoveryPolicy;

.field private hidSnapshot:Lpenfix/HidHostMonitor$State;

.field private hidState:I

.field private final identitySaved:Ljava/util/concurrent/atomic/AtomicBoolean;

.field private final inputs:Ljava/util/concurrent/BlockingQueue;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/BlockingQueue<",
            "Ljava/lang/Long;",
            ">;"
        }
    .end annotation
.end field

.field private nativeWakeToken:J

.field private oldHandle:I

.field private oldServiceEpoch:J

.field private policyAt:J

.field private previous:Ljava/lang/String;

.field private final published:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Integer;",
            ">;"
        }
    .end annotation
.end field

.field private final readers:Ljava/util/Map;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Map<",
            "Ljava/lang/String;",
            "Ljava/lang/Process;",
            ">;"
        }
    .end annotation
.end field

.field private reconnectOwed:Z

.field private final root:Ljava/nio/file/Path;

.field private scanAt:J

.field private final tpEvents:Ljava/util/concurrent/atomic/AtomicReference;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/atomic/AtomicReference<",
            "Lpenfix/core/FactoryTpEvent;",
            ">;"
        }
    .end annotation
.end field

.field private final wake:Ljava/util/concurrent/Semaphore;

.field private final wakeResults:Ljava/util/Queue;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/Queue<",
            "Lpenfix/ControllerDaemon$WakeResult;",
            ">;"
        }
    .end annotation
.end field


# direct methods
.method public static synthetic $r8$lambda$DaeYqbtG4VmbSSP5kMdr95riZKM(Lpenfix/ControllerDaemon;Ljava/lang/String;)V
    .registers 2

    invoke-direct {p0, p1}, Lpenfix/ControllerDaemon;->notice(Ljava/lang/String;)V

    return-void
.end method

.method public static synthetic $r8$lambda$lbDr9g4yBN_wymwL0I25xB5m-jc(Lpenfix/ControllerDaemon;Ljava/lang/String;)V
    .registers 2

    invoke-direct {p0, p1}, Lpenfix/ControllerDaemon;->notice(Ljava/lang/String;)V

    return-void
.end method

.method constructor <init>(Ljava/nio/file/Path;Z)V
    .registers 9

    .line 63
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 20
    new-instance v0, Ljava/util/concurrent/ArrayBlockingQueue;

    const/16 v1, 0x20

    invoke-direct {v0, v1}, Ljava/util/concurrent/ArrayBlockingQueue;-><init>(I)V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->inputs:Ljava/util/concurrent/BlockingQueue;

    .line 21
    new-instance v0, Ljava/util/concurrent/Semaphore;

    const/4 v2, 0x0

    invoke-direct {v0, v2}, Ljava/util/concurrent/Semaphore;-><init>(I)V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->wake:Ljava/util/concurrent/Semaphore;

    .line 22
    new-instance v0, Ljava/util/concurrent/atomic/AtomicLong;

    const-wide/16 v2, -0x1

    invoke-direct {v0, v2, v3}, Ljava/util/concurrent/atomic/AtomicLong;-><init>(J)V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->dockCueAt:Ljava/util/concurrent/atomic/AtomicLong;

    .line 25
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->readers:Ljava/util/Map;

    .line 26
    new-instance v0, Ljava/util/concurrent/CopyOnWriteArrayList;

    invoke-direct {v0}, Ljava/util/concurrent/CopyOnWriteArrayList;-><init>()V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->childProcesses:Ljava/util/List;

    .line 27
    new-instance v0, Ljava/util/HashMap;

    invoke-direct {v0}, Ljava/util/HashMap;-><init>()V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->published:Ljava/util/Map;

    .line 29
    new-instance v0, Lpenfix/core/HallHealth;

    invoke-direct {v0}, Lpenfix/core/HallHealth;-><init>()V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->hallHealth:Lpenfix/core/HallHealth;

    .line 33
    new-instance v0, Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v4, 0x1

    invoke-direct {v0, v4}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>(Z)V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->hidDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 34
    new-instance v0, Lpenfix/core/FactoryChargeInbox;

    invoke-direct {v0, v1}, Lpenfix/core/FactoryChargeInbox;-><init>(I)V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->chargeEvents:Lpenfix/core/FactoryChargeInbox;

    .line 35
    new-instance v0, Lpenfix/core/FactoryChargeState;

    invoke-direct {v0}, Lpenfix/core/FactoryChargeState;-><init>()V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->chargeState:Lpenfix/core/FactoryChargeState;

    .line 36
    new-instance v0, Ljava/util/concurrent/atomic/AtomicReference;

    invoke-direct {v0}, Ljava/util/concurrent/atomic/AtomicReference;-><init>()V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->tpEvents:Ljava/util/concurrent/atomic/AtomicReference;

    .line 37
    const/4 v0, -0x1

    iput v0, p0, Lpenfix/ControllerDaemon;->hidState:I

    .line 38
    iput-wide v2, p0, Lpenfix/ControllerDaemon;->hidEpoch:J

    .line 39
    const-string v1, ""

    iput-object v1, p0, Lpenfix/ControllerDaemon;->hidError:Ljava/lang/String;

    .line 41
    new-instance v5, Lpenfix/core/HidRecoveryPolicy;

    invoke-direct {v5}, Lpenfix/core/HidRecoveryPolicy;-><init>()V

    iput-object v5, p0, Lpenfix/ControllerDaemon;->hidRecovery:Lpenfix/core/HidRecoveryPolicy;

    .line 47
    new-instance v5, Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-direct {v5, v4}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>(Z)V

    iput-object v5, p0, Lpenfix/ControllerDaemon;->feedbackSettingsDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 48
    iput-wide v2, p0, Lpenfix/ControllerDaemon;->actionToken:J

    iput-wide v2, p0, Lpenfix/ControllerDaemon;->connectAt:J

    iput-wide v2, p0, Lpenfix/ControllerDaemon;->actionUntil:J

    .line 49
    iput v0, p0, Lpenfix/ControllerDaemon;->oldHandle:I

    .line 50
    iput-wide v2, p0, Lpenfix/ControllerDaemon;->oldServiceEpoch:J

    .line 52
    iput-object v1, p0, Lpenfix/ControllerDaemon;->previous:Ljava/lang/String;

    .line 55
    new-instance v0, Ljava/util/concurrent/ConcurrentLinkedQueue;

    invoke-direct {v0}, Ljava/util/concurrent/ConcurrentLinkedQueue;-><init>()V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->wakeResults:Ljava/util/Queue;

    .line 56
    new-instance v0, Ljava/util/concurrent/atomic/AtomicBoolean;

    invoke-direct {v0}, Ljava/util/concurrent/atomic/AtomicBoolean;-><init>()V

    iput-object v0, p0, Lpenfix/ControllerDaemon;->identitySaved:Ljava/util/concurrent/atomic/AtomicBoolean;

    .line 57
    iput-wide v2, p0, Lpenfix/ControllerDaemon;->nativeWakeToken:J

    .line 64
    iput-object p1, p0, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    new-instance p1, Lpenfix/core/Controller;

    invoke-direct {p1, p2, v4}, Lpenfix/core/Controller;-><init>(ZZ)V

    iput-object p1, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    .line 65
    invoke-static {}, Ljava/lang/Runtime;->getRuntime()Ljava/lang/Runtime;

    move-result-object p1

    new-instance p2, Ljava/lang/Thread;

    new-instance v0, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda12;

    invoke-direct {v0, p0}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda12;-><init>(Lpenfix/ControllerDaemon;)V

    const-string v1, "pen-reader-cleanup"

    invoke-direct {p2, v0, v1}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    invoke-virtual {p1, p2}, Ljava/lang/Runtime;->addShutdownHook(Ljava/lang/Thread;)V

    .line 73
    return-void
.end method

.method static synthetic access$000(Lpenfix/ControllerDaemon;)Lpenfix/RomBluetooth;
    .registers 1

    .line 17
    iget-object p0, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    return-object p0
.end method

.method private advance(J)V
    .registers 22
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 205
    move-object/from16 v1, p0

    move-wide/from16 v9, p1

    iget-wide v2, v1, Lpenfix/ControllerDaemon;->actionToken:J

    const-wide/16 v11, 0x0

    cmp-long v0, v2, v11

    if-gez v0, :cond_d

    return-void

    .line 206
    :cond_d
    iget-wide v2, v1, Lpenfix/ControllerDaemon;->actionToken:J

    iget-object v0, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v4, v0, Lpenfix/core/Controller;->generation:J

    cmp-long v0, v2, v4

    const-wide/16 v13, -0x1

    if-nez v0, :cond_23c

    iget-object v0, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->allowed:Z

    if-eqz v0, :cond_23c

    iget-object v0, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->awake:Z

    if-eqz v0, :cond_23c

    iget-object v0, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v0, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v2, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-eq v0, v2, :cond_2f

    goto/16 :goto_23c

    .line 210
    :cond_2f
    iget-object v0, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0}, Lpenfix/RomBluetooth;->transport()Lpenfix/RomBluetooth$Transport;

    move-result-object v0

    .line 211
    iget v15, v0, Lpenfix/RomBluetooth$Transport;->state:I

    iget v8, v0, Lpenfix/RomBluetooth$Transport;->handle:I

    .line 212
    iget-wide v2, v0, Lpenfix/RomBluetooth$Transport;->epoch:J

    iget-wide v4, v1, Lpenfix/ControllerDaemon;->oldServiceEpoch:J

    cmp-long v0, v2, v4

    const/4 v7, 0x1

    const/4 v6, 0x0

    if-eqz v0, :cond_77

    .line 213
    const-string v0, "ACTION_SERVICE_CHANGED no_handle_comparison=1 no_replay=1"

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 214
    iput-wide v13, v1, Lpenfix/ControllerDaemon;->actionToken:J

    iput-wide v13, v1, Lpenfix/ControllerDaemon;->connectAt:J

    iput-boolean v6, v1, Lpenfix/ControllerDaemon;->reconnectOwed:Z

    .line 215
    iget-object v0, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v2, v2, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    iget-object v3, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v3, v3, Lpenfix/core/Controller;->awake:Z

    invoke-virtual {v0, v9, v10, v2, v3}, Lpenfix/core/Controller;->serviceUnavailable(JLpenfix/core/Controller$Dock;Z)V

    iput-boolean v6, v1, Lpenfix/ControllerDaemon;->allowed:Z

    iput-wide v11, v1, Lpenfix/ControllerDaemon;->policyAt:J

    .line 216
    iget-object v0, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz v0, :cond_76

    iget-object v0, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v2, v2, Lpenfix/core/Controller;->awake:Z

    iget-object v3, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v3, v3, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v4, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-ne v3, v4, :cond_72

    goto :goto_73

    :cond_72
    move v7, v6

    :goto_73
    invoke-virtual {v0, v6, v2, v7}, Lpenfix/PenFeedback;->policy(ZZZ)V

    .line 217
    :cond_76
    return-void

    .line 219
    :cond_77
    iget-wide v2, v1, Lpenfix/ControllerDaemon;->connectAt:J

    cmp-long v0, v2, v11

    const/16 v4, 0x64

    if-ltz v0, :cond_1ac

    iget-wide v2, v1, Lpenfix/ControllerDaemon;->connectAt:J

    iget v0, v1, Lpenfix/ControllerDaemon;->oldHandle:I

    move-wide/from16 v16, v2

    move-wide/from16 v2, p1

    move-wide/from16 v4, v16

    move v6, v15

    move v7, v0

    move/from16 v16, v8

    invoke-static/range {v2 .. v8}, Lpenfix/core/AclReconnectPolicy;->ready(JJIII)Z

    move-result v0

    if-eqz v0, :cond_1a5

    .line 220
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "CONNECT_ADVANCE state="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v15}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " handle="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    move/from16 v2, v16

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v3, " fallback_remaining_ms="

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v3, v1, Lpenfix/ControllerDaemon;->connectAt:J

    sub-long/2addr v3, v9

    .line 221
    invoke-static {v11, v12, v3, v4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v3

    invoke-virtual {v0, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    .line 220
    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 222
    iget-object v0, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0}, Lpenfix/RomBluetooth;->permitsControl()Z

    move-result v0

    if-eqz v0, :cond_198

    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v0

    iget-object v0, v0, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v3, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v3, :cond_198

    const-string v0, "/sys/class/backlight/panel0-backlight/bl_power"

    invoke-static {v0}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v3, "0"

    invoke-virtual {v0, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_e9

    const/4 v3, 0x0

    goto/16 :goto_199

    .line 226
    :cond_e9
    iput-wide v13, v1, Lpenfix/ControllerDaemon;->connectAt:J

    const/4 v3, 0x0

    iput-boolean v3, v1, Lpenfix/ControllerDaemon;->reconnectOwed:Z

    .line 227
    iget-object v0, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    if-nez v0, :cond_113

    .line 228
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "CONNECT_REQUEST legacy_fallback=1 result="

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v4, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v4}, Lpenfix/RomBluetooth;->connectProfiles()I

    move-result v4

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    const/4 v4, 0x1

    const/16 v5, 0x64

    goto/16 :goto_1b0

    .line 230
    :cond_113
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->readHidForRecovery()Lpenfix/HidHostMonitor$State;

    move-result-object v0

    .line 231
    iget v4, v0, Lpenfix/HidHostMonitor$State;->value:I

    if-nez v4, :cond_16b

    iget v4, v0, Lpenfix/HidHostMonitor$State;->policy:I

    const/16 v5, 0x64

    if-ne v4, v5, :cond_16d

    .line 232
    iget-object v4, v1, Lpenfix/ControllerDaemon;->hidRecovery:Lpenfix/core/HidRecoveryPolicy;

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v6

    invoke-virtual {v4, v6, v7}, Lpenfix/core/HidRecoveryPolicy;->consume(J)V

    .line 233
    :try_start_12a
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "HID_CONNECT_REQUEST stock_policy100="

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->requestHid(Lpenfix/HidHostMonitor$State;)Z

    move-result v0

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v4, " input=UNVERIFIED"

    invoke-virtual {v0, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_14a
    .catch Ljava/lang/Exception; {:try_start_12a .. :try_end_14a} :catch_14b

    .line 234
    goto :goto_191

    :catch_14b
    move-exception v0

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "HID_CONNECT_REQUEST_FAILED no_replay=1 "

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v0}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    goto :goto_191

    .line 231
    :cond_16b
    const/16 v5, 0x64

    .line 235
    :cond_16d
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "HID_CONNECT_NOT_REQUESTED state="

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    iget v6, v0, Lpenfix/HidHostMonitor$State;->value:I

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v6, " policy="

    invoke-virtual {v4, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    iget v0, v0, Lpenfix/HidHostMonitor$State;->policy:I

    invoke-virtual {v4, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 236
    :goto_191
    iget-object v0, v1, Lpenfix/ControllerDaemon;->hidDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v4, 0x1

    invoke-virtual {v0, v4}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    goto :goto_1b0

    .line 222
    :cond_198
    const/4 v3, 0x0

    .line 223
    :goto_199
    const-string v0, "CONNECT_GATE_CHANGED"

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    iput-wide v13, v1, Lpenfix/ControllerDaemon;->actionToken:J

    iput-wide v13, v1, Lpenfix/ControllerDaemon;->connectAt:J

    iput-boolean v3, v1, Lpenfix/ControllerDaemon;->reconnectOwed:Z

    return-void

    .line 219
    :cond_1a5
    move/from16 v2, v16

    const/4 v3, 0x0

    const/4 v4, 0x1

    const/16 v5, 0x64

    goto :goto_1b0

    :cond_1ac
    move v5, v4

    move v3, v6

    move v4, v7

    move v2, v8

    .line 239
    :goto_1b0
    iget v0, v1, Lpenfix/ControllerDaemon;->oldHandle:I

    if-eq v2, v0, :cond_1bd

    if-ltz v2, :cond_1bd

    const v0, 0xffff

    if-eq v2, v0, :cond_1bd

    move v7, v4

    goto :goto_1be

    :cond_1bd
    move v7, v3

    .line 240
    :goto_1be
    iget-object v0, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    if-nez v0, :cond_1c6

    if-eqz v15, :cond_1c6

    move v0, v4

    goto :goto_1c7

    :cond_1c6
    move v0, v3

    .line 241
    :goto_1c7
    iget-object v6, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    if-eqz v6, :cond_1e8

    iget-wide v3, v1, Lpenfix/ControllerDaemon;->connectAt:J

    cmp-long v3, v3, v11

    if-gez v3, :cond_1e8

    .line 243
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->readHidForRecovery()Lpenfix/HidHostMonitor$State;

    move-result-object v0

    .line 244
    iget v3, v0, Lpenfix/HidHostMonitor$State;->policy:I

    if-ne v3, v5, :cond_1e4

    iget v0, v0, Lpenfix/HidHostMonitor$State;->value:I

    invoke-static {v0}, Lpenfix/core/HidRecoveryPolicy;->restored(I)Z

    move-result v0

    if-eqz v0, :cond_1e4

    const/16 v18, 0x1

    goto :goto_1e6

    :cond_1e4
    const/16 v18, 0x0

    :goto_1e6
    move/from16 v0, v18

    .line 246
    :cond_1e8
    iget-wide v3, v1, Lpenfix/ControllerDaemon;->connectAt:J

    cmp-long v3, v3, v11

    if-gez v3, :cond_22c

    if-eqz v0, :cond_22c

    if-nez v7, :cond_1f8

    iget-wide v3, v1, Lpenfix/ControllerDaemon;->actionUntil:J

    cmp-long v0, v9, v3

    if-ltz v0, :cond_22c

    .line 247
    :cond_1f8
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "TRANSPORT_RESULT handle="

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " changed="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, v7}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v2, " writing=UNVERIFIED"

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 248
    iget-object v0, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v2, v1, Lpenfix/ControllerDaemon;->actionToken:J

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v4

    invoke-virtual {v0, v2, v3, v4, v5}, Lpenfix/core/Controller;->completed(JJ)V

    iput-wide v13, v1, Lpenfix/ControllerDaemon;->actionToken:J

    goto :goto_23b

    .line 249
    :cond_22c
    iget-wide v2, v1, Lpenfix/ControllerDaemon;->actionUntil:J

    cmp-long v0, v9, v2

    if-ltz v0, :cond_23b

    .line 250
    const-string v0, "TRANSPORT_TIMEOUT writing=UNVERIFIED"

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    iput-wide v13, v1, Lpenfix/ControllerDaemon;->actionToken:J

    iput-wide v13, v1, Lpenfix/ControllerDaemon;->connectAt:J

    .line 252
    :cond_23b
    :goto_23b
    return-void

    .line 207
    :cond_23c
    :goto_23c
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "ACTION_CANCEL generation="

    invoke-virtual {v0, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-wide v2, v1, Lpenfix/ControllerDaemon;->actionToken:J

    invoke-virtual {v0, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {v1, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 208
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->restore()V

    iput-wide v13, v1, Lpenfix/ControllerDaemon;->actionToken:J

    iput-wide v13, v1, Lpenfix/ControllerDaemon;->connectAt:J

    return-void
.end method

.method private begin(Lpenfix/core/Controller$Action;J)V
    .registers 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 160
    iget-object v0, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0}, Lpenfix/RomBluetooth;->permitsControl()Z

    move-result v0

    if-eqz v0, :cond_b1

    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v0

    iget-object v0, v0, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v1, :cond_b1

    const-string v0, "/sys/class/backlight/panel0-backlight/bl_power"

    invoke-static {v0}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "0"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_22

    goto/16 :goto_b1

    .line 161
    :cond_22
    iget-object v0, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0}, Lpenfix/RomBluetooth;->transport()Lpenfix/RomBluetooth$Transport;

    move-result-object v0

    .line 162
    iget-object v1, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v1, v1, Lpenfix/core/Controller;->generation:J

    iput-wide v1, p0, Lpenfix/ControllerDaemon;->actionToken:J

    iget v1, v0, Lpenfix/RomBluetooth$Transport;->handle:I

    iput v1, p0, Lpenfix/ControllerDaemon;->oldHandle:I

    iget-wide v0, v0, Lpenfix/RomBluetooth$Transport;->epoch:J

    iput-wide v0, p0, Lpenfix/ControllerDaemon;->oldServiceEpoch:J

    const/4 v0, 0x1

    iput-boolean v0, p0, Lpenfix/ControllerDaemon;->reconnectOwed:Z

    .line 163
    const-wide/16 v0, 0x2ee0

    add-long/2addr p2, v0

    iput-wide p2, p0, Lpenfix/ControllerDaemon;->actionUntil:J

    .line 164
    sget-object p2, Lpenfix/core/Controller$Action;->CYCLE_ACL:Lpenfix/core/Controller$Action;

    if-ne p1, p2, :cond_92

    .line 165
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "CYCLE_BEGIN generation="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-wide p2, p0, Lpenfix/ControllerDaemon;->actionToken:J

    invoke-virtual {p1, p2, p3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " old_handle="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget p2, p0, Lpenfix/ControllerDaemon;->oldHandle:I

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 166
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "ACL_REQUEST result="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-object p2, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {p2}, Lpenfix/RomBluetooth;->disconnectAcl()I

    move-result p2

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, " (request result is not a recovery verdict)"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 167
    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide p1

    const-wide/16 v0, 0x258

    add-long/2addr p1, v0

    iput-wide p1, p0, Lpenfix/ControllerDaemon;->connectAt:J

    goto :goto_b0

    .line 168
    :cond_92
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string p2, "CONNECT_BEGIN generation="

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    iget-wide p2, p0, Lpenfix/ControllerDaemon;->actionToken:J

    invoke-virtual {p1, p2, p3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide p1

    iput-wide p1, p0, Lpenfix/ControllerDaemon;->connectAt:J

    .line 169
    :goto_b0
    return-void

    .line 160
    :cond_b1
    :goto_b1
    const-string p1, "CONTROL_GATE_CHANGED"

    invoke-direct {p0, p1}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    return-void
.end method

.method private beginNativeWake()V
    .registers 13
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 171
    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v2, v0, Lpenfix/core/Controller;->generation:J

    .line 174
    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    invoke-virtual {v0}, Lpenfix/core/Controller;->factoryNative()Z

    move-result v9

    .line 175
    iget-object v0, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz v0, :cond_94

    iget-boolean v0, p0, Lpenfix/ControllerDaemon;->allowed:Z

    if-eqz v0, :cond_94

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->allowed:Z

    if-eqz v0, :cond_94

    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v0

    iget-object v0, v0, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v1, :cond_94

    if-nez v9, :cond_33

    const-string v0, "/sys/class/backlight/panel0-backlight/bl_power"

    invoke-static {v0}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "0"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_33

    goto :goto_94

    .line 178
    :cond_33
    iget-object v0, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0}, Lpenfix/RomBluetooth;->transport()Lpenfix/RomBluetooth$Transport;

    move-result-object v0

    iput-wide v2, p0, Lpenfix/ControllerDaemon;->nativeWakeToken:J

    .line 179
    if-eqz v9, :cond_40

    iget-object v1, p0, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;

    goto :goto_41

    :cond_40
    const/4 v1, 0x0

    .line 180
    :goto_41
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "NATIVE_WAKE_REQUEST generation="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v2, v3}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, " handle="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    iget v5, v0, Lpenfix/RomBluetooth$Transport;->handle:I

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, " factory_event="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v9}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, " input_window_ms="

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-wide/16 v5, 0xbb8

    invoke-virtual {v4, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {p0, v4}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 181
    iget-object v4, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    iget-wide v5, v0, Lpenfix/RomBluetooth$Transport;->epoch:J

    iget v0, v0, Lpenfix/RomBluetooth$Transport;->handle:I

    iget-object v7, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v7, v7, Lpenfix/core/Controller;->deadline:J

    new-instance v10, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda10;

    invoke-direct {v10, p0, v1}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda10;-><init>(Lpenfix/ControllerDaemon;Lpenfix/HidHostMonitor$State;)V

    new-instance v11, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda11;

    invoke-direct {v11, p0, v2, v3}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda11;-><init>(Lpenfix/ControllerDaemon;J)V

    move-object v1, v4

    move-wide v4, v5

    move v6, v0

    invoke-virtual/range {v1 .. v11}, Lpenfix/PenFeedback;->nativeWake(JJIJZLjava/util/function/BooleanSupplier;Ljava/util/function/Consumer;)V

    .line 187
    return-void

    .line 176
    :cond_94
    :goto_94
    const-string v0, "NATIVE_WAKE_CONTROL_GATE_CHANGED"

    invoke-direct {p0, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    iget-object v1, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v4

    const/4 v6, 0x0

    invoke-virtual/range {v1 .. v6}, Lpenfix/core/Controller;->nativeWakeResult(JJZ)V

    return-void
.end method

.method private cancelNativeWakeIfStale()V
    .registers 5

    .line 189
    iget-wide v0, p0, Lpenfix/ControllerDaemon;->nativeWakeToken:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-ltz v0, :cond_4e

    iget-wide v0, p0, Lpenfix/ControllerDaemon;->nativeWakeToken:J

    iget-object v2, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v2, v2, Lpenfix/core/Controller;->generation:J

    cmp-long v0, v0, v2

    if-nez v0, :cond_1a

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v0, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    if-eq v0, v1, :cond_4e

    .line 190
    :cond_1a
    iget-wide v0, p0, Lpenfix/ControllerDaemon;->nativeWakeToken:J

    iget-object v2, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v2, v2, Lpenfix/core/Controller;->generation:J

    cmp-long v0, v0, v2

    if-nez v0, :cond_42

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v0, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    if-ne v0, v1, :cond_42

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->allowed:Z

    if-eqz v0, :cond_42

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->awake:Z

    if-eqz v0, :cond_42

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v0, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v1, :cond_42

    const/4 v0, 0x1

    goto :goto_43

    :cond_42
    const/4 v0, 0x0

    .line 192
    :goto_43
    iget-object v1, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    iget-wide v2, p0, Lpenfix/ControllerDaemon;->nativeWakeToken:J

    invoke-virtual {v1, v2, v3, v0}, Lpenfix/PenFeedback;->cancelNativeWake(JZ)V

    const-wide/16 v0, -0x1

    iput-wide v0, p0, Lpenfix/ControllerDaemon;->nativeWakeToken:J

    .line 194
    :cond_4e
    return-void
.end method

.method private checkHallHealth(J)V
    .registers 6
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 271
    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->active:Z

    if-eqz v0, :cond_108

    iget-object v0, p0, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    invoke-interface {v0}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object v0

    const-string v1, "/data/adb/modules/pen_controller"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_108

    iget-wide v0, p0, Lpenfix/ControllerDaemon;->hallHealthAt:J

    cmp-long v0, p1, v0

    if-gez v0, :cond_1c

    goto/16 :goto_108

    .line 272
    :cond_1c
    const-wide/16 v0, 0x7530

    add-long/2addr p1, v0

    iput-wide p1, p0, Lpenfix/ControllerDaemon;->hallHealthAt:J

    .line 273
    iget-object p1, p0, Lpenfix/ControllerDaemon;->hallHealth:Lpenfix/core/HallHealth;

    invoke-direct {p0}, Lpenfix/ControllerDaemon;->nativeStateReady()Z

    move-result p2

    iget-object v0, p0, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    const-string v1, "owns-odm-hall-stop"

    invoke-interface {v0, v1}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v0

    const/4 v1, 0x0

    new-array v1, v1, [Ljava/nio/file/LinkOption;

    invoke-static {v0, v1}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v0

    invoke-virtual {p1, p2, v0}, Lpenfix/core/HallHealth;->sample(ZZ)Lpenfix/core/HallHealth$Action;

    move-result-object p1

    .line 274
    sget-object p2, Lpenfix/core/HallHealth$Action;->NONE:Lpenfix/core/HallHealth$Action;

    if-ne p1, p2, :cond_3f

    return-void

    .line 275
    :cond_3f
    sget-object p2, Lpenfix/core/HallHealth$Action;->RETIRE:Lpenfix/core/HallHealth$Action;

    if-ne p1, p2, :cond_73

    .line 278
    const-string p2, "android.os.SystemProperties"

    invoke-static {p2}, Ljava/lang/Class;->forName(Ljava/lang/String;)Ljava/lang/Class;

    move-result-object p2

    const-class v0, Ljava/lang/String;

    filled-new-array {v0}, [Ljava/lang/Class;

    move-result-object v0

    const-string v1, "get"

    invoke-virtual {p2, v1, v0}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object p2

    const-string v0, "init.svc.c17fix_pen_hall"

    filled-new-array {v0}, [Ljava/lang/Object;

    move-result-object v0

    .line 279
    const/4 v1, 0x0

    invoke-virtual {p2, v1, v0}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Ljava/lang/String;

    .line 280
    const-string v0, "running"

    invoke-virtual {p2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_73

    const-string v0, "restarting"

    invoke-virtual {p2, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-nez p2, :cond_73

    return-void

    .line 282
    :cond_73
    sget-object p2, Lpenfix/core/HallHealth$Action;->RESTORE:Lpenfix/core/HallHealth$Action;

    if-ne p1, p2, :cond_7a

    const-string p2, "restore-hall.sh"

    goto :goto_7c

    :cond_7a
    const-string p2, "retire-hall.sh"

    .line 284
    :goto_7c
    new-instance v0, Ljava/lang/ProcessBuilder;

    iget-object v1, p0, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    invoke-interface {v1, p2}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object p2

    invoke-interface {p2}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object p2

    invoke-static {}, Landroid/os/Process;->myPid()I

    move-result v1

    invoke-static {v1}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v1

    const-string v2, "sh"

    filled-new-array {v2, p2, v1}, [Ljava/lang/String;

    move-result-object p2

    invoke-direct {v0, p2}, Ljava/lang/ProcessBuilder;-><init>([Ljava/lang/String;)V

    .line 285
    const/4 p2, 0x1

    invoke-virtual {v0, p2}, Ljava/lang/ProcessBuilder;->redirectErrorStream(Z)Ljava/lang/ProcessBuilder;

    move-result-object p2

    invoke-virtual {p2}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object p2

    .line 286
    iget-object v0, p0, Lpenfix/ControllerDaemon;->childProcesses:Ljava/util/List;

    invoke-interface {v0, p2}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    invoke-virtual {p2}, Ljava/lang/Process;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v0

    invoke-virtual {v0}, Ljava/io/OutputStream;->close()V

    .line 288
    :try_start_ae
    sget-object v0, Ljava/util/concurrent/TimeUnit;->SECONDS:Ljava/util/concurrent/TimeUnit;

    const-wide/16 v1, 0x2

    invoke-virtual {p2, v1, v2, v0}, Ljava/lang/Process;->waitFor(JLjava/util/concurrent/TimeUnit;)Z

    move-result v0

    if-nez v0, :cond_d7

    invoke-virtual {p2}, Ljava/lang/Process;->destroy()V

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "HALL_HEALTH helper timed out action="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_d1
    .catchall {:try_start_ae .. :try_end_d1} :catchall_101

    .line 290
    iget-object p1, p0, Lpenfix/ControllerDaemon;->childProcesses:Ljava/util/List;

    invoke-interface {p1, p2}, Ljava/util/List;->remove(Ljava/lang/Object;)Z

    .line 288
    return-void

    .line 289
    :cond_d7
    :try_start_d7
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "HALL_HEALTH action="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " rc="

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p2}, Ljava/lang/Process;->exitValue()I

    move-result v0

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-direct {p0, p1}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_fb
    .catchall {:try_start_d7 .. :try_end_fb} :catchall_101

    .line 290
    iget-object p1, p0, Lpenfix/ControllerDaemon;->childProcesses:Ljava/util/List;

    invoke-interface {p1, p2}, Ljava/util/List;->remove(Ljava/lang/Object;)Z

    .line 291
    return-void

    .line 290
    :catchall_101
    move-exception p1

    iget-object v0, p0, Lpenfix/ControllerDaemon;->childProcesses:Ljava/util/List;

    invoke-interface {v0, p2}, Ljava/util/List;->remove(Ljava/lang/Object;)Z

    throw p1

    .line 271
    :cond_108
    :goto_108
    return-void
.end method

.method private checkpointIdentity()V
    .registers 4

    .line 87
    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->active:Z

    if-eqz v0, :cond_1b

    iget-object v0, p0, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    if-eqz v0, :cond_1b

    iget-object v0, p0, Lpenfix/ControllerDaemon;->identitySaved:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x0

    const/4 v2, 0x1

    invoke-virtual {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicBoolean;->compareAndSet(ZZ)Z

    move-result v0

    if-eqz v0, :cond_1b

    iget-object v0, p0, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    iget-object v1, p0, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    invoke-virtual {v0, v1}, Lpenfix/DockEventWatcher;->checkpoint(Ljava/nio/file/Path;)V

    :cond_1b
    return-void
.end method

.method private declared-synchronized log(Ljava/lang/String;)V
    .registers 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    monitor-enter p0

    .line 80
    :try_start_1
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 81
    iget-object v0, p0, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    const-string v1, "controller.log"

    invoke-interface {v0, v1}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v0

    .line 82
    const/4 v1, 0x0

    new-array v2, v1, [Ljava/nio/file/LinkOption;

    invoke-static {v0, v2}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v2

    const/4 v3, 0x1

    if-eqz v2, :cond_4a

    invoke-static {v0}, Ljava/nio/file/Files;->size(Ljava/nio/file/Path;)J

    move-result-wide v4

    const-wide/32 v6, 0x40000

    cmp-long v2, v4, v6

    if-lez v2, :cond_4a

    iget-object v2, p0, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    const-string v4, "controller.log.1"

    invoke-interface {v2, v4}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v2

    new-array v4, v3, [Ljava/nio/file/CopyOption;

    sget-object v5, Ljava/nio/file/StandardCopyOption;->REPLACE_EXISTING:Ljava/nio/file/StandardCopyOption;

    aput-object v5, v4, v1

    invoke-static {v0, v2, v4}, Ljava/nio/file/Files;->move(Ljava/nio/file/Path;Ljava/nio/file/Path;[Ljava/nio/file/CopyOption;)Ljava/nio/file/Path;

    .line 83
    :cond_4a
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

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
    :try_end_71
    .catchall {:try_start_1 .. :try_end_71} :catchall_73

    .line 84
    monitor-exit p0

    return-void

    .line 79
    :catchall_73
    move-exception p1

    monitor-exit p0

    throw p1
.end method

.method public static main([Ljava/lang/String;)V
    .registers 10

    .line 457
    const/4 v0, 0x2

    const/4 v1, 0x0

    :try_start_2
    array-length v2, p0

    const/4 v3, 0x3

    if-ne v2, v3, :cond_b5

    const/4 v2, 0x1

    aget-object v3, p0, v2

    const-string v4, "observe"

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3
    :try_end_f
    .catchall {:try_start_2 .. :try_end_f} :catchall_bd

    const-string v4, "active"

    if-nez v3, :cond_1b

    :try_start_13
    aget-object v3, p0, v2

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_b5

    .line 459
    :cond_1b
    aget-object v3, p0, v0

    invoke-static {v3}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v3

    .line 460
    aget-object v5, p0, v1

    new-array v6, v1, [Ljava/lang/String;

    invoke-static {v5, v6}, Ljava/nio/file/Paths;->get(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v5

    .line 461
    invoke-interface {v5}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object v6

    const-string v7, "/data/adb/modules/pen_controller"

    invoke-virtual {v6, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    .line 462
    if-nez v6, :cond_4a

    invoke-interface {v5}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object v7

    const-string v8, "/data/local/tmp/pen-controller-session"

    invoke-virtual {v7, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v7

    if-eqz v7, :cond_42

    goto :goto_4a

    :cond_42
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v2, "Unexpected session path"

    invoke-direct {p0, v2}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 463
    :cond_4a
    :goto_4a
    if-ltz v3, :cond_ad

    const/16 v7, 0x708

    if-gt v3, v7, :cond_ad

    if-nez v3, :cond_54

    if-eqz v6, :cond_ad

    .line 464
    :cond_54
    new-array v6, v1, [Ljava/nio/file/attribute/FileAttribute;

    invoke-static {v5, v6}, Ljava/nio/file/Files;->createDirectories(Ljava/nio/file/Path;[Ljava/nio/file/attribute/FileAttribute;)Ljava/nio/file/Path;

    .line 465
    new-instance v6, Ljava/io/RandomAccessFile;

    const-string v7, "lock"

    invoke-interface {v5, v7}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v7

    invoke-interface {v7}, Ljava/nio/file/Path;->toFile()Ljava/io/File;

    move-result-object v7

    const-string v8, "rw"

    invoke-direct {v6, v7, v8}, Ljava/io/RandomAccessFile;-><init>(Ljava/io/File;Ljava/lang/String;)V
    :try_end_6a
    .catchall {:try_start_13 .. :try_end_6a} :catchall_bd

    .line 466
    :try_start_6a
    invoke-virtual {v6}, Ljava/io/RandomAccessFile;->getChannel()Ljava/nio/channels/FileChannel;

    move-result-object v7

    invoke-virtual {v7}, Ljava/nio/channels/FileChannel;->tryLock()Ljava/nio/channels/FileLock;

    move-result-object v7
    :try_end_72
    .catchall {:try_start_6a .. :try_end_72} :catchall_a3

    .line 467
    if-eqz v7, :cond_90

    .line 468
    :try_start_74
    invoke-static {}, Landroid/os/Looper;->prepareMainLooper()V

    .line 469
    new-instance v8, Lpenfix/ControllerDaemon;

    aget-object p0, p0, v2

    invoke-virtual {p0, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p0

    invoke-direct {v8, v5, p0}, Lpenfix/ControllerDaemon;-><init>(Ljava/nio/file/Path;Z)V

    invoke-direct {v8, v3}, Lpenfix/ControllerDaemon;->run(I)V
    :try_end_85
    .catchall {:try_start_74 .. :try_end_85} :catchall_8e

    .line 470
    if-eqz v7, :cond_8a

    :try_start_87
    invoke-virtual {v7}, Ljava/nio/channels/FileLock;->close()V
    :try_end_8a
    .catchall {:try_start_87 .. :try_end_8a} :catchall_a3

    :cond_8a
    :try_start_8a
    invoke-virtual {v6}, Ljava/io/RandomAccessFile;->close()V
    :try_end_8d
    .catchall {:try_start_8a .. :try_end_8d} :catchall_bd

    .line 471
    goto :goto_c4

    .line 465
    :catchall_8e
    move-exception p0

    goto :goto_98

    .line 467
    :cond_90
    :try_start_90
    new-instance p0, Ljava/lang/IllegalStateException;

    const-string v2, "Controller already running"

    invoke-direct {p0, v2}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p0
    :try_end_98
    .catchall {:try_start_90 .. :try_end_98} :catchall_8e

    .line 465
    :goto_98
    if-eqz v7, :cond_a2

    :try_start_9a
    invoke-virtual {v7}, Ljava/nio/channels/FileLock;->close()V
    :try_end_9d
    .catchall {:try_start_9a .. :try_end_9d} :catchall_9e

    goto :goto_a2

    :catchall_9e
    move-exception v2

    :try_start_9f
    invoke-virtual {p0, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :cond_a2
    :goto_a2
    throw p0
    :try_end_a3
    .catchall {:try_start_9f .. :try_end_a3} :catchall_a3

    :catchall_a3
    move-exception p0

    :try_start_a4
    invoke-virtual {v6}, Ljava/io/RandomAccessFile;->close()V
    :try_end_a7
    .catchall {:try_start_a4 .. :try_end_a7} :catchall_a8

    goto :goto_ac

    :catchall_a8
    move-exception v2

    :try_start_a9
    invoke-virtual {p0, v2}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_ac
    throw p0

    .line 463
    :cond_ad
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v2, "Bounded trial required"

    invoke-direct {p0, v2}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0

    .line 458
    :cond_b5
    new-instance p0, Ljava/lang/IllegalArgumentException;

    const-string v2, "<session-dir> observe|active <seconds>"

    invoke-direct {p0, v2}, Ljava/lang/IllegalArgumentException;-><init>(Ljava/lang/String;)V

    throw p0
    :try_end_bd
    .catchall {:try_start_a9 .. :try_end_bd} :catchall_bd

    .line 471
    :catchall_bd
    move-exception p0

    invoke-virtual {p0}, Ljava/lang/Throwable;->printStackTrace()V

    invoke-static {v0}, Ljava/lang/System;->exit(I)V

    .line 472
    :goto_c4
    invoke-static {v1}, Ljava/lang/System;->exit(I)V

    .line 473
    return-void
.end method

.method private mirror()V
    .registers 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 103
    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->active:Z

    if-nez v0, :cond_7

    return-void

    .line 106
    :cond_7
    iget-wide v0, p0, Lpenfix/ControllerDaemon;->actionToken:J

    const-wide/16 v2, 0x0

    cmp-long v0, v0, v2

    if-gez v0, :cond_a7

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v0, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    if-eq v0, v1, :cond_a7

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v0, v0, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v1, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    if-ne v0, v1, :cond_21

    goto/16 :goto_a7

    .line 111
    :cond_21
    const-string v0, "/sys/bus/i2c/devices/11-0041/tx_status"

    invoke-static {v0}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 112
    iget-object v1, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v1, v1, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v2, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    const/4 v3, 0x1

    const/4 v4, 0x0

    if-ne v1, v2, :cond_33

    move v0, v4

    goto :goto_50

    .line 113
    :cond_33
    iget-object v1, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v1, v1, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v2, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-ne v1, v2, :cond_4f

    const-string v1, "cps_boost_mode:[01],\\s*cps_wls_en:[01]"

    invoke-virtual {v0, v1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_4f

    .line 114
    const-string v1, "cps_wls_en:1"

    invoke-virtual {v0, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_4d

    move v0, v3

    goto :goto_50

    :cond_4d
    move v0, v4

    goto :goto_50

    :cond_4f
    const/4 v0, -0x1

    .line 115
    :goto_50
    const-string v1, "lenovo_pen_tx_enabled"

    invoke-direct {p0, v1, v0}, Lpenfix/ControllerDaemon;->publish(Ljava/lang/String;I)V

    .line 117
    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->linked:Z

    const-string v1, "lenovo_pen_link_connected"

    invoke-direct {p0, v1, v0}, Lpenfix/ControllerDaemon;->publish(Ljava/lang/String;I)V

    .line 118
    const-string v0, "pencil_connect_state"

    const-string v1, "ipe_pencil_connect_state"

    const-string v2, "ipe_pencil_connection_state"

    const-string v5, "PENCIL_CONNECT_STATE"

    filled-new-array {v2, v5, v0, v1}, [Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_72
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_8b

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/String;

    .line 119
    iget-object v2, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v2, v2, Lpenfix/core/Controller;->linked:Z

    if-eqz v2, :cond_86

    const/4 v2, 0x2

    goto :goto_87

    :cond_86
    move v2, v4

    :goto_87
    invoke-direct {p0, v1, v2}, Lpenfix/ControllerDaemon;->publish(Ljava/lang/String;I)V

    goto :goto_72

    .line 120
    :cond_8b
    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->linked:Z

    if-eqz v0, :cond_a0

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v0, v0, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v1, :cond_a0

    iget-object v0, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v0, v0, Lpenfix/core/Controller;->allowed:Z

    if-eqz v0, :cond_a0

    goto :goto_a1

    :cond_a0
    move v3, v4

    :goto_a1
    const-string v0, "settings_enable_oppo_pencil"

    invoke-direct {p0, v0, v3}, Lpenfix/ControllerDaemon;->publish(Ljava/lang/String;I)V

    .line 121
    return-void

    .line 106
    :cond_a7
    :goto_a7
    return-void
.end method

.method private nativeStateReady()Z
    .registers 5

    .line 261
    const/4 v0, 0x0

    new-array v1, v0, [Ljava/lang/String;

    const-string v2, "/data/user/0/com.oplus.ipemanager/files"

    invoke-static {v2, v1}, Ljava/nio/file/Paths;->get(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v1

    .line 262
    iget-object v2, p0, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    const-string v3, "retire-legacy-hall.enabled"

    invoke-interface {v2, v3}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v2

    new-array v3, v0, [Ljava/nio/file/LinkOption;

    invoke-static {v2, v3}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v2

    if-eqz v2, :cond_6e

    .line 263
    const-string v2, "penfix-native-state.enable"

    invoke-interface {v1, v2}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v2

    new-array v3, v0, [Ljava/nio/file/LinkOption;

    invoke-static {v2, v3}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v2

    if-nez v2, :cond_28

    goto :goto_6e

    .line 264
    :cond_28
    const-string v2, "penfix-native-state.pid"

    invoke-interface {v1, v2}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v1

    invoke-interface {v1}, Ljava/nio/file/Path;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 265
    const-string v2, "[1-9][0-9]{0,8}"

    invoke-virtual {v1, v2}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_3f

    return v0

    .line 266
    :cond_3f
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "/proc/"

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v2, "/cmdline"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    .line 267
    invoke-virtual {v1, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v2

    .line 268
    if-gez v2, :cond_63

    goto :goto_67

    :cond_63
    invoke-virtual {v1, v0, v2}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v1

    :goto_67
    const-string v0, "com.oplus.ipemanager:ble"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    return v0

    .line 263
    :cond_6e
    :goto_6e
    return v0
.end method

.method private notice(Ljava/lang/String;)V
    .registers 2

    .line 86
    :try_start_0
    invoke-direct {p0, p1}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_3
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_3} :catch_4

    goto :goto_5

    :catch_4
    move-exception p1

    :goto_5
    return-void
.end method

.method static now()J
    .registers 2

    .line 74
    invoke-static {}, Landroid/os/SystemClock;->elapsedRealtime()J

    move-result-wide v0

    return-wide v0
.end method

.method private publish(Ljava/lang/String;I)V
    .registers 5
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 98
    iget-object v0, p0, Lpenfix/ControllerDaemon;->published:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_17

    iget-object v0, p0, Lpenfix/ControllerDaemon;->published:Ljava/util/Map;

    invoke-interface {v0, p1}, Ljava/util/Map;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Ljava/lang/Integer;

    invoke-virtual {v0}, Ljava/lang/Integer;->intValue()I

    move-result v0

    if-ne v0, p2, :cond_17

    return-void

    .line 99
    :cond_17
    invoke-static {p2}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v0

    iget-object v1, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v1, p1}, Lpenfix/RomBluetooth;->readGlobal(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_2c

    iget-object v0, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0, p1, p2}, Lpenfix/RomBluetooth;->writeGlobal(Ljava/lang/String;I)V

    .line 100
    :cond_2c
    iget-object v0, p0, Lpenfix/ControllerDaemon;->published:Ljava/util/Map;

    invoke-static {p2}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object p2

    invoke-interface {v0, p1, p2}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    .line 101
    return-void
.end method

.method static read(Ljava/lang/String;)Ljava/lang/String;
    .registers 3

    .line 76
    :try_start_0
    new-instance v0, Ljava/lang/String;

    const/4 v1, 0x0

    new-array v1, v1, [Ljava/lang/String;

    invoke-static {p0, v1}, Ljava/nio/file/Paths;->get(Ljava/lang/String;[Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object p0

    invoke-static {p0}, Ljava/nio/file/Files;->readAllBytes(Ljava/nio/file/Path;)[B

    move-result-object p0

    sget-object v1, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v0, p0, v1}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-virtual {v0}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object p0
    :try_end_16
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_16} :catch_17

    return-object p0

    .line 77
    :catch_17
    move-exception p0

    const-string p0, ""

    return-object p0
.end method

.method private readHidForRecovery()Lpenfix/HidHostMonitor$State;
    .registers 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Lpenfix/core/RecoverableService$Unavailable;
        }
    .end annotation

    .line 196
    :try_start_0
    iget-object v0, p0, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    invoke-virtual {v0}, Lpenfix/HidHostMonitor;->read()Lpenfix/HidHostMonitor$State;

    move-result-object v0
    :try_end_6
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_6} :catch_7

    return-object v0

    .line 197
    :catch_7
    move-exception v0

    new-instance v1, Lpenfix/core/RecoverableService$Unavailable;

    const-string v2, "HID endpoint unavailable; no mutation replay"

    invoke-direct {v1, v2, v0}, Lpenfix/core/RecoverableService$Unavailable;-><init>(Ljava/lang/String;Ljava/lang/Throwable;)V

    throw v1
.end method

.method private requestHid(Lpenfix/HidHostMonitor$State;)Z
    .registers 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 200
    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v0

    iget-object v0, v0, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v1, :cond_1f

    const-string v0, "/sys/class/backlight/panel0-backlight/bl_power"

    invoke-static {v0}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "0"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_1f

    .line 202
    iget-object v0, p0, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    invoke-virtual {v0, p1}, Lpenfix/HidHostMonitor;->requestReconnect(Lpenfix/HidHostMonitor$State;)Z

    move-result p1

    return p1

    .line 201
    :cond_1f
    new-instance p1, Ljava/lang/IllegalStateException;

    const-string v0, "HID physical gate changed"

    invoke-direct {p1, v0}, Ljava/lang/IllegalStateException;-><init>(Ljava/lang/String;)V

    throw p1
.end method

.method private restore()V
    .registers 3
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 254
    iget-boolean v0, p0, Lpenfix/ControllerDaemon;->reconnectOwed:Z

    if-eqz v0, :cond_47

    iget-object v0, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    if-eqz v0, :cond_47

    iget-object v0, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v0}, Lpenfix/RomBluetooth;->permitsControl()Z

    move-result v0

    if-eqz v0, :cond_47

    .line 255
    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v0

    iget-object v0, v0, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v1, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v0, v1, :cond_47

    const-string v0, "/sys/class/backlight/panel0-backlight/bl_power"

    invoke-static {v0}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    const-string v1, "0"

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_47

    .line 256
    const/4 v0, 0x0

    iput-boolean v0, p0, Lpenfix/ControllerDaemon;->reconnectOwed:Z

    .line 257
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "CLEANUP_CONNECT result="

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    iget-object v1, p0, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v1}, Lpenfix/RomBluetooth;->connectProfiles()I

    move-result v1

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-direct {p0, v0}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 259
    :cond_47
    return-void
.end method

.method private run(I)V
    .registers 50
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 293
    move-object/from16 v1, p0

    move/from16 v2, p1

    const-string v3, "STATE "

    const-string v4, " hall3="

    const-string v5, " hall2="

    const-string v6, " dock="

    const-string v7, "generation="

    const-string v8, "arm-next-undock"

    const-string v9, "STOP"

    const-string v10, "CLEANUP_SERVICE_UNAVAILABLE no_replay=1"

    const-string v11, " awake="

    new-instance v12, Lpenfix/RomBluetooth;

    const-string v13, "DC:EB:4D:06:AC:79"

    invoke-direct {v12, v13}, Lpenfix/RomBluetooth;-><init>(Ljava/lang/String;)V

    iput-object v12, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    .line 294
    iget-object v12, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v12, v12, Lpenfix/core/Controller;->active:Z

    if-eqz v12, :cond_3b

    new-instance v12, Lpenfix/core/OrderedDockPublisher;

    new-instance v13, Lpenfix/ControllerDaemon$1;

    invoke-direct {v13, v1}, Lpenfix/ControllerDaemon$1;-><init>(Lpenfix/ControllerDaemon;)V

    new-instance v14, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda1;

    invoke-direct {v14}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda1;-><init>()V

    new-instance v15, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda2;

    invoke-direct {v15, v1}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda2;-><init>(Lpenfix/ControllerDaemon;)V

    invoke-direct {v12, v13, v14, v15}, Lpenfix/core/OrderedDockPublisher;-><init>(Lpenfix/core/OrderedDockPublisher$Sink;Ljava/util/function/LongSupplier;Ljava/util/function/Consumer;)V

    iput-object v12, v1, Lpenfix/ControllerDaemon;->dockPublisher:Lpenfix/core/OrderedDockPublisher;

    .line 299
    :cond_3b
    iget-object v12, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v12, v12, Lpenfix/core/Controller;->active:Z

    if-eqz v12, :cond_70

    :try_start_41
    new-instance v12, Lpenfix/HidHostMonitor;

    iget-object v13, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    new-instance v14, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda3;

    invoke-direct {v14, v1}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda3;-><init>(Lpenfix/ControllerDaemon;)V

    invoke-direct {v12, v13, v14}, Lpenfix/HidHostMonitor;-><init>(Lpenfix/RomBluetooth;Ljava/lang/Runnable;)V

    iput-object v12, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;
    :try_end_4f
    .catch Ljava/lang/Exception; {:try_start_41 .. :try_end_4f} :catch_50

    .line 300
    goto :goto_70

    :catch_50
    move-exception v0

    move-object v12, v0

    new-instance v13, Ljava/lang/StringBuilder;

    invoke-direct {v13}, Ljava/lang/StringBuilder;-><init>()V

    const-string v14, "FACTORY_HID_UNAVAILABLE no_HAL_writes=1 "

    invoke-virtual {v13, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v13

    invoke-virtual {v12}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v13, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    invoke-direct {v1, v12}, Lpenfix/ControllerDaemon;->notice(Ljava/lang/String;)V

    .line 301
    :cond_70
    :goto_70
    iget-object v12, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v12, v12, Lpenfix/core/Controller;->active:Z

    if-eqz v12, :cond_b2

    new-instance v12, Lpenfix/PenFeedback;

    iget-object v14, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    iget-object v15, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    new-instance v13, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda4;

    invoke-direct {v13, v1}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda4;-><init>(Lpenfix/ControllerDaemon;)V

    invoke-direct {v12, v14, v15, v13}, Lpenfix/PenFeedback;-><init>(Lpenfix/RomBluetooth;Ljava/nio/file/Path;Ljava/util/function/BooleanSupplier;)V

    iput-object v12, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    .line 305
    iget-object v12, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    iget-object v12, v12, Lpenfix/RomBluetooth;->context:Landroid/content/Context;

    invoke-virtual {v12}, Landroid/content/Context;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v12

    const-string v13, "com.oplus.ipemanager"

    const/4 v14, 0x0

    invoke-virtual {v12, v13, v14}, Landroid/content/pm/PackageManager;->getApplicationInfo(Ljava/lang/String;I)Landroid/content/pm/ApplicationInfo;

    move-result-object v12

    iget v12, v12, Landroid/content/pm/ApplicationInfo;->uid:I

    .line 306
    new-instance v13, Lpenfix/FeedbackServer;

    iget-object v14, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    new-instance v15, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda5;

    invoke-direct {v15, v1}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda5;-><init>(Lpenfix/ControllerDaemon;)V

    invoke-direct {v13, v14, v12, v15}, Lpenfix/FeedbackServer;-><init>(Lpenfix/PenFeedback;ILjava/lang/Runnable;)V

    iput-object v13, v1, Lpenfix/ControllerDaemon;->feedbackServer:Lpenfix/FeedbackServer;

    .line 307
    new-instance v12, Lpenfix/GestureDispatcher;

    iget-object v13, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    iget-object v14, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    iget-object v15, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    invoke-direct {v12, v13, v14, v15}, Lpenfix/GestureDispatcher;-><init>(Lpenfix/RomBluetooth;Lpenfix/PenFeedback;Ljava/nio/file/Path;)V

    iput-object v12, v1, Lpenfix/ControllerDaemon;->gestures:Lpenfix/GestureDispatcher;

    .line 309
    :cond_b2
    if-nez v2, :cond_ba

    const-wide v12, 0x7fffffffffffffffL

    goto :goto_c4

    :cond_ba
    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v12

    int-to-long v14, v2

    const-wide/16 v16, 0x3e8

    mul-long v14, v14, v16

    add-long/2addr v12, v14

    .line 310
    :goto_c4
    new-instance v14, Ljava/lang/StringBuilder;

    invoke-direct {v14}, Ljava/lang/StringBuilder;-><init>()V

    const-string v15, "START version=1.0.10-code34-ordered-factory-lifecycle mode="

    invoke-virtual {v14, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v14

    iget-object v15, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v15, v15, Lpenfix/core/Controller;->active:Z

    if-eqz v15, :cond_d8

    const-string v15, "active"

    goto :goto_da

    :cond_d8
    const-string v15, "observe"

    :goto_da
    invoke-virtual {v14, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v14

    const-string v15, " duration_s="

    invoke-virtual {v14, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v14

    invoke-virtual {v14, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 312
    :try_start_ef
    new-instance v2, Lpenfix/DockEventWatcher;

    new-instance v14, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda6;

    invoke-direct {v14, v1}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda6;-><init>(Lpenfix/ControllerDaemon;)V

    new-instance v15, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda7;

    invoke-direct {v15, v1}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda7;-><init>(Lpenfix/ControllerDaemon;)V
    :try_end_fb
    .catch Ljava/lang/Exception; {:try_start_ef .. :try_end_fb} :catch_123
    .catchall {:try_start_ef .. :try_end_fb} :catchall_117

    move-object/from16 v16, v9

    :try_start_fd
    new-instance v9, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda8;

    invoke-direct {v9, v1}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda8;-><init>(Lpenfix/ControllerDaemon;)V
    :try_end_102
    .catch Ljava/lang/Exception; {:try_start_fd .. :try_end_102} :catch_115
    .catchall {:try_start_fd .. :try_end_102} :catchall_113

    move-object/from16 v17, v10

    :try_start_104
    new-instance v10, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda9;

    invoke-direct {v10, v1}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda9;-><init>(Lpenfix/ControllerDaemon;)V

    invoke-direct {v2, v14, v15, v9, v10}, Lpenfix/DockEventWatcher;-><init>(Ljava/lang/Runnable;Lpenfix/DockEventWatcher$Notice;Ljava/util/function/Consumer;Ljava/util/function/Consumer;)V

    iput-object v2, v1, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;
    :try_end_10e
    .catch Ljava/lang/Exception; {:try_start_104 .. :try_end_10e} :catch_111
    .catchall {:try_start_104 .. :try_end_10e} :catchall_10f

    goto :goto_147

    .line 443
    :catchall_10f
    move-exception v0

    goto :goto_11c

    .line 317
    :catch_111
    move-exception v0

    goto :goto_128

    .line 443
    :catchall_113
    move-exception v0

    goto :goto_11a

    .line 317
    :catch_115
    move-exception v0

    goto :goto_126

    .line 443
    :catchall_117
    move-exception v0

    move-object/from16 v16, v9

    :goto_11a
    move-object/from16 v17, v10

    :goto_11c
    move-object v4, v0

    move-object/from16 v3, v16

    move-object/from16 v2, v17

    goto/16 :goto_be8

    .line 317
    :catch_123
    move-exception v0

    move-object/from16 v16, v9

    :goto_126
    move-object/from16 v17, v10

    :goto_128
    move-object v2, v0

    :try_start_129
    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "DOCK_EVENTS_UNAVAILABLE fallback_poll=1 "

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v9, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    :goto_147
    nop

    .line 318
    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v2, v2, Lpenfix/core/Controller;->active:Z
    :try_end_14c
    .catchall {:try_start_129 .. :try_end_14c} :catchall_be2

    if-eqz v2, :cond_15f

    :try_start_14e
    iget-object v2, v1, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    if-eqz v2, :cond_15f

    iget-object v2, v1, Lpenfix/ControllerDaemon;->chargeState:Lpenfix/core/FactoryChargeState;

    iget-object v9, v1, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    iget-object v10, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    invoke-virtual {v9, v10}, Lpenfix/DockEventWatcher;->restore(Ljava/nio/file/Path;)Lpenfix/core/FactoryIdentityJournal$Snapshot;

    move-result-object v9

    invoke-virtual {v2, v9}, Lpenfix/core/FactoryChargeState;->restoreIdentity(Lpenfix/core/FactoryIdentityJournal$Snapshot;)Z
    :try_end_15f
    .catchall {:try_start_14e .. :try_end_15f} :catchall_10f

    .line 319
    :cond_15f
    :try_start_15f
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->scanInputs()V

    .line 320
    :goto_162
    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v9
    :try_end_166
    .catchall {:try_start_15f .. :try_end_166} :catchall_be2

    cmp-long v2, v9, v12

    if-gez v2, :cond_b7e

    :try_start_16a
    iget-object v2, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    const/4 v9, 0x0

    new-array v10, v9, [Ljava/nio/file/LinkOption;

    invoke-static {v2, v10}, Ljava/nio/file/Files;->isDirectory(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v2

    if-eqz v2, :cond_b7e

    iget-object v2, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    const-string v9, "stop"

    invoke-interface {v2, v9}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v2

    const/4 v9, 0x0

    new-array v10, v9, [Ljava/nio/file/LinkOption;

    invoke-static {v2, v10}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v2

    if-nez v2, :cond_b7e

    iget-object v2, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    const-string v9, "disable"

    invoke-interface {v2, v9}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v2

    const/4 v9, 0x0

    new-array v10, v9, [Ljava/nio/file/LinkOption;

    invoke-static {v2, v10}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v2

    if-nez v2, :cond_b7e

    .line 321
    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v9

    .line 322
    invoke-static {}, Lpenfix/PhysicalDock;->read()Lpenfix/core/DockReading;

    move-result-object v2

    .line 323
    iget-object v14, v1, Lpenfix/ControllerDaemon;->dockPublisher:Lpenfix/core/OrderedDockPublisher;

    if-eqz v14, :cond_1ba

    iget-object v14, v2, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    sget-object v15, Lpenfix/core/Controller$Dock;->UNKNOWN:Lpenfix/core/Controller$Dock;

    if-eq v14, v15, :cond_1ba

    .line 324
    iget-object v14, v1, Lpenfix/ControllerDaemon;->dockPublisher:Lpenfix/core/OrderedDockPublisher;

    iget-object v15, v2, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    move-wide/from16 v25, v12

    sget-object v12, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-ne v15, v12, :cond_1b5

    const/4 v12, 0x1

    goto :goto_1b6

    :cond_1b5
    const/4 v12, 0x0

    :goto_1b6
    invoke-virtual {v14, v12}, Lpenfix/core/OrderedDockPublisher;->observe(I)V

    goto :goto_1bc

    .line 323
    :cond_1ba
    move-wide/from16 v25, v12

    .line 325
    :goto_1bc
    const-string v12, "/sys/class/backlight/panel0-backlight/bl_power"

    invoke-static {v12}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    .line 326
    iget-object v13, v2, Lpenfix/core/DockReading;->dock:Lpenfix/core/Controller$Dock;

    .line 327
    const-string v14, "0"

    invoke-virtual {v12, v14}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    .line 328
    iget-object v14, v1, Lpenfix/ControllerDaemon;->dockCueAt:Ljava/util/concurrent/atomic/AtomicLong;

    move-object v15, v3

    move-object/from16 v37, v4

    const-wide/16 v3, -0x1

    invoke-virtual {v14, v3, v4}, Ljava/util/concurrent/atomic/AtomicLong;->getAndSet(J)J

    move-result-wide v18
    :try_end_1d5
    .catchall {:try_start_16a .. :try_end_1d5} :catchall_10f

    .line 329
    const-wide/16 v3, 0x0

    cmp-long v14, v18, v3

    const-string v3, " physical="

    if-ltz v14, :cond_20a

    :try_start_1dd
    iget-object v4, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v4, v4, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    if-eq v13, v4, :cond_20a

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v14, "DOCK_EVENT_SAMPLE event_age_ms="

    invoke-virtual {v4, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v20

    move-object/from16 v38, v15

    sub-long v14, v20, v18

    invoke-virtual {v4, v14, v15}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-direct {v1, v4}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_209
    .catchall {:try_start_1dd .. :try_end_209} :catchall_10f

    goto :goto_20c

    :cond_20a
    move-object/from16 v38, v15

    .line 331
    :goto_20c
    :try_start_20c
    iget-wide v14, v1, Lpenfix/ControllerDaemon;->policyAt:J
    :try_end_20e
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_20c .. :try_end_20e} :catch_a41
    .catchall {:try_start_20c .. :try_end_20e} :catchall_10f

    cmp-long v14, v9, v14

    const-string v15, " allowed="

    const/16 v18, 0xbb8

    if-gez v14, :cond_229

    :try_start_216
    iget-object v14, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v14, v14, Lpenfix/core/Controller;->awake:Z

    if-ne v12, v14, :cond_229

    iget-object v14, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v14, v14, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    if-eq v13, v14, :cond_223

    goto :goto_229

    :cond_223
    move-object/from16 v39, v2

    move-object/from16 v40, v5

    goto/16 :goto_2a4

    .line 332
    :cond_229
    :goto_229
    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v19

    iget-object v14, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-boolean v14, v14, Lpenfix/core/Controller;->awake:Z

    if-ne v12, v14, :cond_23c

    iget-object v14, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v14, v14, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;
    :try_end_237
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_216 .. :try_end_237} :catch_a41
    .catchall {:try_start_216 .. :try_end_237} :catchall_10f

    if-eq v13, v14, :cond_23a

    goto :goto_23c

    :cond_23a
    const/4 v14, 0x0

    goto :goto_23d

    :cond_23c
    :goto_23c
    const/4 v14, 0x1

    .line 333
    :goto_23d
    :try_start_23d
    iget-object v4, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v4}, Lpenfix/RomBluetooth;->permitsControl()Z

    move-result v4

    iput-boolean v4, v1, Lpenfix/ControllerDaemon;->allowed:Z
    :try_end_245
    .catch Ljava/lang/Exception; {:try_start_23d .. :try_end_245} :catch_24a
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_23d .. :try_end_245} :catch_a41
    .catchall {:try_start_23d .. :try_end_245} :catchall_10f

    .line 334
    move-object/from16 v39, v2

    move-object/from16 v40, v5

    goto :goto_269

    :catch_24a
    move-exception v0

    move-object v4, v0

    move-object/from16 v39, v2

    const/4 v2, 0x0

    :try_start_24f
    iput-boolean v2, v1, Lpenfix/ControllerDaemon;->allowed:Z

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    :try_end_256
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_24f .. :try_end_256} :catch_a32
    .catchall {:try_start_24f .. :try_end_256} :catchall_10f

    move-object/from16 v40, v5

    :try_start_258
    const-string v5, "POLICY_UNKNOWN "

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_269
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_258 .. :try_end_269} :catch_a20
    .catchall {:try_start_258 .. :try_end_269} :catchall_10f

    .line 335
    :goto_269
    if-eqz v14, :cond_299

    :try_start_26b
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "POLICY_REFRESH elapsed_ms="

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v4

    sub-long v4, v4, v19

    invoke-virtual {v2, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-boolean v4, v1, Lpenfix/ControllerDaemon;->allowed:Z

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_299
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_26b .. :try_end_299} :catch_2cb
    .catchall {:try_start_26b .. :try_end_299} :catchall_10f

    .line 336
    :cond_299
    if-eqz v12, :cond_29e

    move/from16 v2, v18

    goto :goto_2a0

    :cond_29e
    const/16 v2, 0x7530

    :goto_2a0
    int-to-long v2, v2

    add-long/2addr v2, v9

    :try_start_2a2
    iput-wide v2, v1, Lpenfix/ControllerDaemon;->policyAt:J

    .line 338
    :goto_2a4
    sget-object v2, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;
    :try_end_2a6
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_2a2 .. :try_end_2a6} :catch_a20
    .catchall {:try_start_2a2 .. :try_end_2a6} :catchall_10f

    if-ne v13, v2, :cond_2df

    :try_start_2a8
    iget-object v2, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    invoke-interface {v2, v8}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v2

    const/4 v3, 0x0

    new-array v4, v3, [Ljava/nio/file/LinkOption;

    invoke-static {v2, v4}, Ljava/nio/file/Files;->exists(Ljava/nio/file/Path;[Ljava/nio/file/LinkOption;)Z

    move-result v2

    if-eqz v2, :cond_2df

    .line 339
    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    invoke-virtual {v2}, Lpenfix/core/Controller;->armTrial()V

    iget-object v2, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    invoke-interface {v2, v8}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v2

    invoke-static {v2}, Ljava/nio/file/Files;->delete(Ljava/nio/file/Path;)V

    const-string v2, "EXPLICIT_TRIAL_ARMED"

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_2ca
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_2a8 .. :try_end_2ca} :catch_2cb
    .catchall {:try_start_2a8 .. :try_end_2ca} :catchall_10f

    goto :goto_2df

    .line 421
    :catch_2cb
    move-exception v0

    move-object v2, v0

    move-object v4, v6

    move-object v3, v7

    move-object/from16 v41, v8

    :goto_2d1
    move-wide/from16 v18, v9

    move-object v6, v11

    move v5, v12

    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    move-object/from16 v7, v40

    goto/16 :goto_a51

    .line 341
    :cond_2df
    :goto_2df
    :try_start_2df
    iget-object v2, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v2}, Lpenfix/RomBluetooth;->transport()Lpenfix/RomBluetooth$Transport;

    move-result-object v2

    iget v3, v2, Lpenfix/RomBluetooth$Transport;->state:I

    .line 342
    iget-boolean v4, v1, Lpenfix/ControllerDaemon;->bluetoothUnavailable:Z
    :try_end_2e9
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_2df .. :try_end_2e9} :catch_a20
    .catchall {:try_start_2df .. :try_end_2e9} :catchall_10f

    if-eqz v4, :cond_2f7

    const/4 v4, 0x0

    :try_start_2ec
    iput-boolean v4, v1, Lpenfix/ControllerDaemon;->bluetoothUnavailable:Z

    const-wide/16 v4, 0x0

    iput-wide v4, v1, Lpenfix/ControllerDaemon;->policyAt:J

    const-string v4, "BLUETOOTH_SERVICE_RESTORED controller_restart=0"

    invoke-direct {v1, v4}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_2f7
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_2ec .. :try_end_2f7} :catch_2cb
    .catchall {:try_start_2ec .. :try_end_2f7} :catchall_10f

    .line 343
    :cond_2f7
    :try_start_2f7
    iget-object v4, v1, Lpenfix/ControllerDaemon;->chargeEvents:Lpenfix/core/FactoryChargeInbox;

    invoke-virtual {v4}, Lpenfix/core/FactoryChargeInbox;->drain()Lpenfix/core/FactoryChargeInbox$Batch;

    move-result-object v4

    .line 344
    iget-object v5, v1, Lpenfix/ControllerDaemon;->tpEvents:Ljava/util/concurrent/atomic/AtomicReference;

    const/4 v14, 0x0

    invoke-virtual {v5, v14}, Ljava/util/concurrent/atomic/AtomicReference;->getAndSet(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Lpenfix/core/FactoryTpEvent;

    .line 345
    nop

    .line 346
    iget-object v14, v4, Lpenfix/core/FactoryChargeInbox$Batch;->events:Ljava/util/List;

    invoke-interface {v14}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v14

    const/16 v20, 0x0

    :goto_30f
    invoke-interface {v14}, Ljava/util/Iterator;->hasNext()Z

    move-result v21
    :try_end_313
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_2f7 .. :try_end_313} :catch_a20
    .catchall {:try_start_2f7 .. :try_end_313} :catchall_10f

    if-eqz v21, :cond_346

    :try_start_315
    invoke-interface {v14}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v21
    :try_end_319
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_315 .. :try_end_319} :catch_33f
    .catchall {:try_start_315 .. :try_end_319} :catchall_10f

    move-object/from16 v41, v8

    :try_start_31b
    move-object/from16 v8, v21

    check-cast v8, Lpenfix/core/FactoryChargeEvent;

    move-object/from16 v21, v14

    iget v14, v8, Lpenfix/core/FactoryChargeEvent;->attached:I

    if-nez v14, :cond_334

    move-object/from16 v42, v15

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v14

    invoke-virtual {v8, v14, v15}, Lpenfix/core/FactoryChargeEvent;->fresh(J)Z

    move-result v8
    :try_end_32f
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_31b .. :try_end_32f} :catch_33d
    .catchall {:try_start_31b .. :try_end_32f} :catchall_10f

    if-eqz v8, :cond_336

    const/16 v20, 0x1

    goto :goto_336

    :cond_334
    move-object/from16 v42, v15

    :cond_336
    :goto_336
    move-object/from16 v14, v21

    move-object/from16 v8, v41

    move-object/from16 v15, v42

    goto :goto_30f

    .line 421
    :catch_33d
    move-exception v0

    goto :goto_342

    :catch_33f
    move-exception v0

    move-object/from16 v41, v8

    :goto_342
    move-object v2, v0

    move-object v4, v6

    move-object v3, v7

    goto :goto_2d1

    .line 347
    :cond_346
    move-object/from16 v41, v8

    move-object/from16 v42, v15

    :try_start_34a
    iget-object v8, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v8, v8, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    sget-object v14, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;
    :try_end_350
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_34a .. :try_end_350} :catch_a1c
    .catchall {:try_start_34a .. :try_end_350} :catchall_10f

    if-ne v8, v14, :cond_358

    :try_start_352
    sget-object v8, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;
    :try_end_354
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_352 .. :try_end_354} :catch_33d
    .catchall {:try_start_352 .. :try_end_354} :catchall_10f

    if-ne v13, v8, :cond_358

    const/4 v8, 0x1

    goto :goto_359

    :cond_358
    const/4 v8, 0x0

    .line 348
    :goto_359
    :try_start_359
    iget-object v14, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;
    :try_end_35b
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_359 .. :try_end_35b} :catch_a1c
    .catchall {:try_start_359 .. :try_end_35b} :catchall_10f

    if-eqz v14, :cond_4a6

    :try_start_35d
    iget-object v14, v1, Lpenfix/ControllerDaemon;->hidDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v15, 0x0

    invoke-virtual {v14, v15}, Ljava/util/concurrent/atomic/AtomicBoolean;->getAndSet(Z)Z

    move-result v14
    :try_end_364
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_35d .. :try_end_364} :catch_48a
    .catchall {:try_start_35d .. :try_end_364} :catchall_10f

    if-nez v14, :cond_386

    :try_start_366
    iget-wide v14, v1, Lpenfix/ControllerDaemon;->hidAt:J

    cmp-long v14, v9, v14

    if-gez v14, :cond_386

    if-nez v20, :cond_386

    if-nez v8, :cond_386

    if-nez v5, :cond_386

    iget-object v14, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    invoke-virtual {v14, v9, v10}, Lpenfix/core/Controller;->wakeDeadlineDue(J)Z

    move-result v14
    :try_end_378
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_366 .. :try_end_378} :catch_33d
    .catchall {:try_start_366 .. :try_end_378} :catchall_10f

    if-eqz v14, :cond_37b

    goto :goto_386

    :cond_37b
    move-object/from16 v43, v2

    move-object/from16 v44, v6

    move-object v14, v7

    move-object/from16 v45, v11

    move/from16 v46, v12

    goto/16 :goto_4af

    .line 349
    :cond_386
    :goto_386
    if-eqz v12, :cond_38b

    move/from16 v14, v18

    goto :goto_38d

    :cond_38b
    const/16 v14, 0x7530

    :goto_38d
    int-to-long v14, v14

    add-long/2addr v14, v9

    :try_start_38f
    iput-wide v14, v1, Lpenfix/ControllerDaemon;->hidAt:J
    :try_end_391
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_38f .. :try_end_391} :catch_48a
    .catchall {:try_start_38f .. :try_end_391} :catchall_10f

    .line 350
    :try_start_391
    iget-object v15, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    invoke-virtual {v15}, Lpenfix/HidHostMonitor;->read()Lpenfix/HidHostMonitor$State;

    move-result-object v15

    iget v14, v15, Lpenfix/HidHostMonitor$State;->policy:I
    :try_end_399
    .catch Ljava/lang/Exception; {:try_start_391 .. :try_end_399} :catch_450
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_391 .. :try_end_399} :catch_48a
    .catchall {:try_start_391 .. :try_end_399} :catchall_10f

    move-object/from16 v43, v2

    const/16 v2, 0x64

    if-ne v14, v2, :cond_3ad

    :try_start_39f
    iget v2, v15, Lpenfix/HidHostMonitor$State;->value:I
    :try_end_3a1
    .catch Ljava/lang/Exception; {:try_start_39f .. :try_end_3a1} :catch_3a2
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_39f .. :try_end_3a1} :catch_33d
    .catchall {:try_start_39f .. :try_end_3a1} :catchall_10f

    goto :goto_3ae

    .line 354
    :catch_3a2
    move-exception v0

    move-object v2, v0

    move-object/from16 v44, v6

    move-object v14, v7

    :goto_3a7
    move-object/from16 v45, v11

    move/from16 v46, v12

    goto/16 :goto_45b

    .line 350
    :cond_3ad
    const/4 v2, -0x1

    .line 351
    :goto_3ae
    const/4 v14, 0x2

    if-ne v2, v14, :cond_3ec

    :try_start_3b1
    iget v14, v1, Lpenfix/ControllerDaemon;->hidState:I
    :try_end_3b3
    .catch Ljava/lang/Exception; {:try_start_3b1 .. :try_end_3b3} :catch_3e6
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_3b1 .. :try_end_3b3} :catch_3d0
    .catchall {:try_start_3b1 .. :try_end_3b3} :catchall_10f

    move-object/from16 v44, v6

    const/4 v6, 0x2

    if-eq v14, v6, :cond_3ee

    :try_start_3b8
    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v20
    :try_end_3bc
    .catch Ljava/lang/Exception; {:try_start_3b8 .. :try_end_3bc} :catch_3ce
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_3b8 .. :try_end_3bc} :catch_3cc
    .catchall {:try_start_3b8 .. :try_end_3bc} :catchall_10f

    const-wide/16 v22, 0xbb8

    move-object v14, v7

    add-long v6, v20, v22

    :try_start_3c1
    iput-wide v6, v1, Lpenfix/ControllerDaemon;->hidInputsUntil:J

    const-wide/16 v6, 0x0

    iput-wide v6, v1, Lpenfix/ControllerDaemon;->scanAt:J
    :try_end_3c7
    .catch Ljava/lang/Exception; {:try_start_3c1 .. :try_end_3c7} :catch_3ca
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_3c1 .. :try_end_3c7} :catch_3c8
    .catchall {:try_start_3c1 .. :try_end_3c7} :catchall_10f

    goto :goto_3ef

    .line 421
    :catch_3c8
    move-exception v0

    goto :goto_3d4

    .line 354
    :catch_3ca
    move-exception v0

    goto :goto_3ea

    .line 421
    :catch_3cc
    move-exception v0

    goto :goto_3d3

    .line 354
    :catch_3ce
    move-exception v0

    goto :goto_3e9

    .line 421
    :catch_3d0
    move-exception v0

    move-object/from16 v44, v6

    :goto_3d3
    move-object v14, v7

    :goto_3d4
    move-object v2, v0

    move-wide/from16 v18, v9

    move-object v6, v11

    move v5, v12

    move-object v3, v14

    :goto_3da
    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    move-object/from16 v7, v40

    move-object/from16 v4, v44

    goto/16 :goto_a51

    .line 354
    :catch_3e6
    move-exception v0

    move-object/from16 v44, v6

    :goto_3e9
    move-object v14, v7

    :goto_3ea
    move-object v2, v0

    goto :goto_3a7

    .line 351
    :cond_3ec
    move-object/from16 v44, v6

    :cond_3ee
    move-object v14, v7

    .line 352
    :goto_3ef
    :try_start_3ef
    iget v6, v1, Lpenfix/ControllerDaemon;->hidState:I

    if-ne v2, v6, :cond_400

    iget-wide v6, v15, Lpenfix/HidHostMonitor$State;->epoch:J
    :try_end_3f5
    .catch Ljava/lang/Exception; {:try_start_3ef .. :try_end_3f5} :catch_44e
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_3ef .. :try_end_3f5} :catch_44c
    .catchall {:try_start_3ef .. :try_end_3f5} :catchall_10f

    move-object/from16 v45, v11

    move/from16 v46, v12

    :try_start_3f9
    iget-wide v11, v1, Lpenfix/ControllerDaemon;->hidEpoch:J

    cmp-long v6, v6, v11

    if-eqz v6, :cond_438

    goto :goto_404

    :cond_400
    move-object/from16 v45, v11

    move/from16 v46, v12

    :goto_404
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "FACTORY_HID state="

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " policy="

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    iget v7, v15, Lpenfix/HidHostMonitor$State;->policy:I

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " epoch="

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    iget-wide v11, v15, Lpenfix/HidHostMonitor$State;->epoch:J

    invoke-virtual {v6, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v7, " no_HAL_writes=1"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-direct {v1, v6}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 353
    :cond_438
    iput v2, v1, Lpenfix/ControllerDaemon;->hidState:I

    iput-object v15, v1, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;

    iget-wide v6, v15, Lpenfix/HidHostMonitor$State;->epoch:J

    iput-wide v6, v1, Lpenfix/ControllerDaemon;->hidEpoch:J

    const-string v6, ""

    iput-object v6, v1, Lpenfix/ControllerDaemon;->hidError:Ljava/lang/String;

    iget-object v6, v1, Lpenfix/ControllerDaemon;->hidRecovery:Lpenfix/core/HidRecoveryPolicy;

    invoke-virtual {v6, v2}, Lpenfix/core/HidRecoveryPolicy;->observe(I)V
    :try_end_449
    .catch Ljava/lang/Exception; {:try_start_3f9 .. :try_end_449} :catch_44a
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_3f9 .. :try_end_449} :catch_4c6
    .catchall {:try_start_3f9 .. :try_end_449} :catchall_10f

    goto :goto_489

    .line 354
    :catch_44a
    move-exception v0

    goto :goto_45a

    .line 421
    :catch_44c
    move-exception v0

    goto :goto_48e

    .line 354
    :catch_44e
    move-exception v0

    goto :goto_456

    :catch_450
    move-exception v0

    move-object/from16 v43, v2

    move-object/from16 v44, v6

    move-object v14, v7

    :goto_456
    move-object/from16 v45, v11

    move/from16 v46, v12

    :goto_45a
    move-object v2, v0

    :goto_45b
    const/4 v6, -0x1

    :try_start_45c
    iput v6, v1, Lpenfix/ControllerDaemon;->hidState:I

    const/4 v6, 0x0

    iput-object v6, v1, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;

    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v2

    iget-object v6, v1, Lpenfix/ControllerDaemon;->hidError:Ljava/lang/String;

    invoke-virtual {v2, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v6

    if-nez v6, :cond_487

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "FACTORY_HID_WAIT "

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-direct {v1, v6}, Lpenfix/ControllerDaemon;->notice(Ljava/lang/String;)V

    :cond_487
    iput-object v2, v1, Lpenfix/ControllerDaemon;->hidError:Ljava/lang/String;
    :try_end_489
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_45c .. :try_end_489} :catch_4c6
    .catchall {:try_start_45c .. :try_end_489} :catchall_10f

    :goto_489
    goto :goto_4af

    .line 421
    :catch_48a
    move-exception v0

    move-object/from16 v44, v6

    move-object v14, v7

    :goto_48e
    move-object/from16 v45, v11

    move/from16 v46, v12

    :goto_492
    move-object v2, v0

    move-wide/from16 v18, v9

    move-object v3, v14

    :goto_496
    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    move-object/from16 v7, v40

    move-object/from16 v4, v44

    move-object/from16 v6, v45

    move/from16 v5, v46

    goto/16 :goto_a51

    .line 348
    :cond_4a6
    move-object/from16 v43, v2

    move-object/from16 v44, v6

    move-object v14, v7

    move-object/from16 v45, v11

    move/from16 v46, v12

    .line 356
    :goto_4af
    :try_start_4af
    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget v6, v1, Lpenfix/ControllerDaemon;->hidState:I

    invoke-virtual {v2, v6}, Lpenfix/core/Controller;->actualHid(I)V

    .line 357
    nop

    .line 358
    iget-boolean v2, v4, Lpenfix/core/FactoryChargeInbox$Batch;->invalidated:Z
    :try_end_4b9
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_4af .. :try_end_4b9} :catch_a09
    .catchall {:try_start_4af .. :try_end_4b9} :catchall_10f

    if-eqz v2, :cond_4c8

    :try_start_4bb
    iget-object v2, v1, Lpenfix/ControllerDaemon;->chargeState:Lpenfix/core/FactoryChargeState;

    invoke-virtual {v2}, Lpenfix/core/FactoryChargeState;->invalidate()V

    const-string v2, "FACTORY_CHARGE_INVALIDATED previous_identity=UNKNOWN"

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_4c5
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_4bb .. :try_end_4c5} :catch_4c6
    .catchall {:try_start_4bb .. :try_end_4c5} :catchall_10f

    goto :goto_4c8

    .line 421
    :catch_4c6
    move-exception v0

    goto :goto_492

    .line 359
    :cond_4c8
    :goto_4c8
    :try_start_4c8
    iget-object v2, v4, Lpenfix/core/FactoryChargeInbox$Batch;->events:Ljava/util/List;

    invoke-interface {v2}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v2

    const/4 v6, 0x0

    :goto_4cf
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v7
    :try_end_4d3
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_4c8 .. :try_end_4d3} :catch_a09
    .catchall {:try_start_4c8 .. :try_end_4d3} :catchall_10f

    const-string v11, " hid="

    if-eqz v7, :cond_598

    :try_start_4d7
    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v7

    check-cast v7, Lpenfix/core/FactoryChargeEvent;

    .line 360
    iget-object v12, v1, Lpenfix/ControllerDaemon;->chargeState:Lpenfix/core/FactoryChargeState;

    iget v15, v1, Lpenfix/ControllerDaemon;->hidState:I

    move-object/from16 v18, v2

    iget-boolean v2, v1, Lpenfix/ControllerDaemon;->allowed:Z

    invoke-virtual {v12, v7, v15, v2}, Lpenfix/core/FactoryChargeState;->accept(Lpenfix/core/FactoryChargeEvent;IZ)Lpenfix/core/FactoryChargeState$Change;

    move-result-object v2

    .line 361
    if-eqz v2, :cond_588

    .line 362
    iget-object v12, v2, Lpenfix/core/FactoryChargeState$Change;->action:Lpenfix/core/FactoryChargeState$Action;

    sget-object v15, Lpenfix/core/FactoryChargeState$Action;->WAKE_0505_SPEC:Lpenfix/core/FactoryChargeState$Action;
    :try_end_4ef
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_4d7 .. :try_end_4ef} :catch_590
    .catchall {:try_start_4d7 .. :try_end_4ef} :catchall_10f

    if-ne v12, v15, :cond_4fe

    move-object v12, v14

    :try_start_4f2
    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v14

    invoke-virtual {v7, v14, v15}, Lpenfix/core/FactoryChargeEvent;->fresh(J)Z

    move-result v14

    if-eqz v14, :cond_4ff

    const/4 v6, 0x1

    goto :goto_4ff

    :cond_4fe
    move-object v12, v14

    .line 363
    :cond_4ff
    :goto_4ff
    new-instance v14, Ljava/lang/StringBuilder;

    invoke-direct {v14}, Ljava/lang/StringBuilder;-><init>()V

    const-string v15, "FACTORY_CHARGE seq="

    invoke-virtual {v14, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v14

    move-object v15, v5

    move/from16 v19, v6

    iget-wide v5, v7, Lpenfix/core/FactoryChargeEvent;->sequence:J

    invoke-virtual {v14, v5, v6}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " attached="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget v6, v7, Lpenfix/core/FactoryChargeEvent;->attached:I

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " charging="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-object v6, v7, Lpenfix/core/FactoryChargeEvent;->charging:Ljava/lang/String;

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " code="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget v6, v7, Lpenfix/core/FactoryChargeEvent;->charge:I

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " level="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget v6, v7, Lpenfix/core/FactoryChargeEvent;->level:I

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " type="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget v6, v7, Lpenfix/core/FactoryChargeEvent;->type:I

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " previous_identity="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    .line 364
    iget-object v6, v2, Lpenfix/core/FactoryChargeState$Change;->previousIdentity:Ljava/lang/String;

    if-nez v6, :cond_55c

    const-string v6, "UNKNOWN"

    goto :goto_55e

    :cond_55c
    iget-object v6, v2, Lpenfix/core/FactoryChargeState$Change;->previousIdentity:Ljava/lang/String;

    :goto_55e
    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget v6, v1, Lpenfix/ControllerDaemon;->hidState:I

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v6, " action="

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    iget-object v2, v2, Lpenfix/core/FactoryChargeState$Change;->action:Lpenfix/core/FactoryChargeState$Action;

    invoke-virtual {v5, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v5, " sleep_observe_only=1"

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 363
    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    move/from16 v6, v19

    goto :goto_58a

    .line 361
    :cond_588
    move-object v15, v5

    move-object v12, v14

    .line 367
    :goto_58a
    move-object v14, v12

    move-object v5, v15

    move-object/from16 v2, v18

    goto/16 :goto_4cf

    .line 421
    :catch_590
    move-exception v0

    move-object v12, v14

    :goto_592
    move-object v2, v0

    move-wide/from16 v18, v9

    move-object v3, v12

    goto/16 :goto_496

    .line 371
    :cond_598
    move-object v15, v5

    move-object v12, v14

    if-eqz v8, :cond_5ac

    iget-boolean v2, v4, Lpenfix/core/FactoryChargeInbox$Batch;->invalidated:Z

    if-nez v2, :cond_5ac

    iget-object v2, v1, Lpenfix/ControllerDaemon;->chargeState:Lpenfix/core/FactoryChargeState;

    invoke-virtual {v2}, Lpenfix/core/FactoryChargeState;->attachedMatches()Z

    move-result v2
    :try_end_5a6
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_4f2 .. :try_end_5a6} :catch_5aa
    .catchall {:try_start_4f2 .. :try_end_5a6} :catchall_10f

    if-eqz v2, :cond_5ac

    const/4 v2, 0x1

    goto :goto_5ad

    .line 421
    :catch_5aa
    move-exception v0

    goto :goto_592

    .line 371
    :cond_5ac
    const/4 v2, 0x0

    .line 372
    :goto_5ad
    :try_start_5ad
    iget-object v4, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    if-lez v3, :cond_5b4

    const/16 v23, 0x1

    goto :goto_5b6

    :cond_5b4
    const/16 v23, 0x0

    :goto_5b6
    iget-boolean v5, v1, Lpenfix/ControllerDaemon;->allowed:Z

    move-object/from16 v18, v4

    move-wide/from16 v19, v9

    move-object/from16 v21, v13

    move/from16 v22, v46

    move/from16 v24, v5

    invoke-virtual/range {v18 .. v24}, Lpenfix/core/Controller;->sample(JLpenfix/core/Controller$Dock;ZZZ)V

    .line 373
    if-nez v6, :cond_5cf

    if-eqz v2, :cond_5ca

    goto :goto_5cf

    :cond_5ca
    move-object/from16 v4, v45

    move/from16 v5, v46

    goto :goto_629

    :cond_5cf
    :goto_5cf
    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v4

    invoke-virtual {v2, v4, v5}, Lpenfix/core/Controller;->factoryPickup(J)Z

    move-result v2
    :try_end_5d9
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_5ad .. :try_end_5d9} :catch_a04
    .catchall {:try_start_5ad .. :try_end_5d9} :catchall_10f

    if-eqz v2, :cond_625

    .line 374
    :try_start_5db
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "FACTORY_PICKUP_ARMED source="

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2
    :try_end_5e6
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_5db .. :try_end_5e6} :catch_61f
    .catchall {:try_start_5db .. :try_end_5e6} :catchall_10f

    if-eqz v6, :cond_5eb

    :try_start_5e8
    const-string v4, "QI_DETACH"
    :try_end_5ea
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_5e8 .. :try_end_5ea} :catch_5aa
    .catchall {:try_start_5e8 .. :try_end_5ea} :catchall_10f

    goto :goto_5ed

    :cond_5eb
    :try_start_5eb
    const-string v4, "HALL_WITH_QI_IDENTITY"

    :goto_5ed
    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v4, " generation="

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v4, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v4, v4, Lpenfix/core/Controller;->generation:J

    invoke-virtual {v2, v4, v5}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2
    :try_end_5ff
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_5eb .. :try_end_5ff} :catch_61f
    .catchall {:try_start_5eb .. :try_end_5ff} :catchall_10f

    move-object/from16 v4, v45

    :try_start_601
    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2
    :try_end_605
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_601 .. :try_end_605} :catch_61d
    .catchall {:try_start_601 .. :try_end_605} :catchall_10f

    move/from16 v5, v46

    :try_start_607
    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget v6, v1, Lpenfix/ControllerDaemon;->hidState:I

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_61c
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_607 .. :try_end_61c} :catch_644
    .catchall {:try_start_607 .. :try_end_61c} :catchall_10f

    goto :goto_629

    .line 421
    :catch_61d
    move-exception v0

    goto :goto_622

    :catch_61f
    move-exception v0

    move-object/from16 v4, v45

    :goto_622
    move/from16 v5, v46

    goto :goto_645

    .line 373
    :cond_625
    move-object/from16 v4, v45

    move/from16 v5, v46

    .line 375
    :goto_629
    :try_start_629
    iget-wide v6, v1, Lpenfix/ControllerDaemon;->actionToken:J
    :try_end_62b
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_629 .. :try_end_62b} :catch_9f3
    .catchall {:try_start_629 .. :try_end_62b} :catchall_10f

    const-wide/16 v18, 0x0

    cmp-long v2, v6, v18

    if-gez v2, :cond_64c

    :try_start_631
    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v2, v2, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v6, Lpenfix/core/Controller$Phase;->CONNECTING:Lpenfix/core/Controller$Phase;

    if-eq v2, v6, :cond_64c

    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v2, v2, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v6, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;
    :try_end_63f
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_631 .. :try_end_63f} :catch_644
    .catchall {:try_start_631 .. :try_end_63f} :catchall_10f

    if-ne v2, v6, :cond_642

    goto :goto_64c

    :cond_642
    const/4 v2, 0x0

    goto :goto_64d

    .line 421
    :catch_644
    move-exception v0

    :goto_645
    move-object v2, v0

    move-object v6, v4

    move-wide/from16 v18, v9

    move-object v3, v12

    goto/16 :goto_3da

    .line 375
    :cond_64c
    :goto_64c
    const/4 v2, 0x1

    .line 376
    :goto_64d
    :try_start_64d
    iget-boolean v6, v1, Lpenfix/ControllerDaemon;->allowed:Z
    :try_end_64f
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_64d .. :try_end_64f} :catch_9f3
    .catchall {:try_start_64d .. :try_end_64f} :catchall_10f

    .line 377
    if-eqz v15, :cond_67e

    :try_start_651
    invoke-virtual {v15}, Lpenfix/core/FactoryTpEvent;->owned()Z

    move-result v7

    if-eqz v7, :cond_67e

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v7

    move-object v14, v15

    invoke-virtual {v14, v7, v8}, Lpenfix/core/FactoryTpEvent;->fresh(J)Z

    move-result v7

    if-eqz v7, :cond_67f

    iget v7, v1, Lpenfix/ControllerDaemon;->hidState:I
    :try_end_664
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_651 .. :try_end_664} :catch_644
    .catchall {:try_start_651 .. :try_end_664} :catchall_10f

    if-nez v7, :cond_67f

    if-nez v2, :cond_67f

    :try_start_668
    iget-boolean v6, v1, Lpenfix/ControllerDaemon;->allowed:Z

    if-eqz v6, :cond_676

    iget-object v6, v1, Lpenfix/ControllerDaemon;->bt:Lpenfix/RomBluetooth;

    invoke-virtual {v6}, Lpenfix/RomBluetooth;->userSetupComplete()Z

    move-result v6
    :try_end_672
    .catch Ljava/lang/Exception; {:try_start_668 .. :try_end_672} :catch_67a
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_668 .. :try_end_672} :catch_644
    .catchall {:try_start_668 .. :try_end_672} :catchall_10f

    if-eqz v6, :cond_676

    const/4 v6, 0x1

    goto :goto_677

    :cond_676
    const/4 v6, 0x0

    :goto_677
    move/from16 v33, v6

    goto :goto_681

    :catch_67a
    move-exception v0

    const/16 v33, 0x0

    goto :goto_681

    :cond_67e
    move-object v14, v15

    .line 378
    :cond_67f
    move/from16 v33, v6

    :goto_681
    :try_start_681
    iget-object v6, v1, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;
    :try_end_683
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_681 .. :try_end_683} :catch_9f3
    .catchall {:try_start_681 .. :try_end_683} :catchall_10f

    if-eqz v6, :cond_6b0

    :try_start_685
    iget-object v6, v1, Lpenfix/ControllerDaemon;->hidRecovery:Lpenfix/core/HidRecoveryPolicy;

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v28

    iget-object v7, v1, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;

    iget v7, v7, Lpenfix/HidHostMonitor$State;->value:I

    iget-object v8, v1, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;

    iget v8, v8, Lpenfix/HidHostMonitor$State;->policy:I

    sget-object v15, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v13, v15, :cond_69a

    const/16 v35, 0x1

    goto :goto_69c

    :cond_69a
    const/16 v35, 0x0

    :goto_69c
    move-object/from16 v27, v6

    move-object/from16 v30, v14

    move/from16 v31, v7

    move/from16 v32, v8

    move/from16 v34, v5

    move/from16 v36, v2

    invoke-virtual/range {v27 .. v36}, Lpenfix/core/HidRecoveryPolicy;->takeTp(JLpenfix/core/FactoryTpEvent;IIZZZZ)Z

    move-result v6
    :try_end_6ac
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_685 .. :try_end_6ac} :catch_644
    .catchall {:try_start_685 .. :try_end_6ac} :catchall_10f

    if-eqz v6, :cond_6b0

    const/4 v6, 0x1

    goto :goto_6b1

    :cond_6b0
    const/4 v6, 0x0

    .line 379
    :goto_6b1
    const-string v7, " input=UNVERIFIED"

    if-eqz v14, :cond_70c

    :try_start_6b5
    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v15, "FACTORY_TP seq="

    invoke-virtual {v8, v15}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8
    :try_end_6c0
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_6b5 .. :try_end_6c0} :catch_6f7
    .catchall {:try_start_6b5 .. :try_end_6c0} :catchall_10f

    move v15, v3

    move-object/from16 v45, v4

    :try_start_6c3
    iget-wide v3, v14, Lpenfix/core/FactoryTpEvent;->sequence:J

    invoke-virtual {v8, v3, v4}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " owned="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v14}, Lpenfix/core/FactoryTpEvent;->owned()Z

    move-result v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget v4, v1, Lpenfix/ControllerDaemon;->hidState:I

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " request="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v6}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v1, v3}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_6f6
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_6c3 .. :try_end_6f6} :catch_761
    .catchall {:try_start_6c3 .. :try_end_6f6} :catchall_10f

    goto :goto_70f

    .line 421
    :catch_6f7
    move-exception v0

    move-object/from16 v45, v4

    :goto_6fa
    move-object v2, v0

    move-wide/from16 v18, v9

    move-object v3, v12

    :goto_6fe
    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    move-object/from16 v7, v40

    move-object/from16 v4, v44

    move-object/from16 v6, v45

    goto/16 :goto_a51

    .line 379
    :cond_70c
    move v15, v3

    move-object/from16 v45, v4

    .line 380
    :goto_70f
    :try_start_70f
    iget-object v3, v1, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;
    :try_end_711
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_70f .. :try_end_711} :catch_9e1
    .catchall {:try_start_70f .. :try_end_711} :catchall_10f

    if-eqz v3, :cond_78a

    if-nez v6, :cond_740

    :try_start_715
    iget-object v3, v1, Lpenfix/ControllerDaemon;->hidRecovery:Lpenfix/core/HidRecoveryPolicy;

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v28

    iget-object v4, v1, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;

    iget v4, v4, Lpenfix/HidHostMonitor$State;->value:I

    iget-object v6, v1, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;

    iget v6, v6, Lpenfix/HidHostMonitor$State;->policy:I

    iget-boolean v8, v1, Lpenfix/ControllerDaemon;->allowed:Z

    sget-object v11, Lpenfix/core/Controller$Dock;->UNDOCKED:Lpenfix/core/Controller$Dock;

    if-ne v13, v11, :cond_72c

    const/16 v34, 0x1

    goto :goto_72e

    :cond_72c
    const/16 v34, 0x0

    :goto_72e
    move-object/from16 v27, v3

    move/from16 v30, v4

    move/from16 v31, v6

    move/from16 v32, v8

    move/from16 v33, v5

    move/from16 v35, v2

    invoke-virtual/range {v27 .. v35}, Lpenfix/core/HidRecoveryPolicy;->take(JIIZZZZ)Z

    move-result v2
    :try_end_73e
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_715 .. :try_end_73e} :catch_761
    .catchall {:try_start_715 .. :try_end_73e} :catchall_10f

    if-eqz v2, :cond_78a

    .line 383
    :cond_740
    :try_start_740
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "HID_OUTAGE_REQUEST stock_policy100="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v3, v1, Lpenfix/ControllerDaemon;->hidSnapshot:Lpenfix/HidHostMonitor$State;

    invoke-direct {v1, v3}, Lpenfix/ControllerDaemon;->requestHid(Lpenfix/HidHostMonitor$State;)Z

    move-result v3

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_760
    .catch Ljava/lang/Exception; {:try_start_740 .. :try_end_760} :catch_763
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_740 .. :try_end_760} :catch_761
    .catchall {:try_start_740 .. :try_end_760} :catchall_10f

    goto :goto_783

    .line 421
    :catch_761
    move-exception v0

    goto :goto_6fa

    .line 384
    :catch_763
    move-exception v0

    move-object v2, v0

    :try_start_765
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "HID_OUTAGE_REQUEST_FAILED no_replay=1 "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    :goto_783
    nop

    .line 385
    iget-object v2, v1, Lpenfix/ControllerDaemon;->hidDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v3, 0x1

    invoke-virtual {v2, v3}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V
    :try_end_78a
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_765 .. :try_end_78a} :catch_761
    .catchall {:try_start_765 .. :try_end_78a} :catchall_10f

    .line 387
    :cond_78a
    :try_start_78a
    iget-object v2, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;
    :try_end_78c
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_78a .. :try_end_78c} :catch_9e1
    .catchall {:try_start_78a .. :try_end_78c} :catchall_10f

    if-eqz v2, :cond_7db

    .line 388
    :try_start_78e
    iget-object v2, v1, Lpenfix/ControllerDaemon;->chargeState:Lpenfix/core/FactoryChargeState;

    invoke-virtual {v2}, Lpenfix/core/FactoryChargeState;->attachedMatches()Z

    move-result v2

    if-nez v2, :cond_7a1

    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    invoke-virtual {v2}, Lpenfix/core/Controller;->factoryNative()Z

    move-result v2

    if-eqz v2, :cond_79f

    goto :goto_7a1

    :cond_79f
    const/4 v2, 0x0

    goto :goto_7a2

    :cond_7a1
    :goto_7a1
    const/4 v2, 0x1

    .line 389
    :goto_7a2
    iget-object v3, v1, Lpenfix/ControllerDaemon;->chargeState:Lpenfix/core/FactoryChargeState;

    invoke-virtual {v3}, Lpenfix/core/FactoryChargeState;->fullAttached()Z

    move-result v3

    .line 390
    iget-object v4, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {v4, v2, v3}, Lpenfix/PenFeedback;->factoryContext(ZZ)V

    .line 391
    iget-object v2, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    iget-boolean v3, v1, Lpenfix/ControllerDaemon;->allowed:Z

    sget-object v4, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-ne v13, v4, :cond_7b7

    const/4 v4, 0x1

    goto :goto_7b8

    :cond_7b7
    const/4 v4, 0x0

    :goto_7b8
    invoke-virtual {v2, v3, v5, v4}, Lpenfix/PenFeedback;->policy(ZZZ)V

    .line 392
    iget-object v2, v1, Lpenfix/ControllerDaemon;->feedbackSettingsDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v3, 0x0

    invoke-virtual {v2, v3}, Ljava/util/concurrent/atomic/AtomicBoolean;->getAndSet(Z)Z

    move-result v2

    .line 393
    if-nez v2, :cond_7ca

    iget-wide v3, v1, Lpenfix/ControllerDaemon;->feedbackSettingsAt:J

    cmp-long v3, v9, v3

    if-ltz v3, :cond_7db

    :cond_7ca
    const-wide/16 v3, 0x7530

    add-long/2addr v3, v9

    iput-wide v3, v1, Lpenfix/ControllerDaemon;->feedbackSettingsAt:J

    iget-object v3, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {v3}, Lpenfix/PenFeedback;->refreshSettings()V

    if-eqz v2, :cond_7db

    const-string v2, "SETTINGS_REFRESH notified=1"

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_7db
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_78e .. :try_end_7db} :catch_761
    .catchall {:try_start_78e .. :try_end_7db} :catchall_10f

    .line 396
    :cond_7db
    :goto_7db
    :try_start_7db
    iget-object v2, v1, Lpenfix/ControllerDaemon;->inputs:Ljava/util/concurrent/BlockingQueue;

    invoke-interface {v2}, Ljava/util/concurrent/BlockingQueue;->poll()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Long;
    :try_end_7e3
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_7db .. :try_end_7e3} :catch_9e1
    .catchall {:try_start_7db .. :try_end_7e3} :catchall_10f

    if-eqz v2, :cond_832

    .line 397
    :try_start_7e5
    iget-object v3, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v3, v3, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    if-eq v3, v4, :cond_7ef

    const/4 v3, 0x1

    goto :goto_7f0

    :cond_7ef
    const/4 v3, 0x0

    .line 398
    :goto_7f0
    iget-object v4, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;
    :try_end_7f2
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_7e5 .. :try_end_7f2} :catch_82a
    .catchall {:try_start_7e5 .. :try_end_7f2} :catchall_10f

    move-object v14, v12

    :try_start_7f3
    invoke-virtual {v2}, Ljava/lang/Long;->longValue()J

    move-result-wide v11

    invoke-virtual {v4, v11, v12}, Lpenfix/core/Controller;->input(J)V

    .line 399
    if-eqz v3, :cond_828

    iget-object v3, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v3, v3, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v4, Lpenfix/core/Controller$Phase;->VERIFIED:Lpenfix/core/Controller$Phase;

    if-ne v3, v4, :cond_828

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "REAL_INPUT generation="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-object v4, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v11, v4, Lpenfix/core/Controller;->generation:J

    invoke-virtual {v3, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " received_at="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V
    :try_end_828
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_7f3 .. :try_end_828} :catch_885
    .catchall {:try_start_7f3 .. :try_end_828} :catchall_10f

    .line 400
    :cond_828
    move-object v12, v14

    goto :goto_7db

    .line 421
    :catch_82a
    move-exception v0

    move-object v14, v12

    :goto_82c
    move-object v2, v0

    move-wide/from16 v18, v9

    move-object v3, v14

    goto/16 :goto_6fe

    .line 396
    :cond_832
    move-object v14, v12

    .line 402
    :goto_833
    :try_start_833
    iget-object v2, v1, Lpenfix/ControllerDaemon;->wakeResults:Ljava/util/Queue;

    invoke-interface {v2}, Ljava/util/Queue;->poll()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Lpenfix/ControllerDaemon$WakeResult;
    :try_end_83b
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_833 .. :try_end_83b} :catch_9dc
    .catchall {:try_start_833 .. :try_end_83b} :catchall_10f

    if-eqz v2, :cond_887

    .line 403
    :try_start_83d
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "NATIVE_WAKE_REPLY generation="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v11, v2, Lpenfix/ControllerDaemon$WakeResult;->token:J

    invoke-virtual {v3, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " completed="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-boolean v4, v2, Lpenfix/ControllerDaemon$WakeResult;->completed:Z

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " received_at="

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    iget-wide v11, v2, Lpenfix/ControllerDaemon$WakeResult;->received:J

    invoke-virtual {v3, v11, v12}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v1, v3}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 404
    iget-object v3, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v11, v2, Lpenfix/ControllerDaemon$WakeResult;->token:J

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v21

    iget-boolean v2, v2, Lpenfix/ControllerDaemon$WakeResult;->completed:Z

    move-object/from16 v18, v3

    move-wide/from16 v19, v11

    move/from16 v23, v2

    invoke-virtual/range {v18 .. v23}, Lpenfix/core/Controller;->nativeWakeResult(JJZ)V
    :try_end_884
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_83d .. :try_end_884} :catch_885
    .catchall {:try_start_83d .. :try_end_884} :catchall_10f

    goto :goto_833

    .line 421
    :catch_885
    move-exception v0

    goto :goto_82c

    .line 406
    :cond_887
    :try_start_887
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->cancelNativeWakeIfStale()V

    .line 407
    invoke-direct {v1, v9, v10}, Lpenfix/ControllerDaemon;->advance(J)V

    .line 408
    iget-object v2, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v3

    invoke-virtual {v2, v3, v4}, Lpenfix/core/Controller;->tick(J)Lpenfix/core/Controller$Action;

    move-result-object v2

    .line 409
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->cancelNativeWakeIfStale()V

    .line 410
    sget-object v3, Lpenfix/core/Controller$Action;->NATIVE_WAKE:Lpenfix/core/Controller$Action;
    :try_end_89c
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_887 .. :try_end_89c} :catch_9dc
    .catchall {:try_start_887 .. :try_end_89c} :catchall_10f

    if-ne v2, v3, :cond_8a2

    :try_start_89e
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->beginNativeWake()V
    :try_end_8a1
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_89e .. :try_end_8a1} :catch_885
    .catchall {:try_start_89e .. :try_end_8a1} :catchall_10f

    goto :goto_8ad

    .line 411
    :cond_8a2
    :try_start_8a2
    sget-object v3, Lpenfix/core/Controller$Action;->NONE:Lpenfix/core/Controller$Action;
    :try_end_8a4
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_8a2 .. :try_end_8a4} :catch_9dc
    .catchall {:try_start_8a2 .. :try_end_8a4} :catchall_10f

    if-eq v2, v3, :cond_8ad

    :try_start_8a6
    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v3

    invoke-direct {v1, v2, v3, v4}, Lpenfix/ControllerDaemon;->begin(Lpenfix/core/Controller$Action;J)V
    :try_end_8ad
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_8a6 .. :try_end_8ad} :catch_885
    .catchall {:try_start_8a6 .. :try_end_8ad} :catchall_10f

    .line 412
    :cond_8ad
    :goto_8ad
    :try_start_8ad
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->mirror()V

    .line 413
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V
    :try_end_8b5
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_8ad .. :try_end_8b5} :catch_9dc
    .catchall {:try_start_8ad .. :try_end_8b5} :catchall_10f

    move-object v3, v14

    :try_start_8b6
    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v4, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v6, v4, Lpenfix/core/Controller;->generation:J

    invoke-virtual {v2, v6, v7}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2
    :try_end_8c2
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_8b6 .. :try_end_8c2} :catch_9d8
    .catchall {:try_start_8b6 .. :try_end_8c2} :catchall_10f

    move-object/from16 v4, v44

    :try_start_8c4
    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v6, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v6, v6, Lpenfix/core/Controller;->dock:Lpenfix/core/Controller$Dock;

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2
    :try_end_8d0
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_8c4 .. :try_end_8d0} :catch_9cc
    .catchall {:try_start_8c4 .. :try_end_8d0} :catchall_10f

    move-object/from16 v6, v45

    :try_start_8d2
    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v7, " link="

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    move v7, v15

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    move-object/from16 v7, v42

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-boolean v7, v1, Lpenfix/ControllerDaemon;->allowed:Z

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v7, " phase="

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v7, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v7, v7, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v7, " handle="

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    move-object/from16 v7, v43

    iget v8, v7, Lpenfix/RomBluetooth$Transport;->handle:I

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v8, " bt_epoch="

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-wide v7, v7, Lpenfix/RomBluetooth$Transport;->epoch:J

    invoke-virtual {v2, v7, v8}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2
    :try_end_919
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_8d2 .. :try_end_919} :catch_9c7
    .catchall {:try_start_8d2 .. :try_end_919} :catchall_10f

    move-object/from16 v7, v40

    :try_start_91b
    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2
    :try_end_91f
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_91b .. :try_end_91f} :catch_9bc
    .catchall {:try_start_91b .. :try_end_91f} :catchall_10f

    move-object/from16 v8, v39

    :try_start_921
    iget v11, v8, Lpenfix/core/DockReading;->hall2:I

    invoke-virtual {v2, v11}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2
    :try_end_927
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_921 .. :try_end_927} :catch_9b3
    .catchall {:try_start_921 .. :try_end_927} :catchall_10f

    move-object/from16 v11, v37

    :try_start_929
    invoke-virtual {v2, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget v12, v8, Lpenfix/core/DockReading;->hall3:I

    invoke-virtual {v2, v12}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v12, " coil="

    invoke-virtual {v2, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v12, "/sys/bus/i2c/devices/11-0041/tx_status"

    .line 416
    invoke-static {v12}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v12

    invoke-virtual {v2, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 417
    iget-object v12, v1, Lpenfix/ControllerDaemon;->previous:Ljava/lang/String;

    invoke-virtual {v2, v12}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v12

    if-nez v12, :cond_9a7

    .line 418
    iput-object v2, v1, Lpenfix/ControllerDaemon;->previous:Ljava/lang/String;

    new-instance v12, Ljava/lang/StringBuilder;

    invoke-direct {v12}, Ljava/lang/StringBuilder;-><init>()V
    :try_end_956
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_929 .. :try_end_956} :catch_9af
    .catchall {:try_start_929 .. :try_end_956} :catchall_10f

    move-object/from16 v14, v38

    :try_start_958
    invoke-virtual {v12, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v12

    invoke-virtual {v12}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v12

    invoke-direct {v1, v12}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 419
    iget-object v12, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    const-string v15, "status.txt"

    invoke-interface {v12, v15}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v12

    new-instance v15, Ljava/lang/StringBuilder;

    invoke-direct {v15}, Ljava/lang/StringBuilder;-><init>()V
    :try_end_974
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_958 .. :try_end_974} :catch_9a2
    .catchall {:try_start_958 .. :try_end_974} :catchall_10f

    move-wide/from16 v18, v9

    :try_start_976
    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v9

    invoke-virtual {v15, v9, v10}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v9

    const-string v10, " "

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v9, "\n"

    invoke-virtual {v2, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    sget-object v9, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v2, v9}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v2

    const/4 v9, 0x0

    new-array v10, v9, [Ljava/nio/file/OpenOption;

    invoke-static {v12, v2, v10}, Ljava/nio/file/Files;->write(Ljava/nio/file/Path;[B[Ljava/nio/file/OpenOption;)Ljava/nio/file/Path;
    :try_end_99e
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_976 .. :try_end_99e} :catch_99f
    .catchall {:try_start_976 .. :try_end_99e} :catchall_10f

    goto :goto_9ab

    .line 421
    :catch_99f
    move-exception v0

    goto/16 :goto_a50

    :catch_9a2
    move-exception v0

    move-wide/from16 v18, v9

    goto/16 :goto_a50

    .line 417
    :cond_9a7
    move-wide/from16 v18, v9

    move-object/from16 v14, v38

    .line 436
    :goto_9ab
    move-object v12, v3

    const/4 v8, 0x0

    goto/16 :goto_b3c

    .line 421
    :catch_9af
    move-exception v0

    move-wide/from16 v18, v9

    goto :goto_9b8

    :catch_9b3
    move-exception v0

    move-wide/from16 v18, v9

    move-object/from16 v11, v37

    :goto_9b8
    move-object/from16 v14, v38

    goto/16 :goto_a50

    :catch_9bc
    move-exception v0

    move-wide/from16 v18, v9

    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    goto/16 :goto_a50

    :catch_9c7
    move-exception v0

    move-wide/from16 v18, v9

    goto/16 :goto_a29

    :catch_9cc
    move-exception v0

    move-wide/from16 v18, v9

    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    move-object/from16 v7, v40

    goto :goto_9ef

    :catch_9d8
    move-exception v0

    move-wide/from16 v18, v9

    goto :goto_9e5

    :catch_9dc
    move-exception v0

    move-wide/from16 v18, v9

    move-object v3, v14

    goto :goto_9e5

    :catch_9e1
    move-exception v0

    move-wide/from16 v18, v9

    move-object v3, v12

    :goto_9e5
    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    move-object/from16 v7, v40

    move-object/from16 v4, v44

    :goto_9ef
    move-object/from16 v6, v45

    goto/16 :goto_a50

    :catch_9f3
    move-exception v0

    move-object v6, v4

    move-wide/from16 v18, v9

    move-object v3, v12

    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    move-object/from16 v7, v40

    move-object/from16 v4, v44

    goto/16 :goto_a50

    :catch_a04
    move-exception v0

    move-wide/from16 v18, v9

    move-object v3, v12

    goto :goto_a0d

    :catch_a09
    move-exception v0

    move-wide/from16 v18, v9

    move-object v3, v14

    :goto_a0d
    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    move-object/from16 v7, v40

    move-object/from16 v4, v44

    move-object/from16 v6, v45

    move/from16 v5, v46

    goto :goto_a50

    :catch_a1c
    move-exception v0

    move-object v4, v6

    move-object v3, v7

    goto :goto_a25

    :catch_a20
    move-exception v0

    move-object v4, v6

    move-object v3, v7

    move-object/from16 v41, v8

    :goto_a25
    move-wide/from16 v18, v9

    move-object v6, v11

    move v5, v12

    :goto_a29
    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    move-object/from16 v7, v40

    goto :goto_a50

    :catch_a32
    move-exception v0

    move-object v4, v6

    move-object v3, v7

    move-object/from16 v41, v8

    move-wide/from16 v18, v9

    move-object v6, v11

    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object/from16 v8, v39

    goto :goto_a4e

    :catch_a41
    move-exception v0

    move-object v4, v6

    move-object v3, v7

    move-object/from16 v41, v8

    move-wide/from16 v18, v9

    move-object v6, v11

    move-object/from16 v11, v37

    move-object/from16 v14, v38

    move-object v8, v2

    :goto_a4e
    move-object v7, v5

    move v5, v12

    :goto_a50
    move-object v2, v0

    .line 422
    :goto_a51
    :try_start_a51
    iget-boolean v9, v1, Lpenfix/ControllerDaemon;->bluetoothUnavailable:Z

    if-nez v9, :cond_a6f

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "BLUETOOTH_SERVICE_WAIT controller_restart=0 "

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v2}, Lpenfix/core/RecoverableService$Unavailable;->getMessage()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v9, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 423
    :cond_a6f
    const/4 v2, 0x1

    iput-boolean v2, v1, Lpenfix/ControllerDaemon;->bluetoothUnavailable:Z

    const/4 v9, 0x0

    iput-boolean v9, v1, Lpenfix/ControllerDaemon;->allowed:Z

    const-wide/16 v9, 0x0

    iput-wide v9, v1, Lpenfix/ControllerDaemon;->policyAt:J

    .line 424
    iget-object v9, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    move-object v12, v3

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v2

    invoke-virtual {v9, v2, v3, v13, v5}, Lpenfix/core/Controller;->serviceUnavailable(JLpenfix/core/Controller$Dock;Z)V

    .line 425
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->cancelNativeWakeIfStale()V

    .line 428
    const-wide/16 v2, -0x1

    iput-wide v2, v1, Lpenfix/ControllerDaemon;->actionToken:J

    iput-wide v2, v1, Lpenfix/ControllerDaemon;->connectAt:J

    const/4 v2, 0x0

    iput-boolean v2, v1, Lpenfix/ControllerDaemon;->reconnectOwed:Z

    .line 429
    iget-object v2, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz v2, :cond_aa0

    iget-object v2, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    sget-object v3, Lpenfix/core/Controller$Dock;->DOCKED:Lpenfix/core/Controller$Dock;

    if-ne v13, v3, :cond_a9b

    const/4 v3, 0x1

    goto :goto_a9c

    :cond_a9b
    const/4 v3, 0x0

    :goto_a9c
    const/4 v9, 0x0

    invoke-virtual {v2, v9, v5, v3}, Lpenfix/PenFeedback;->policy(ZZZ)V

    .line 430
    :cond_aa0
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v3, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v9, v3, Lpenfix/core/Controller;->generation:J

    invoke-virtual {v2, v9, v10}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v13}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v3, " link=UNKNOWN allowed=false phase="

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget-object v3, v1, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object v3, v3, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget v3, v8, Lpenfix/core/DockReading;->hall2:I

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v11}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    iget v3, v8, Lpenfix/core/DockReading;->hall3:I

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    .line 432
    iget-object v3, v1, Lpenfix/ControllerDaemon;->previous:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-nez v3, :cond_b3b

    .line 433
    iput-object v2, v1, Lpenfix/ControllerDaemon;->previous:Ljava/lang/String;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v3, v14}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {v1, v3}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 434
    iget-object v3, v1, Lpenfix/ControllerDaemon;->root:Ljava/nio/file/Path;

    const-string v8, "status.txt"

    invoke-interface {v3, v8}, Ljava/nio/file/Path;->resolve(Ljava/lang/String;)Ljava/nio/file/Path;

    move-result-object v3

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v9

    invoke-virtual {v8, v9, v10}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object v8

    const-string v9, " "

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v8, "\n"

    invoke-virtual {v2, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    sget-object v8, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v2, v8}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v2

    const/4 v8, 0x0

    new-array v9, v8, [Ljava/nio/file/OpenOption;

    invoke-static {v3, v2, v9}, Ljava/nio/file/Files;->write(Ljava/nio/file/Path;[B[Ljava/nio/file/OpenOption;)Ljava/nio/file/Path;

    goto :goto_b3c

    .line 432
    :cond_b3b
    const/4 v8, 0x0

    .line 437
    :goto_b3c
    iget-wide v2, v1, Lpenfix/ControllerDaemon;->scanAt:J

    cmp-long v2, v18, v2

    if-ltz v2, :cond_b5a

    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->scanInputs()V

    iget-wide v2, v1, Lpenfix/ControllerDaemon;->hidInputsUntil:J

    cmp-long v2, v18, v2

    if-gez v2, :cond_b4e

    const/16 v2, 0xfa

    goto :goto_b55

    :cond_b4e
    if-eqz v5, :cond_b53

    const/16 v2, 0x1388

    goto :goto_b55

    :cond_b53
    const/16 v2, 0x7530

    :goto_b55
    int-to-long v2, v2

    add-long v9, v18, v2

    iput-wide v9, v1, Lpenfix/ControllerDaemon;->scanAt:J

    .line 438
    :cond_b5a
    move-wide/from16 v2, v18

    invoke-direct {v1, v2, v3}, Lpenfix/ControllerDaemon;->checkHallHealth(J)V

    .line 439
    iget-object v2, v1, Lpenfix/ControllerDaemon;->wake:Ljava/util/concurrent/Semaphore;

    invoke-direct {v1, v5}, Lpenfix/ControllerDaemon;->waitMillis(Z)J

    move-result-wide v9

    sget-object v3, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {v2, v9, v10, v3}, Ljava/util/concurrent/Semaphore;->tryAcquire(JLjava/util/concurrent/TimeUnit;)Z

    .line 440
    iget-object v2, v1, Lpenfix/ControllerDaemon;->wake:Ljava/util/concurrent/Semaphore;

    invoke-virtual {v2}, Ljava/util/concurrent/Semaphore;->drainPermits()I
    :try_end_b6f
    .catchall {:try_start_a51 .. :try_end_b6f} :catchall_10f

    .line 441
    move-object v5, v7

    move-object v7, v12

    move-object v3, v14

    move-wide/from16 v12, v25

    move-object/from16 v8, v41

    move-object/from16 v47, v6

    move-object v6, v4

    move-object v4, v11

    move-object/from16 v11, v47

    goto/16 :goto_162

    .line 443
    :cond_b7e
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->checkpointIdentity()V

    .line 444
    iget-object v2, v1, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    if-eqz v2, :cond_b8a

    iget-object v2, v1, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    invoke-virtual {v2}, Lpenfix/DockEventWatcher;->close()V

    .line 445
    :cond_b8a
    iget-object v2, v1, Lpenfix/ControllerDaemon;->dockPublisher:Lpenfix/core/OrderedDockPublisher;

    if-eqz v2, :cond_b93

    iget-object v2, v1, Lpenfix/ControllerDaemon;->dockPublisher:Lpenfix/core/OrderedDockPublisher;

    invoke-virtual {v2}, Lpenfix/core/OrderedDockPublisher;->close()V

    .line 446
    :cond_b93
    iget-object v2, v1, Lpenfix/ControllerDaemon;->feedbackServer:Lpenfix/FeedbackServer;

    if-eqz v2, :cond_b9c

    iget-object v2, v1, Lpenfix/ControllerDaemon;->feedbackServer:Lpenfix/FeedbackServer;

    invoke-virtual {v2}, Lpenfix/FeedbackServer;->close()V

    .line 447
    :cond_b9c
    iget-object v2, v1, Lpenfix/ControllerDaemon;->gestures:Lpenfix/GestureDispatcher;

    if-eqz v2, :cond_ba5

    iget-object v2, v1, Lpenfix/ControllerDaemon;->gestures:Lpenfix/GestureDispatcher;

    invoke-virtual {v2}, Lpenfix/GestureDispatcher;->close()V

    .line 448
    :cond_ba5
    iget-object v2, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz v2, :cond_bae

    iget-object v2, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {v2}, Lpenfix/PenFeedback;->close()V

    .line 449
    :cond_bae
    iget-object v2, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    if-eqz v2, :cond_bb7

    iget-object v2, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    invoke-virtual {v2}, Lpenfix/HidHostMonitor;->close()V

    .line 450
    :cond_bb7
    iget-object v2, v1, Lpenfix/ControllerDaemon;->readers:Ljava/util/Map;

    invoke-interface {v2}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v2

    invoke-interface {v2}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v2

    :goto_bc1
    invoke-interface {v2}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_bd1

    invoke-interface {v2}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/Process;

    invoke-virtual {v3}, Ljava/lang/Process;->destroy()V

    goto :goto_bc1

    .line 451
    :cond_bd1
    :try_start_bd1
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->restore()V
    :try_end_bd4
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_bd1 .. :try_end_bd4} :catch_bd5

    goto :goto_bdb

    :catch_bd5
    move-exception v0

    move-object/from16 v2, v17

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 452
    :goto_bdb
    move-object/from16 v3, v16

    invoke-direct {v1, v3}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 453
    nop

    .line 454
    return-void

    .line 443
    :catchall_be2
    move-exception v0

    move-object/from16 v3, v16

    move-object/from16 v2, v17

    move-object v4, v0

    :goto_be8
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->checkpointIdentity()V

    .line 444
    iget-object v5, v1, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    if-eqz v5, :cond_bf4

    iget-object v5, v1, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    invoke-virtual {v5}, Lpenfix/DockEventWatcher;->close()V

    .line 445
    :cond_bf4
    iget-object v5, v1, Lpenfix/ControllerDaemon;->dockPublisher:Lpenfix/core/OrderedDockPublisher;

    if-eqz v5, :cond_bfd

    iget-object v5, v1, Lpenfix/ControllerDaemon;->dockPublisher:Lpenfix/core/OrderedDockPublisher;

    invoke-virtual {v5}, Lpenfix/core/OrderedDockPublisher;->close()V

    .line 446
    :cond_bfd
    iget-object v5, v1, Lpenfix/ControllerDaemon;->feedbackServer:Lpenfix/FeedbackServer;

    if-eqz v5, :cond_c06

    iget-object v5, v1, Lpenfix/ControllerDaemon;->feedbackServer:Lpenfix/FeedbackServer;

    invoke-virtual {v5}, Lpenfix/FeedbackServer;->close()V

    .line 447
    :cond_c06
    iget-object v5, v1, Lpenfix/ControllerDaemon;->gestures:Lpenfix/GestureDispatcher;

    if-eqz v5, :cond_c0f

    iget-object v5, v1, Lpenfix/ControllerDaemon;->gestures:Lpenfix/GestureDispatcher;

    invoke-virtual {v5}, Lpenfix/GestureDispatcher;->close()V

    .line 448
    :cond_c0f
    iget-object v5, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz v5, :cond_c18

    iget-object v5, v1, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {v5}, Lpenfix/PenFeedback;->close()V

    .line 449
    :cond_c18
    iget-object v5, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    if-eqz v5, :cond_c21

    iget-object v5, v1, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    invoke-virtual {v5}, Lpenfix/HidHostMonitor;->close()V

    .line 450
    :cond_c21
    iget-object v5, v1, Lpenfix/ControllerDaemon;->readers:Ljava/util/Map;

    invoke-interface {v5}, Ljava/util/Map;->values()Ljava/util/Collection;

    move-result-object v5

    invoke-interface {v5}, Ljava/util/Collection;->iterator()Ljava/util/Iterator;

    move-result-object v5

    :goto_c2b
    invoke-interface {v5}, Ljava/util/Iterator;->hasNext()Z

    move-result v6

    if-eqz v6, :cond_c3b

    invoke-interface {v5}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v6

    check-cast v6, Ljava/lang/Process;

    invoke-virtual {v6}, Ljava/lang/Process;->destroy()V

    goto :goto_c2b

    .line 451
    :cond_c3b
    :try_start_c3b
    invoke-direct/range {p0 .. p0}, Lpenfix/ControllerDaemon;->restore()V
    :try_end_c3e
    .catch Lpenfix/core/RecoverableService$Unavailable; {:try_start_c3b .. :try_end_c3e} :catch_c3f

    goto :goto_c43

    :catch_c3f
    move-exception v0

    invoke-direct {v1, v2}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 452
    :goto_c43
    invoke-direct {v1, v3}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 453
    throw v4
.end method

.method private scanInputs()V
    .registers 15
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;
        }
    .end annotation

    .line 123
    iget-object v0, p0, Lpenfix/ControllerDaemon;->readers:Ljava/util/Map;

    invoke-interface {v0}, Ljava/util/Map;->entrySet()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_a
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_38

    .line 124
    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/util/Map$Entry;

    .line 125
    invoke-interface {v1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Process;

    invoke-virtual {v2}, Ljava/lang/Process;->isAlive()Z

    move-result v2

    if-nez v2, :cond_37

    invoke-interface {v1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Ljava/lang/Process;

    invoke-virtual {v2}, Ljava/lang/Process;->destroy()V

    iget-object v2, p0, Lpenfix/ControllerDaemon;->childProcesses:Ljava/util/List;

    invoke-interface {v1}, Ljava/util/Map$Entry;->getValue()Ljava/lang/Object;

    move-result-object v1

    invoke-interface {v2, v1}, Ljava/util/List;->remove(Ljava/lang/Object;)Z

    invoke-interface {v0}, Ljava/util/Iterator;->remove()V

    .line 126
    :cond_37
    goto :goto_a

    .line 127
    :cond_38
    new-instance v0, Ljava/io/File;

    const-string v1, "/sys/class/input"

    invoke-direct {v0, v1}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    invoke-virtual {v0}, Ljava/io/File;->listFiles()[Ljava/io/File;

    move-result-object v0

    .line 128
    if-nez v0, :cond_46

    return-void

    .line 129
    :cond_46
    array-length v1, v0

    const/4 v2, 0x0

    :goto_48
    if-ge v2, v1, :cond_109

    aget-object v3, v0, v2

    .line 130
    invoke-virtual {v3}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v4

    const-string v5, "event"

    invoke-virtual {v4, v5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v4

    if-nez v4, :cond_5a

    goto/16 :goto_105

    .line 131
    :cond_5a
    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v4

    const-string v5, "/device/name"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    invoke-static {v4}, Lpenfix/ControllerDaemon;->read(Ljava/lang/String;)Ljava/lang/String;

    move-result-object v4

    .line 132
    const-string v5, "NVTCapacitivePen"

    invoke-virtual {v4, v5}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v5

    .line 133
    const-string v6, "Lenovo Tab Pen Pro 2 Consumer Control"

    invoke-virtual {v4, v6}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v4

    .line 134
    if-nez v5, :cond_83

    if-nez v4, :cond_83

    goto/16 :goto_105

    .line 135
    :cond_83
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "/dev/input/"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v3}, Ljava/io/File;->getName()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v6, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 136
    iget-object v6, p0, Lpenfix/ControllerDaemon;->readers:Ljava/util/Map;

    invoke-interface {v6, v3}, Ljava/util/Map;->containsKey(Ljava/lang/Object;)Z

    move-result v6

    if-eqz v6, :cond_a3

    goto :goto_105

    .line 137
    :cond_a3
    invoke-static {}, Landroid/os/Process;->myPid()I

    move-result v6

    .line 138
    new-instance v13, Ljava/lang/ProcessBuilder;

    .line 139
    if-eqz v5, :cond_ae

    const-string v7, "tip"

    goto :goto_b0

    :cond_ae
    const-string v7, "gesture"

    :goto_b0
    move-object v9, v7

    invoke-static {v6}, Ljava/lang/Integer;->toString(I)Ljava/lang/String;

    move-result-object v11

    invoke-static {v6}, Lpenfix/InputReader;->ownerStart(I)Ljava/lang/String;

    move-result-object v12

    const-string v6, "/system/bin/app_process"

    const-string v7, "/system/bin"

    const-string v8, "penfix.InputReader"

    move-object v10, v3

    filled-new-array/range {v6 .. v12}, [Ljava/lang/String;

    move-result-object v6

    invoke-direct {v13, v6}, Ljava/lang/ProcessBuilder;-><init>([Ljava/lang/String;)V

    invoke-virtual {v13}, Ljava/lang/ProcessBuilder;->start()Ljava/lang/Process;

    move-result-object v6

    .line 140
    invoke-virtual {v6}, Ljava/lang/Process;->getOutputStream()Ljava/io/OutputStream;

    move-result-object v7

    invoke-virtual {v7}, Ljava/io/OutputStream;->close()V

    iget-object v7, p0, Lpenfix/ControllerDaemon;->readers:Ljava/util/Map;

    invoke-interface {v7, v3, v6}, Ljava/util/Map;->put(Ljava/lang/Object;Ljava/lang/Object;)Ljava/lang/Object;

    iget-object v7, p0, Lpenfix/ControllerDaemon;->childProcesses:Ljava/util/List;

    invoke-interface {v7, v6}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 141
    new-instance v7, Ljava/lang/Thread;

    new-instance v8, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;

    invoke-direct {v8, p0, v6, v5, v4}, Lpenfix/ControllerDaemon$$ExternalSyntheticLambda0;-><init>(Lpenfix/ControllerDaemon;Ljava/lang/Process;ZZ)V

    const-string v4, "pen-tip-events"

    invoke-direct {v7, v8, v4}, Ljava/lang/Thread;-><init>(Ljava/lang/Runnable;Ljava/lang/String;)V

    .line 156
    const/4 v4, 0x1

    invoke-virtual {v7, v4}, Ljava/lang/Thread;->setDaemon(Z)V

    invoke-virtual {v7}, Ljava/lang/Thread;->start()V

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "INPUT_READER "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-direct {p0, v3}, Lpenfix/ControllerDaemon;->log(Ljava/lang/String;)V

    .line 129
    :goto_105
    add-int/lit8 v2, v2, 0x1

    goto/16 :goto_48

    .line 158
    :cond_109
    return-void
.end method

.method private signal()V
    .registers 2

    .line 85
    iget-object v0, p0, Lpenfix/ControllerDaemon;->wake:Ljava/util/concurrent/Semaphore;

    invoke-virtual {v0}, Ljava/util/concurrent/Semaphore;->availablePermits()I

    move-result v0

    if-nez v0, :cond_d

    iget-object v0, p0, Lpenfix/ControllerDaemon;->wake:Ljava/util/concurrent/Semaphore;

    invoke-virtual {v0}, Ljava/util/concurrent/Semaphore;->release()V

    :cond_d
    return-void
.end method

.method private waitMillis(Z)J
    .registers 10

    .line 89
    const-wide/16 v0, 0x3e8

    if-eqz p1, :cond_7

    const-wide/16 v2, 0xfa

    goto :goto_8

    :cond_7
    move-wide v2, v0

    .line 90
    :goto_8
    iget-boolean v4, p0, Lpenfix/ControllerDaemon;->bluetoothUnavailable:Z

    if-eqz v4, :cond_12

    if-eqz p1, :cond_f

    goto :goto_11

    :cond_f
    const-wide/16 v0, 0x1388

    :goto_11
    return-wide v0

    .line 93
    :cond_12
    iget-object p1, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object p1, p1, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v0, Lpenfix/core/Controller$Phase;->GRACE:Lpenfix/core/Controller$Phase;

    const-wide/16 v4, 0x0

    if-eq p1, v0, :cond_24

    iget-object p1, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-object p1, p1, Lpenfix/core/Controller;->phase:Lpenfix/core/Controller$Phase;

    sget-object v0, Lpenfix/core/Controller$Phase;->WAKING:Lpenfix/core/Controller$Phase;

    if-ne p1, v0, :cond_3f

    :cond_24
    iget-object p1, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v0, p1, Lpenfix/core/Controller;->deadline:J

    cmp-long p1, v0, v4

    if-ltz p1, :cond_3f

    iget-object p1, p0, Lpenfix/ControllerDaemon;->core:Lpenfix/core/Controller;

    iget-wide v0, p1, Lpenfix/core/Controller;->deadline:J

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v6

    sub-long/2addr v0, v6

    const-wide/16 v6, 0x1

    invoke-static {v6, v7, v0, v1}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v0

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v2

    .line 94
    :cond_3f
    iget-wide v0, p0, Lpenfix/ControllerDaemon;->actionToken:J

    cmp-long p1, v0, v4

    if-ltz p1, :cond_4b

    const-wide/16 v0, 0x32

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->min(JJ)J

    move-result-wide v2

    .line 95
    :cond_4b
    return-wide v2
.end method


# virtual methods
.method synthetic lambda$beginNativeWake$2$penfix-ControllerDaemon(Lpenfix/HidHostMonitor$State;)Z
    .registers 7

    .line 182
    const/4 v0, 0x0

    :try_start_1
    iget-object v1, p0, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    invoke-virtual {v1}, Lpenfix/HidHostMonitor;->read()Lpenfix/HidHostMonitor$State;

    move-result-object v1

    if-eqz p1, :cond_23

    iget v2, v1, Lpenfix/HidHostMonitor$State;->value:I

    const/4 v3, 0x2

    if-ne v2, v3, :cond_23

    iget v2, v1, Lpenfix/HidHostMonitor$State;->policy:I

    const/16 v3, 0x64

    if-ne v2, v3, :cond_23

    iget-object v2, v1, Lpenfix/HidHostMonitor$State;->endpoint:Landroid/os/IBinder;

    iget-object v3, p1, Lpenfix/HidHostMonitor$State;->endpoint:Landroid/os/IBinder;

    if-ne v2, v3, :cond_23

    iget-wide v1, v1, Lpenfix/HidHostMonitor$State;->epoch:J

    iget-wide v3, p1, Lpenfix/HidHostMonitor$State;->epoch:J
    :try_end_1e
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1e} :catch_24

    cmp-long p1, v1, v3

    if-nez p1, :cond_23

    const/4 v0, 0x1

    :cond_23
    return v0

    .line 184
    :catch_24
    move-exception p1

    return v0
.end method

.method synthetic lambda$beginNativeWake$3$penfix-ControllerDaemon(JLjava/lang/Boolean;)V
    .registers 12

    .line 186
    iget-object v0, p0, Lpenfix/ControllerDaemon;->wakeResults:Ljava/util/Queue;

    new-instance v7, Lpenfix/ControllerDaemon$WakeResult;

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v4

    invoke-virtual {p3}, Ljava/lang/Boolean;->booleanValue()Z

    move-result v6

    move-object v1, v7

    move-wide v2, p1

    invoke-direct/range {v1 .. v6}, Lpenfix/ControllerDaemon$WakeResult;-><init>(JJZ)V

    invoke-interface {v0, v7}, Ljava/util/Queue;->offer(Ljava/lang/Object;)Z

    invoke-direct {p0}, Lpenfix/ControllerDaemon;->signal()V

    return-void
.end method

.method synthetic lambda$new$0$penfix-ControllerDaemon()V
    .registers 3

    .line 66
    invoke-direct {p0}, Lpenfix/ControllerDaemon;->checkpointIdentity()V

    .line 67
    iget-object v0, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz v0, :cond_c

    iget-object v0, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {v0}, Lpenfix/PenFeedback;->close()V

    .line 68
    :cond_c
    iget-object v0, p0, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    if-eqz v0, :cond_15

    iget-object v0, p0, Lpenfix/ControllerDaemon;->dockEvents:Lpenfix/DockEventWatcher;

    invoke-virtual {v0}, Lpenfix/DockEventWatcher;->close()V

    .line 69
    :cond_15
    iget-object v0, p0, Lpenfix/ControllerDaemon;->dockPublisher:Lpenfix/core/OrderedDockPublisher;

    if-eqz v0, :cond_1e

    iget-object v0, p0, Lpenfix/ControllerDaemon;->dockPublisher:Lpenfix/core/OrderedDockPublisher;

    invoke-virtual {v0}, Lpenfix/core/OrderedDockPublisher;->close()V

    .line 70
    :cond_1e
    iget-object v0, p0, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    if-eqz v0, :cond_27

    iget-object v0, p0, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    invoke-virtual {v0}, Lpenfix/HidHostMonitor;->close()V

    .line 71
    :cond_27
    iget-object v0, p0, Lpenfix/ControllerDaemon;->childProcesses:Ljava/util/List;

    invoke-interface {v0}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :goto_2d
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v1

    if-eqz v1, :cond_3d

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v1

    check-cast v1, Ljava/lang/Process;

    invoke-virtual {v1}, Ljava/lang/Process;->destroy()V

    goto :goto_2d

    .line 72
    :cond_3d
    return-void
.end method

.method synthetic lambda$run$4$penfix-ControllerDaemon()V
    .registers 3

    .line 299
    iget-object v0, p0, Lpenfix/ControllerDaemon;->hidDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    invoke-direct {p0}, Lpenfix/ControllerDaemon;->signal()V

    return-void
.end method

.method synthetic lambda$run$5$penfix-ControllerDaemon()Z
    .registers 5

    .line 302
    const/4 v0, 0x0

    :try_start_1
    iget-object v1, p0, Lpenfix/ControllerDaemon;->hid:Lpenfix/HidHostMonitor;

    invoke-virtual {v1}, Lpenfix/HidHostMonitor;->read()Lpenfix/HidHostMonitor$State;

    move-result-object v1

    iget v2, v1, Lpenfix/HidHostMonitor$State;->value:I

    const/4 v3, 0x2

    if-ne v2, v3, :cond_13

    iget v1, v1, Lpenfix/HidHostMonitor$State;->policy:I
    :try_end_e
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_e} :catch_14

    const/16 v2, 0x64

    if-ne v1, v2, :cond_13

    const/4 v0, 0x1

    :cond_13
    return v0

    .line 303
    :catch_14
    move-exception v1

    return v0
.end method

.method synthetic lambda$run$6$penfix-ControllerDaemon()V
    .registers 3

    .line 306
    iget-object v0, p0, Lpenfix/ControllerDaemon;->feedbackSettingsDirty:Ljava/util/concurrent/atomic/AtomicBoolean;

    const/4 v1, 0x1

    invoke-virtual {v0, v1}, Ljava/util/concurrent/atomic/AtomicBoolean;->set(Z)V

    invoke-direct {p0}, Lpenfix/ControllerDaemon;->signal()V

    return-void
.end method

.method synthetic lambda$run$7$penfix-ControllerDaemon()V
    .registers 4

    .line 312
    iget-object v0, p0, Lpenfix/ControllerDaemon;->dockCueAt:Ljava/util/concurrent/atomic/AtomicLong;

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v1

    invoke-virtual {v0, v1, v2}, Ljava/util/concurrent/atomic/AtomicLong;->set(J)V

    const-string v0, "DOCK_EVENT_CUE resample_only=1"

    invoke-direct {p0, v0}, Lpenfix/ControllerDaemon;->notice(Ljava/lang/String;)V

    invoke-direct {p0}, Lpenfix/ControllerDaemon;->signal()V

    return-void
.end method

.method synthetic lambda$run$8$penfix-ControllerDaemon(Lpenfix/core/FactoryChargeEvent;)V
    .registers 3

    .line 313
    iget-object v0, p0, Lpenfix/ControllerDaemon;->chargeEvents:Lpenfix/core/FactoryChargeInbox;

    invoke-virtual {v0, p1}, Lpenfix/core/FactoryChargeInbox;->offer(Lpenfix/core/FactoryChargeEvent;)Z

    move-result p1

    if-eqz p1, :cond_b

    invoke-direct {p0}, Lpenfix/ControllerDaemon;->signal()V

    .line 314
    :cond_b
    return-void
.end method

.method synthetic lambda$run$9$penfix-ControllerDaemon(Lpenfix/core/FactoryTpEvent;)V
    .registers 3

    .line 315
    iget-object v0, p0, Lpenfix/ControllerDaemon;->tpEvents:Ljava/util/concurrent/atomic/AtomicReference;

    invoke-virtual {v0, p1}, Ljava/util/concurrent/atomic/AtomicReference;->set(Ljava/lang/Object;)V

    if-eqz p1, :cond_a

    invoke-direct {p0}, Lpenfix/ControllerDaemon;->signal()V

    .line 316
    :cond_a
    return-void
.end method

.method synthetic lambda$scanInputs$1$penfix-ControllerDaemon(Ljava/lang/Process;ZZ)V
    .registers 7

    .line 142
    :try_start_0
    new-instance v0, Ljava/io/BufferedReader;

    new-instance v1, Ljava/io/InputStreamReader;

    invoke-virtual {p1}, Ljava/lang/Process;->getInputStream()Ljava/io/InputStream;

    move-result-object p1

    sget-object v2, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v1, p1, v2}, Ljava/io/InputStreamReader;-><init>(Ljava/io/InputStream;Ljava/nio/charset/Charset;)V

    invoke-direct {v0, v1}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_10
    .catch Ljava/io/IOException; {:try_start_0 .. :try_end_10} :catch_8a
    .catchall {:try_start_0 .. :try_end_10} :catchall_7d

    .line 144
    :cond_10
    :goto_10
    :try_start_10
    invoke-virtual {v0}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object p1

    if-eqz p1, :cond_69

    .line 145
    iget-object v1, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz v1, :cond_21

    if-eqz p2, :cond_21

    iget-object v1, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {v1, p1}, Lpenfix/PenFeedback;->input(Ljava/lang/String;)V

    .line 146
    :cond_21
    iget-object v1, p0, Lpenfix/ControllerDaemon;->gestures:Lpenfix/GestureDispatcher;

    if-eqz v1, :cond_2c

    if-eqz p3, :cond_2c

    iget-object v1, p0, Lpenfix/ControllerDaemon;->gestures:Lpenfix/GestureDispatcher;

    invoke-virtual {v1, p1}, Lpenfix/GestureDispatcher;->input(Ljava/lang/String;)V

    .line 148
    :cond_2c
    const-string v1, "EV_KEY"

    invoke-virtual {p1, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-eqz v1, :cond_10

    invoke-virtual {p1}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    const-string v2, "DOWN"

    invoke-virtual {v1, v2}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_10

    const-string v1, "BTN_TOUCH"

    .line 149
    invoke-virtual {p1, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_58

    const-string v1, "BTN_TOOL_PEN"

    invoke-virtual {p1, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v1

    if-nez v1, :cond_58

    const-string v1, "BTN_TOOL_RUBBER"

    invoke-virtual {p1, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result p1

    if-eqz p1, :cond_10

    .line 150
    :cond_58
    iget-object p1, p0, Lpenfix/ControllerDaemon;->inputs:Ljava/util/concurrent/BlockingQueue;

    invoke-static {}, Lpenfix/ControllerDaemon;->now()J

    move-result-wide v1

    invoke-static {v1, v2}, Ljava/lang/Long;->valueOf(J)Ljava/lang/Long;

    move-result-object v1

    invoke-interface {p1, v1}, Ljava/util/concurrent/BlockingQueue;->offer(Ljava/lang/Object;)Z

    invoke-direct {p0}, Lpenfix/ControllerDaemon;->signal()V
    :try_end_68
    .catchall {:try_start_10 .. :try_end_68} :catchall_73

    goto :goto_10

    .line 153
    :cond_69
    :try_start_69
    invoke-virtual {v0}, Ljava/io/BufferedReader;->close()V
    :try_end_6c
    .catch Ljava/io/IOException; {:try_start_69 .. :try_end_6c} :catch_8a
    .catchall {:try_start_69 .. :try_end_6c} :catchall_7d

    .line 154
    iget-object p1, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz p1, :cond_96

    if-eqz p2, :cond_96

    goto :goto_91

    .line 142
    :catchall_73
    move-exception p1

    :try_start_74
    invoke-virtual {v0}, Ljava/io/BufferedReader;->close()V
    :try_end_77
    .catchall {:try_start_74 .. :try_end_77} :catchall_78

    goto :goto_7c

    :catchall_78
    move-exception p3

    :try_start_79
    invoke-virtual {p1, p3}, Ljava/lang/Throwable;->addSuppressed(Ljava/lang/Throwable;)V

    :goto_7c
    throw p1
    :try_end_7d
    .catch Ljava/io/IOException; {:try_start_79 .. :try_end_7d} :catch_8a
    .catchall {:try_start_79 .. :try_end_7d} :catchall_7d

    .line 154
    :catchall_7d
    move-exception p1

    iget-object p3, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz p3, :cond_89

    if-eqz p2, :cond_89

    iget-object p2, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {p2}, Lpenfix/PenFeedback;->readerEnded()V

    :cond_89
    throw p1

    .line 153
    :catch_8a
    move-exception p1

    .line 154
    iget-object p1, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    if-eqz p1, :cond_96

    if-eqz p2, :cond_96

    :goto_91
    iget-object p1, p0, Lpenfix/ControllerDaemon;->feedback:Lpenfix/PenFeedback;

    invoke-virtual {p1}, Lpenfix/PenFeedback;->readerEnded()V

    .line 155
    :cond_96
    return-void
.end method
