FROM debian:trixie-slim

SHELL ["/bin/bash", "-c"]

ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        bash ca-certificates curl git jq unzip zip xz-utils tini tzdata procps \
        build-essential pkg-config python3 nginx \
        libssl-dev libyaml-dev libffi-dev zlib1g-dev libreadline-dev libgmp-dev \
        ffmpeg imagemagick libvips-tools webp sox \
        tesseract-ocr tesseract-ocr-eng tesseract-ocr-ind \
        chromium fonts-liberation fonts-noto-color-emoji \
 && (apt-get install -y --no-install-recommends redis-server \
     || apt-get install -y --no-install-recommends valkey-server) \
 && rm -rf /var/lib/apt/lists/*

RUN curl -fsSLo /tmp/sury.deb https://packages.sury.org/debsuryorg-archive-keyring.deb \
 && dpkg -i /tmp/sury.deb && rm /tmp/sury.deb \
 && echo "deb [signed-by=/usr/share/keyrings/deb.sury.org-php.gpg] https://packages.sury.org/php/ trixie main" \
        > /etc/apt/sources.list.d/php.list \
 && apt-get update \
 && for v in 8.3 8.4 8.5; do \
        apt-get install -y --no-install-recommends \
            php$v-cli php$v-fpm php$v-bcmath php$v-curl php$v-gd php$v-gmp php$v-intl \
            php$v-mbstring php$v-mysql php$v-pgsql php$v-sqlite3 php$v-soap php$v-xml \
            php$v-xsl php$v-zip php$v-imagick php$v-redis php$v-apcu; \
    done \
 && apt-get install -y --no-install-recommends php8.3-opcache php8.4-opcache \
 && rm -rf /var/lib/apt/lists/* /etc/php/*/fpm/pool.d/*

COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /usr/local/bin/

RUN git clone --depth 1 https://github.com/rbenv/ruby-build.git /tmp/ruby-build \
 && PREFIX=/usr/local /tmp/ruby-build/install.sh \
 && rm -rf /tmp/ruby-build

ARG NODE_DEFAULT=24
ARG PYTHON_DEFAULT=3.13
ARG GO_DEFAULT=1.27
ARG JAVA_DEFAULT=21
ARG RUBY_DEFAULT=3.4
ARG PHP_DEFAULT=8.4

COPY docker/lib/runtimes.sh /opt/aio/lib/runtimes.sh

RUN set -eu; . /opt/aio/lib/runtimes.sh; \
    rt_install_node   "$NODE_DEFAULT"   /opt/rt/node/$NODE_DEFAULT; \
    rt_install_python "$PYTHON_DEFAULT" /opt/rt/python/$PYTHON_DEFAULT; \
    rt_install_go     "$GO_DEFAULT"     /opt/rt/go/$GO_DEFAULT; \
    rt_install_java   "$JAVA_DEFAULT"   /opt/rt/java/$JAVA_DEFAULT; \
    rt_install_ruby   "$RUBY_DEFAULT"   /opt/rt/ruby/$RUBY_DEFAULT

ENV PATH=/opt/rt/node/${NODE_DEFAULT}/bin:/opt/rt/python/${PYTHON_DEFAULT}/bin:/opt/rt/go/${GO_DEFAULT}/bin:/opt/rt/java/${JAVA_DEFAULT}/bin:/opt/rt/ruby/${RUBY_DEFAULT}/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

RUN set -eux; \
    case "$(uname -m)" in x86_64) b=x64; d=x86_64;; aarch64) b=aarch64; d=aarch64;; *) exit 1;; esac; \
    npm install -g --no-fund --no-audit pm2 yarn; \
    npm install -g --no-fund --no-audit pnpm || npm install -g --no-fund --no-audit pnpm@9; \
    npm cache clean --force; \
    gem install --no-document bundler; \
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
    rm -f /tmp/bun.* /tmp/deno.*

COPY docker/ /opt/aio/

RUN { for f in ips-v4 ips-v6; do curl -fsS "https://www.cloudflare.com/$f"; echo; done; } \
        | sed '/^[[:space:]]*$/d; s|.*|set_real_ip_from &;|' > /opt/aio/nginx/cloudflare.conf \
 && test -s /opt/aio/nginx/cloudflare.conf \
 && printf 'real_ip_header CF-Connecting-IP;\nreal_ip_recursive on;\n' >> /opt/aio/nginx/cloudflare.conf \
 && install -m 0755 /opt/aio/bin/aio-start /opt/aio/bin/aio-php-web /opt/aio/bin/git-askpass /usr/local/bin/ \
 && install -m 0755 /opt/aio/entrypoint.sh /entrypoint.sh \
 && mkdir -p /opt/rt/php/bin \
 && ln -sf /usr/bin/php$PHP_DEFAULT /opt/rt/php/bin/php \
 && ln -sf /usr/sbin/php-fpm$PHP_DEFAULT /opt/rt/php/bin/php-fpm \
 && useradd -m -d /home/container -s /bin/bash container

ENV AIO_NODE_DEFAULT=${NODE_DEFAULT} \
    AIO_PYTHON_DEFAULT=${PYTHON_DEFAULT} \
    AIO_GO_DEFAULT=${GO_DEFAULT} \
    AIO_JAVA_DEFAULT=${JAVA_DEFAULT} \
    AIO_RUBY_DEFAULT=${RUBY_DEFAULT} \
    AIO_PHP_DEFAULT=${PHP_DEFAULT} \
    USER=container \
    HOME=/home/container \
    XDG_CACHE_HOME=/home/container/.cache \
    NPM_CONFIG_PREFIX=/home/container/.npm-global \
    NPM_CONFIG_CACHE=/home/container/.cache/npm \
    UV_CACHE_DIR=/home/container/.cache/uv \
    UV_LINK_MODE=copy \
    GOPATH=/home/container/go \
    GOCACHE=/home/container/.cache/go-build \
    JAVA_HOME=/opt/rt/java/${JAVA_DEFAULT} \
    PUPPETEER_SKIP_DOWNLOAD=true \
    PUPPETEER_EXECUTABLE_PATH=/usr/bin/chromium \
    CHROME_BIN=/usr/bin/chromium \
    PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 \
    DOTNET_CLI_TELEMETRY_OPTOUT=1 \
    DOTNET_NOLOGO=1 \
    DOTNET_SYSTEM_GLOBALIZATION_INVARIANT=1 \
    DOTNET_CLI_HOME=/home/container/.dotnet

ENV PATH=/home/container/.npm-global/bin:/home/container/go/bin:/opt/rt/php/bin:${PATH}

LABEL org.opencontainers.image.source="https://github.com/PterokuDesu/egg-aio" \
      org.opencontainers.image.description="AIO (All-in-One): Node.js, Python, PHP, Go, Java, Ruby, Rust, .NET untuk Pterodactyl/Pelican"

USER container
WORKDIR /home/container

ENTRYPOINT ["/usr/bin/tini","-g","--"]
CMD ["/bin/bash","/entrypoint.sh"]
