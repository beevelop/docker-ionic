[![Docker Image workflow](https://img.shields.io/github/actions/workflow/status/beevelop/docker-ionic/docker.yml?branch=latest)](https://github.com/beevelop/docker-ionic/actions/workflows/docker.yml)
[![Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/ionic)](https://hub.docker.com/r/beevelop/ionic)
[![GitHub release](https://img.shields.io/github/v/release/beevelop/docker-ionic)](https://github.com/beevelop/docker-ionic/releases)

# Docker Ionic Framework

Build Ionic apps for Android in a `linux/amd64` container with Ionic CLI 7.2.1, Node.js 24, and the toolchain for Capacitor 9. Capacitor builds use JDK 21, Android SDK Platform 37.0, and Build-Tools 37.0.0. Existing Cordova builds use the parent image's JDK 17 through `CORDOVA_JAVA_HOME`. [Capacitor 9 migration guide](https://capacitorjs.com/docs/updating/9-0) · [Beevelop Cordova image](https://github.com/beevelop/docker-cordova)

Your app supplies its own Ionic Framework and Capacitor packages. CI builds an Ionic React 9 app with Capacitor 9.0.0 and verifies that the Android debug APK exists.

## Use the image

```sh
docker pull --platform linux/amd64 beevelop/ionic:latest
docker run --rm -it --platform linux/amd64 beevelop/ionic:latest bash
```

From a Capacitor project with an `android/` directory, install the locked dependencies, build the web assets, sync Android, and compile a debug APK.

```sh
docker run --rm --platform linux/amd64 \
  --user "$(id -u):$(id -g)" \
  --env HOME=/tmp --env GRADLE_USER_HOME=/tmp/.gradle \
  --env npm_config_cache=/tmp/.npm \
  --mount "type=bind,source=$PWD,target=/app" --workdir /app \
  beevelop/ionic:latest bash -c \
  'npm ci && ionic build --no-interactive && npx --no-install cap sync android && (cd android && ./gradlew --no-daemon assembleDebug)'
```

The APK is written to `android/app/build/outputs/apk/debug/`. For repeatable CI builds, use a specific `vYYYY.MM.MICRO` release tag or its digest from [Docker Hub tags](https://hub.docker.com/r/beevelop/ionic/tags).

## Build and verify locally

From this repository, build the image and run the same Ionic and Capacitor build as CI.

```sh
docker buildx build --platform linux/amd64 --load -t ionic:local .
docker run --rm --env CI=true \
  --mount "type=bind,source=$PWD/tests,target=/tests,readonly" \
  ionic:local bash /tests/smoke.sh
```

The Dockerfile pins the upstream Cordova image digest. To test a newer local parent, add `--build-arg BASE_IMAGE=cordova:local` using the default Docker builder. Dependabot proposes updated upstream digests after they appear on Docker Hub.

## Publishing

Pull requests build the image and compile the smoke APK with read-only GitHub permissions. Successful pushes to `latest` publish `beevelop/ionic:latest`. Version tags matching `v*.*.*` publish that tag and `latest`. The daily scheduled run publishes `nightly`. Published images include an SBOM and provenance attestation.

---

# All Docker images

| Badge | Pulls | Build Status | Release Date | Release |
| --- | --- | --- | --- | --- |
| [![base](https://img.shields.io/badge/beevelop%2Fbase-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-base) | ![Docker Pulls](https://img.shields.io/docker/pulls/beevelop/base.svg?style=flat-square) | ![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-base/docker.yml?style=flat-square) | ![GitHub Release Date](https://img.shields.io/github/release-date/beevelop/docker-base?style=flat-square) | ![GitHub release](https://img.shields.io/github/release/beevelop/docker-base.svg?style=flat-square) |
| [![java](https://img.shields.io/badge/beevelop%2Fjava-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-java) | ![Docker Pulls](https://img.shields.io/docker/pulls/beevelop/java.svg?style=flat-square) | ![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-java/docker.yml?style=flat-square) | ![GitHub Release Date](https://img.shields.io/github/release-date/beevelop/docker-java?style=flat-square) | ![GitHub release](https://img.shields.io/github/release/beevelop/docker-java.svg?style=flat-square) |
| [![android](https://img.shields.io/badge/beevelop%2Fandroid-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-android) | ![Docker Pulls](https://img.shields.io/docker/pulls/beevelop/android.svg?style=flat-square) | ![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-android/docker.yml?style=flat-square) | ![GitHub Release Date](https://img.shields.io/github/release-date/beevelop/docker-android?style=flat-square) | ![GitHub release](https://img.shields.io/github/release/beevelop/docker-android.svg?style=flat-square) |
| [![android-nodejs](https://img.shields.io/badge/beevelop%2Fandroid_nodejs-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-android-nodejs) | ![Docker Pulls](https://img.shields.io/docker/pulls/beevelop/android-nodejs.svg?style=flat-square) | ![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-android-nodejs/docker.yml?style=flat-square) | ![GitHub Release Date](https://img.shields.io/github/release-date/beevelop/docker-android-nodejs?style=flat-square) | ![GitHub release](https://img.shields.io/github/release/beevelop/docker-android-nodejs.svg?style=flat-square) |
| [![cordova](https://img.shields.io/badge/beevelop%2Fcordova-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-cordova) | ![Docker Pulls](https://img.shields.io/docker/pulls/beevelop/cordova.svg?style=flat-square) | ![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-cordova/docker.yml?style=flat-square) | ![GitHub Release Date](https://img.shields.io/github/release-date/beevelop/docker-cordova?style=flat-square) | ![GitHub release](https://img.shields.io/github/release/beevelop/docker-cordova.svg?style=flat-square) |
| [![ionic](https://img.shields.io/badge/beevelop%2Fionic-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-ionic) | ![Docker Pulls](https://img.shields.io/docker/pulls/beevelop/ionic.svg?style=flat-square) | ![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-ionic/docker.yml?style=flat-square) | ![GitHub Release Date](https://img.shields.io/github/release-date/beevelop/docker-ionic?style=flat-square) | ![GitHub release](https://img.shields.io/github/release/beevelop/docker-ionic.svg?style=flat-square) |
| [![nginx-basic-auth](https://img.shields.io/badge/beevelop%2Fnginx_basic_auth-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-nginx-basic-auth) | ![Docker Pulls](https://img.shields.io/docker/pulls/beevelop/nginx-basic-auth.svg?style=flat-square) | ![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-nginx-basic-auth/docker.yml?style=flat-square) | ![GitHub Release Date](https://img.shields.io/github/release-date/beevelop/docker-nginx-basic-auth?style=flat-square) | ![GitHub release](https://img.shields.io/github/release/beevelop/docker-nginx-basic-auth.svg?style=flat-square) |

---

![Beevelop's Docker Image Hierarchy](https://gist.githubusercontent.com/beevelop/b0cddab7209a683c77560d06ff00bc8e/raw/15429ee1d02e2c4dc019b760ca8c7ceff5911b82/hierarchy.png)

### Use tags where possible, because

![One does not simply use latest](https://i.imgflip.com/1fgwxr.jpg)
