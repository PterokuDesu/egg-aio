#!/bin/sh
set -u
cd /mnt/server || exit 1

if [ "${WORDPRESS:-0}" = "1" ] || [ "${WORDPRESS:-0}" = "true" ]; then
    mkdir -p public_html
    if [ -n "$(ls -A public_html 2>/dev/null)" ]; then
        echo "[PERINGATAN] public_html tidak kosong, pemasangan WordPress dilewati."
    else
        echo "Mengunduh WordPress..."
        curl -fsSL -o /tmp/wordpress.tar.gz https://wordpress.org/latest.tar.gz \
            || { echo "[ERROR] Gagal mengunduh WordPress."; exit 1; }

        expected="$(curl -fsSL https://wordpress.org/latest.tar.gz.sha1 2>/dev/null || true)"
        expected="${expected%% *}"
        if [ -n "$expected" ]; then
            actual="$(sha1sum /tmp/wordpress.tar.gz | cut -d' ' -f1)"
            if [ "$expected" != "$actual" ]; then
                echo "[ERROR] Checksum WordPress tidak cocok, instalasi dibatalkan."
                exit 1
            fi
        else
            echo "[PERINGATAN] Checksum WordPress tidak bisa diambil, lanjut tanpa verifikasi."
        fi

        tar -xzf /tmp/wordpress.tar.gz -C public_html --strip-components=1 \
            || { echo "[ERROR] Gagal mengekstrak WordPress."; exit 1; }
        rm -f /tmp/wordpress.tar.gz
        echo "WordPress terpasang di public_html. Set LANGUAGE ke php atau biarkan auto."
    fi
fi

echo "Instalasi selesai."
