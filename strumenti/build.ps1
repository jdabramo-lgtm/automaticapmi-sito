# Genera le pagine HTML del sito a partire dai file in /src.
# Uso (da PowerShell, nella cartella del sito):  .\strumenti\build.ps1
# Ogni file di src ha: riga 1 = titolo, riga 2 = descrizione, poi il contenuto della pagina.
# Il nome "casi-uso__ordini.html" diventa /casi-uso/ordini/. "index.html" e' la home.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$src  = Join-Path $root 'src'
$base = 'https://automaticapmi.com'
$utf8 = New-Object System.Text.UTF8Encoding($false)

$header = @'
<a class="skip" href="#main">Vai al contenuto</a>
<header class="site-header">
  <div class="wrap">
    <a class="brand" href="/">Automatica <span>PMI</span></a>
    <nav class="nav" aria-label="Principale">
      <a href="/#cosa-facciamo">Cosa facciamo</a>
      <a href="/#come-funziona">Come funziona</a>
      <a href="/chi-siamo/">Chi siamo</a>
      <a href="/#domande">Domande</a>
      <a class="btn" href="/azienda-pilota/">Diventa azienda pilota</a>
    </nav>
  </div>
</header>
'@

$footer = @'
<footer class="site-footer">
  <div class="wrap">
    <div class="cols">
      <div>
        <h2>Automatica PMI</h2>
        <p>Automazione del lavoro ripetitivo per le PMI italiane, senza cambiare il gestionale. Lavoriamo da Madrid, in videochiamata.</p>
        <p><span class="placeholder">[RAGIONE SOCIALE o NOMI DEI TITOLARI]</span><br>P. IVA <span class="placeholder">[PARTITA IVA]</span></p>
      </div>
      <div>
        <h2>Contatti</h2>
        <ul>
          <li>Email: <span class="placeholder">[EMAIL]</span></li>
          <li>Telefono: <span class="placeholder">[TELEFONO ITALIANO]</span></li>
          <li><a href="/azienda-pilota/">Modulo di candidatura</a></li>
        </ul>
      </div>
      <div>
        <h2>Pagine</h2>
        <ul>
          <li><a href="/chi-siamo/">Chi siamo</a></li>
          <li><a href="/casi-uso/ordini/">Ordini dal gestionale</a></li>
          <li><a href="/privacy/">Privacy</a></li>
          <li><a href="/cookie/">Cookie</a></li>
        </ul>
      </div>
    </div>
    <div class="legal">&copy; 2026 Automatica PMI. I nomi di aziende, persone e articoli mostrati nelle demo sono di fantasia.</div>
  </div>
</footer>
'@

$template = @'
<!doctype html>
<html lang="it">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{{TITLE}}</title>
<meta name="description" content="{{DESC}}">
<link rel="canonical" href="{{URL}}">
<meta property="og:type" content="website">
<meta property="og:locale" content="it_IT">
<meta property="og:site_name" content="Automatica PMI">
<meta property="og:title" content="{{TITLE}}">
<meta property="og:description" content="{{DESC}}">
<meta property="og:url" content="{{URL}}">
<meta property="og:image" content="https://automaticapmi.com/assets/og.png">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#0f2742">
<link rel="icon" href="/assets/favicon.svg" type="image/svg+xml">
<link rel="stylesheet" href="/assets/style.css">
</head>
<body>
{{HEADER}}
<main id="main">
{{BODY}}
</main>
{{FOOTER}}
<script src="/assets/site.js" defer></script>
</body>
</html>
'@

$urls = @()
Get-ChildItem $src -Filter *.html | ForEach-Object {
  $lines = Get-Content $_.FullName -Encoding UTF8
  $title = $lines[0].Trim()
  $desc  = $lines[1].Trim()
  $body  = ($lines | Select-Object -Skip 2) -join "`n"
  $name  = $_.BaseName
  if ($name -eq 'index') { $rel = ''; $out = 'index.html' }
  elseif ($name -eq '404') { $rel = $null; $out = '404.html' }
  else { $rel = ($name -replace '__','/') + '/'; $out = ($name -replace '__','/') + '/index.html' }
  $url = if ($null -ne $rel) { "$base/$rel" } else { "$base/" }
  $html = $template.Replace('{{TITLE}}',$title).Replace('{{DESC}}',$desc).Replace('{{URL}}',$url).Replace('{{HEADER}}',$header).Replace('{{FOOTER}}',$footer).Replace('{{BODY}}',$body)
  $dest = Join-Path $root $out
  New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
  [IO.File]::WriteAllText($dest, $html, $utf8)
  if ($null -ne $rel -and $name -ne 'grazie') { $urls += $url }
  Write-Host "ok  $out"
}

$sm = '<?xml version="1.0" encoding="UTF-8"?>' + "`n" + '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">' + "`n"
foreach ($u in ($urls | Sort-Object)) { $sm += "  <url><loc>$u</loc></url>`n" }
$sm += '</urlset>' + "`n"
[IO.File]::WriteAllText((Join-Path $root 'sitemap.xml'), $sm, $utf8)
Write-Host 'ok  sitemap.xml'
