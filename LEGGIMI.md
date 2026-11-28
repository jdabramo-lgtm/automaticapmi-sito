# Sito Automatica PMI

Sito statico (HTML/CSS/JS), pubblicabile con GitHub Pages sul dominio automaticapmi.com.

## Come modificare i testi
1. Modifichi il file in `src/` (riga 1 = titolo, riga 2 = descrizione, poi il contenuto).
2. Da PowerShell, nella cartella del sito: `.\strumenti\build.ps1`
3. Carichi su GitHub le cartelle/i file cambiati.

Stile: `assets/style.css`. Demo e modulo: `assets/site.js`.

## Da completare (cerchi i segnaposto `[...]` nei file di `src/`)
- Nomi legali, partita IVA, email, telefono italiano
- Foto, bio e link LinkedIn di Jacopo e Giorgio
- ID del modulo Formspree: sostituire `[ID-FORMSPREE]` in `src/azienda-pilota.html`
- Anno del dato Istat sul 55,1% (home) e verifica che i tre dati siano ancora i più recenti
- Testi legali (privacy, cookie) da far controllare a un professionista

## Pubblicazione su GitHub Pages
1. Repository pubblico nell'account jdabramo-lgtm, con il contenuto di questa cartella nella radice.
2. Settings > Pages > Source: "Deploy from a branch", branch `main`, cartella `/ (root)`.
3. Dominio: in Settings > Pages inserire `automaticapmi.com` (il file `CNAME` c'è già) e attivare "Enforce HTTPS".
4. Su GoDaddy (DNS): quattro record A per `@` verso 185.199.108.153, 185.199.109.153, 185.199.110.153, 185.199.111.153; un record CNAME `www` verso `jdabramo-lgtm.github.io`. Verificare gli indirizzi sulla documentazione GitHub Pages prima di inserirli.
