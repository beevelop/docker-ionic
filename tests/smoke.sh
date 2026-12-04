#!/usr/bin/env bash
set -euo pipefail

workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

test "$(ionic --version)" = "$IONIC_VERSION"
node --version
java -version
"${CORDOVA_JAVA_HOME}/bin/java" -version
timeout 30s node /tests/verify-cli-tar.cjs "$(npm root --global)" "$workdir"

cp /tests/fixture/* "$workdir/"
cd "$workdir"
npm ci --no-audit --no-fund
ionic build --no-interactive
npx --no-install cap add android
cd android
build_log="$workdir/gradle-build.log"
if ./gradlew --no-daemon assembleDebug > "$build_log" 2>&1; then
    cat "$build_log"
else
    cat "$build_log"
    # Gradle can report the request URL and its status on adjacent lines.
    if ! awk '
        /Could not (GET|HEAD).*https:\/\/repo\.maven\.apache\.org\/maven2\// {
            maven_request = NR
            if (/Received status code 429/) found = 1
        }
        maven_request && NR == maven_request + 1 &&
            /^[[:space:]]*> Received status code 429/ { found = 1 }
        END { exit !found }
    ' "$build_log"; then
        exit 1
    fi

    printf '%s\n' 'Maven Central rate limited the build. Retrying once through its Google Cloud mirror.'
    sleep 10
    ./gradlew --no-daemon --init-script /tests/maven-central-mirror.gradle assembleDebug
fi

test -s app/build/outputs/apk/debug/app-debug.apk
