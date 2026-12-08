#!/usr/bin/env bash
set -euo pipefail
IMG="${1:?pemakaian: tests/smoke.sh image:tag runtime}"
RUNTIME="${2:?runtime: node|python|go}"
DIR="$(mktemp -d)"; chmod 777 "$DIR"
NAME="aio-smoke-$$"
trap 'docker rm -f "$NAME" >/dev/null 2>&1 || true; rm -rf "$DIR" 2>/dev/null || true' EXIT

fail() { echo "GAGAL: $*"; exit 1; }

RUN=(docker run --rm --user 1234:1234 --read-only --tmpfs /tmp:rw,exec,nosuid
     --cap-drop ALL --security-opt no-new-privileges -v "$DIR":/home/container
     -e SERVER_MEMORY=512 -e STARTUP=aio-start)

echo "== 1. runtime =="
case "$RUNTIME" in
    node)   "${RUN[@]}" "$IMG" bash -c 'node -v && npm -v && pm2 -v && pnpm -v && yarn -v && bun -v && deno --version | head -n1 && uv --version' ;;
    python) "${RUN[@]}" "$IMG" bash -c 'python --version && pip --version && uv --version' ;;
    go)     "${RUN[@]}" "$IMG" bash -c 'go version && uv --version' ;;
esac

echo "== 2. alat media =="
"${RUN[@]}" "$IMG" bash -c 'ffmpeg -version | head -n1 && (magick -version || convert -version) | head -n1 && vips --version && cwebp -version && sox --version && tesseract --list-langs | grep -qx ind && (redis-server --version || valkey-server --version)'

echo "== 3. kode keluar dan variabel =="
set +e
out="$("${RUN[@]}" -e CMD_RUN='echo ok-$AIO_RUNTIME; exit 3' "$IMG" 2>&1)"; rc=$?
set -e
echo "$out"
[ "$rc" = "3" ] || fail "kode keluar aplikasi tidak diteruskan (dapat $rc)"
echo "$out" | grep -q "ok-$RUNTIME" || fail "CMD_RUN tidak dijalankan"

echo "== 4. dependensi =="
case "$RUNTIME" in
    node)
        echo '{"name":"t","version":"1.0.0","dependencies":{"is-odd":"3.0.1"}}' > "$DIR/package.json"
        "${RUN[@]}" -e CMD_RUN='node -e "console.log(require(\"is-odd\")(3))"' "$IMG" | tee /dev/stderr | grep -qx true || fail "npm install tidak jalan" ;;
    python)
        echo 'six==1.16.0' > "$DIR/requirements.txt"
        "${RUN[@]}" -e CMD_RUN='python -c "import six; print(six.__version__)"' "$IMG" | tee /dev/stderr | grep -qx 1.16.0 || fail "requirements tidak terpasang" ;;
    go)
        printf 'module t\n\ngo 1.21\n' > "$DIR/go.mod"
        printf 'package main\nimport "fmt"\nfunc main(){ fmt.Println("go-ok") }\n' > "$DIR/main.go"
        "${RUN[@]}" "$IMG" | tee /dev/stderr | grep -qx go-ok || fail "go run tidak jalan" ;;
esac

echo "== 5. Redis lokal =="
"${RUN[@]}" -e REDIS_MODE=local -e CMD_RUN='(redis-cli ping || valkey-cli ping)' "$IMG" | tee /dev/stderr | grep -q PONG || fail "Redis tidak merespons"

if [ "$RUNTIME" = "node" ]; then
    echo "== 6. Chromium =="
    out="$("${RUN[@]}" "$IMG" chromium --headless --no-sandbox --disable-gpu --disable-dev-shm-usage --user-data-dir=/tmp/cr --dump-dom about:blank 2>&1)" || true
    echo "$out" | grep -qi "<html" || { echo "$out" | tail -n 30; fail "Chromium headless gagal"; }
fi

echo "== 7. stop bersih (SIGINT) =="
docker run -d --name "$NAME" --user 1234:1234 --read-only --tmpfs /tmp:rw,exec,nosuid -v "$DIR":/home/container \
    -e STARTUP=aio-start -e CMD_RUN='sleep 300' "$IMG" >/dev/null
sleep 3
docker kill --signal=SIGINT "$NAME" >/dev/null
for _ in $(seq 1 15); do
    [ "$(docker inspect -f '{{.State.Running}}' "$NAME")" = "false" ] && break
    sleep 1
done
[ "$(docker inspect -f '{{.State.Running}}' "$NAME")" = "false" ] || fail "container tidak berhenti setelah SIGINT"

echo "SEMUA UJI LULUS"
