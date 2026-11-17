#!/usr/bin/env python3
"""Bounded unfiltered root log capture; never requests pairing or changes a bond."""
import argparse
import datetime
import json
from pathlib import Path
import re
import shlex
import subprocess


def buffer_sizes(text):
    result = {}
    for name, amount, unit in re.findall(
            r"^(\w+): ring buffer is (\d+) (KiB|MiB|B)", text, re.MULTILINE):
        result.setdefault(name, int(amount) * {"B": 1, "KiB": 1024, "MiB": 1048576}[unit])
    if not result:
        raise ValueError("No original logcat buffer sizes found")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--adb", type=Path, required=True)
    parser.add_argument("--serial", default="HA2Q67G1")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--seconds", type=int, default=30)
    parser.add_argument("--restore-from", type=Path,
                        help="Original logcat -g output, if buffers were enlarged before this run")
    args = parser.parse_args()
    if not 1 <= args.seconds <= 180:
        parser.error("--seconds must be 1..180")
    args.out.mkdir(parents=True, exist_ok=False)
    adb = [str(args.adb.resolve()), "-s", args.serial]

    def shell(script, timeout=30):
        result = subprocess.run(adb + ["shell", "su -c 'sh -s'"], input=script,
                                text=True, capture_output=True, timeout=timeout)
        if result.returncode:
            raise RuntimeError(result.stdout + result.stderr)
        return result.stdout

    original = shell("logcat -b all -g\n")
    (args.out / "buffers-before.txt").write_text(original)
    sizes = buffer_sizes(args.restore_from.read_text() if args.restore_from else original)
    stamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    prefix = "/data/local/tmp/pen-pair-evidence-" + stamp
    quoted = shlex.quote(prefix)
    # Start before dumpsys; trap stops the exact child and restores each original buffer.
    restore = "\n".join("logcat -b " + shlex.quote(k) + " -G " + str(v) for k, v in sizes.items())
    script = f"""set -eu
prefix={quoted}
log_pid=''
cleanup() {{
  if [ -n "$log_pid" ]; then kill "$log_pid" 2>/dev/null || :; wait "$log_pid" 2>/dev/null || :; fi
  {restore}
}}
trap cleanup EXIT HUP INT TERM
logcat -b all -G 16M
cat /proc/sys/kernel/random/boot_id > "$prefix-boot-id.txt"
logcat -b all -v threadtime,uid > "$prefix-logcat.txt" 2> "$prefix-logcat-stderr.txt" &
log_pid=$!
dumpsys bluetooth_manager > "$prefix-bluetooth-before.txt"
sleep {args.seconds}
dumpsys bluetooth_manager > "$prefix-bluetooth-after.txt"
"""
    try:
        output = shell(script, timeout=args.seconds + 60)
        (args.out / "capture-output.txt").write_text(output)
    finally:
        # Independent restoration also covers a disconnected/killed remote shell.
        restoration = shell(restore + "\nlogcat -b all -g\n")
        (args.out / "buffers-restored.txt").write_text(restoration)
    for suffix in ("boot-id", "logcat", "logcat-stderr", "bluetooth-before", "bluetooth-after"):
        remote = prefix + "-" + suffix + ".txt"
        subprocess.run(adb + ["pull", remote, str(args.out / (suffix + ".txt"))], check=True)
    (args.out / "capture.json").write_text(json.dumps({
        "serial": args.serial, "device_prefix": prefix, "seconds": args.seconds,
        "format": "threadtime,uid", "buffers": "all", "filter": None,
        "pairing_requested": False, "restore_bytes": sizes,
    }, indent=2) + "\n")


if __name__ == "__main__":
    main()
