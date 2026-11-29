/* Demo a passi + modulo. Senza JavaScript le demo mostrano direttamente il risultato finale. */
(function () {
  var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  document.querySelectorAll('.demo').forEach(function (demo) {
    var total = parseInt(demo.getAttribute('data-steps') || '4', 10);
    var step = 1, timer = null, playing = false, started = false;
    demo.classList.add('js');
    demo.setAttribute('data-step', '1');

    var btnPlay = demo.querySelector('[data-act="play"]');
    var btnPrev = demo.querySelector('[data-act="prev"]');
    var btnNext = demo.querySelector('[data-act="next"]');
    var counter = demo.querySelector('[data-count]');
    var note = demo.querySelector('.demo-note');

    function render() {
      demo.setAttribute('data-step', String(step));
      if (counter) counter.textContent = 'Passo ' + step + ' di ' + total;
      if (btnPrev) btnPrev.disabled = step <= 1;
      if (btnNext) btnNext.disabled = step >= total;
      if (btnPlay) btnPlay.textContent = playing ? 'Pausa' : (step >= total ? 'Rivedi' : 'Riproduci');
      if (note) note.setAttribute('aria-live', playing ? 'off' : 'polite');
    }
    function set(n) { step = Math.max(1, Math.min(total, n)); render(); }
    function stop() { playing = false; clearInterval(timer); render(); }
    function play() {
      if (playing) return;
      if (step >= total) step = 1;
      playing = true; render();
      timer = setInterval(function () {
        if (step >= total) { stop(); return; }
        set(step + 1);
      }, 5500);
    }
    demo.addEventListener('click', function (e) {
      var b = e.target.closest('[data-act]');
      if (!b) return;
      var a = b.getAttribute('data-act');
      if (a === 'next') { stop(); set(step + 1); }
      if (a === 'prev') { stop(); set(step - 1); }
      if (a === 'play') { playing ? stop() : play(); }
    });
    // se la persona tocca o usa la tastiera nella demo, smette di andare da sola
    ['pointerdown', 'touchstart', 'focusin'].forEach(function (ev) {
      demo.addEventListener(ev, function (e) { if (playing && !e.target.closest('[data-act="play"]')) stop(); }, { passive: true });
    });

    render();
    if (reduce || !('IntersectionObserver' in window)) { stop(); return; }
    new IntersectionObserver(function (entries, obs) {
      entries.forEach(function (en) {
        if (en.isIntersecting && !started) { started = true; play(); obs.disconnect(); }
      });
    }, { threshold: 0.75 }).observe(demo);
  });

  /* Modulo pilota: invio con fetch verso Formspree, poi pagina di ringraziamento */
  var form = document.getElementById('pilot-form');
  if (form) {
    form.addEventListener('submit', function (e) {
      var action = form.getAttribute('action') || '';
      if (action.indexOf('[') !== -1) { // segnaposto non ancora sostituito
        e.preventDefault();
        showMsg('Il modulo non è ancora collegato: manca l\'indirizzo Formspree. Scrivici per email.');
        return;
      }
      if (!window.fetch) return; // invio classico
      e.preventDefault();
      var btn = form.querySelector('button[type=submit]');
      btn.disabled = true; btn.textContent = 'Invio in corso…';
      fetch(action, { method: 'POST', body: new FormData(form), headers: { 'Accept': 'application/json' } })
        .then(function (r) {
          if (r.ok) { window.location.href = new URL('grazie/', document.querySelector('.brand').href).href; }
          else { throw new Error('http'); }
        })
        .catch(function () {
          btn.disabled = false; btn.textContent = 'Invia la candidatura';
          showMsg('Non siamo riusciti a inviare il modulo. Riprova tra poco o scrivici per email.');
        });
    });
    function showMsg(t) {
      var m = document.getElementById('form-msg');
      m.textContent = t; m.className = 'form-msg err';
    }
  }
})();
