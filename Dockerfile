FROM debian:trixie-slim

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        bash ca-certificates curl git jq unzip zip xz-utils tini tzdata procps \
        build-essential pkg-config \
        ffmpeg imagemagick libvips-tools webp sox \
        tesseract-ocr tesseract-ocr-eng tesseract-ocr-ind \
        fonts-liberation fonts-noto-color-emoji \
 && (apt-get install -y --no-install-recommends redis-server \
     || apt-get install -y --no-install-recommends valkey-server) \
 && rm -rf /var/lib/apt/lists/*

COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

ARG RUNTIME=node
ARG VERSION=24

RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    case "$RUNTIME" in \
      node) \
        apt-get update; \
        apt-get install -y --no-install-recommends chromium python3; \
        rm -rf /var/lib/apt/lists/*; \
        case "$arch" in amd64) n=x64; b=x64; d=x86_64;; arm64) n=arm64; b=aarch64; d=aarch64;; *) exit 1;; esac; \
        base="https://nodejs.org/dist/latest-v${VERSION}.x"; \
        curl -fsSL "$base/SHASUMS256.txt" -o /tmp/SHASUMS256.txt; \
        file="$(awk -v s="-linux-$n.tar.xz" 'index($2, s) && $2 ~ /^node-v/ {print $2}' /tmp/SHASUMS256.txt)"; \
        curl -fsSL "$base/$file" -o "/tmp/$file"; \
        (cd /tmp && grep " $file\$" SHASUMS256.txt | sha256sum -c -); \
        tar -xJf "/tmp/$file" -C /usr/local --strip-components=1 --no-same-owner; \
        rm -f "/tmp/$file" /tmp/SHASUMS256.txt; \
        npm install -g --no-fund --no-audit pm2; \
        npm install -g --no-fund --no-audit pnpm || npm install -g --no-fund --no-audit pnpm@9; \
        npm install -g --no-fund --no-audit yarn; \
        npm cache clean --force; \
        bun_url="https://github.com/oven-sh/bun/releases/latest/download"; \
        curl -fsSL "$bun_url/bun-linux-$b.zip" -o /tmp/bun.zip; \
        curl -fsSL "$bun_url/SHASUMS256.txt" -o /tmp/bun.sums; \
        (cd /tmp && echo "$(grep " bun-linux-$b.zip\$" bun.sums | awk '{print $1}')  bun.zip" | sha256sum -c -); \
        unzip -q -j /tmp/bun.zip "*/bun" -d /usr/local/bin; \
        ln -s bun /usr/local/bin/bunx; \
        deno_url="https://github.com/denoland/deno/releases/latest/download"; \
        curl -fsSL "$deno_url/deno-$d-unknown-linux-gnu.zip" -o /tmp/deno.zip; \
        curl -fsSL "$deno_url/deno-$d-unknown-linux-gnu.zip.sha256sum" -o /tmp/deno.sum; \
        (cd /tmp && echo "$(awk '{print $1}' deno.sum)  deno.zip" | sha256sum -c -); \
        unzip -q /tmp/deno.zip -d /usr/local/bin; \
        rm -f /tmp/bun.* /tmp/deno.* \
        ;; \
      python) \
        export UV_PYTHON_INSTALL_DIR=/opt/python; \
        uv python install "$VERSION"; \
        py="$(uv python find "$VERSION")"; \
        ln -s "$py" /usr/local/bin/python3; \
        ln -s python3 /usr/local/bin/python; \
        printf '#!/bin/sh\nexec python3 -m pip "$@"\n' > /usr/local/bin/pip; \
        chmod 755 /usr/local/bin/pip \
        ;; \
      go) \
        case "$arch" in amd64) g=amd64;; arm64) g=arm64;; *) exit 1;; esac; \
        curl -fsSL 'https://go.dev/dl/?mode=json&include=all' -o /tmp/go.json; \
        rel="$(jq -c --arg v "go${VERSION}" '[.[] | select(.version == $v or (.version | startswith($v + ".")))][0]' /tmp/go.json)"; \
        file="$(echo "$rel" | jq -r --arg a "$g" '.files[] | select(.os=="linux" and .arch==$a and .kind=="archive") | .filename')"; \
        sum="$(echo "$rel" | jq -r --arg a "$g" '.files[] | select(.os=="linux" and .arch==$a and .kind=="archive") | .sha256')"; \
        curl -fsSL "https://go.dev/dl/$file" -o "/tmp/$file"; \
        echo "$sum  /tmp/$file" | sha256sum -c -; \
        tar -xzf "/tmp/$file" -C /usr/local --no-same-owner; \
        rm -f "/tmp/$file" /tmp/go.json \
        ;; \
      *) echo "RUNTIME tidak dikenal: $RUNTIME"; exit 1 ;; \
    esac

RUN useradd -m -d /home/container -s /bin/bash container

COPY docker/entrypoint.sh /entrypoint.sh
COPY docker/bin/aio-start docker/bin/git-askpass /usr/local/bin/
RUN chmod 755 /entrypoint.sh /usr/local/bin/aio-start /usr/local/bin/git-askpass

ENV AIO_RUNTIME=${RUNTIME} \
    AIO_VERSION=${VERSION} \
    USER=container \
    HOME=/home/container \
    XDG_CACHE_HOME=/home/container/.cache \
    NPM_CONFIG_PREFIX=/home/container/.npm-global \
    NPM_CONFIG_CACHE=/home/container/.cache/npm \
    UV_CACHE_DIR=/home/container/.cache/uv \
    UV_LINK_MODE=copy \
    UV_PYTHON_INSTALL_DIR=/opt/python \
    GOPATH=/home/container/go \
    GOCACHE=/home/container/.cache/go-build \
    PATH=/home/container/.npm-global/bin:/home/container/go/bin:/usr/local/go/bin:/usr/local/bin:/usr/bin:/bin

LABEL org.opencontainers.image.source="https://github.com/PterokuDesu/egg-aio" \
      org.opencontainers.image.description="AIO runtime untuk Pterodactyl/Pelican: Node.js, Python, Go dengan FFmpeg, ImageMagick, libvips, Tesseract, Redis"

USER container
WORKDIR /home/container

ENTRYPOINT ["/usr/bin/tini","-g","--"]
CMD ["/bin/bash","/entrypoint.sh"]
