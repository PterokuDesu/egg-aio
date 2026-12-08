#!/usr/bin/env bash
set -euo pipefail
IMG="${1:?pemakaian: tests/smoke.sh image:tag}"
DIR="$(mktemp -d)"; chmod 777 "$DIR"
NAME="aio-smoke-$$"
PORT=18080
trap 'docker logs "$NAME" 2>&1 | tail -n 30 || true; docker rm -f "$NAME" >/dev/null 2>&1 || true; rm -rf "$DIR" 2>/dev/null || true' EXIT

fail() { echo "GAGAL: $*"; exit 1; }

RUN=(docker run --rm --user 1234:1234 --read-only --tmpfs /tmp:rw,exec,nosuid
     --cap-drop ALL --security-opt no-new-privileges -v "$DIR":/home/container
     -e SERVER_MEMORY=512 -e STARTUP=aio-start)

run_cmd() { "${RUN[@]}" -e LANGUAGE="$1" -e CMD_RUN="$2" "${@:3}" "$IMG"; }

echo "== 1. runtime bawaan =="
"${RUN[@]}" "$IMG" bash -c 'node -v && npm -v && pm2 -v && pnpm -v && yarn -v && bun -v && deno --version | head -n1 \
    && python --version && uv --version && go version && java -version 2>&1 | head -n1 && ruby -v && bundle -v \
    && php -v | head -n1 && composer --version && nginx -v && test -x /usr/bin/chromium'

echo "== 2. alat media =="
"${RUN[@]}" "$IMG" bash -c 'ffmpeg -version | head -n1 && (magick -version || convert -version) | head -n1 && vips --version \
    && cwebp -version && sox --version && tesseract --list-langs | grep -qx ind && (redis-server --version || valkey-server --version)'

echo "== 3. kode keluar =="
set +e
out="$(run_cmd python 'echo ok-$AIO_PYTHON_DEFAULT; exit 3' 2>&1)"; rc=$?
set -e
echo "$out"
[ "$rc" = "3" ] || fail "kode keluar tidak diteruskan (dapat $rc)"
echo "$out" | grep -q "ok-3.13" || fail "CMD_RUN tidak dijalankan"

echo "== 4. ganti versi lewat variabel =="
run_cmd node 'node -v' -e NODE_VERSION=22 | tee /dev/stderr | grep -q '^v22\.' || fail "NODE_VERSION=22"
run_cmd python 'python --version' -e PYTHON_VERSION=3.12 | tee /dev/stderr | grep -q 'Python 3\.12' || fail "PYTHON_VERSION=3.12"
run_cmd java 'java -version 2>&1 | head -n1' -e JAVA_VERSION=17 | tee /dev/stderr | grep -q '"17\.' || fail "JAVA_VERSION=17"
run_cmd php 'php -r "echo PHP_MAJOR_VERSION.\".\".PHP_MINOR_VERSION;"' -e PHP_VERSION=8.5 | tee /dev/stderr | grep -q '8\.5' || fail "PHP_VERSION=8.5"
run_cmd rust 'rustc --version' | tee /dev/stderr | grep -q '^rustc ' || fail "Rust"
run_cmd dotnet 'dotnet --version' | tee /dev/stderr | grep -q '^10\.' || fail ".NET"

echo "== 5. dependensi =="
rm -rf "$DIR"/* "$DIR"/.[!.]* 2>/dev/null || true
echo '{"name":"t","version":"1.0.0","dependencies":{"is-odd":"3.0.1"}}' > "$DIR/package.json"
run_cmd auto 'node -e "console.log(require(\"is-odd\")(3))"' | tee /dev/stderr | grep -qx true || fail "npm install"
rm -rf "$DIR"/* "$DIR"/.[!.]* 2>/dev/null || true
echo 'six==1.16.0' > "$DIR/requirements.txt"
run_cmd python 'python -c "import six; print(six.__version__)"' | tee /dev/stderr | grep -qx 1.16.0 || fail "requirements.txt"
rm -rf "$DIR"/* "$DIR"/.[!.]* 2>/dev/null || true
printf 'module t\n\ngo 1.21\n' > "$DIR/go.mod"
printf 'package main\nimport "fmt"\nfunc main(){ fmt.Println("go-ok") }\n' > "$DIR/main.go"
run_cmd go '' | tee /dev/stderr | grep -qx go-ok || fail "go run"

echo "== 6. Redis lokal =="
run_cmd python '(redis-cli ping || valkey-cli ping)' -e REDIS_MODE=local | tee /dev/stderr | grep -q PONG || fail "Redis"

echo "== 7. Chromium =="
out="$("${RUN[@]}" "$IMG" chromium --headless --no-sandbox --disable-gpu --disable-dev-shm-usage --user-data-dir=/tmp/cr --dump-dom about:blank 2>&1)" || true
echo "$out" | grep -qi "<html" || { echo "$out" | tail -n 30; fail "Chromium headless"; }

echo "== 8. website PHP =="
rm -rf "$DIR"/* "$DIR"/.[!.]* 2>/dev/null || true
docker run -d --name "$NAME" --user 1234:1234 --read-only --tmpfs /tmp:rw,exec,nosuid -v "$DIR":/home/container \
    -e STARTUP=aio-start -e LANGUAGE=php -e SERVER_PORT=8080 -e SERVER_MEMORY=512 -e TZ=Asia/Makassar \
    -p "$PORT":8080 "$IMG" >/dev/null
for _ in $(seq 1 40); do
    curl -fsS "http://127.0.0.1:$PORT/" -o "$DIR/../smoke-index.html" 2>/dev/null && break
    sleep 1
done
grep -q "Server web kamu sudah jalan" "$DIR/../smoke-index.html" || fail "halaman sambutan tidak muncul"
docker exec "$NAME" sh -c 'echo "<?php echo \"ok\".(2+2).\"|\".ini_get(\"memory_limit\").\"|\".ini_get(\"upload_max_filesize\").\"|\".(extension_loaded(\"gd\")?\"gd\":\"nogd\");" > /home/container/public_html/t.php'
out="$(curl -fsS "http://127.0.0.1:$PORT/t.php")"; echo "keluaran: $out"
[ "$out" = "ok4|256M|64M|gd" ] || fail "nilai PHP tidak sesuai"
docker exec "$NAME" sh -c 'cd /home/container/public_html && echo SECRET > .env && mkdir -p vendor && echo x > vendor/a.txt && echo x > dump.sql'
for p in .env vendor/a.txt dump.sql; do
    code="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/$p")"
    [ "$code" = "404" ] || fail "/$p mengembalikan $code"
done

echo "== 9. stop bersih (SIGINT) =="
docker kill --signal=SIGINT "$NAME" >/dev/null
for _ in $(seq 1 15); do
    [ "$(docker inspect -f '{{.State.Running}}' "$NAME")" = "false" ] && break
    sleep 1
done
[ "$(docker inspect -f '{{.State.Running}}' "$NAME")" = "false" ] || fail "container tidak berhenti setelah SIGINT"
docker rm -f "$NAME" >/dev/null
rm -rf "$DIR"/* "$DIR"/.[!.]* 2>/dev/null || true
docker run -d --name "$NAME" --user 1234:1234 --read-only --tmpfs /tmp:rw,exec,nosuid -v "$DIR":/home/container \
    -e STARTUP=aio-start -e LANGUAGE=node -e CMD_RUN='sleep 300' "$IMG" >/dev/null
sleep 3
docker kill --signal=SIGINT "$NAME" >/dev/null
for _ in $(seq 1 15); do
    [ "$(docker inspect -f '{{.State.Running}}' "$NAME")" = "false" ] && break
    sleep 1
done
[ "$(docker inspect -f '{{.State.Running}}' "$NAME")" = "false" ] || fail "mode perintah tidak berhenti setelah SIGINT"

echo "SEMUA UJI LULUS"
