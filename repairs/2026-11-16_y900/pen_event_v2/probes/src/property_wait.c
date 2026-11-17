#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <inttypes.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/system_properties.h>
#include <time.h>

/* Android API >=26; arm64 executable. No writes, no restart, no wakelock.
 * __system_property_wait uses the serial/futex notification, not timed getprop.
 * The one deadline only bounds this diagnostic; it is not periodic polling. */
struct sample {
    uint32_t serial;
};

static int64_t ns(clockid_t id) {
    struct timespec value;
    if (clock_gettime(id, &value) != 0) {
        perror("clock_gettime");
        exit(2);
    }
    return (int64_t)value.tv_sec * INT64_C(1000000000) + value.tv_nsec;
}

static void snapshot(void *cookie, const char *name, const char *value, uint32_t serial) {
    struct sample *state = cookie;
    state->serial = serial;
    printf("PROPERTY_SAMPLE boot_ns=%" PRId64 " mono_ns=%" PRId64
           " name=%s value=%s serial=%" PRIu32 "\n",
           ns(CLOCK_BOOTTIME), ns(CLOCK_MONOTONIC), name, value, serial);
    fflush(stdout);
}

int main(int argc, char **argv) {
    if (argc != 3) {
        fprintf(stderr, "Usage: property-wait init.svc.c17fix_pen_hall SECONDS\n");
        return 2;
    }
    char *end = NULL;
    long seconds = strtol(argv[2], &end, 10);
    if (end == argv[2] || *end != '\0' || seconds < 1 || seconds > 3600) return 2;
    const prop_info *property = __system_property_find(argv[1]);
    if (!property) {
        printf("PROPERTY_ABSENT_OR_DENIED %s: cannot subscribe to a nonexistent/inaccessible entry; INCONCLUSIVE\n", argv[1]);
        return 0;
    }
    struct sample state = {0};
    __system_property_read_callback(property, snapshot, &state);
    int64_t deadline = ns(CLOCK_MONOTONIC) + seconds * INT64_C(1000000000);
    printf("PROPERTY_WAIT_ARMED property=%s serial=%" PRIu32 " active_seconds=%ld\n", argv[1], state.serial, seconds);
    fflush(stdout);
    unsigned wakes = 0;
    for (;;) {
        int64_t remaining = deadline - ns(CLOCK_MONOTONIC);
        if (remaining <= 0) break;
        struct timespec timeout = {
            .tv_sec = (time_t)(remaining / INT64_C(1000000000)),
            .tv_nsec = (long)(remaining % INT64_C(1000000000))
        };
        uint32_t new_serial = state.serial;
        bool notified = __system_property_wait(property, state.serial, &new_serial, &timeout);
        if (!notified) {
            printf("PROPERTY_WAIT_FALSE errno=%d remaining_ns=%" PRId64
                   " (no observed change; early return needs investigation)\n",
                   errno, deadline - ns(CLOCK_MONOTONIC));
            break;
        }
        ++wakes;
        printf("PROPERTY_NOTIFY old_serial=%" PRIu32 " notified_serial=%" PRIu32 "\n", state.serial, new_serial);
        /* Read callback returns a coherent value+serial, including a newer change
         * racing with wakeup. Waiting with that serial cannot miss the latest state.
         * Rapid intermediate states can coalesce; this is a state observer. */
        __system_property_read_callback(property, snapshot, &state);
    }
    printf("PROPERTY_WAIT_FINISHED notifications=%u (0 is NOT_OBSERVED, not proof of unavailable notification)\n", wakes);
    return 0;
}
