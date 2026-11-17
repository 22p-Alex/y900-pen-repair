#!/bin/bash
set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
cd "$HERE"
PROD=$(cd "$HERE/../src/penfix/pairing" && pwd)
BUILD="$HERE/.build"
RUNTIME="$HERE/runtime"

if [ -e /system/bin/am ]; then
    echo "SAFETY: /system/bin/am exists on this host; refusing to run the absent-path dispatch test." >&2
    exit 2
fi

rm -rf "$BUILD" "$RUNTIME"
mkdir -p "$BUILD/classes" "$RUNTIME"

{
    find "$HERE/stubs" -name '*.java' -type f -print
    find "$HERE/tests" -name '*.java' -type f -print
    find "$PROD" -name '*.java' -type f -print
} | sort > "$BUILD/sources.list"

echo "PRODUCTION_SOURCE=$PROD/PairingCoordinator.java"
echo "PRODUCTION_SHA256=$(shasum -a 256 "$PROD/PairingCoordinator.java" | awk '{print $1}')"
echo "COMPILE_COMMAND=javac -encoding UTF-8 -source 11 -target 11 -Xlint:all -d $BUILD/classes @$BUILD/sources.list"

if ! javac -encoding UTF-8 -source 11 -target 11 -Xlint:all \
        -d "$BUILD/classes" @"$BUILD/sources.list" > "$RUNTIME/compile-output.txt" 2>&1; then
    cat "$RUNTIME/compile-output.txt" >&2
    exit 2
fi

TEST_COMMAND="java -cp $BUILD/classes penfix.pairing.PairingCoordinatorTest"
echo "TEST_COMMAND=$TEST_COMMAND"
set +e
$TEST_COMMAND 2>&1 | tee "$RUNTIME/run-output.txt"
STATUS=${PIPESTATUS[0]}
set -e
exit "$STATUS"
