#!/bin/sh
set -eu
TASK_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
mkdir -p "$TASK_ROOT/build/tests"
javac -encoding UTF-8 --release 11 -d "$TASK_ROOT/build/tests" \
  "$TASK_ROOT/src/penfix/pairing/PairingPolicy.java" "$TASK_ROOT/tests/PairingPolicyTest.java"
java -cp "$TASK_ROOT/build/tests" penfix.pairing.PairingPolicyTest
bash "$TASK_ROOT/test-runtime/run.sh"
