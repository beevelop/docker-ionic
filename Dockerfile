# syntax=docker/dockerfile:1
ARG BASE_IMAGE=parent
FROM beevelop/cordova:latest@sha256:b3fda99a4c0026418e76b87d9fb1e34634c3f6f4098444c33fe3df0498ed16d7 AS parent
FROM ${BASE_IMAGE}

LABEL org.opencontainers.image.title="Beevelop Ionic" \
      org.opencontainers.image.description="Ionic CLI with the Android toolchain for Capacitor and Cordova" \
      org.opencontainers.image.source="https://github.com/beevelop/docker-ionic" \
      org.opencontainers.image.licenses="MIT"

ARG IONIC_VERSION=7.2.1
ARG ANDROID_TOOLS_VERSION=22.0
ARG ANDROID_TOOLS_BUILD=15859902
ARG ANDROID_TOOLS_SHA256=4e4c464f145a7512b57d088ac6c278c03c9eea610886b35a5e0804e74eedf583
ENV IONIC_VERSION=${IONIC_VERSION} \
    CORDOVA_JAVA_HOME=${JAVA_HOME} \
    CAPACITOR_ANDROID_PLATFORM_VERSION=android-37.0 \
    CAPACITOR_ANDROID_BUILD_TOOLS_VERSION=37.0.0
ENV JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64
ENV PATH="${JAVA_HOME}/bin:${PATH}"

RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        bzip2 git openjdk-21-jdk-headless openssh-client && \
    rm -rf /var/lib/apt/lists/*

# Released Cordova parents can predate API 37 and the SDK tools that install it.
RUN set -eu; \
    if [ ! -s "${ANDROID_HOME}/platforms/${CAPACITOR_ANDROID_PLATFORM_VERSION}/android.jar" ] || \
       [ ! -x "${ANDROID_HOME}/build-tools/${CAPACITOR_ANDROID_BUILD_TOOLS_VERSION}/aapt2" ] || \
       [ ! -s "${ANDROID_HOME}/licenses/android-sdk-license" ]; then \
        if [ "$(sdkmanager --version)" != "${ANDROID_TOOLS_VERSION}" ]; then \
            tools_dir="$(mktemp -d)"; \
            curl --fail --show-error --silent --location --retry 3 \
                "https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_TOOLS_BUILD}_latest.zip" \
                --output "${tools_dir}/tools.zip"; \
            echo "${ANDROID_TOOLS_SHA256}  ${tools_dir}/tools.zip" | sha256sum --check; \
            unzip -q "${tools_dir}/tools.zip" -d "${tools_dir}"; \
            rm -rf "${ANDROID_HOME}/cmdline-tools/latest"; \
            mv "${tools_dir}/cmdline-tools" "${ANDROID_HOME}/cmdline-tools/latest"; \
            rm -rf "${tools_dir}"; \
        fi; \
        yes | sdkmanager --licenses >/dev/null; \
        sdkmanager --install "build-tools;${CAPACITOR_ANDROID_BUILD_TOOLS_VERSION}" "platforms;${CAPACITOR_ANDROID_PLATFORM_VERSION}"; \
    fi

# Keep the CLI dependency override in its own npm project.
RUN --mount=type=cache,target=/root/.npm,sharing=locked \
    --mount=type=bind,source=compat/ionic-tar.cjs,target=/tmp/ionic-tar.cjs,readonly \
    mkdir -p /opt/ionic-cli && \
    cd /opt/ionic-cli && \
    printf '{"private":true}\n' > package.json && \
    npm pkg set "dependencies.@ionic/cli=${IONIC_VERSION}" "overrides.@ionic/cli.tar=8.1.2" && \
    npm install --omit=dev --no-audit --no-fund && \
    node /tmp/ionic-tar.cjs && \
    cd node_modules/@ionic/cli && \
    npm link --offline --no-audit --no-fund && \
    test "$(ionic --version)" = "${IONIC_VERSION}"
