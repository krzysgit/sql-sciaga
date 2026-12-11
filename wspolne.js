// Wspólne: kopiowanie kodu, wyszukiwarka, podświetlanie spisu, konwerter INSERT-ów.
(function () {
  const $ = id => document.getElementById(id);

  // ---------- przyciski "kopiuj" ----------
  document.querySelectorAll('main pre').forEach(p => {
    const b = document.createElement('button');
    b.className = 'copy'; b.textContent = 'kopiuj';
    b.onclick = () => {
      const t = p.cloneNode(true); t.querySelector('.copy')?.remove();
      navigator.clipboard.writeText(t.innerText.trimEnd());
      b.textContent = 'skopiowano'; setTimeout(() => b.textContent = 'kopiuj', 1200);
    };
    p.appendChild(b);
  });

  // ---------- wyszukiwarka ----------
  const inp = $('q-szukaj'), box = $('q-wyniki');
  const norm = s => s.toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/ł/g, 'l');
  const IDX = (window.SZUKAJ || []).map(e => ({ ...e, nt: norm(e.t), nx: norm(e.x) }));
  let akt = 0, wyn = [];
  function snippet(e, w) {
    const i = e.nx.indexOf(w[0]);
    if (i < 0) return e.x.slice(0, 110);
    const a = Math.max(0, i - 40);
    return (a ? '…' : '') + e.x.slice(a, a + 130) + '…';
  }
  function szukaj() {
    const w = norm(inp.value).split(/\s+/).filter(Boolean);
    if (!w.length) { box.style.display = 'none'; return; }
    wyn = IDX.map(e => {
      let s = 0;
      for (const x of w) {
        if (e.nt.includes(x)) s += 10; else if (e.nx.includes(x)) s += 1; else return null;
      }
      return [s, e];
    }).filter(Boolean).sort((a, b) => b[0] - a[0]).slice(0, 14).map(x => x[1]);
    akt = 0;
    box.innerHTML = wyn.length ? wyn.map((e, i) =>
      `<a href="${e.u}" class="${i === 0 ? 'akt' : ''}"><b>${e.t}</b> <span class="mut" style="font-size:12px">— ${e.p}</span><small>${snippet(e, w).replace(/</g, '&lt;')}</small></a>`).join('')
      : '<a><small>Nic nie znaleziono.</small></a>';
    box.style.display = 'block';
  }
  if (inp) {
    inp.addEventListener('input', szukaj);
    inp.addEventListener('focus', () => inp.value && szukaj());
    inp.addEventListener('keydown', e => {
      const l = box.querySelectorAll('a[href]');
      if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
        e.preventDefault(); if (!l.length) return;
        l[akt]?.classList.remove('akt');
        akt = (akt + (e.key === 'ArrowDown' ? 1 : l.length - 1)) % l.length;
        l[akt].classList.add('akt'); l[akt].scrollIntoView({ block: 'nearest' });
      } else if (e.key === 'Enter') { if (l[akt]) location.href = l[akt].href; box.style.display = 'none'; }
      else if (e.key === 'Escape') { box.style.display = 'none'; inp.blur(); }
    });
    document.addEventListener('click', e => { if (!e.target.closest('.szukaj')) box.style.display = 'none'; });
    document.addEventListener('keydown', e => {
      if (e.key === '/' && !/INPUT|TEXTAREA|SELECT/.test(document.activeElement.tagName)) { e.preventDefault(); inp.focus(); inp.select(); }
    });
  }

  // ---------- podświetlanie pozycji w spisie "na tej stronie" ----------
  const linki = [...document.querySelectorAll('aside.spis a')];
  if (linki.length && 'IntersectionObserver' in window) {
    const mapa = new Map(linki.map(a => [a.getAttribute('href').slice(1), a]));
    const io = new IntersectionObserver(es => {
      for (const e of es) if (e.isIntersecting) {
        linki.forEach(a => a.classList.remove('akt'));
        mapa.get(e.target.id)?.classList.add('akt');
      }
    }, { rootMargin: '-130px 0px -70% 0px' });
    mapa.forEach((_, id) => { const h = $(id); if (h) io.observe(h); });
  }

  // ---------- konwerter tabela -> INSERT ----------
  function splitRow(l) {
    l = l.trim().replace(/^\||\|$/g, '');
    if (l.includes('\t')) return l.split('\t'); if (l.includes('|')) return l.split('|');
    if (l.includes(';')) return l.split(';'); if (/ {2,}/.test(l)) return l.split(/ {2,}/);
    if (l.includes(',')) return l.split(','); return l.split(/\s+/);
  }
  function conv(txt, tab, db, create) {
    const lines = txt.split('\n').filter(l => l.trim() && !/^[\s|+\-=:]+$/.test(l));
    if (!lines.length) return '';
    const head = splitRow(lines[0]).map(s => s.trim());
    const rows = lines.slice(1).map(l => splitRow(l).map(s => s.trim()));
    const num = /^-?\d+(\.\d+)?$/, dat = /^\d{4}-\d{2}-\d{2}$/;
    const pusty = v => v === undefined || v === '' || /^null$/i.test(v);
    const kind = head.map((_, i) => {
      let k = null;
      for (const r of rows) { const v = r[i]; if (pusty(v)) continue;
        const t = num.test(v) ? 'n' : dat.test(v) ? 'd' : 's'; k = k === null ? t : (k === t ? k : 's'); }
      return k || 's';
    });
    const lit = (v, k) => pusty(v) ? 'NULL' : k === 'n' ? v : k === 'd' ? "DATE '" + v + "'"
      : "'" + v.replace(/^'(.*)'$/, '$1').replace(/'/g, "''") + "'";
    let out = '';
    if (create) {
      const ty = k => k === 'n' ? (db === 'ora' ? 'NUMBER' : 'NUMERIC') : k === 'd' ? 'DATE' : (db === 'ora' ? 'VARCHAR2(100)' : 'VARCHAR(100)');
      out += 'CREATE TABLE ' + tab + ' (\n' + head.map((h, i) => '  ' + h + ' ' + ty(kind[i])).join(',\n') + '\n);\n';
    }
    for (const r of rows) out += 'INSERT INTO ' + tab + ' VALUES (' + head.map((_, i) => lit(r[i], kind[i])).join(', ') + ');\n';
    return out;
  }
  if ($('cv-go')) {
    $('cv-go').onclick = () => { $('cv-out').value = conv($('cv-in').value, $('cv-tab').value.trim() || 't', ($('cv-db') ? $('cv-db').value : 'ora'), $('cv-create').checked); };
    $('cv-copy').onclick = () => navigator.clipboard.writeText($('cv-out').value);
  }
})();
