// Hekatan Math Studio Web — HOVER CON EL DEDO (celular / tableta). Con el ratón no cambia nada.
// Problema (1-dic-2026, Jorge): «el hover solo funciona cuando presiono, no cuando arrastro». Las gráficas leen el valor con
// mousemove / pointermove; con el dedo, al arrastrar el navegador desplaza la hoja (o gira la 3D) y corta esos eventos, y el globo
// salía a +14 px del punto: BAJO el dedo, sin verse.
// Aquí, para TODA gráfica con hover (curvas/mapas/superficies de la hoja, graficas2, #dibujo SVG, hk-surf, hk-map, modelo3d, malla):
//   · tocar             → lee el valor en ese punto (globo ~60 px ENCIMA del dedo y una mira en el punto leído);
//   · tocar y arrastrar → lo de siempre (desplazar la hoja, girar la 3D);
//   · mantener ~300 ms y arrastrar → LUPA: el globo SIGUE al dedo y el valor se actualiza en cada touchmove (la hoja no se mueve);
//   · al soltar el globo queda visible hasta el siguiente toque fuera de la gráfica.
// Cómo: se fabrican pointermove + mousemove (como si fuera el ratón) en el punto del dedo; cada gráfica calcula su valor como siempre
// y, si HK.lupa.texto(…) devuelve true, en vez de pintar su globo junto al cursor se lo entrega a este globo flotante.
(function (G) {
  const HK = G.HK || (G.HK = {});
  const OBJ = 'canvas.hk-graf, canvas.hk-surf, .hk-m3d canvas, svg.hk-dib-svg, span.hk-map img';
  const ESPERA = 300, HOLGURA = 10;          // ms quieto para la lupa · px que el dedo puede moverse sin que cuente como arrastre
  let sint = false, leido = false, g = null, ult = null, previo = null, globo = null, mira = null, tToque = -1e9;
  const esc = () => Math.max(1, G.innerWidth / ((G.screen && G.screen.width) || G.innerWidth));          // APK: viewport de 900 px en un celular de 412 → 60 px de PANTALLA
  const objetivo = (t) => (t && t.closest ? t.closest(OBJ) : null);
  const orbita = (el) => getComputedStyle(el).touchAction === 'none';          // 3D: el arrastre gira el modelo
  function crea() {
    if (globo) return;
    const st = document.createElement('style'); st.id = 'hk-lupa-css';
    st.textContent = OBJ.split(',').map((s) => s.trim()).join(',') + '{-webkit-touch-callout:none;-webkit-user-select:none;user-select:none}' +
      '#hk-lupa{position:fixed;z-index:10050;display:none;pointer-events:none;background:#fffffff5;border:1px solid #555;border-radius:6px;padding:4px 8px;font:12px/1.35 Consolas,monospace;color:#111;box-shadow:0 3px 10px rgba(0,0,0,.3);white-space:pre}' +
      '#hk-mira{position:fixed;z-index:10049;display:none;pointer-events:none;border:2px solid #c00;border-radius:50%;box-shadow:0 0 0 1px #fff}' +
      '#hk-mira::before,#hk-mira::after{content:"";position:absolute;background:#c00}#hk-mira::before{left:50%;top:-40%;width:2px;height:180%;margin-left:-1px}#hk-mira::after{top:50%;left:-40%;height:2px;width:180%;margin-top:-1px}';
    document.head.appendChild(st);
    globo = document.createElement('div'); globo.id = 'hk-lupa'; document.body.appendChild(globo);
    mira = document.createElement('div'); mira.id = 'hk-mira'; document.body.appendChild(mira);
  }
  function pon(x, y) {          // mira en el punto leído; globo centrado ~60 px por encima (si no cabe arriba, debajo)
    crea(); const k = esc(), d = 22 * k;
    mira.style.width = mira.style.height = d + 'px'; mira.style.left = (x - d / 2) + 'px'; mira.style.top = (y - d / 2) + 'px'; mira.style.display = 'block';
    if (globo.style.display !== 'block') return;
    globo.style.fontSize = (12 * k) + 'px';
    const w = globo.offsetWidth, h = globo.offsetHeight, W = G.innerWidth, H = G.innerHeight;
    let L = x - w / 2, T = y - 60 * k - h; if (T < 4) T = Math.min(H - h - 4, y + 60 * k);
    globo.style.left = Math.max(4, Math.min(W - w - 4, L)) + 'px'; globo.style.top = Math.max(4, T) + 'px';
  }
  function apaga(avisa) {          // esconde globo y mira; la gráfica anterior limpia su marca (como al salir el ratón)
    if (globo) globo.style.display = 'none'; if (mira) mira.style.display = 'none';
    const p = previo; previo = null; ult = null;
    if (avisa && p && p.isConnected) { sint = true; try { const o = { bubbles: false, clientX: -1, clientY: -1, view: G }; p.dispatchEvent(new PointerEvent('pointerleave', Object.assign({ pointerType: 'mouse' }, o))); p.dispatchEvent(new MouseEvent('mouseleave', o)); } finally { sint = false; } }
  }
  function lee(x, y) {          // el «ratón» pasa por el punto del dedo: cada gráfica calcula su valor y llama a HK.lupa.texto
    const el = document.elementFromPoint(x, y), ob = objetivo(el); if (!ob) { if (globo) globo.style.display = 'none'; if (mira) mira.style.display = 'none'; return; }
    if (previo && previo !== ob) apaga(true);
    previo = ob; ult = { x, y }; leido = false; sint = true;
    try {
      const o = { bubbles: true, cancelable: true, view: G, clientX: x, clientY: y, buttons: 0 };
      el.dispatchEvent(new PointerEvent('pointermove', Object.assign({ pointerType: 'mouse', pointerId: 1, isPrimary: true }, o)));
      el.dispatchEvent(new MouseEvent('mousemove', o));
    } finally { sint = false; }
    if (!leido && globo) globo.style.display = 'none';
    pon(x, y);
  }
  function suelta(el) {          // la 3D estaba girando con el dedo: se le dice que el arrastre terminó (deja de girar y vuelve a dar hover)
    sint = true; try { el.dispatchEvent(new PointerEvent('pointerup', { bubbles: true, pointerType: 'mouse', pointerId: 1, view: G })); document.dispatchEvent(new MouseEvent('mouseup', { bubbles: true, view: G })); } finally { sint = false; }
  }
  // ---- API para las gráficas: true = «estoy en modo dedo: el globo lo pongo yo»; la gráfica entonces no pinta el suyo
  function texto(t) {
    if (!(sint || (Date.now() - tToque < 1200 && ult))) return false;
    crea(); const s = Array.isArray(t) ? t.join('\n') : String(t == null ? '' : t); if (!s) return false;
    globo.textContent = s; globo.style.display = 'block'; leido = true; if (!sint && ult) pon(ult.x, ult.y);
    return true;
  }
  // ---- gestos (fase de captura en window: van antes que los de cada gráfica)
  G.addEventListener('touchstart', (e) => {
    tToque = Date.now();
    if (g) { clearTimeout(g.tm); g = null; }
    if (e.touches.length !== 1) { apaga(true); return; }
    const t = e.touches[0], ob = objetivo(e.target);
    if (!ob) { if (!(globo && globo.contains(e.target))) apaga(true); return; }
    g = { ob, x0: t.clientX, y0: t.clientY, activo: false, orb: orbita(ob) };
    if (!g.orb) lee(t.clientX, t.clientY);          // 2D: el toque ya da el valor (la 3D lo da al soltar: el dedo puede ir a girarla)
    g.tm = setTimeout(() => { if (!g) return; g.activo = true; if (g.orb) suelta(g.ob); try { if (navigator.vibrate) navigator.vibrate(12); } catch (x) { /* nada */ } lee(g.x, g.y == null ? g.y0 : g.y); }, ESPERA);
    g.x = t.clientX; g.y = t.clientY;
  }, { capture: true, passive: true });
  G.addEventListener('touchmove', (e) => {
    if (!g) return;
    if (e.touches.length !== 1) { clearTimeout(g.tm); g = null; apaga(true); return; }
    const t = e.touches[0]; g.x = t.clientX; g.y = t.clientY;
    if (g.activo) { if (e.cancelable) e.preventDefault(); e.stopImmediatePropagation(); lee(t.clientX, t.clientY); return; }          // LUPA: la hoja no se mueve, la 3D no gira
    if (Math.hypot(t.clientX - g.x0, t.clientY - g.y0) > (g.orb ? 5 : HOLGURA)) { clearTimeout(g.tm); g = null; apaga(true); }          // arrastre normal: desplazar / girar
  }, { capture: true, passive: false });
  const fin = () => {
    if (!g) return; clearTimeout(g.tm); const q = g; g = null;
    if (!q.activo && q.orb) setTimeout(() => lee(q.x0, q.y0), 0);          // toque corto en una 3D: ahora sí el valor (ya terminó su pointerup)
  };
  G.addEventListener('touchend', fin, { capture: true, passive: true });
  G.addEventListener('touchcancel', () => { if (g) { clearTimeout(g.tm); g = null; } }, { capture: true, passive: true });
  // eventos REALES del dedo que no deben llegar a las gráficas: los movimientos sobre una 2D (su valor lo da lee) o durante la lupa,
  // y la «salida» del dedo al levantarlo (borraría el globo recién leído)
  G.addEventListener('pointermove', (e) => {
    if (sint) return;
    if (e.pointerType === 'mouse') { if (globo && globo.style.display === 'block' && Date.now() - tToque > 1200) apaga(true); return; }          // vuelve el ratón: fuera el globo del dedo
    const ob = objetivo(e.target); if ((g && g.activo) || (ob && !orbita(ob))) e.stopImmediatePropagation();
  }, true);
  for (const ty of ['pointerleave', 'pointerout', 'mouseleave', 'mouseout']) G.addEventListener(ty, (e) => {
    if (sint) return;
    if ((e.pointerType && e.pointerType !== 'mouse') || (!e.pointerType && Date.now() - tToque < 1200)) e.stopImmediatePropagation();
  }, true);
  G.addEventListener('contextmenu', (e) => { if (Date.now() - tToque < 1500 && objetivo(e.target)) e.preventDefault(); }, true);          // mantener el dedo no abre «guardar imagen»
  G.addEventListener('scroll', () => { if (!g || !g.activo) { if (globo && globo.style.display === 'block' && ult) apaga(true); } }, { capture: true, passive: true });
  HK.lupa = { texto, apaga: () => apaga(true), estado: () => ({ dedo: !!g, activo: !!(g && g.activo), visible: !!(globo && globo.style.display === 'block'), texto: globo ? globo.textContent : '', x: ult && ult.x, y: ult && ult.y }) };
})(window);
