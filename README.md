<p align="center">
  <img src="https://cdn.zass.in/eG0H4qm8wU.png" alt="Maskot PterokuDesu" width="200">
</p>

<h1 align="center">egg-aio</h1>

<p align="center">
  <b>AIO (All-in-One)</b><br>
  Egg Pterodactyl dan Pelican serba ada untuk Node.js, Python, dan Go, lengkap dengan FFmpeg, ImageMagick, Tesseract, Chromium, dan Redis.
</p>

<p align="center">
  <a href="https://www.pterokudesu.com/help">Pusat bantuan</a>
  &nbsp;/&nbsp;
  <a href="https://www.pterokudesu.com">Beli panel</a>
</p>

---

Pilih versi lewat **Docker Image** di tab Startup, upload project, isi `CMD_RUN`, nyalakan. Dibuat dan dipakai di [PterokuDesu](https://www.pterokudesu.com).

## Versi

Satu image per runtime dan versi, jadi ukurannya tetap wajar dan versi bisa diganti kapan saja tanpa menyentuh file project.

| Runtime | Versi |
|---|---|
| Node.js | 26, 24 (default), 22, 25 dan 20 (sudah EOL) |
| Python | 3.15, 3.14, 3.13, 3.12, 3.11, 3.10 (EOL) |
| Go | 1.27, 1.26 |

Versi yang sudah EOL tidak lagi menerima perbaikan keamanan dari pembuatnya dan hanya disediakan untuk script lama yang belum bisa naik versi. Image EOL tetap dibangun ulang tiap bulan untuk patch Debian dan alat sistem, tetapi runtime-nya sendiri berhenti di rilis terakhir.

## Isi image

| | |
|---|---|
| **Basis** | Debian 13 (glibc), jalan sebagai user non-root |
| **Node.js** | npm, pnpm, yarn, PM2, Bun, Deno, Chromium headless (Puppeteer dan Playwright siap pakai), node-gyp |
| **Python** | uv, pip, virtualenv otomatis di `.venv` |
| **Go** | Toolchain resmi, `go mod download` otomatis |
| **Media** | FFmpeg, SoX, ImageMagick, libvips, WebP |
| **OCR** | Tesseract bahasa Indonesia dan Inggris |
| **Redis** | Opsional, berjalan di dalam server (`REDIS_MODE=local`) |
| **Git** | Clone otomatis, Auto Update, repo private. Token tidak ditulis ke disk |
| **Console** | Opsional, jalankan perintah seperti `npm install` dari tab Console |

Chromium hanya ada di image Node.js. Di dalam container, jalankan dengan `--no-sandbox` dan `--disable-dev-shm-usage`. Puppeteer otomatis memakai `/usr/bin/chromium`.

## Pasang di panel

1. Buka **Admin → Nests**, pilih nest, lalu **Import Egg** dan pilih `egg-aio.json`.
2. Buat server dengan egg ini dan pilih Docker Image sesuai bahasa dan versi.
3. Upload project lewat tab **Files**, atau isi **Alamat repo Git**.
4. Isi **Perintah menjalankan** (contoh `node index.js`), lalu nyalakan server. Jika dikosongkan, dicoba deteksi otomatis (`npm start`, `index.js`, `main.py`, `go run .`).

## Variabel

| Variabel | Default | Keterangan |
|---|---|---|
| `CMD_RUN` | kosong | Perintah menjalankan aplikasi |
| `GIT_ADDRESS` | kosong | Repo yang di-clone saat start pertama (folder harus kosong) |
| `GIT_BRANCH` | kosong | Branch, kosong untuk default |
| `GIT_USERNAME` | kosong | Untuk repo private |
| `GIT_ACCESS_TOKEN` | kosong | Personal Access Token |
| `AUTO_UPDATE` | `0` | `git pull` setiap start |
| `INSTALL_DEPS` | `1` | Pasang dependensi (npm/pnpm/yarn/bun, `requirements.txt`, `go mod`) hanya jika file dependensinya berubah |
| `REDIS_MODE` | `off` | `local` menjalankan Redis di `127.0.0.1:6379` dan mengisi `REDIS_URL` |
| `ENABLE_CONSOLE` | `0` | Jalankan perintah dari Console panel di folder server |

Batas memori heap Node.js diatur otomatis sekitar 75% RAM server jika `NODE_OPTIONS` tidak diisi.

## Build image sendiri

Image dibangun oleh GitHub Actions (`.github/workflows/build.yml`) dan di-push ke `ghcr.io/<owner>/egg-aio:<runtime>-<versi>` setelah lolos `tests/smoke.sh`. Workflow berjalan saat ada perubahan dan otomatis tiap tanggal 1.

1. Fork repo ini, lalu jalankan workflow **Build image**.
2. Ubah visibilitas paket di GitHub Packages menjadi **Public**.
3. Hasilkan egg:

```
python3 tools/build-egg.py --owner <username-github> --author <email>
```

Daftar versi diatur di `tools/build-egg.py` dan matriks di `build.yml`. Image dibangun untuk amd64 dan arm64 pada sisi kode, tetapi workflow bawaan hanya membangun amd64.

## Lisensi

[MIT](LICENSE), hak cipta PterokuDesu.
