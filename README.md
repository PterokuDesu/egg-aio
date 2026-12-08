<p align="center">
  <img src="https://cdn.zass.in/eG0H4qm8wU.png" alt="Maskot PterokuDesu" width="180">
</p>

<h1 align="center">AIO (All-in-One)</h1>

<p align="center">
  Satu egg Pterodactyl dan Pelican untuk <b>Node.js, Python, PHP, Go, Java, Ruby, Rust, dan .NET</b>.<br>
  Bot, website WordPress dan Laravel, API, sampai Lavalink, tanpa ganti egg.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Node.js-24-339933?style=for-the-badge&logo=nodedotjs&logoColor=white" alt="Node.js">
  <img src="https://img.shields.io/badge/Python-3.13-3776AB?style=for-the-badge&logo=python&logoColor=white" alt="Python">
  <img src="https://img.shields.io/badge/PHP-8.4-777BB4?style=for-the-badge&logo=php&logoColor=white" alt="PHP">
  <img src="https://img.shields.io/badge/Go-1.27-00ADD8?style=for-the-badge&logo=go&logoColor=white" alt="Go">
  <img src="https://img.shields.io/badge/Java-21-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white" alt="Java">
  <img src="https://img.shields.io/badge/Ruby-3.4-CC342D?style=for-the-badge&logo=ruby&logoColor=white" alt="Ruby">
  <img src="https://img.shields.io/badge/Rust-stable-000000?style=for-the-badge&logo=rust&logoColor=white" alt="Rust">
  <img src="https://img.shields.io/badge/.NET-10-512BD4?style=for-the-badge&logo=dotnet&logoColor=white" alt=".NET">
</p>

<p align="center">
  <a href="https://www.pterokudesu.com/help">Pusat bantuan</a>
  &nbsp;/&nbsp;
  <a href="https://www.pterokudesu.com">Beli panel</a>
</p>

---

Pilih bahasa di variabel **Bahasa**, upload project, nyalakan. Versi lain tinggal diisi nomornya, diunduh otomatis sekali saja. Dibuat dan dipakai di [PterokuDesu](https://www.pterokudesu.com).

<table>
  <tr>
    <td align="center" width="25%"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/nodejs/nodejs-original.svg" width="44"><br><b>Node.js</b><br>npm, pnpm, yarn, PM2<br>Bun, Deno, Chromium</td>
    <td align="center" width="25%"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/python/python-original.svg" width="44"><br><b>Python</b><br>uv, pip<br>venv otomatis</td>
    <td align="center" width="25%"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/php/php-original.svg" width="44"><br><b>PHP</b><br>Nginx + PHP-FPM, Composer<br>WordPress, Laravel</td>
    <td align="center" width="25%"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/go/go-original.svg" width="44"><br><b>Go</b><br>Toolchain resmi<br>modul otomatis</td>
  </tr>
  <tr>
    <td align="center"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/java/java-original.svg" width="44"><br><b>Java</b><br>Eclipse Temurin JDK<br>Lavalink, JDA</td>
    <td align="center"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/ruby/ruby-original.svg" width="44"><br><b>Ruby</b><br>Bundler<br>gem otomatis</td>
    <td align="center"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/rust/rust-original.svg" width="44"><br><b>Rust</b><br>rustup, cargo<br>diunduh saat dipakai</td>
    <td align="center"><img src="https://cdn.jsdelivr.net/gh/devicons/devicon/icons/dotnetcore/dotnetcore-original.svg" width="44"><br><b>.NET</b><br>SDK resmi Microsoft<br>diunduh saat dipakai</td>
  </tr>
</table>

Semua bahasa tersedia bersamaan di satu server, jadi bot Node.js bisa memanggil script Python, atau website PHP bisa memakai Redis, tanpa pindah egg.

## Versi

| Bahasa | Bawaan | Pilihan lain lewat variabel |
|---|---|---|
| Node.js | 24 | Versi apa pun yang ada di nodejs.org, termasuk 26, 22, 20, 18 |
| Python | 3.13 | 3.15, 3.14, 3.12, 3.11, 3.10, dan seterusnya |
| PHP | 8.4 | 8.3, 8.5 (sudah terpasang, langsung ganti) |
| Go | 1.27 | 1.26 dan versi lain di go.dev |
| Java | 21 | 8, 11, 17, 25 |
| Ruby | 3.4 | 3.3, 4.0, dan versi lain (dibangun dari source, butuh beberapa menit) |
| Rust | stable | beta, nightly, atau nomor versi |
| .NET | 10.0 | 9.0, 8.0 (keduanya sudah tidak mendapat update) |

Versi selain bawaan diunduh sekali ke folder `.runtimes` di server, diverifikasi checksum, lalu dipakai ulang. Perlu koneksi internet dan ruang disk (sekitar 50 sampai 300 MB per versi). Bawaan sudah ada di image dan langsung jalan.

## Isi image

| | |
|---|---|
| **Basis** | Debian 13, berjalan sebagai user non-root |
| **Media** | FFmpeg, SoX, ImageMagick, libvips, WebP |
| **OCR** | Tesseract bahasa Indonesia dan Inggris |
| **Browser** | Chromium headless, Puppeteer dan Playwright siap pakai |
| **Redis** | Opsional, berjalan di dalam server |
| **Git** | Clone otomatis, Auto Update, repo private. Token tidak ditulis ke disk |
| **Console** | Opsional, jalankan perintah seperti `npm install` atau `php artisan migrate` dari tab Console |

Ekstensi PHP: bcmath, curl, exif, gd, gmp, intl, mbstring, mysqli, pdo_mysql, pdo_pgsql, pdo_sqlite, soap, sockets, xsl, zip, imagick, redis, apcu, opcache.

Chromium di dalam container dijalankan dengan `--no-sandbox` dan `--disable-dev-shm-usage`.

## Pasang di panel

1. Buka **Admin → Nests**, pilih nest, lalu **Import Egg** dan pilih `egg-aio.json`.
2. Buat server dengan egg ini.
3. Upload project lewat tab **Files**, atau isi **Alamat repo Git**.
4. Atur variabel **Bahasa** dan **Perintah menjalankan** lalu nyalakan server.

## Contoh

| Kebutuhan | Bahasa | Perintah menjalankan |
|---|---|---|
| Bot WhatsApp, Telegram, Discord | `node` | `node index.js` |
| Bot Python | `python` | `python main.py` |
| Website WordPress atau Laravel | `php` | kosong |
| Server musik Lavalink | `java` | `java -jar Lavalink.jar` |
| API Go | `go` | `go run .` |
| Bot Discord.Net | `dotnet` | `dotnet run` |
| Aplikasi Rust | `rust` | `cargo run --release` |

Bahasa `auto` membaca isi project (`package.json`, `requirements.txt`, `go.mod`, `pom.xml`, `Gemfile`, `Cargo.toml`, folder `public_html`) dan memilih sendiri. Perintah menjalankan yang kosong dilengkapi otomatis (`npm start`, `index.js`, `main.py`, `go run .`, dst).

Untuk website PHP, file website ada di `public_html`. Isi **PHP: subfolder publik** dengan `public` untuk Laravel. Kustomisasi Nginx dan PHP ada di `config/nginx.d` dan `config/php.d`.

## Variabel

| Variabel | Default | Keterangan |
|---|---|---|
| `LANGUAGE` | `auto` | `auto`, `node`, `python`, `php`, `go`, `java`, `dotnet`, `ruby`, `rust` |
| `CMD_RUN` | kosong | Perintah menjalankan aplikasi |
| `NODE_VERSION` `PYTHON_VERSION` `PHP_VERSION` `GO_VERSION` `JAVA_VERSION` `DOTNET_VERSION` `RUBY_VERSION` `RUST_VERSION` | kosong | Kosong berarti versi bawaan |
| `GIT_ADDRESS` `GIT_BRANCH` `GIT_USERNAME` `GIT_ACCESS_TOKEN` | kosong | Clone repo otomatis, repo private didukung |
| `AUTO_UPDATE` | `0` | `git pull` setiap start |
| `INSTALL_DEPS` | `1` | Pasang dependensi hanya jika file dependensinya berubah |
| `REDIS_MODE` | `off` | `local` menjalankan Redis di `127.0.0.1:6379` dan mengisi `REDIS_URL` |
| `ENABLE_CONSOLE` | `0` | Jalankan perintah dari Console panel |
| `WORDPRESS` | `0` | Pasang WordPress saat install, hanya jika `public_html` kosong |
| `PUBLIC_DIR` `PHP_MEMORY_LIMIT` `UPLOAD_MAX_SIZE` `MAX_EXECUTION_TIME` `ACCESS_LOG` `CLOUDFLARE` `PHP_DISPLAY_ERRORS` | | Pengaturan website PHP |

## Lisensi

[MIT](LICENSE), hak cipta PterokuDesu.
