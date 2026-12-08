<?php
$docroot = $_SERVER['DOCUMENT_ROOT'] ?? '';
$home = '/home/container/';
$folder = str_starts_with($docroot, $home) ? substr($docroot, strlen($home)) : basename($docroot);
$folder = $folder !== '' ? $folder : 'public_html';

$h = static fn($v) => htmlspecialchars((string) $v, ENT_QUOTES, 'UTF-8');
$versi = PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION;

$ikon = [
    'buku' => '<path d="M12 7v14"/><path d="M3 18a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1h5a4 4 0 0 1 4 4 4 4 0 0 1 4-4h5a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1h-6a3 3 0 0 0-3 3 3 3 0 0 0-3-3z"/>',
    'keranjang' => '<circle cx="8" cy="21" r="1"/><circle cx="19" cy="21" r="1"/><path d="M2.05 2.05h2l2.66 12.42a2 2 0 0 0 2 1.58h9.78a2 2 0 0 0 1.95-1.57l1.65-7.43H5.12"/>',
];

$aksi = [
    ['label' => 'Panduan hosting PHP', 'ikon' => 'buku', 'utama' => true,
     'href' => 'https://www.pterokudesu.com/help/cara-hosting-website-php-di-panel-pterodactyl'],
    ['label' => 'Install WordPress', 'ikon' => 'buku',
     'href' => 'https://www.pterokudesu.com/help/cara-install-wordpress-di-panel-pterodactyl'],
    ['label' => 'Hosting Laravel', 'ikon' => 'buku',
     'href' => 'https://www.pterokudesu.com/help/cara-hosting-laravel-di-panel-pterodactyl'],
    ['label' => 'Beli panel', 'ikon' => 'keranjang',
     'href' => 'https://www.pterokudesu.com'],
];
?><!DOCTYPE html>
<html lang="id">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="robots" content="noindex">
<title>Server web siap</title>
<style>
  :root{
    --bg:#fafafa; --fg:#18181b; --muted:#71717a; --border:#e4e4e7; --surface:#ffffff;
    --primary:#dc2626; --primary-fg:#ffffff;
  }
  @media (prefers-color-scheme:dark){
    :root{ --bg:#0c0c0e; --fg:#fafafa; --muted:#a1a1aa; --border:#27272a; --surface:#18181b; --primary:#ef4444; }
  }
  *{box-sizing:border-box}
  body{margin:0;background:var(--bg);color:var(--fg);font-family:system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;-webkit-font-smoothing:antialiased}
  main{display:flex;align-items:center;justify-content:center;min-height:100dvh;padding:40px 20px}
  .grid{display:grid;gap:32px;align-items:center;width:100%;max-width:64rem}
  .art{display:block;width:100%;height:auto;max-width:28rem;max-height:42dvh;margin-inline:auto;object-fit:contain}
  .isi{text-align:center}
  h1{margin:0 0 12px;font-size:1.5rem;font-weight:700;letter-spacing:-.01em;line-height:1.25;text-wrap:balance}
  .desk{margin:0 auto;max-width:28rem;color:var(--muted);font-size:.875rem;line-height:1.65;text-wrap:pretty}
  .status{margin:12px 0 0;color:var(--primary);font-size:.875rem;font-weight:600}
  .aksi{display:flex;flex-wrap:wrap;justify-content:center;gap:12px;margin-top:24px}
  .tombol{display:inline-flex;align-items:center;gap:8px;height:44px;padding:0 18px;border:1px solid var(--border);border-radius:999px;background:var(--surface);color:var(--fg);font-size:.875rem;font-weight:600;text-decoration:none;transition:border-color .15s,transform .15s}
  .tombol:hover{border-color:var(--primary)}
  .tombol:active{transform:scale(.97)}
  .tombol:focus-visible{outline:2px solid var(--primary);outline-offset:2px}
  .tombol.utama{background:var(--primary);border-color:var(--primary);color:var(--primary-fg)}
  .tombol.utama:hover{filter:brightness(1.08)}
  .tombol svg{width:18px;height:18px;flex:none;fill:none;stroke:currentColor;stroke-width:2;stroke-linecap:round;stroke-linejoin:round}
  .rujukan{margin:20px 0 0;color:var(--muted);opacity:.7;font:11px ui-monospace,SFMono-Regular,Menlo,Consolas,monospace}
  @media (min-width:640px){
    h1{font-size:1.875rem}
    .desk{font-size:1rem}
  }
  @media (min-width:768px){
    .grid{grid-template-columns:1.15fr 1fr;gap:48px}
    .art{max-width:none;max-height:68dvh}
    .isi{text-align:left}
    .desk{margin-inline:0}
    .aksi{justify-content:flex-start}
  }
</style>
</head>
<body>
<main>
  <div class="grid">
    <img class="art" src="https://cdn.zass.in/eG0H4qm8wU.png" alt="Maskot PterokuDesu" fetchpriority="high" decoding="async" onerror="this.remove()">
    <div class="isi">
      <h1>Server web kamu sudah jalan</h1>
      <p class="desk">Ini halaman bawaan. Upload file website ke folder <b><?= $h($folder) ?></b> lewat tab Files di panel, dan halaman ini akan otomatis tergantikan.</p>
      <p class="status" role="status">PHP <?= $h($versi) ?> aktif</p>
      <div class="aksi">
<?php foreach ($aksi as $a): ?>
        <a class="tombol<?= !empty($a['utama']) ? ' utama' : '' ?>" href="<?= $h($a['href']) ?>" target="_blank" rel="noopener">
          <svg viewBox="0 0 24 24" aria-hidden="true"><?= $ikon[$a['ikon']] ?></svg>
          <?= $h($a['label']) ?>
        </a>
<?php endforeach; ?>
      </div>
      <p class="rujukan">PHP <?= $h(PHP_VERSION) ?> · Nginx · <?= $h($folder) ?></p>
    </div>
  </div>
</main>
</body>
</html>
