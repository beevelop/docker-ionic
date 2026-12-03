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

## All Docker images

| Badge | Pulls | Build Status | Release Date | Release |
| --- | --- | --- | --- | --- |
| [![beevelop/base](https://img.shields.io/badge/beevelop%2Fbase-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-base) | [![beevelop/base Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/base.svg?style=flat-square)](https://hub.docker.com/r/beevelop/base) | [![beevelop/base build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-base/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-base/actions/workflows/docker.yml) | [![beevelop/base release date](https://img.shields.io/github/release-date/beevelop/docker-base?style=flat-square)](https://github.com/beevelop/docker-base/releases/latest) | [![beevelop/base latest release](https://img.shields.io/github/v/release/beevelop/docker-base?style=flat-square)](https://github.com/beevelop/docker-base/releases/latest) |
| [![beevelop/java](https://img.shields.io/badge/beevelop%2Fjava-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-java) | [![beevelop/java Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/java.svg?style=flat-square)](https://hub.docker.com/r/beevelop/java) | [![beevelop/java build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-java/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-java/actions/workflows/docker.yml) | [![beevelop/java release date](https://img.shields.io/github/release-date/beevelop/docker-java?style=flat-square)](https://github.com/beevelop/docker-java/releases/latest) | [![beevelop/java latest release](https://img.shields.io/github/v/release/beevelop/docker-java?style=flat-square)](https://github.com/beevelop/docker-java/releases/latest) |
| [![beevelop/android](https://img.shields.io/badge/beevelop%2Fandroid-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-android) | [![beevelop/android Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/android.svg?style=flat-square)](https://hub.docker.com/r/beevelop/android) | [![beevelop/android build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-android/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-android/actions/workflows/docker.yml) | [![beevelop/android release date](https://img.shields.io/github/release-date/beevelop/docker-android?style=flat-square)](https://github.com/beevelop/docker-android/releases/latest) | [![beevelop/android latest release](https://img.shields.io/github/v/release/beevelop/docker-android?style=flat-square)](https://github.com/beevelop/docker-android/releases/latest) |
| [![beevelop/android-nodejs](https://img.shields.io/badge/beevelop%2Fandroid--nodejs-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-android-nodejs) | [![beevelop/android-nodejs Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/android-nodejs.svg?style=flat-square)](https://hub.docker.com/r/beevelop/android-nodejs) | [![beevelop/android-nodejs build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-android-nodejs/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-android-nodejs/actions/workflows/docker.yml) | [![beevelop/android-nodejs release date](https://img.shields.io/github/release-date/beevelop/docker-android-nodejs?style=flat-square)](https://github.com/beevelop/docker-android-nodejs/releases/latest) | [![beevelop/android-nodejs latest release](https://img.shields.io/github/v/release/beevelop/docker-android-nodejs?style=flat-square)](https://github.com/beevelop/docker-android-nodejs/releases/latest) |
| [![beevelop/cordova](https://img.shields.io/badge/beevelop%2Fcordova-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-cordova) | [![beevelop/cordova Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/cordova.svg?style=flat-square)](https://hub.docker.com/r/beevelop/cordova) | [![beevelop/cordova build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-cordova/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-cordova/actions/workflows/docker.yml) | [![beevelop/cordova release date](https://img.shields.io/github/release-date/beevelop/docker-cordova?style=flat-square)](https://github.com/beevelop/docker-cordova/releases/latest) | [![beevelop/cordova latest release](https://img.shields.io/github/v/release/beevelop/docker-cordova?style=flat-square)](https://github.com/beevelop/docker-cordova/releases/latest) |
| [![beevelop/ionic](https://img.shields.io/badge/beevelop%2Fionic-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-ionic) | [![beevelop/ionic Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/ionic.svg?style=flat-square)](https://hub.docker.com/r/beevelop/ionic) | [![beevelop/ionic build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-ionic/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-ionic/actions/workflows/docker.yml) | [![beevelop/ionic release date](https://img.shields.io/github/release-date/beevelop/docker-ionic?style=flat-square)](https://github.com/beevelop/docker-ionic/releases/latest) | [![beevelop/ionic latest release](https://img.shields.io/github/v/release/beevelop/docker-ionic?style=flat-square)](https://github.com/beevelop/docker-ionic/releases/latest) |
| [![beevelop/nginx-basic-auth](https://img.shields.io/badge/beevelop%2Fnginx--basic--auth-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-nginx-basic-auth) | [![beevelop/nginx-basic-auth Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/nginx-basic-auth.svg?style=flat-square)](https://hub.docker.com/r/beevelop/nginx-basic-auth) | [![beevelop/nginx-basic-auth build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-nginx-basic-auth/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-nginx-basic-auth/actions/workflows/docker.yml) | [![beevelop/nginx-basic-auth release date](https://img.shields.io/github/release-date/beevelop/docker-nginx-basic-auth?style=flat-square)](https://github.com/beevelop/docker-nginx-basic-auth/releases/latest) | [![beevelop/nginx-basic-auth latest release](https://img.shields.io/github/v/release/beevelop/docker-nginx-basic-auth?style=flat-square)](https://github.com/beevelop/docker-nginx-basic-auth/releases/latest) |
| [![beevelop/claude](https://img.shields.io/badge/beevelop%2Fclaude-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-claude) | [![beevelop/claude Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/claude.svg?style=flat-square)](https://hub.docker.com/r/beevelop/claude) | [![beevelop/claude build status](https://img.shields.io/github/actions/workflow/status/beevelop/docker-claude/docker.yml?branch=latest&style=flat-square)](https://github.com/beevelop/docker-claude/actions/workflows/docker.yml) | — | — |
| [![beevelop/nodejs](https://img.shields.io/badge/beevelop%2Fnodejs-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-nodejs) | [![beevelop/nodejs Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/nodejs.svg?style=flat-square)](https://hub.docker.com/r/beevelop/nodejs) | — | [![beevelop/nodejs release date](https://img.shields.io/github/release-date/beevelop/docker-nodejs?style=flat-square)](https://github.com/beevelop/docker-nodejs/releases/latest) | [![beevelop/nodejs latest release](https://img.shields.io/github/v/release/beevelop/docker-nodejs?style=flat-square)](https://github.com/beevelop/docker-nodejs/releases/latest) |
| [![beevelop/nodejs-python](https://img.shields.io/badge/beevelop%2Fnodejs--python-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-nodejs-python) | [![beevelop/nodejs-python Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/nodejs-python.svg?style=flat-square)](https://hub.docker.com/r/beevelop/nodejs-python) | — | [![beevelop/nodejs-python release date](https://img.shields.io/github/release-date/beevelop/docker-nodejs-python?style=flat-square)](https://github.com/beevelop/docker-nodejs-python/releases/latest) | [![beevelop/nodejs-python latest release](https://img.shields.io/github/v/release/beevelop/docker-nodejs-python?style=flat-square)](https://github.com/beevelop/docker-nodejs-python/releases/latest) |
| [![beevelop/uniqush](https://img.shields.io/badge/beevelop%2Funiqush-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-uniqush) | [![beevelop/uniqush Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/uniqush.svg?style=flat-square)](https://hub.docker.com/r/beevelop/uniqush) | — | [![beevelop/uniqush release date](https://img.shields.io/github/release-date/beevelop/docker-uniqush?style=flat-square)](https://github.com/beevelop/docker-uniqush/releases/latest) | [![beevelop/uniqush latest release](https://img.shields.io/github/v/release/beevelop/docker-uniqush?style=flat-square)](https://github.com/beevelop/docker-uniqush/releases/latest) |
| [![beevelop/shields](https://img.shields.io/badge/beevelop%2Fshields-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-shields) | [![beevelop/shields Docker Hub pulls](https://img.shields.io/docker/pulls/beevelop/shields.svg?style=flat-square)](https://hub.docker.com/r/beevelop/shields) | — | — | — |
| [![beevelop/directus](https://img.shields.io/badge/beevelop%2Fdirectus-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-directus) | — | Archived | [![beevelop/directus release date](https://img.shields.io/github/release-date/beevelop/docker-directus?style=flat-square)](https://github.com/beevelop/docker-directus/releases/latest) | [![beevelop/directus latest release](https://img.shields.io/github/v/release/beevelop/docker-directus?style=flat-square)](https://github.com/beevelop/docker-directus/releases/latest) |
| [![beevelop/taiga-back](https://img.shields.io/badge/beevelop%2Ftaiga--back-grey?style=flat-square&logo=github)](https://github.com/beevelop/docker-taiga-back) | — | Archived | [![beevelop/taiga-back release date](https://img.shields.io/github/release-date/beevelop/docker-taiga-back?style=flat-square)](https://github.com/beevelop/docker-taiga-back/releases/latest) | [![beevelop/taiga-back latest release](https://img.shields.io/github/v/release/beevelop/docker-taiga-back?style=flat-square)](https://github.com/beevelop/docker-taiga-back/releases/latest) |

---

![Beevelop's Docker Image Hierarchy](https://gist.githubusercontent.com/beevelop/b0cddab7209a683c77560d06ff00bc8e/raw/15429ee1d02e2c4dc019b760ca8c7ceff5911b82/hierarchy.png)

### Use tags where possible, because

![One does not simply use latest](https://i.imgflip.com/1fgwxr.jpg)
