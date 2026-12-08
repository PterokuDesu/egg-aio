# Dipakai oleh Dockerfile (pasang default) dan aio-start (pasang versi lain saat start).
# Setiap rt_install_<bahasa> <versi> <tujuan> memasang ke folder <tujuan>.

case "$(uname -m)" in
    x86_64)  RT_NODE_ARCH=x64;   RT_GO_ARCH=amd64; RT_JAVA_ARCH=x64;     RT_UNAME=x86_64 ;;
    aarch64) RT_NODE_ARCH=arm64; RT_GO_ARCH=arm64; RT_JAVA_ARCH=aarch64; RT_UNAME=aarch64 ;;
    *) echo "Arsitektur tidak didukung: $(uname -m)" >&2; return 1 ;;
esac

rt_dl() { curl -fsSL --retry 3 --retry-delay 2 "$1" -o "$2"; }

rt_install_node() {
    local v="$1" dest="$2" base file tmp
    if [[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then base="https://nodejs.org/dist/v$v"
    else base="https://nodejs.org/dist/latest-v${v}.x"; fi
    tmp="$(mktemp -d)"
    rt_dl "$base/SHASUMS256.txt" "$tmp/sums" || return 1
    file="$(awk -v s="-linux-$RT_NODE_ARCH.tar.xz" 'index($2, s) && $2 ~ /^node-v/ {print $2}' "$tmp/sums")"
    [ -n "$file" ] || { echo "Node.js $v tidak ditemukan." >&2; rm -rf "$tmp"; return 1; }
    rt_dl "$base/$file" "$tmp/$file" || return 1
    (cd "$tmp" && grep " $file\$" sums | sha256sum -c - >/dev/null) || { echo "Checksum Node.js tidak cocok." >&2; rm -rf "$tmp"; return 1; }
    mkdir -p "$dest" && tar -xJf "$tmp/$file" -C "$dest" --strip-components=1 --no-same-owner
    rm -rf "$tmp"
}

rt_install_python() {
    local v="$1" dest="$2" py
    mkdir -p "$dest/bin"
    UV_PYTHON_INSTALL_DIR="$dest/store" uv python install "$v" >/dev/null || return 1
    py="$(UV_PYTHON_INSTALL_DIR="$dest/store" uv python find "$v")" || return 1
    ln -sf "$py" "$dest/bin/python3"
    ln -sf python3 "$dest/bin/python"
    printf '#!/bin/sh\nexec python3 -m pip "$@"\n' > "$dest/bin/pip"
    chmod 755 "$dest/bin/pip"
}

rt_install_go() {
    local v="$1" dest="$2" tmp rel file sum
    tmp="$(mktemp -d)"
    rt_dl 'https://go.dev/dl/?mode=json&include=all' "$tmp/go.json" || return 1
    rel="$(jq -c --arg v "go$v" '[.[] | select(.version == $v or (.version | startswith($v + ".")))][0]' "$tmp/go.json")"
    file="$(echo "$rel" | jq -r --arg a "$RT_GO_ARCH" '.files[]? | select(.os=="linux" and .arch==$a and .kind=="archive") | .filename')"
    sum="$(echo "$rel" | jq -r --arg a "$RT_GO_ARCH" '.files[]? | select(.os=="linux" and .arch==$a and .kind=="archive") | .sha256')"
    [ -n "$file" ] || { echo "Go $v tidak ditemukan." >&2; rm -rf "$tmp"; return 1; }
    rt_dl "https://go.dev/dl/$file" "$tmp/$file" || return 1
    echo "$sum  $tmp/$file" | sha256sum -c - >/dev/null || { echo "Checksum Go tidak cocok." >&2; rm -rf "$tmp"; return 1; }
    mkdir -p "$dest" && tar -xzf "$tmp/$file" -C "$dest" --strip-components=1 --no-same-owner
    rm -rf "$tmp"
}

rt_install_java() {
    local v="$1" dest="$2" tmp api url file
    tmp="$(mktemp -d)"
    api="https://api.adoptium.net/v3/binary/latest/$v/ga/linux/$RT_JAVA_ARCH/jdk/hotspot/normal/eclipse"
    url="$(curl -fsS -o /dev/null -w '%{redirect_url}' "$api")"
    [ -n "$url" ] || { echo "Java $v tidak ditemukan." >&2; rm -rf "$tmp"; return 1; }
    file="$(basename "$url")"
    rt_dl "$url" "$tmp/$file" || return 1
    rt_dl "$url.sha256.txt" "$tmp/sum" || return 1
    (cd "$tmp" && sha256sum -c sum >/dev/null) || { echo "Checksum Java tidak cocok." >&2; rm -rf "$tmp"; return 1; }
    mkdir -p "$dest" && tar -xzf "$tmp/$file" -C "$dest" --strip-components=1 --no-same-owner
    rm -rf "$tmp"
}

rt_install_ruby() {
    local v="$1" dest="$2" full
    if [[ "$v" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then full="$v"
    else full="$(ruby-build --definitions | grep -E "^${v//./\\.}\.[0-9]+\$" | sort -V | tail -n1)"; fi
    [ -n "$full" ] || { echo "Ruby $v tidak ditemukan." >&2; return 1; }
    RUBY_CONFIGURE_OPTS="--disable-install-doc" MAKE_OPTS="-j$(nproc)" ruby-build "$full" "$dest" >/dev/null
}

rt_install_rust() {
    local v="$1" dest="$2" tmp base
    tmp="$(mktemp -d)"
    base="https://static.rust-lang.org/rustup/dist/$RT_UNAME-unknown-linux-gnu"
    rt_dl "$base/rustup-init" "$tmp/rustup-init" || return 1
    rt_dl "$base/rustup-init.sha256" "$tmp/rustup-init.sha256" || return 1
    (cd "$tmp" && sha256sum -c rustup-init.sha256 >/dev/null) || { echo "Checksum rustup tidak cocok." >&2; rm -rf "$tmp"; return 1; }
    chmod +x "$tmp/rustup-init"
    mkdir -p "$dest"
    RUSTUP_HOME="$dest/rustup" CARGO_HOME="$dest/cargo" \
        "$tmp/rustup-init" -y --profile minimal --no-modify-path --default-toolchain "$v" >/dev/null 2>&1
    local rc=$?
    rm -rf "$tmp"
    return $rc
}

rt_install_dotnet() {
    local v="$1" dest="$2" tmp
    tmp="$(mktemp -d)"
    rt_dl https://dot.net/v1/dotnet-install.sh "$tmp/dotnet-install.sh" || return 1
    bash "$tmp/dotnet-install.sh" --channel "$v" --install-dir "$dest" --no-path >/dev/null
    local rc=$?
    rm -rf "$tmp"
    return $rc
}
