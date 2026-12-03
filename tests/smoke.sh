#!/usr/bin/env bash
set -euo pipefail

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

test "$(ionic --version)" = "$IONIC_VERSION"
node --version
java -version
"${CORDOVA_JAVA_HOME}/bin/java" -version

cp /tests/fixture/* "$workdir/"
cd "$workdir"
npm ci --no-audit --no-fund
ionic build --no-interactive
npx --no-install cap add android
cd android
./gradlew --no-daemon assembleDebug

test -s app/build/outputs/apk/debug/app-debug.apk
