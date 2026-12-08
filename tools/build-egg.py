#!/usr/bin/env python3
"""Hasilkan egg-aio.json (format PTDL_v2)."""
import argparse
import datetime
import json
import pathlib

root = pathlib.Path(__file__).resolve().parent.parent
ap = argparse.ArgumentParser()
ap.add_argument("--owner", default="GANTI_USERNAME_GITHUB")
ap.add_argument("--author", default="GANTI@EMAIL-KAMU.com")
ap.add_argument("--image", default="egg-aio")
ap.add_argument("--tag", default="latest")
ap.add_argument("--out", default=str(root / "egg-aio.json"))
args = ap.parse_args()

img = f"ghcr.io/{args.owner.lower()}/{args.image}:{args.tag}"


def var(name, desc, env, default, rules):
    return {
        "name": name, "description": desc, "env_variable": env,
        "default_value": default, "user_viewable": True, "user_editable": True,
        "rules": rules, "field_type": "text",
    }


ver_rule = "nullable|string|max:20|regex:/^[A-Za-z0-9._-]*$/"

variables = [
    var("Bahasa",
        "auto, node, python, php, go, java, dotnet, ruby, atau rust. Auto membaca file project (package.json, requirements.txt, go.mod, pom.xml, Gemfile, Cargo.toml, folder public_html, dst). Untuk hosting website PHP (WordPress, Laravel) pilih php.",
        "LANGUAGE", "auto", "required|string|in:auto,node,python,php,go,java,dotnet,ruby,rust"),
    var("Perintah menjalankan",
        "Contoh: node index.js, python main.py, java -jar bot.jar, dotnet run, bun run index.ts. Kosongkan untuk perintah otomatis sesuai bahasa. Untuk php, kosong berarti website (Nginx + PHP-FPM).",
        "CMD_RUN", "", "nullable|string|max:300"),
    var("Versi Node.js",
        "Kosong = 24. Isi nomor versi, contoh 22, 20, 18, atau 22.5.1. Versi selain bawaan diunduh sekali ke folder .runtimes.",
        "NODE_VERSION", "", ver_rule),
    var("Versi Python",
        "Kosong = 3.13. Contoh: 3.12, 3.11, 3.10.",
        "PYTHON_VERSION", "", ver_rule),
    var("Versi PHP",
        "Kosong = 8.4. Pilihan: 8.3, 8.4, 8.5.",
        "PHP_VERSION", "", "nullable|string|in:8.3,8.4,8.5"),
    var("Versi Go",
        "Kosong = 1.27. Contoh: 1.26.",
        "GO_VERSION", "", ver_rule),
    var("Versi Java",
        "Kosong = 21. Pilihan umum: 8, 11, 17, 21, 25 (Eclipse Temurin).",
        "JAVA_VERSION", "", "nullable|string|max:3|regex:/^[0-9]*$/"),
    var("Versi .NET",
        "Kosong = 10.0 (saat bahasa dotnet). Contoh: 9.0, 8.0. Diunduh sekali, ukurannya sekitar 300 MB.",
        "DOTNET_VERSION", "", ver_rule),
    var("Versi Ruby",
        "Kosong = 3.4. Versi lain dibangun dari source saat pertama kali dan butuh beberapa menit.",
        "RUBY_VERSION", "", ver_rule),
    var("Versi Rust",
        "Kosong = stable (saat bahasa rust). Contoh: 1.90.0, beta, nightly.",
        "RUST_VERSION", "", ver_rule),
    var("Alamat repo Git",
        "Isi untuk clone otomatis saat server pertama dinyalakan (folder harus kosong). Contoh: https://github.com/user/repo.git",
        "GIT_ADDRESS", "", "nullable|string|max:300"),
    var("Branch Git", "Kosongkan untuk branch default repo.",
        "GIT_BRANCH", "", "nullable|string|max:100"),
    var("Username Git", "Hanya untuk repo private.",
        "GIT_USERNAME", "", "nullable|string|max:100"),
    var("Token akses Git",
        "Hanya untuk repo private. Pakai Personal Access Token, bukan password akun. Token tidak ditulis ke file di server.",
        "GIT_ACCESS_TOKEN", "", "nullable|string|max:300"),
    var("Auto update (git pull)",
        "0 = tidak, 1 = ya. Tarik perubahan terbaru dari repo setiap server dinyalakan.",
        "AUTO_UPDATE", "0", "required|boolean"),
    var("Pasang dependensi otomatis",
        "0 = tidak, 1 = ya. npm/pnpm/yarn/bun, requirements.txt (ke .venv), go mod, Composer, dan Bundler. Hanya dijalankan ulang jika file dependensinya berubah.",
        "INSTALL_DEPS", "1", "required|boolean"),
    var("Redis lokal",
        "off = tidak, local = jalankan Redis di dalam server ini (127.0.0.1:6379, REDIS_URL otomatis tersedia). Memakai sebagian RAM server.",
        "REDIS_MODE", "off", "required|string|in:off,local"),
    var("Perintah console",
        "0 = tidak, 1 = ya. Perintah yang kamu ketik di Console panel dijalankan di folder project (contoh: npm install paket, composer require, php artisan migrate). Aplikasi tidak menerima input dari Console saat ini aktif.",
        "ENABLE_CONSOLE", "0", "required|boolean"),
    var("Pasang WordPress",
        "0 = tidak, 1 = ya. Hanya dipakai saat install atau reinstall dan hanya jika public_html kosong. WordPress butuh database MySQL/MariaDB.",
        "WORDPRESS", "0", "required|boolean"),
    var("PHP: subfolder publik",
        "Hanya bahasa php. Kosongkan untuk memakai public_html langsung, isi 'public' untuk Laravel.",
        "PUBLIC_DIR", "", "nullable|string|max:100|regex:/^[A-Za-z0-9_.\\/-]*$/"),
    var("PHP: batas memori",
        "memory_limit per skrip PHP, contoh 128M, 256M, 512M.",
        "PHP_MEMORY_LIMIT", "256M", "required|string|regex:/^[0-9]{2,4}M$/"),
    var("PHP: ukuran upload maksimal",
        "Batas upload lewat PHP dan Nginx, contoh 64M atau 256M.",
        "UPLOAD_MAX_SIZE", "64M", "required|string|regex:/^[0-9]{1,4}M$/"),
    var("PHP: batas waktu skrip (detik)",
        "max_execution_time PHP, antara 10 dan 300.",
        "MAX_EXECUTION_TIME", "60", "required|integer|between:10,300"),
    var("PHP: log akses Nginx",
        "0 = tidak, 1 = ya. Ditulis ke logs/access.log.",
        "ACCESS_LOG", "0", "required|boolean"),
    var("PHP: IP asli di belakang Cloudflare",
        "0 = tidak, 1 = ya. Aktifkan jika domain memakai proxy Cloudflare (awan oranye).",
        "CLOUDFLARE", "0", "required|boolean"),
    var("PHP: tampilkan error",
        "0 = tidak, 1 = ya. Hanya untuk debugging.",
        "PHP_DISPLAY_ERRORS", "0", "required|boolean"),
]

egg = {
    "meta": {"version": "PTDL_v2", "update_url": None},
    "exported_at": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S+00:00"),
    "name": "AIO (All-in-One)",
    "author": args.author,
    "description": "Satu egg untuk Node.js, Python, PHP (WordPress, Laravel), Go, Java, Ruby, Rust, dan .NET. Sudah termasuk FFmpeg, ImageMagick, Tesseract, Chromium, dan Redis opsional. Versi lain diunduh otomatis lewat variabel.",
    "features": None,
    "docker_images": {"AIO (All-in-One)": img},
    "file_denylist": [],
    "startup": "aio-start",
    "config": {
        "files": "{}",
        "startup": json.dumps({"done": "$ ", "userInteraction": []}, indent=4),
        "logs": "{}",
        "stop": "^C",
    },
    "scripts": {
        "installation": {
            "script": (root / "egg" / "install.sh").read_text(),
            "container": "ghcr.io/pterodactyl/installers:alpine",
            "entrypoint": "ash",
        }
    },
    "variables": variables,
}

pathlib.Path(args.out).write_text(json.dumps(egg, indent=4, ensure_ascii=False) + "\n")
print("Ditulis:", args.out)
