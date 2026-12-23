# ZapFast in a browser: the native Linux app on a virtual display that
# Selkies streams over HTTPS, with sound, microphone, clipboard and file
# transfer. Build it from the repository root (compose.yaml does):
#
#   docker build -f docker/Dockerfile -t zapfast-web .
#
# The root Dockerfile is something else: the environment for Linux checks.

# Keep in step with rust-toolchain.toml.
FROM rust:1.98.0-slim-trixie AS rust

# The same Ubuntu release as the runtime stage, so both share one glibc.
FROM ubuntu:24.04 AS build
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        ca-certificates git build-essential pkg-config cmake perl \
        clang libclang-dev \
        libxkbcommon-dev libwayland-dev libgl1-mesa-dev \
        libasound2-dev libpipewire-0.3-dev \
    && rm -rf /var/lib/apt/lists/*
COPY --from=rust /usr/local/rustup /usr/local/rustup
COPY --from=rust /usr/local/cargo /usr/local/cargo
# RUSTUP_TOOLCHAIN skips rust-toolchain.toml's rustfmt and clippy.
ENV RUSTUP_HOME=/usr/local/rustup \
    CARGO_HOME=/usr/local/cargo \
    PATH=/usr/local/cargo/bin:$PATH \
    RUSTUP_TOOLCHAIN=1.98.0 \
    CARGO_NET_GIT_FETCH_WITH_CLI=true
WORKDIR /src
COPY . .
RUN --mount=type=cache,target=/usr/local/cargo/registry \
    --mount=type=cache,target=/usr/local/cargo/git \
    --mount=type=cache,target=/src/target \
    cargo build --locked --release --bin zapfast \
    && install -Dm755 target/release/zapfast /out/zapfast

FROM lsiobase/selkies:ubuntunoble
# gnome-keyring holds the message archive's key, zenity shows the file
# dialogs, and ALSA reaches the browser's sound through PulseAudio.
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        gnome-keyring zenity \
        libasound2t64 libasound2-plugins libpipewire-0.3-0t64 \
        libgl1 libegl1 libgl1-mesa-dri libxkbcommon-x11-0 libxcursor1 libxi6 \
    && rm -rf /var/lib/apt/lists/* \
    && setcap -r /usr/bin/gnome-keyring-daemon 2>/dev/null || true
COPY --from=build /out/zapfast /usr/bin/zapfast
COPY packaging/applications/zapfast.desktop /usr/share/applications/zapfast.desktop
COPY packaging/icons/zapfast.svg /usr/share/icons/hicolor/scalable/apps/zapfast.svg
COPY packaging/macos/icon-1024.png /usr/share/selkies/www/icon.png
COPY docker/session.sh /usr/local/bin/zapfast-session
RUN chmod 755 /usr/local/bin/zapfast-session \
    && echo /usr/local/bin/zapfast-session > /defaults/autostart

# One app, not a desktop: no terminal, sudo, app store, gamepads or nested
# Docker for whoever holds the password.
# Pasted pictures need the binary clipboard; uploads and downloads share a folder.
# CSS scaling keeps the window at the page's own size, readable on a phone;
# the fixed DPI stops the page from scaling a HiDPI screen a second time.
# Without DISABLE_IPV6 nginx does not start on a host that has no IPv6; Docker
# still forwards IPv6 visitors to the IPv4 listener.
ENV TITLE=ZapFast \
    SELKIES_UI_TITLE=ZapFast \
    SELKIES_ENABLE_BINARY_CLIPBOARD=true \
    SELKIES_USE_CSS_SCALING=true \
    SELKIES_SCALING_DPI=96 \
    FILE_MANAGER_PATH=/config/Downloads \
    DISABLE_IPV6=true \
    PIXELFLUX_WAYLAND=false \
    NO_DECOR=true \
    NO_GAMEPAD=true \
    START_DOCKER=false \
    DISABLE_SUDO=true \
    DISABLE_TERMINALS=true \
    SELKIES_COMMAND_ENABLED=false \
    SELKIES_UI_SIDEBAR_SHOW_APPS=false

# The Docker edition's version, the same as the image tag in compose.yaml.
LABEL org.opencontainers.image.title="ZapFast web" \
      org.opencontainers.image.version="0.8"

EXPOSE 3001
VOLUME /config
