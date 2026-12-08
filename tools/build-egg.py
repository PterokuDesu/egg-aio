#!/usr/bin/env python3
"""Hasilkan egg-aio.json (format PTDL_v2).

Contoh:
  python3 tools/build-egg.py --owner usernamegithub --author kamu@email.com
"""
import argparse
import datetime
import json
import pathlib

root = pathlib.Path(__file__).resolve().parent.parent
ap = argparse.ArgumentParser()
ap.add_argument("--owner", default="GANTI_USERNAME_GITHUB")
ap.add_argument("--author", default="GANTI@EMAIL-KAMU.com")
ap.add_argument("--image", default="egg-aio")
ap.add_argument("--out", default=str(root / "egg-aio.json"))
args = ap.parse_args()

img = f"ghcr.io/{args.owner.lower()}/{args.image}"

# (label, tag); yang pertama jadi default di panel
images = [
    ("Node.js 24 (LTS)", "node-24"),
    ("Node.js 26 (LTS)", "node-26"),
    ("Node.js 22 (LTS)", "node-22"),
    ("Node.js 25 (EOL)", "node-25"),
    ("Node.js 20 (EOL)", "node-20"),
    ("Python 3.13", "python-3.13"),
    ("Python 3.15", "python-3.15"),
    ("Python 3.14", "python-3.14"),
    ("Python 3.12", "python-3.12"),
    ("Python 3.11", "python-3.11"),
    ("Python 3.10 (EOL)", "python-3.10"),
    ("Go 1.27", "go-1.27"),
    ("Go 1.26", "go-1.26"),
]


def var(name, desc, env, default, rules):
    return {
        "name": name, "description": desc, "env_variable": env,
        "default_value": default, "user_viewable": True, "user_editable": True,
        "rules": rules, "field_type": "text",
    }


variables = [
    var("Perintah menjalankan",
        "Perintah untuk menjalankan aplikasi, contoh: node index.js, npm start, python main.py, go run ., bun run index.ts. Kosongkan untuk deteksi otomatis (npm start, index.js, main.py, dst).",
        "CMD_RUN", "", "nullable|string|max:300"),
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
        "0 = tidak, 1 = ya. Node.js: npm/pnpm/yarn/bun sesuai file lock. Python: requirements.txt ke folder .venv. Go: go mod download. Hanya dijalankan ulang jika file dependensi berubah.",
        "INSTALL_DEPS", "1", "required|boolean"),
    var("Redis lokal",
        "off = tidak, local = jalankan Redis di dalam server ini (127.0.0.1:6379, REDIS_URL otomatis tersedia). Memakai sebagian RAM server.",
        "REDIS_MODE", "off", "required|string|in:off,local"),
    var("Perintah console",
        "0 = tidak, 1 = ya. Jika aktif, perintah yang kamu ketik di Console panel dijalankan di folder server (contoh: npm install paket, pm2 list). Aplikasi tidak menerima input dari Console saat ini aktif.",
        "ENABLE_CONSOLE", "0", "required|boolean"),
]

egg = {
    "meta": {"version": "PTDL_v2", "update_url": None},
    "exported_at": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S+00:00"),
    "name": "AIO (All-in-One)",
    "author": args.author,
    "description": "Runtime lengkap untuk bot dan aplikasi: Node.js (plus Bun, Deno, PM2, Chromium), Python (plus uv), Go. Sudah termasuk FFmpeg, ImageMagick, libvips, WebP, Tesseract OCR, dan Redis opsional. Pilih versi lewat Docker Image.",
    "features": None,
    "docker_images": {label: f"{img}:{tag}" for label, tag in images},
    "file_denylist": [],
    "startup": "aio-start",
    "config": {
        "files": "{}",
        "startup": json.dumps({"done": "Menjalankan aplikasi", "userInteraction": []}, indent=4),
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
