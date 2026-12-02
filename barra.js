// Barra superior de Math Studio web (PC): cinta PLEGABLE como Office (▴/▾ y Ctrl+F1), menú y pestañas en UNA línea con «⋯ más»,
// modo «Lectura / Comparar» (F11 o botón: solo la hoja y la barra de páginas). En el celular (body.movil) no hace nada: allí manda su propia barra.
(function () {
  const B = document.body, $ = (id) => document.getElementById(id), KEY = 'hk.cintaPlegada';
  const lee = () => { try { const v = localStorage.getItem(KEY); return v === null ? null : v === '1'; } catch (e) { return null; } };
  const guarda = (v) => { try { localStorage.setItem(KEY, v ? '1' : '0'); } catch (e) { } };
  const movil = () => B.classList.contains('movil');
  let pleg = lee(); if (pleg === null) pleg = innerWidth < 1400;          // ventana estrecha: plegada por defecto (lo que el usuario elija se recuerda)

  // ---- botón ▴/▾ al final de las pestañas
  const bt = document.createElement('div'); bt.id = 'hk-plegar'; bt.className = 'mi sola'; bt.innerHTML = '<span></span>';          // en la barra de menú, junto a «📖 Lectura»: se ve
  bt.addEventListener('mousedown', (e) => e.preventDefault());
  bt.onclick = (e) => { e.stopPropagation(); pleg = !pleg; guarda(pleg); B.classList.remove('cinta-flotante'); aplica(); };
  function aplica() {
    bt.firstChild.textContent = pleg ? 'Mostrar cinta ▾' : 'Ocultar cinta ▴'; bt.title = pleg ? 'Mostrar la cinta (Ctrl+F1)' : 'Plegar la cinta: quedan solo las pestañas (Ctrl+F1)';
    B.classList.toggle('cinta-plegada', pleg && !movil()); if (!pleg) B.classList.remove('cinta-flotante');
    requestAnimationFrame(ajustaTodo);
  }
  // cinta plegada: la pestaña la despliega FLOTANDO sobre la hoja; se vuelve a plegar al usarla o al hacer clic en la hoja
  function flota() {
    if (!pleg || movil()) return; const p = $('pestanas').getBoundingClientRect();
    $('cinta').style.top = Math.round(p.bottom) + 'px'; B.classList.add('cinta-flotante');
  }
  const cierraFlota = () => B.classList.remove('cinta-flotante');
  document.addEventListener('click', (e) => {
    const tab = e.target.closest && e.target.closest('#pestanas > button:not(#hk-plegar):not(.hk-mas)');
    if (tab) { if (pleg) setTimeout(flota, 0); return; }
    if (!B.classList.contains('cinta-flotante')) return;
    if (e.target.closest('#cinta')) { if (e.target.closest('button') && !e.target.closest('select')) setTimeout(cierraFlota, 150); return; }          // un botón de la cinta: hace lo suyo y la cinta se pliega
    if (!e.target.closest('#pestanas')) cierraFlota();
  }, true);
  $('area') && $('area').addEventListener('mousedown', cierraFlota);

  // ---- menú y pestañas en una sola línea: lo que no cabe va a «⋯ más»
  function ajusta(cont, sel) {
    if (!cont || movil()) return;
    let mas = cont.querySelector(':scope > .hk-mas');
    if (!mas) {
      mas = document.createElement(cont.id === 'menu' ? 'div' : 'button'); mas.className = 'hk-mas' + (cont.id === 'menu' ? ' mi' : ''); mas.title = 'Más';
      mas.innerHTML = cont.id === 'menu' ? '<span>⋯ más</span><div class="sub hk-mas-pop"></div>' : '⋯ más';
      if (cont.id !== 'menu') { mas.type = 'button'; const pop = document.createElement('div'); pop.className = 'hk-mas-pop hk-mas-tabs'; document.body.appendChild(pop); mas._pop = pop;
        mas.onclick = (e) => { e.stopPropagation(); const r = mas.getBoundingClientRect(); pop.style.left = Math.max(4, r.right - 220) + 'px'; pop.style.top = r.bottom + 'px'; pop.classList.toggle('abierto'); }; }
      else { mas.querySelector('span').onclick = (e) => { e.stopPropagation(); mas.classList.toggle('abierto'); }; }
      cont.appendChild(mas);
    }
    const pop = cont.id === 'menu' ? mas.querySelector('.hk-mas-pop') : mas._pop;
    [...pop.children].forEach((c) => cont.insertBefore(c, mas));          // todo vuelve a su sitio y se mide otra vez
    const fijos = [...cont.querySelectorAll(':scope > #m-lectura, :scope > #hk-plegar')]; fijos.forEach((f) => cont.appendChild(f));          // «📖 Lectura» y «Ocultar cinta» siempre a la vista
    mas.style.display = 'none';
    const hijos = () => [...cont.children].filter((c) => c !== mas && !fijos.includes(c) && c.style.display !== 'none');
    if (cont.scrollWidth <= cont.clientWidth + 1) return;
    mas.style.display = ''; fijos.forEach((f) => cont.appendChild(f));
    const l = hijos(); for (let k = l.length - 1; k >= 0 && cont.scrollWidth > cont.clientWidth + 1; k--) { if (l[k].classList.contains('sel')) continue; pop.prepend(l[k]); }
  }
  function ajustaTodo() { ajusta($('menu')); ajusta($('pestanas')); }
  document.addEventListener('click', (e) => { document.querySelectorAll('.hk-mas-tabs.abierto').forEach((p) => { if (!p.contains(e.target)) p.classList.remove('abierto'); }); document.querySelectorAll('#menu > .hk-mas.abierto').forEach((m) => { if (!m.contains(e.target)) m.classList.remove('abierto'); }); });
  document.addEventListener('click', (e) => { const b = e.target.closest && e.target.closest('.hk-mas-tabs button'); if (!b) return; b.closest('.hk-mas-tabs').classList.remove('abierto'); setTimeout(() => { [...$('pestanas').children, ...b.parentElement.children].forEach((x) => x.classList.toggle('sel', x === b)); ajustaTodo(); if (pleg) flota(); }, 0); });          // pestaña desde «⋯ más»: queda marcada y vuelve a la línea
  let rt = 0; addEventListener('resize', () => { clearTimeout(rt); rt = setTimeout(() => { cierraFlota(); ajustaTodo(); }, 120); });

  // ---- Lectura / Comparar: solo la hoja y la barra de páginas (F11 dentro de la app, Esc o el botón para volver)
  const lec = document.createElement('div'); lec.className = 'mi sola'; lec.id = 'm-lectura'; lec.title = 'Lectura / Comparar: solo la hoja y la barra de páginas (F11; Esc para volver)'; lec.innerHTML = '<span>📖 Lectura</span>';
  const sal = document.createElement('button'); sal.id = 'hk-salir-lectura'; sal.type = 'button'; sal.textContent = '✕ Salir de Lectura (Esc)';
  function lectura(on) { B.classList.toggle('lectura', on === undefined ? !B.classList.contains('lectura') : on); cierraFlota(); setTimeout(() => { if (window.HK && HK.app && HK.app.pagina) HK.app.pagina(); }, 50); }
  lec.onclick = () => lectura(); sal.onclick = () => lectura(false);
  document.addEventListener('keydown', (e) => {
    if (e.key === 'F11' && !movil()) { e.preventDefault(); lectura(); }
    else if (e.key === 'Escape' && B.classList.contains('lectura')) lectura(false);
    else if (e.key === 'F1' && e.ctrlKey && !movil()) { e.preventDefault(); bt.click(); }
    else if (e.key === 'Escape') cierraFlota();
  });

  function arranca() {
    if (!$('pestanas') || !$('menu')) return;
    $('menu').appendChild(lec); $('menu').appendChild(bt); document.body.appendChild(sal);
    aplica();
    // hoja de un .mcdx (tema «mathcad»): la cinta se pliega para comparar con Mathcad (sin guardar la preferencia)
    let temaAntes = B.classList.contains('tema-mathcad'); new MutationObserver(() => { const t = B.classList.contains('tema-mathcad'); if (t && !temaAntes && !pleg) { pleg = true; aplica(); } temaAntes = t; }).observe(B, { attributes: true, attributeFilter: ['class'] });          // solo cuando se ABRE una hoja de Mathcad
  }
  if (document.readyState === 'loading') addEventListener('DOMContentLoaded', arranca); else arranca();
})();
