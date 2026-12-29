// Hekatan Math Studio Web — la hoja: regiones de texto, ecuaciones (nodos) y deslizadores; abrir y guardar .hmath
(function (G) {
  const HK = G.HK;
  const hoja = document.getElementById('hoja');
  const reg = [];          // {t:'eq'|'txt'|'slider', ...}
  let activo = null, ultimaFila = null;

  function ptr(e, cv) { const b = cv.getBoundingClientRect(), k = b.width ? cv.offsetWidth / b.width : 1; return { x: (e.clientX - b.left) * k, y: (e.clientY - b.top) * k }; }
  function fila() { const d = document.createElement('div'); d.className = 'fila'; hoja.appendChild(d); return d; }
  function contenedor(mismaLinea) {
    if (mismaLinea && ultimaFila && ultimaFila.isConnected) return ultimaFila;
    ultimaFila = fila(); return ultimaFila;
  }
  // CELULAR (body.movil): no hay ancho para «lado = derecha»; el dibujo baja DEBAJO de sus datos (hasta el próximo título, texto «debajo» u otro dibujo). Solo mueve el DOM: el orden guardado (reg) no cambia
  function apilaDibDer() {
    if (!document.body.classList.contains('movil')) return;
    const fin = (n) => n.classList.contains('dib-der') || n.classList.contains('debajo') || !!n.querySelector(':scope > .txt.titulo');
    for (const c of [...hoja.querySelectorAll(':scope > .fila.dib-der')]) { let n = c.nextElementSibling, ult = null; while (n && !fin(n)) { ult = n; n = n.nextElementSibling; } if (ult) ult.after(c); }
  }
  function agregaTxt(texto, titulo, nivel, mismo) {
    const c = contenedor(!!mismo), d = document.createElement('div');
    d.className = 'txt' + (titulo ? ' titulo n' + (nivel || 1) : '') + (mismo ? ' lado' : ''); d.contentEditable = 'true'; d.textContent = texto; d.spellcheck = false;
    d.addEventListener('focus', () => { activo = null; redibuja(); });
    c.appendChild(d); const r = { t: 'txt', el: d, titulo: !!titulo, nivel: nivel || 1, mismo: !!mismo }; reg.push(r);
    if (mismo) alineaLado(d);
    return r;
  }
  // «Ec. (n)» y demás comentarios de la misma línea: se centran con la PRIMERA línea de la ecuación que tienen a la izquierda (no con el bloque entero, que incluye el resultado de abajo)
  function alineaLado(d) {
    const prev = d.previousElementSibling; if (!prev) return;
    const eq = prev.classList.contains('grupo') ? prev.firstElementChild : prev; if (!eq || !eq.classList.contains('eq')) return;
    d.style.alignSelf = 'flex-start';
    const ajusta = () => { const h = eq.getBoundingClientRect().height, hc = d.getBoundingClientRect().height; d.style.marginTop = Math.max(0, Math.round((h - hc) / 2)) + 'px'; };
    ajusta(); if (window.ResizeObserver) new ResizeObserver(ajusta).observe(eq);
  }
  // ---------------------------------------------------------------- ecuaciones DENTRO de un párrafo (como el WPF: texto + fórmulas en la misma línea, todo editable)
  let rangoTxt = null;          // último cursor dentro de un texto: { el, range }
  document.addEventListener('selectionchange', () => { const s = getSelection(); if (!s.rangeCount || !s.anchorNode) return; const n = s.anchorNode.nodeType === 3 ? s.anchorNode.parentElement : s.anchorNode, el = n && n.closest ? n.closest('.txt') : null; if (el && el.isContentEditable) rangoTxt = { el, range: s.getRangeAt(0).cloneRange() }; });
  document.addEventListener('mousedown', (e) => { if (e.target.closest && e.target.closest('.txt')) limpiaHuecos(); if (!e.target.closest || e.target.closest('.txt') || e.target.closest('#cinta') || e.target.closest('.menu')) return; rangoTxt = null; }, true);
  function agregaEqEnTexto(el, codigo, modo, rango) {
    const sp = document.createElement('span'); sp.className = 'ifx'; sp.contentEditable = 'false';
    if (rango && el.contains(rango.startContainer)) { rango.deleteContents(); rango.insertNode(sp); } else el.appendChild(sp);
    const r = agregaEq(codigo || '', { grupo: sp, modo: modo || 0 }); r.enTexto = true; r.spanTxt = sp; r.txtEl = el;
    r.ed.alSalir = (d) => { activo = null; redibuja(); el.focus(); const rg = document.createRange(); if (d > 0) rg.setStartAfter(sp); else rg.setStartBefore(sp); rg.collapse(true); const g = getSelection(); g.removeAllRanges(); g.addRange(rg); };          // flecha al borde de la fórmula: el cursor vuelve al texto
    r.ed.alVaciar = () => { sp.remove(); const i = reg.indexOf(r); if (i >= 0) reg.splice(i, 1); activo = null; el.focus(); resolver(); };
    return r;
  }
  function eqEnTexto(modo) {          // botones «Fórmula / Simbólica / Numérica en texto»: dentro del párrafo donde está el cursor; si no hay, una ecuación suelta
    if (rangoTxt && document.body.contains(rangoTxt.el)) {
      const r = agregaEqEnTexto(rangoTxt.el, '', modo, rangoTxt.range); rangoTxt = null; activo = r.ed; r.ed.cargar([]);
      if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); resolver(); redibuja(); return r;
    }
    return nuevaEq('', false, modo);
  }
  const esTeclado = (el) => !!(el && el.dataset && el.dataset.hkTeclado);          // campo invisible del teclado del celular (tactil.js)
  let multi = null;          // selección que cruza varias ecuaciones de la misma fila: { eds: [...] } (cada una guarda su propia selección)
  function limpiaMulti() { if (multi) { multi.eds.forEach((e) => e.quitaSel()); multi = null; } }
  function edsDeFila(cv) { const f = cv.closest('.fila'); return reg.filter((r) => r.t === 'eq' && !r.enTexto && f && f.contains(r.el)).sort((a, b) => a.ed.canvas.getBoundingClientRect().left - b.ed.canvas.getBoundingClientRect().left).map((r) => r.ed); }
  function agregaEq(codigo, o) {
    o = o || {};
    const tr = o.tras && (o.tras.el.parentElement.classList.contains('grupo') ? o.tras.el.parentElement : o.tras.el), c = o.grupo || (tr ? tr.parentElement : contenedor(o.mismaLinea)), d = document.createElement('div'); d.className = 'eq' + (o.oculto ? ' oculto' : ''); const cv = document.createElement('canvas'); d.appendChild(cv); c.appendChild(d); if (tr) tr.after(d);
    const ed = new HK.Editor(cv, { tam: 14 }); ed.alCambiar = () => { r.editado = true; if (r.huecoAuto && ed.fila.length) { r.huecoAuto = false; r.el.classList.remove('hueco'); } resolver(); const a = r.apoyo; if (a && r.el.style.left === a.left && r.el.style.marginTop === a.mt && r.el.style.top === a.tp) alineaIndicador(r, a.rx, a.ry, a.z, a.maxRelX, true, a.sube); };
    const r = { t: 'eq', ed, el: d, modo: o.modo || 0, codigo, editado: false, mismaLinea: !!o.mismaLinea, oculto: !!o.oculto };
    ed.cargar(codigo ? HK.codigoAFilas(codigo) : []);
    cv.addEventListener('mousedown', (e) => {
      if (e.button !== 0) return;
      if (HK.sug) HK.sug.oculta(); limpiaHuecos(r); const q = ptr(e, cv); activo = ed; ed.clic(q.x, q.y, e.shiftKey); redibuja(); e.preventDefault();
      if (document.activeElement && document.activeElement.blur && !esTeclado(document.activeElement)) document.activeElement.blur();          // el campo del teclado del CELULAR (tactil.js) no se suelta: el teclado sigue abierto al pasar a otra ecuación
      if (HK.tactil && HK.tactil.reciente()) HK.tactil.abre(ed);          // CELULAR: el teclado se abre YA, dentro del toque (no se espera al click, que a veces no llega si la ecuación cambia de ancho al activarse)
      limpiaMulti(); let cur = ed; const ancEd = ed, ancla0 = ed.ancla ? { fila: ed.ancla.fila, i: ed.ancla.i } : null;          // arrastrar de una ecuación a la vecina de la MISMA línea selecciona de una a otra (como el WPF); el cursor sigue al ratón
      const mueve = (ev) => {
        const o = eqEnFila(cv, ev.clientX), dest = o ? o.ed : ancEd;
        if (dest === ancEd) { if (multi) { limpiaMulti(); ancEd.ancla = ancla0; } cur = ancEd; activo = ancEd; const q1 = ptr(ev, ancEd.canvas); ancEd.arrastra(q1.x, q1.y); return; }
        const lista = edsDeFila(cv), ia = lista.indexOf(ancEd), id = lista.indexOf(dest); if (ia < 0 || id < 0) return; const dir = id > ia ? 1 : -1;
        lista.forEach((e2, k) => {
          const dentro = k >= Math.min(ia, id) && k <= Math.max(ia, id);
          if (!dentro) { e2.quitaSel(); return; }
          if (e2 === ancEd) { e2.ancla = ancla0; e2.cur = { fila: e2.fila, i: dir > 0 ? e2.fila.length : 0 }; e2.actualizaSel(); }
          else if (e2 === dest) { e2.ancla = { fila: e2.fila, i: dir > 0 ? 0 : e2.fila.length }; const q2 = ptr(ev, e2.canvas); e2.arrastra(Math.max(0, Math.min(q2.x, e2.canvas.offsetWidth)), Math.max(0, Math.min(q2.y, e2.canvas.offsetHeight))); }
          else { e2.ancla = { fila: e2.fila, i: 0 }; e2.cur = { fila: e2.fila, i: e2.fila.length }; e2.actualizaSel(); }
        });
        multi = { eds: lista.slice(Math.min(ia, id), Math.max(ia, id) + 1) }; cur = dest; activo = dest; redibuja();
      };
      const suelta = () => { document.removeEventListener('mousemove', mueve); document.removeEventListener('mouseup', suelta); };
      document.addEventListener('mousemove', mueve); document.addEventListener('mouseup', suelta);
    });
    cv.addEventListener('dblclick', (e) => { const q = ptr(e, cv); activo = ed; ed.dobleClic(q.x, q.y); redibuja(); });
    ed.alSalir = (d) => salta(r, d);
    ed.alVaciar = () => quita(r);
    ed.alUne = () => uneConAnterior(r);
    reg.push(r); return r;
  }
  function agregaSlider(nombre, min, max, valor, inc, mismo, op) {          // op: { anim, local, paso } (de «#anim fplot(…), n = a:paso:b» / «#slider …» de Hekatan LISP)
    op = op || {};
    const c = contenedor(!!mismo), d = document.createElement('div'); d.className = 'slider' + (op.anim ? ' anim' : '');
    d.innerHTML = '<span class="nom"></span><button>▶</button><input type="range"><span class="val"></span>';
    const nom = d.children[0], bt = d.children[1], rg = d.children[2], vl = d.children[3];
    nom.textContent = nombre; rg.min = min; rg.max = max; rg.step = inc || (max - min) / 100; rg.value = valor; vl.textContent = HK.fmt ? HK.fmt(parseFloat(Number(valor).toPrecision(6))) : valor;
    const r = { t: 'slider', nombre, min, max, valor, inc: inc || (max - min) / 100, el: d, anim: !!op.anim, local: !!op.local, paso: !!op.paso, solo: !!op.solo };
    if (op.anim) { bt.title = 'Reproducir / pausar la animación'; d.title = 'Animación de Hekatan LISP: ▶ recorre ' + nombre + ' de ' + min + ' a ' + max; }
    rg.addEventListener('input', () => { r.valor = parseFloat(rg.value); vl.textContent = HK.fmt(r.valor); resolver(); });
    let tm = null;
    bt.addEventListener('click', () => {
      if (tm) { clearInterval(tm); tm = null; bt.textContent = '▶'; return; }
      bt.textContent = '⏸'; let dir = 1;
      if (r.anim && parseFloat(rg.value) >= max - 1e-9) rg.value = min;          // animación: si está al final, vuelve a empezar
      tm = setInterval(() => {
        let v;
        if (r.anim) { v = parseFloat(rg.value) + parseFloat(rg.step); if (v > max + 1e-9) v = min; }          // animación (#anim de Hekatan LISP): cuadro a cuadro de min a max y vuelta al primero
        else { v = parseFloat(rg.value) + dir * parseFloat(rg.step) * 2; if (v > max) { v = max; dir = -1; } if (v < min) { v = min; dir = 1; } }
        rg.value = v; r.valor = parseFloat(rg.value); vl.textContent = HK.fmt(r.valor); resolver();
      }, r.anim ? 140 : 60);
    });
    r.para = () => { if (tm) { clearInterval(tm); tm = null; bt.textContent = '▶'; } };
    c.appendChild(d); reg.push(r); return r;
  }
  // bloque CAD: código AutoLISP del motor (linea, rect, circulo…) arriba, el dibujo (SVG) abajo; se baja como .lsp (AutoCAD) o DXF
  function agregaRaw(texto, oculto, mismo) {          // bloque de Hekatan LISP guardado TAL CUAL (directivas que los nodos no dibujan): se edita como texto
    const c = contenedor(!!mismo), d = document.createElement('div'); d.className = 'raw' + (oculto ? ' oculto' : '');
    d.innerHTML = '<div class="raw-bar"><b>Código de Hekatan LISP</b><span>Math Studio todavía no dibuja esta parte; se guarda tal cual. Para verla: «λ Abrir en Hekatan LISP» (arriba)</span></div>';
    const ta = document.createElement('textarea'); ta.spellcheck = false; ta.value = texto; ta.rows = Math.min(14, Math.max(2, texto.split('\n').length)); d.appendChild(ta); c.appendChild(d);
    const r = { t: 'raw', el: d, ta, oculto: !!oculto }; reg.push(r);
    if (/^\s*#(voz|modo|salto|salto_pagina|pagebreak)\b/.test(texto)) d.classList.add('oculto');          // narración y avisos para Hekatan LISP: no se dibujan (se guardan; se ven con «Ver ocultos»)
    if (HK.graf3 && HK.graf3.es(texto)) {          // #contourf/#map, #surf, #tabla, #modelo3d: se dibujan AQUÍ con los valores de la hoja (graficos3.js, mismos scripts que Hekatan LISP)
      d.classList.add('dib'); d.querySelector('.raw-bar').innerHTML = '<b>Gráfica</b><span>de Hekatan LISP · con los valores de la hoja</span><button type="button" class="dib-cod" title="Mostrar / ocultar el código">‹› código</button>';
      const vista = document.createElement('div'); vista.className = 'dib-vista'; d.insertBefore(vista, ta); ta.style.display = 'none';
      d.querySelector('.dib-cod').addEventListener('click', () => { ta.style.display = ta.style.display === 'none' ? '' : 'none'; });
      // PEREZOSO: la gráfica se calcula y se dibuja cuando llega a la vista (con 400 px de adelanto). Una hoja FEM trae varias y juntas
      // bloqueaban la pestaña ~2-3 s al abrir (en un equipo cargado parecía colgada); así se ve la hoja enseguida y cada gráfica aparece al llegar.
      vista.style.minHeight = '140px'; let pend = true;
      const pintar = () => { pend = false; vista.style.minHeight = ''; try { HK.graf3.pinta(vista, ta.value); } catch (e) { vista.innerHTML = '<div class="hk-dib-err">⚠ ' + String(e.message).replace(/&/g, '&amp;').replace(/</g, '&lt;') + '</div>'; } };
      const cerca = () => { const rc = vista.getBoundingClientRect(); return rc.bottom > -400 && rc.top < (window.innerHeight || 900) + 400; };
      if ('IntersectionObserver' in window) new IntersectionObserver((en) => { if (pend && en.some((x) => x.isIntersecting)) pintar(); }, { rootMargin: '400px 0px' }).observe(vista);
      r.vals = null; r.dibuja = () => { pend = true; if (!('IntersectionObserver' in window) || cerca()) pintar(); };
      ta.addEventListener('input', () => { clearTimeout(r.tm); r.tm = setTimeout(r.dibuja, 300); });
      return r;
    }
    if (HK.dibujo && HK.dibujo.esDibujo(texto)) {          // «#dibujo(…) … #fin»: se dibuja AQUÍ (SVG, puerto de LispDibujo.cs) con los valores de la hoja; el código queda plegado debajo
      d.classList.add('dib');
      if (/lado\s*=\s*der/i.test(texto.split(String.fromCharCode(10))[0])) c.classList.add('dib-der');          // «lado = derecha»: flota a la derecha de lo que sigue (sus datos), como en Hekatan LISP y en el WPF
      d.querySelector('.raw-bar').innerHTML = '<b>Dibujo</b><span>#dibujo de Hekatan LISP · con los valores de la hoja</span><button type="button" class="dib-cod" title="Mostrar / ocultar el código del dibujo">‹› código</button>';
      const vista = document.createElement('div'); vista.className = 'dib-vista'; d.insertBefore(vista, ta); ta.style.display = 'none';
      d.querySelector('.dib-cod').addEventListener('click', () => { ta.style.display = ta.style.display === 'none' ? '' : 'none'; });
      r.vals = null;          // variables de la hoja en el punto del bloque (las pone resolver)
      r.dibuja = () => { try { vista.innerHTML = HK.dibujo.render(ta.value, HK.dibujo.lookupDe(r.vals || (HK.entorno && HK.entorno.v) || {})); } catch (e) { vista.innerHTML = '<div class="hk-dib-err">⚠ #dibujo: ' + String(e.message).replace(/&/g, '&amp;').replace(/</g, '&lt;') + '</div>'; } };
      ta.addEventListener('input', () => { clearTimeout(r.tm); r.tm = setTimeout(r.dibuja, 200); });
      r.dibuja();
    }
    return r;
  }
  const CAD_CAB = ';; Dibujo AutoLISP (Hekatan Math Studio): cada línea agrega una entidad; abajo se dibuja.';
  function agregaCad(codigo, titulo, mismo) {
    const c = contenedor(!!mismo), d = document.createElement('div'); d.className = 'cad';
    d.innerHTML = '<div class="cad-bar"><b class="cad-tit"></b><span class="cad-msg"></span><button data-a="hcad" title="Editar este dibujo en «Dibujar» (la misma ventana de Hekatan LISP)">✏ Dibujar</button><button data-a="hcad0" title="Editor simple anterior (respaldo)">✏ simple</button><button data-a="cod" title="Mostrar / ocultar el código">‹›</button><button data-a="lsp" title="Bajar como AutoLISP (.lsp) para AutoCAD">.lsp</button><button data-a="dxf" title="Bajar como DXF">DXF</button></div><textarea spellcheck="false"></textarea><div class="cad-vista"></div><div class="cad-pie">Guardar dibujo como <button data-a="dwg" title="Guardar como DWG (AutoCAD 2018), igual que el WPF">DWG</button></div>';
    d.querySelector('.cad-tit').textContent = titulo || 'CAD · AutoLISP';
    const ta = d.querySelector('textarea'), vista = d.querySelector('.cad-vista'), msg = d.querySelector('.cad-msg');
    const r = { t: 'cad', el: d, ta, ents: [], titulo: titulo || '' };
    ta.value = codigo; ta.style.display = 'none';          // como el WPF: se ve el dibujo; el código se muestra con el botón ‹›
    r.dibuja = () => {
      ta.rows = Math.max(3, Math.min(14, ta.value.split('\n').length + 1));
      const o = HK.cad.ejecuta(ta.value); if (!o.error) r.ents = o.ents;
      let esc = ''; if (!o.error) { let x0 = Infinity, x1 = -Infinity; for (const e of r.ents) for (const g of e) if ((g.c === 10 || g.c === 11) && g.r && isFinite(+g.r[0])) { x0 = Math.min(x0, +g.r[0]); x1 = Math.max(x1, +g.r[0]); } if (x1 > x0) { const N = [10, 20, 25, 50, 75, 100, 150, 200, 250, 500, 1000].reduce((p, q) => Math.abs(q - (x1 - x0) * 1000 / (300 * 0.2646)) < Math.abs(p - (x1 - x0) * 1000 / (300 * 0.2646)) ? q : p); esc = ' · Esc. 1:' + N + ' · geometría en m'; } }
      msg.textContent = o.error ? '⚠ ' + o.error : r.ents.length + (r.ents.length === 1 ? ' entidad' : ' entidades') + esc; msg.classList.toggle('mal', !!o.error);
      if (!o.error) vista.innerHTML = HK.cad.aSvg(r.ents, Math.max(220, Math.min(440, ((document.getElementById('hoja') || document.documentElement).clientWidth || 440) - 34)));          // celular: el dibujo a lo ancho de la hoja (a 440 salía cortado a la derecha)
      if (o.cargando) setTimeout(r.dibuja, 400);
    };
    // cotas editables como en Hekatan CAD: doble clic en el número = nueva medida; arrastrar las manijas azules = mover los puntos medidos o la línea de cota
    const aplica = (k, ch) => { const n = HK.cad.editaCota(ta.value, k, ch); if (n == null) { msg.textContent = '⚠ esa cota usa expresiones: edítala en el código ‹›'; return false; } ta.value = n; r.dibuja(); return true; };
    const num2 = (s) => s.split(',').map(Number);
    vista.addEventListener('dblclick', (e) => {
      const t = e.target.closest && e.target.closest('.cota-t'); if (!t) return;
      const g = t.closest('.hk-cota'), k = +g.dataset.k, A = num2(g.dataset.a), B = num2(g.dataset.b), L = Math.hypot(B[0] - A[0], B[1] - A[1]);
      const rc = t.getBoundingClientRect(), vr = vista.getBoundingClientRect(), inp = document.createElement('input');
      inp.value = String(+L.toFixed(4)); inp.className = 'cota-inp'; inp.style.left = (rc.left - vr.left + rc.width / 2 - 34) + 'px'; inp.style.top = (rc.top - vr.top - 4) + 'px';
      vista.style.position = 'relative'; vista.appendChild(inp); inp.focus(); inp.select();
      let hecho = false; const fin = (ok) => { if (hecho) return; hecho = true; const v = parseFloat(inp.value.replace(',', '.')); inp.remove(); if (ok && isFinite(v) && v > 0) aplica(k, { medida: v }); };
      inp.addEventListener('keydown', (ev) => { ev.stopPropagation(); if (ev.key === 'Enter') fin(true); else if (ev.key === 'Escape') fin(false); });
      inp.addEventListener('blur', () => fin(true));
    });
    vista.addEventListener('mousedown', (e) => {
      const h = e.target.closest && e.target.closest('.h'); if (!h) return; e.preventDefault();
      const g = h.closest('.hk-cota'), k = +g.dataset.k, p = h.dataset.p, A = num2(g.dataset.a), B = num2(g.dataset.b), s0 = +g.dataset.s;
      const L = Math.hypot(B[0] - A[0], B[1] - A[1]) || 1, nx = -(B[1] - A[1]) / L, ny = (B[0] - A[0]) / L;
      const mundo = (ev) => {          // píxel → coordenada del dibujo (inversa de aSvg)
        const sv = vista.querySelector('svg'), [x0, y0, s, alto, M] = sv.dataset.g.split(',').map(Number), rc = sv.getBoundingClientRect(), f = rc.width / +sv.getAttribute('width');
        return [x0 + ((ev.clientX - rc.left) / f - M) / s, y0 + (alto - M - (ev.clientY - rc.top) / f) / s];
      };
      let sepCod = null;          // :sep del código al empezar el arrastre (relación fija con la distancia real)
      { const re = /\(cota\b/g; let m, n = 0; while ((m = re.exec(ta.value))) { if (n++ === k) { const mm = /:sep\s+(-?\d+(?:\.\d+)?)/.exec(ta.value.slice(m.index)); if (mm) sepCod = +mm[1]; break; } } }
      const q = (v) => Math.round(v * 100) / 100;          // se pega a 1 cm del dibujo
      const mueve = (ev) => {
        const w = mundo(ev);
        if (p === 's') { const sn = (w[0] - A[0]) * nx + (w[1] - A[1]) * ny; aplica(k, { sep: q(sepCod != null && Math.abs(s0) > 1e-9 ? sepCod * sn / s0 : sn) }); }
        else aplica(k, { [p]: [q(w[0]), q(w[1])] });
      };
      const suelta = () => { document.removeEventListener('mousemove', mueve); document.removeEventListener('mouseup', suelta); };
      document.addEventListener('mousemove', mueve); document.addEventListener('mouseup', suelta);
    });
    ta.addEventListener('input', () => { clearTimeout(r.tm); r.tm = setTimeout(r.dibuja, 200); if (HK.sug) HK.sug.enTextarea(ta); });
    ta.addEventListener('keydown', (e) => { if (HK.sug && HK.sug.tecla(e)) { e.preventDefault(); e.stopPropagation(); } });
    ta.addEventListener('blur', () => { if (HK.sug) setTimeout(HK.sug.oculta, 150); });
    ta.addEventListener('focus', () => { activo = null; redibuja(); });
    d.addEventListener('click', (e) => {
      const a = e.target.dataset && e.target.dataset.a; if (!a) return;
      if (a === 'hcad') HK.cadReal.abre(r);
      else if (a === 'hcad0') HK.cadEditor.abre(r);
      else if (a === 'cod') ta.style.display = ta.style.display === 'none' ? '' : 'none';
      else if (a === 'lsp') HK.cad.baja('dibujo.lsp', HK.cad.aLsp(r.ents, 'dibujo'), 'text/plain');
      else if (a === 'dwg') HK.cad.bajaDwg(r.ents).then((n) => { const m = d.querySelector('.cad-msg'); if (m) m.textContent = 'DWG guardado (' + n + ' bytes)'; }).catch((x) => { const m = d.querySelector('.cad-msg'); if (m) m.textContent = 'DWG: ' + x.message; });
      else HK.cad.baja('dibujo.dxf', HK.cad.aDxf(r.ents), 'application/dxf');
    });
    c.appendChild(d); reg.push(r); r.dibuja(); return r;
  }
  function limpia() { hoja.innerHTML = ''; reg.length = 0; activo = null; ultimaFila = null; numHoja = false; }

  // ---------------------------------------------------------------- gráficas: fplot(f1, f2, …, [a,b])  (la expresión escrita directamente, como en Hekatan LISP)
  const PAL = ['#3a62d9', '#f2792f', '#2e9e4f', '#c13c6b', '#7b57c9', '#1b9aaa'];
  /** curvas(xs, y1, y2, …, "nombre1", "nombre2", …, "título", "eje x", "eje y"): series ya calculadas en la hoja, como en el escritorio. Misma gráfica que fplot. */
  function curvas(args, env) {
    const txt = args.filter((a) => a.t === 'str').map((a) => a.s), num = args.filter((a) => a.t !== 'str'), vec = (a) => { const v = HK.evalua(a, env); return HK.M && HK.M.esM(v) ? Array.from(v.a, Number) : [Number(v)]; };
    if (num.length < 2) throw new Error('curvas: faltan los valores de y');
    const xs = vec(num[0]), ys = num.slice(1).map(vec); ys.forEach((y) => { if (y.length !== xs.length) throw new Error('curvas: x tiene ' + xs.length + ' valores e y tiene ' + y.length); });
    return { xs, ys, nombres: ys.map((_, k) => txt[k] || (num[k + 1].t === 'id' ? num[k + 1].n : 'f' + (k + 1))), pts: [], series: [], eje: txt[ys.length + 1] || 'x' };
  }
  function fplot(args, env) {
    let lo = -1, hi = 1; args = args.slice();
    const num = (a) => HK.evalua(a, env);
    const ult = args[args.length - 1];
    const par = ((q) => q && ((q.t === 'vec' && q.items.length === 2) ? q.items : (q.t === 'mat' && q.rows.length === 2 && q.rows.every((f) => f.length === 1)) ? [q.rows[0][0], q.rows[1][0]] : null));          // rango [a, b]: fila de la web o columna [a; b] del .lisp (vectoresColumna)
    if (par(ult)) { lo = num(par(ult)[0]); hi = num(par(ult)[1]); args.pop(); }
    else if (args.length >= 3) { hi = num(args.pop()); lo = num(args.pop()); }
    const n = 200, xs = Array.from({ length: n + 1 }, (_, i) => lo + (hi - lo) * i / n), ys = [], nombres = [], pts = [], series = [];
    args = args.filter((a) => {          // puntos([x, y; x, y]): marcas (como «puntos = [x y]» de Hekatan LISP), no una curva
      if (!(a.t === 'call' && a.f === 'puntos' && a.args.length === 1)) return true;
      const v = num(a.args[0]), q = HK.M && HK.M.esM(v) ? v : null;
      if (q) { const c = q.c >= 2 ? q.c : 2, r = q.c >= 2 ? q.r : q.a.length / 2; for (let i = 0; i < r; i++) pts.push([+q.a[i * c], +q.a[i * c + 1]]); }
      return false;
    });
    let eje = 'x';          // variable del eje: «x», o la única letra libre de la fórmula (ξ, n, t…), como Hekatan LISP
    for (const a of args) {
      const ex = a.t === 'bin' && a.op === '==' ? a.b : a; if (ex.t === 'mat' || ex.t === 'vec') continue;
      const prueba = (v) => HK.evalua(ex, { v: Object.assign({}, env.v, { [v]: (lo + hi) / 2 }), f: env.f, l: env.l });
      try { prueba('x'); } catch (e) { const m = /^indef:(.+)$/.exec(e.message); if (m && /^[a-zα-ω]$/.test(m[1]) && m[1] !== 'x') { try { prueba(m[1]); eje = m[1]; } catch (e2) { /* faltan más letras: queda el aviso de siempre */ } } }
      if (eje !== 'x') break;
    }
    args.forEach((a, k) => {
      let ex = a, nom = 'f' + (k + 1);
      if (a.t === 'bin' && a.op === '==') { ex = a.b; if (a.a.t === 'id') nom = a.a.n; }          // «ec_1 == 5 − 2x»: la curva se llama ec_1 (leyenda), como Hekatan LISP
      if (ex.t === 'mat' && ex.rows.every((f) => f.length === 2) || ex.t === 'vec' && ex.items.length === 2) {          // «SAP2000 = [x y; x y]» de Hekatan LISP: la serie escrita en la propia gráfica
        series.push({ nom, p: (ex.rows || [ex.items]).map((f) => f.map((q) => +num(q))), col: k }); return; }
      if (ex.t === 'id' && ex.n !== 'x') {          // «Q4 = P_q4» con P_q4 una matriz N×2 calculada en la hoja: SERIE de puntos (x, y), no una curva (HojaNumerica.EsSerieCalculada de Hekatan LISP)
        let v = null; try { v = num(ex); } catch (e) { v = null; }
        if (v && HK.M && HK.M.esM(v) && v.c === 2 && v.r >= 1) { const p = []; for (let i = 0; i < v.r; i++) p.push([+v.a[2 * i], +v.a[2 * i + 1]]); series.push({ nom, p, col: k }); return; }
      }
      ys.push(xs.map((x) => { try { return HK.evalua(ex, { v: Object.assign({}, env.v, { [eje]: x }), f: env.f, l: env.l }); } catch (e) { if (/^indef:x?$/.test(e.message) === false && k === 0 && x === lo) throw e; return NaN; } }));
      nombres.push(nom);
    });
    return { xs, ys, nombres, pts, series, eje };
  }
  // fmapa(f(x,y), [x0,x1], [y0,y1])  y  fsuperficie(f(x,y), [x0,x1], [y0,y1], az, el)
  function malla2(args, env) {
    const num = (a) => HK.evalua(a, env); const par = ((q) => q && ((q.t === 'vec' && q.items.length === 2) ? q.items : (q.t === 'mat' && q.rows.length === 2 && q.rows.every((f) => f.length === 1)) ? [q.rows[0][0], q.rows[1][0]] : null)); let rg = args.filter((a) => par(a)).map((a) => par(a).map(num)), extra;          // rango [a, b] o [a; b] (del .lisp)
    if (rg.length >= 2) extra = args.slice(1).filter((a) => !par(a)).map(num);
    else if (args.length >= 5) { const v = args.slice(1).map(num); rg = [[v[0], v[1]], [v[2], v[3]]]; extra = v.slice(4); }          // fsuperficie(f, x0, x1, y0, y1, az, el)  como en WPF
    else throw new Error('fmapa(f(x,y), [x0,x1], [y0,y1])   o   fmapa(f(x,y), x0, x1, y0, y1)');
    const n = 32, f = args[0], z = [];
    let mn = Infinity, mx = -Infinity;
    for (let i = 0; i <= n; i++) { z.push([]); for (let j = 0; j <= n; j++) { const x = rg[0][0] + (rg[0][1] - rg[0][0]) * i / n, y = rg[1][0] + (rg[1][1] - rg[1][0]) * j / n; let v; try { v = num2(f, env, x, y); } catch (e) { v = NaN; } z[i].push(v); if (isFinite(v)) { mn = Math.min(mn, v); mx = Math.max(mx, v); } } }
    if (!isFinite(mn)) throw new Error('la función no se pudo evaluar en el dominio'); if (mx - mn < 1e-12) mx = mn + 1;
    return { z, n, rg, mn, mx, az: extra.length ? extra[0] : -32, el: extra.length > 1 ? extra[1] : 38 };
  }
  function soloIntegral(e) {          // ¿las únicas funciones simbólicas del árbol son integral(f, v, a, b)?
    let ok = true;
    (function rec(n) { if (!ok || !n || typeof n !== 'object') return; if (n.t === 'call' && HK.SIMBOLICAS.has(n.f) && !(n.f === 'integral' && n.args.length === 4)) { ok = false; return; } for (const k in n) rec(n[k]); })(e);
    return ok;
  }
  function mapaMatriz(args, env) {
    const M = HK.evalua(args[0], env); if (!HK.M.esM(M) || M.r < 2 || M.c < 2) throw new Error('mapa(M [, a, b]): M debe ser una matriz de al menos 2×2');
    const a = args.length === 3 ? HK.evalua(args[1], env) : M.r - 1, b = args.length === 3 ? HK.evalua(args[2], env) : M.c - 1, n = 32, z = []; let mn = Infinity, mx = -Infinity;
    const g = (u, v) => { const i = Math.min(M.r - 2, Math.floor(u)), j = Math.min(M.c - 2, Math.floor(v)), p = u - i, q = v - j; return M.g(i, j) * (1 - p) * (1 - q) + M.g(i + 1, j) * p * (1 - q) + M.g(i, j + 1) * (1 - p) * q + M.g(i + 1, j + 1) * p * q; };
    for (let i = 0; i <= n; i++) { z.push([]); for (let j = 0; j <= n; j++) { const v = g((M.r - 1) * i / n, (M.c - 1) * j / n); z[i].push(v); if (isFinite(v)) { mn = Math.min(mn, v); mx = Math.max(mx, v); } } }
    { let am = -Infinity, ai = 0, aj = 0; for (let i = 0; i < M.r; i++) for (let j = 0; j < M.c; j++) if (M.g(i, j) > am) { am = M.g(i, j); ai = i; aj = j; } mn = Math.min(mn, ...M.a); mx = Math.max(mx, am); var maxPos = [ai / (M.r - 1), aj / (M.c - 1)]; }
    if (mx - mn < 1e-12) mx = mn + 1; return { z, n, rg: [[0, a], [0, b]], mn, mx, az: -37, el: 30, maxPos };
  }
  function num2(f, env, x, y) { return HK.evalua(f, { v: Object.assign({}, env.v, { x, y }), f: env.f, l: env.l }); }
  function jet(t) { t = Math.max(0, Math.min(1, t)); const r = Math.max(0, Math.min(1, 1.5 - Math.abs(4 * t - 3))), g = Math.max(0, Math.min(1, 1.5 - Math.abs(4 * t - 2))), b = Math.max(0, Math.min(1, 1.5 - Math.abs(4 * t - 1))); return [r, g, b].map((q) => Math.round(255 * q)); }
  function paso(rango, n) { const b = rango / n, e = Math.pow(10, Math.floor(Math.log10(b))), f = b / e; return (f <= 1 ? 1 : f <= 2 ? 2 : f <= 5 ? 5 : 10) * e; }          // paso «redondo» 1·2·5 ×10ⁿ
  const marcaTxt = (v) => HK.fmt(parseFloat(v.toPrecision(6)));
  function dibujaMalla(r) {
    const g = r.graf, cv = r.gel, dpr = window.devicePixelRatio || 1, W = r.gw ? Math.max(180, Math.min((r.el.parentElement || r.el).clientWidth - 16, r.gw)) : (g.tipo === 'mapa' && r.el.parentElement && r.el.parentElement.children.length === 1 ? Math.min(r.el.parentElement.clientWidth - 24, 390) : Math.min(r.el.clientWidth - 8, 460)); let H = r.gh || 300;          // un mapa solo en su fila ocupa un ancho como el del WPF
    if (r.gw) r.el.style.flex = '0 0 ' + (W + 8) + 'px';          // el tamaño elegido nunca pasa del ancho de la fila (margen)
    if (g.tipo === 'mapa') H = Math.max(60, Math.min(W - 136, r.gh ? r.gh - 42 : 258)) + 42;          // alto justo: sin franja blanca abajo
    cv.width = W * dpr; cv.height = H * dpr; cv.style.width = W + 'px'; cv.style.height = H + 'px'; cv.style.margin = '4px 0 6px 6px';
    const c = cv.getContext('2d'); c.setTransform(dpr, 0, 0, dpr, 0, 0); c.fillStyle = '#fff'; c.fillRect(0, 0, W, H);
    const d = g.d, n = d.n, col = (v) => { const q = jet(1 - (v - d.mn) / (d.mx - d.mn)); return 'rgb(' + q.join(',') + ')'; };
    if (g.tipo === 'mapa') {
      const Lm = 44, T = 12, lado = Math.min(W - Lm - 92, H - T - 30), w = lado, h = lado, N = 96; r.hv = { k: 'mapa', Lm, T, w, h, d, n };          // el mapa es cuadrado y se interpola (suave) como en el WPF
      const zz = (u, v) => { const x = u * n, y = v * n, i = Math.min(n - 1, Math.floor(x)), j = Math.min(n - 1, Math.floor(y)), p = x - i, q = y - j; return d.z[i][j] * (1 - p) * (1 - q) + d.z[i + 1][j] * p * (1 - q) + d.z[i][j + 1] * (1 - p) * q + d.z[i + 1][j + 1] * p * q; };
      const cw = w / N; for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) { c.fillStyle = col(zz((i + .5) / N, (j + .5) / N)); c.fillRect(Lm + i * cw, T + h - (j + 1) * cw, cw + .6, cw + .6); }
      const nivel = paso(d.mx - d.mn, 8); c.strokeStyle = '#0006'; c.lineWidth = .8;          // curvas de nivel
      for (let lv = Math.ceil(d.mn / nivel + 1e-9) * nivel; lv < d.mx - 1e-9; lv += nivel) { c.beginPath(); for (let i = 0; i < N; i++) for (let j = 0; j < N; j++) { const a = zz(i / N, j / N), b = zz((i + 1) / N, j / N), e = zz(i / N, (j + 1) / N), X0 = Lm + i * cw, Y0 = T + h - j * cw; if ((a - lv) * (b - lv) < 0) { const t = (lv - a) / (b - a); c.moveTo(X0 + t * cw, Y0); c.lineTo(X0 + t * cw, Y0 - cw * .5); } if ((a - lv) * (e - lv) < 0) { const t = (lv - a) / (e - a); c.moveTo(X0, Y0 - t * cw); c.lineTo(X0 + cw * .5, Y0 - t * cw); } } c.stroke(); }
      let bi = 0, bj = 0, bm = -Infinity; for (let i = 0; i <= n; i++) for (let j = 0; j <= n; j++) if (d.z[i][j] > bm) { bm = d.z[i][j]; bi = i; bj = j; }
      { const mp = d.maxPos || [bi / n, bj / n], mx0 = Lm + mp[0] * w, my0 = T + h - mp[1] * h; if (d.maxPos) bm = d.mx; c.strokeStyle = '#000'; c.lineWidth = 1.2; c.beginPath(); c.arc(mx0, my0, 5, 0, 7); c.stroke(); c.beginPath(); c.arc(mx0, my0, 2, 0, 7); c.stroke(); c.font = '11px sans-serif'; const tx = 'máx ' + marcaTxt(bm), tw = c.measureText(tx).width; let lx = mx0 + 8; if (lx + tw + 6 > Lm + w) lx = mx0 - 8 - tw - 6; c.fillStyle = '#fffd'; c.fillRect(lx, my0 - 8, tw + 6, 15); c.fillStyle = '#000'; c.textAlign = 'left'; c.fillText(tx, lx + 3, my0 + 3); }          // la etiqueta nunca sale del mapa
      c.strokeStyle = '#222'; c.lineWidth = 1; c.strokeRect(Lm, T, w, h); c.fillStyle = '#444'; c.font = '11px sans-serif'; c.textAlign = 'center';
      for (let k = 0; k <= 2; k++) { c.fillText(marcaTxt(d.rg[0][0] + (d.rg[0][1] - d.rg[0][0]) * k / 2), Lm + w * k / 2, T + h + 14); c.textAlign = 'right'; c.fillText(marcaTxt(d.rg[1][0] + (d.rg[1][1] - d.rg[1][0]) * k / 2), Lm - 4, T + h - h * k / 2 + 4); c.textAlign = 'center'; }
      const bx = Lm + w + 22; for (let i = 0; i < 80; i++) { c.fillStyle = col(d.mn + (d.mx - d.mn) * (1 - i / 79)); c.fillRect(bx, T + i * h / 80, 14, h / 80 + 1); }
      c.strokeStyle = '#222'; c.strokeRect(bx, T, 14, h); const pc = paso(d.mx - d.mn, 5); c.fillStyle = '#444'; c.textAlign = 'left';
      for (let v = Math.ceil(d.mn / pc - 1e-9) * pc; v <= d.mx + 1e-9; v += pc) { const yy = T + h - (v - d.mn) / (d.mx - d.mn) * h; c.beginPath(); c.moveTo(bx + 14, yy); c.lineTo(bx + 18, yy); c.stroke(); c.fillText(marcaTxt(v), bx + 21, yy + 4); }
    } else {
      const ob = r.orb || (r.orb = { az: 0, el: 0, z: 1 }); const az = (d.az + ob.az) * Math.PI / 180, el = Math.max(-89, Math.min(89, d.el + ob.el)) * Math.PI / 180, pts = [], sx = W * .44, sy = H * .50, esc = Math.min(W, H) * .21 * ob.z;
      const P = (i, j) => { const x = (i / n - .5) * 2, y = (j / n - .5) * 2, z = ((d.z[i][j] - d.mn) / (d.mx - d.mn) - .5) * 1.1; const x1 = x * Math.cos(az) - y * Math.sin(az), y1 = x * Math.sin(az) + y * Math.cos(az); return { X: sx + x1 * esc, Y: sy - (y1 * Math.sin(el) + z * Math.cos(el) * 1.3) * esc, D: y1 * Math.cos(el) }; };
      r.hv = { k: 'sup', P, n, d }; const quads = []; for (let i = 0; i < n; i++) for (let j = 0; j < n; j++) { const a = P(i, j), b = P(i + 1, j), c2 = P(i + 1, j + 1), d2 = P(i, j + 1); quads.push({ p: [a, b, c2, d2], D: (a.D + b.D + c2.D + d2.D) / 4, v: (d.z[i][j] + d.z[i + 1][j] + d.z[i + 1][j + 1] + d.z[i][j + 1]) / 4 }); }
      quads.sort((p, q) => q.D - p.D); c.lineWidth = .4;
      quads.forEach((q) => { c.beginPath(); c.moveTo(q.p[0].X, q.p[0].Y); for (let k = 1; k < 4; k++) c.lineTo(q.p[k].X, q.p[k].Y); c.closePath(); c.fillStyle = col(q.v); c.fill(); c.strokeStyle = '#0003'; c.stroke(); });
      { const bx = W - 38, T0 = 20, hh = H * .55, pc = paso(d.mx - d.mn, 5); for (let i = 0; i < 70; i++) { c.fillStyle = col(d.mn + (d.mx - d.mn) * (1 - i / 69)); c.fillRect(bx, T0 + i * hh / 70, 12, hh / 70 + 1); }          // barra de color con marcas redondas
        c.strokeStyle = '#222'; c.lineWidth = 1; c.strokeRect(bx, T0, 12, hh); c.fillStyle = '#444'; c.font = '10px sans-serif'; c.textAlign = 'right';
        for (let v = Math.ceil(d.mn / pc - 1e-9) * pc; v <= d.mx + 1e-9; v += pc) { const yy = T0 + hh - (v - d.mn) / (d.mx - d.mn) * hh; c.beginPath(); c.moveTo(bx - 3, yy); c.lineTo(bx, yy); c.stroke(); c.fillText(marcaTxt(v), bx - 5, yy + 3); } }
      c.fillStyle = '#444'; c.font = '11px sans-serif'; c.textAlign = 'left'; c.fillText('x de ' + HK.fmt(d.rg[0][0]) + ' a ' + HK.fmt(d.rg[0][1]) + ', y de ' + HK.fmt(d.rg[1][0]) + ' a ' + HK.fmt(d.rg[1][1]) + ', z de ' + HK.fmt(d.mn) + ' a ' + HK.fmt(d.mx), 8, H - 8);
    }
    c.fillStyle = '#888'; c.beginPath(); c.moveTo(W - 2, H - 12); c.lineTo(W - 2, H - 2); c.lineTo(W - 12, H - 2); c.closePath(); c.fill();          // asa: arrastrar para cambiar el tamaño
  }

  // ---------------------------------------------------------------- hover de las gráficas (como el WPF): globo con los valores bajo el cursor
  const fv = (v) => marcaTxt(v);
  function globo(c, lineas, x, y, W, H) {
    if (HK.lupa && HK.lupa.texto(lineas)) return;          // con el dedo el globo va ENCIMA del dedo (lupa.js), no aquí debajo
    c.font = '11px sans-serif'; const w = Math.max(...lineas.map((t) => c.measureText(t).width)) + 12, h = lineas.length * 15 + 8;
    let gx = x + 12, gy = y + 12; if (gx + w > W - 2) gx = x - 12 - w; if (gy + h > H - 2) gy = y - 12 - h; gx = Math.max(2, gx); gy = Math.max(2, gy);
    c.fillStyle = 'rgba(255,255,255,.92)'; c.strokeStyle = '#555'; c.lineWidth = 1; c.beginPath(); c.rect(gx, gy, w, h); c.fill(); c.stroke();
    c.fillStyle = '#111'; c.textAlign = 'left'; lineas.forEach((t, i) => c.fillText(t, gx + 6, gy + 15 + i * 15));
  }
  function limpiaHover(r) { if (r.hov) { const c = r.hov.getContext('2d'); c.setTransform(1, 0, 0, 1, 0, 0); c.clearRect(0, 0, r.hov.width, r.hov.height); } r.hoverTxt = null; }
  function hover(r, e) {
    const hv = r.hv, cv = r.gel; if (!hv || !cv) return;
    if (!r.hov) { r.hov = document.createElement('canvas'); r.hov.className = 'ghov'; r.el.appendChild(r.hov); }
    const b = cv.getBoundingClientRect(), k = b.width ? cv.offsetWidth / b.width : 1, px = (e.clientX - b.left) * k, py = (e.clientY - b.top) * k, W = cv.offsetWidth, H = cv.offsetHeight, dpr = window.devicePixelRatio || 1, o = r.hov;
    o.style.left = cv.offsetLeft + 'px'; o.style.top = cv.offsetTop + 'px'; o.style.width = W + 'px'; o.style.height = H + 'px';
    if (o.width !== Math.round(W * dpr) || o.height !== Math.round(H * dpr)) { o.width = Math.round(W * dpr); o.height = Math.round(H * dpr); }
    const c = o.getContext('2d'); c.setTransform(dpr, 0, 0, dpr, 0, 0); c.clearRect(0, 0, W, H); r.hoverTxt = null;
    if (hv.k === 'curvas') {
      const { L, T, w, h, mn, mx, x0, x1, g } = hv; if (px < L || px > L + w || py < T || py > T + h) return;
      const xv = x0 + (px - L) / w * (x1 - x0); let ik = 0; for (let i = 1; i < g.xs.length; i++) if (Math.abs(g.xs[i] - xv) < Math.abs(g.xs[ik] - xv)) ik = i;
      const X = L + (g.xs[ik] - x0) / (x1 - x0) * w, lin = [(g.eje || 'x') + ' = ' + fv(g.xs[ik])];
      c.strokeStyle = 'rgba(20,20,20,.65)'; c.setLineDash([4, 3]); c.beginPath(); c.moveTo(X, T); c.lineTo(X, T + h); c.stroke(); c.setLineDash([]);
      g.ys.forEach((ys, s) => { const v = ys[ik]; if (!isFinite(v)) return; lin.push((g.nombres[s] || 'serie ' + (s + 1)) + ' = ' + fv(v)); c.fillStyle = PAL[s % PAL.length]; c.strokeStyle = '#fff'; c.lineWidth = 1.5; c.beginPath(); c.arc(X, T + h - (v - mn) / (mx - mn) * h, 4.5, 0, 7); c.fill(); c.stroke(); });
      (g.series || []).forEach((s) => {          // series de datos: el valor en la x del cursor sobre la polilínea (interpolado en el tramo que la contiene; si la curva pasa varias veces, el tramo más cercano al cursor) o el punto más cercano
        const Yp = (y) => T + h - (y - mn) / (mx - mn) * h, xc = g.xs[ik]; let best = null;
        for (let i = 0; i + 1 < s.p.length; i++) { const a = s.p[i], b = s.p[i + 1]; if (![a[0], a[1], b[0], b[1]].every(isFinite) || a[0] === b[0]) continue; if ((xc - a[0]) * (xc - b[0]) > 0) continue; const y = a[1] + (b[1] - a[1]) * (xc - a[0]) / (b[0] - a[0]), d = Math.abs(Yp(y) - py); if (!best || d < best.d) best = { y, d }; }
        if (!best) { const pp = s.p.filter((p) => isFinite(p[0]) && isFinite(p[1])); if (!pp.length) return; let q = pp[0]; for (const p of pp) if (Math.abs(p[0] - xc) < Math.abs(q[0] - xc)) q = p; if (Math.abs(q[0] - xc) > (x1 - x0) * 0.02) return; best = { y: q[1] }; }
        lin.push(s.nom + ' = ' + fv(best.y)); c.fillStyle = PAL[s.col % PAL.length]; c.strokeStyle = '#fff'; c.lineWidth = 1.5; c.beginPath(); c.arc(X, Yp(best.y), 4.5, 0, 7); c.fill(); c.stroke();
      });
      globo(c, lin, X, py, W, H); r.hoverTxt = lin.join(' | ');
    } else if (hv.k === 'mapa') {
      const { Lm, T, w, h, d, n } = hv; if (px < Lm || px > Lm + w || py < T || py > T + h) return;
      const u = (px - Lm) / w, v = 1 - (py - T) / h, x = u * n, y = v * n, i = Math.min(n - 1, Math.floor(x)), j = Math.min(n - 1, Math.floor(y)), p = x - i, q = y - j;
      const z = d.z[i][j] * (1 - p) * (1 - q) + d.z[i + 1][j] * p * (1 - q) + d.z[i][j + 1] * (1 - p) * q + d.z[i + 1][j + 1] * p * q;
      c.strokeStyle = 'rgba(0,0,0,.7)'; c.lineWidth = 1; c.beginPath(); c.moveTo(Lm, py); c.lineTo(Lm + w, py); c.moveTo(px, T); c.lineTo(px, T + h); c.stroke();
      const lin = ['x = ' + fv(d.rg[0][0] + u * (d.rg[0][1] - d.rg[0][0])) + '   y = ' + fv(d.rg[1][0] + v * (d.rg[1][1] - d.rg[1][0])), 'valor = ' + fv(z)];
      globo(c, lin, px, py, W, H); r.hoverTxt = lin.join(' | ');
    } else if (hv.k === 'sup') {
      const { P, n, d } = hv; let mi = 0, mj = 0, md = 1e18, mp = null;
      for (let i = 0; i <= n; i++) for (let j = 0; j <= n; j++) { const q = P(i, j), dd = (q.X - px) * (q.X - px) + (q.Y - py) * (q.Y - py); if (dd < md) { md = dd; mi = i; mj = j; mp = q; } }
      if (!mp || md > 14 * 14) return;
      c.lineWidth = 2.4; c.strokeStyle = '#000'; c.beginPath(); c.arc(mp.X, mp.Y, 5, 0, 7); c.stroke(); c.lineWidth = 1.1; c.strokeStyle = '#fff'; c.beginPath(); c.arc(mp.X, mp.Y, 5, 0, 7); c.stroke();
      const lin = ['x = ' + fv(d.rg[0][0] + mi / n * (d.rg[0][1] - d.rg[0][0])) + '   y = ' + fv(d.rg[1][0] + mj / n * (d.rg[1][1] - d.rg[1][0])), 'valor = ' + fv(d.z[mi][mj])];
      globo(c, lin, mp.X, mp.Y, W, H); r.hoverTxt = lin.join(' | ');
    }
  }
  // marca de agarre en la esquina inferior derecha de toda gráfica: arrastrándola cambian el ancho y el alto
  HK.grip = (c, W, H) => { c.save(); c.strokeStyle = '#7b8699'; c.lineWidth = 1.3; for (let k = 0; k < 3; k++) { c.beginPath(); c.moveTo(W - 4 - k * 4, H - 2); c.lineTo(W - 2, H - 4 - k * 4); c.stroke(); } c.restore(); };
  // ¿marcar los puntos de una serie? Como Hekatan LISP (PlotSvg): pocas filas (≤ 30) sí; con muchas, solo si el nombre dice que son puntos o pasos (pasos_de_Newton, puntos, iteraciones…)
  function serieConMarcas(s) { return s.p.length < 2 || s.p.length <= 30 || /punto|paso|newton|iter|dato|ensayo|sap|etabs|opensees/i.test(s.nom || ''); }
  function dibujaGraf(r) {
    if (!r.graf) { r.el.classList.remove('conGraf', 'soloGraf'); if (r.gel) { r.gel.remove(); r.gel = null; } if (r.hov) { r.hov.remove(); r.hov = null; } r.hv = null; return; }
    r.el.classList.add('conGraf'); r.el.classList.toggle('soloGraf', r.ed !== activo); r.hv = null; limpiaHover(r);          // con gráfica: en una fila con otras piezas se coloca AL LADO (estilo.css)
    if (!r.gel) {
      r.gel = document.createElement('canvas'); r.gel.className = 'hk-graf'; r.el.appendChild(r.gel);
      r.gel.title = 'Arrastra la esquina inferior derecha para cambiar el ancho y el alto · en 3D: arrastra para girar, rueda para zoom, doble clic para restablecer';
      let arr = null;          // órbita de las gráficas 3D, como OrbitControls de Three.js
      r.gel.addEventListener('mousedown', (e) => { if (!(r.graf && (r.graf.tipo === 'sup' || r.graf.tipo === 'esc3'))) return; arr = { x: e.clientX, y: e.clientY }; e.preventDefault(); });
      document.addEventListener('mousemove', (e) => { if (!arr) return; const ob = r.orb || (r.orb = { az: 0, el: 0, z: 1 }); ob.az += (e.clientX - arr.x) * 0.5; ob.el = Math.max(-89, Math.min(89, ob.el + (e.clientY - arr.y) * 0.5)); arr = { x: e.clientX, y: e.clientY }; dibujaGraf(r); });
      document.addEventListener('mouseup', () => { arr = null; });
      r.gel.addEventListener('wheel', (e) => { if (!(r.graf && (r.graf.tipo === 'sup' || r.graf.tipo === 'esc3')) || e.ctrlKey) return; e.preventDefault(); const ob = r.orb || (r.orb = { az: 0, el: 0, z: 1 }); ob.z = Math.max(0.3, Math.min(8, ob.z * (e.deltaY < 0 ? 1.12 : 1 / 1.12))); dibujaGraf(r); }, { passive: false });
      r.gel.addEventListener('dblclick', () => { r.orb = null; activo = r.ed; redibuja(); });          // doble clic en la gráfica: aparece su código para editarlo (fuera de edición solo se ve la gráfica, como Hekatan LISP)
      r.gel.addEventListener('mousemove', (e) => { if (!arr) hover(r, e); });          // hover como el WPF
      let dedo = null;          // CELULAR: girar la 3D con un dedo (estilo.css: canvas.g3d sin desplazamiento táctil)
      r.gel.addEventListener('touchstart', (e) => { if (!(r.graf && (r.graf.tipo === 'sup' || r.graf.tipo === 'esc3')) || e.touches.length !== 1) { dedo = null; return; } dedo = { x: e.touches[0].clientX, y: e.touches[0].clientY }; }, { passive: true });
      r.gel.addEventListener('touchmove', (e) => { if (!dedo || e.touches.length !== 1) return; const t = e.touches[0], ob = r.orb || (r.orb = { az: 0, el: 0, z: 1 }); ob.az += (t.clientX - dedo.x) * 0.5; ob.el = Math.max(-89, Math.min(89, ob.el + (t.clientY - dedo.y) * 0.5)); dedo = { x: t.clientX, y: t.clientY }; if (e.cancelable) e.preventDefault(); dibujaGraf(r); }, { passive: false });
      r.gel.addEventListener('touchend', () => { dedo = null; });
      r.gel.addEventListener('mouseleave', () => limpiaHover(r));
    }
    r.gel.classList.toggle('g3d', !!(r.graf && (r.graf.tipo === 'sup' || r.graf.tipo === 'esc3')));
    if (!HK._rz) { HK._rz = 1; let rz = null;          // cambiar el ancho y el alto de CUALQUIER gráfica arrastrando su esquina inferior derecha (a nivel de documento y en captura: gana al «mover regiones»)
      const agarre = (e) => { const cv = e.target; if (!cv || cv.tagName !== 'CANVAS' || cv.classList.contains('ghov')) return null; const q = reg.find((x) => x.gel === cv); if (!q || !q.graf) return null; const b = cv.getBoundingClientRect(); return e.clientX > b.right - 20 && e.clientY > b.bottom - 20 ? q : null; };
      document.addEventListener('mousedown', (e) => { if (e.button !== 0) return; const q = agarre(e); if (!q) return; rz = { r: q, x: e.clientX, y: e.clientY, w: q.gel.offsetWidth, h: q.gel.offsetHeight }; e.preventDefault(); e.stopImmediatePropagation(); }, true);
      document.addEventListener('mousemove', (e) => { if (rz) { rz.r.gw = Math.max(180, rz.w + e.clientX - rz.x); rz.r.gh = Math.max(120, rz.h + e.clientY - rz.y); dibujaGraf(rz.r); return; } const cv = e.target; if (cv && cv.tagName === 'CANVAS' && !cv.classList.contains('ghov')) cv.style.cursor = agarre(e) ? 'nwse-resize' : ''; }, true);
      document.addEventListener('mouseup', () => { rz = null; }, true); }
    if (r.graf.tipo && HK.graf2 && /^(riemann|gauss1|gauss2|esc3|tabla|malla|resorte|barra|membrana|trocito)$/.test(r.graf.tipo)) { HK.graf2.dibuja(r); return; }
    if (r.graf.tipo) { dibujaMalla(r); return; }
    const LG = r.el.classList.contains('soloGraf') && document.body.classList.contains('lisp') && !(r.el.parentElement && r.el.parentElement.children.length > 1);          // hoja de Hekatan LISP, gráfica sola en su fila: centrada y del tamaño de la de LISP
    r.el.classList.toggle('grafLisp', LG);
    const g = r.graf, cv = r.gel, dpr = window.devicePixelRatio || 1, W = r.gw ? Math.max(180, Math.min((r.el.parentElement || r.el).clientWidth - 16, r.gw)) : Math.min(r.el.clientWidth - 8, LG ? 480 : 460), H = r.gh ? Math.max(120, r.gh) : (LG ? 320 : 230);          // el ancho y el alto que eligió el usuario (arrastrando la esquina)
    if (r.gw) r.el.style.flex = '0 0 ' + (W + 8) + 'px';
    cv.width = W * dpr; cv.height = H * dpr; cv.style.width = W + 'px'; cv.style.height = H + 'px'; cv.style.margin = LG ? '4px auto 6px' : '4px 0 6px 6px';
    const c = cv.getContext('2d'); c.setTransform(dpr, 0, 0, dpr, 0, 0);
    const L = 46, T = 12, R = 12, B = LG ? 40 : 30, w = W - L - R, h = H - T - B;
    let mn = Infinity, mx = -Infinity; g.ys.forEach((y) => y.forEach((v) => { if (isFinite(v)) { mn = Math.min(mn, v); mx = Math.max(mx, v); } })); (g.pts || []).concat(...(g.series || []).map((s) => s.p)).forEach((p) => { if (isFinite(p[1])) { mn = Math.min(mn, p[1]); mx = Math.max(mx, p[1]); } });
    if (!isFinite(mn)) { mn = -1; mx = 1; } if (mx - mn < 1e-12) { mn -= 1; mx += 1; } const sy = paso(mx - mn, 5); mn = Math.floor((mn - (mx - mn) * .04) / sy) * sy; mx = Math.ceil((mx + (mx - mn) * .04) / sy) * sy;          // el eje y arranca y termina en una marca redonda (como el WPF)
    const x0 = g.xs[0], x1 = g.xs[g.xs.length - 1], X = (x) => L + (x - x0) / (x1 - x0) * w, Y = (y) => T + h - (y - mn) / (mx - mn) * h;
    c.fillStyle = '#fff'; c.fillRect(L, T, w, h); c.font = '11px sans-serif'; c.fillStyle = '#555'; c.strokeStyle = '#e3e3e3'; c.lineWidth = 1;
    { const sx = paso(x1 - x0, 5);
      for (let xv = Math.ceil(x0 / sx - 1e-9) * sx; xv <= x1 + 1e-9; xv += sx) { c.beginPath(); c.moveTo(X(xv), T); c.lineTo(X(xv), T + h); c.stroke(); c.textAlign = 'center'; c.fillText(marcaTxt(xv), X(xv), T + h + 14); }
      for (let yv = Math.ceil(mn / sy - 1e-9) * sy; yv <= mx + 1e-9; yv += sy) { c.beginPath(); c.moveTo(L, Y(yv)); c.lineTo(L + w, Y(yv)); c.stroke(); c.textAlign = 'right'; c.fillText(marcaTxt(yv), L - 4, Y(yv) + 4); } }
    if (mn < 0 && mx > 0) { c.strokeStyle = '#999'; c.beginPath(); c.moveTo(L, Y(0)); c.lineTo(L + w, Y(0)); c.stroke(); }
    c.save(); c.beginPath(); c.rect(L, T, w, h); c.clip();
    g.ys.forEach((ys, k) => { c.strokeStyle = PAL[k % PAL.length]; c.lineWidth = 1.8; c.beginPath(); let on = false; ys.forEach((v, i) => { if (!isFinite(v)) { on = false; return; } if (!on) { c.moveTo(X(g.xs[i]), Y(v)); on = true; } else c.lineTo(X(g.xs[i]), Y(v)); }); c.stroke(); });
    (g.series || []).forEach((s) => {          // series (x, y) de la hoja (matriz N×2): POLILÍNEA en el orden de las filas (sin reordenar por x: así las curvas cerradas, como el diagrama P–M, también salen) y marcas en los puntos
      const col = PAL[s.col % PAL.length], marcas = serieConMarcas(s);
      if (s.p.length >= 2) { c.strokeStyle = col; c.lineWidth = 2; c.lineJoin = 'round'; c.beginPath(); let on = false; s.p.forEach((p) => { if (!isFinite(p[0]) || !isFinite(p[1])) { on = false; return; } if (!on) { c.moveTo(X(p[0]), Y(p[1])); on = true; } else c.lineTo(X(p[0]), Y(p[1])); }); c.stroke(); }
      if (marcas) s.p.forEach((p) => { if (!isFinite(p[0]) || !isFinite(p[1])) return; c.fillStyle = col; c.strokeStyle = '#fff'; c.lineWidth = 1.2; c.beginPath(); c.arc(X(p[0]), Y(p[1]), s.p.length > 30 ? 2.5 : 4.5, 0, 7); c.fill(); c.stroke(); });
    });
    (g.pts || []).forEach((p) => { c.fillStyle = '#f0b323'; c.beginPath(); c.arc(X(p[0]), Y(p[1]), 4.5, 0, 7); c.fill(); });          // puntos = [x y]: la marca (como Hekatan LISP: punto amarillo y «puntos» en la leyenda)
    c.restore(); HK.grip(c, W, H); c.strokeStyle = '#222'; c.lineWidth = 1; c.strokeRect(L, T, w, h); r.hv = { k: 'curvas', L, T, w, h, mn, mx, x0, x1, g };
    if (!LG) { g.nombres.forEach((nm, k) => { c.fillStyle = PAL[k % PAL.length]; c.fillRect(L + 8, T + 8 + k * 14, 16, 3); c.fillStyle = '#333'; c.textAlign = 'left'; c.fillText(nm, L + 30, T + 12 + k * 14); }); (g.series || []).forEach((s, q) => { const yy = T + 8 + (g.nombres.length + q) * 14; c.fillStyle = PAL[s.col % PAL.length]; if (s.p.length >= 2) c.fillRect(L + 8, yy, 16, 3); if (serieConMarcas(s)) { c.beginPath(); c.arc(L + 16, yy + 1, 3.5, 0, 7); c.fill(); } c.fillStyle = '#333'; c.textAlign = 'left'; c.fillText(s.nom, L + 30, yy + 4); }); return; }
    {          // como Hekatan LISP: leyenda en un recuadro arriba a la derecha (nombre con subíndice: ec_1 → ec₁, en cursiva) y la «x» bajo el eje
      const ents = g.nombres.map((nm, k) => ({ nm, col: PAL[k % PAL.length] })).concat((g.series || []).map((s) => ({ nm: s.nom, pto: serieConMarcas(s), lin: s.p.length >= 2, col: PAL[s.col % PAL.length], pc: PAL[s.col % PAL.length] })), (g.pts || []).length ? [{ nm: 'puntos', pto: true }] : []);
      const parte = (nm) => { const i = nm.indexOf('_'); return i > 0 ? [nm.slice(0, i), nm.slice(i + 1)] : [nm, '']; };
      const anchoNm = (nm) => { const [b0, s0] = parte(nm); c.font = 'italic 12px serif'; let a = c.measureText(b0).width; c.font = 'italic 9px serif'; return a + (s0 ? c.measureText(s0).width + 1 : 0); };
      const bw = 34 + Math.max(...ents.map((q) => anchoNm(q.nm))) + 8, bh = 8 + ents.length * 17, bx = L + w - bw - 8, by = T + 8;
      c.fillStyle = 'rgba(255,255,255,.92)'; c.fillRect(bx, by, bw, bh); c.strokeStyle = '#333'; c.lineWidth = 1; c.strokeRect(bx + .5, by + .5, bw, bh);
      ents.forEach((q, k) => {
        const yy = by + 13 + k * 17;
        if (!q.pto || q.lin) { c.strokeStyle = q.col; c.lineWidth = 2.4; c.beginPath(); c.moveTo(bx + 8, yy - 1); c.lineTo(bx + 28, yy - 1); c.stroke(); }
        if (q.pto) { c.fillStyle = q.pc || '#f0b323'; c.beginPath(); c.arc(bx + 18, yy - 1, 4.5, 0, 7); c.fill(); }
        const [b0, s0] = parte(q.nm); c.fillStyle = '#222'; c.textAlign = 'left'; c.font = 'italic 12px serif'; c.fillText(b0, bx + 34, yy + 3); if (s0) { const a = c.measureText(b0).width; c.font = 'italic 9px serif'; c.fillText(s0, bx + 34 + a + 1, yy + 7); }
      });
      if (g.ys.length || !(g.series || []).length) { c.fillStyle = '#333'; c.font = 'italic 12px serif'; c.textAlign = 'center'; c.fillText(g.eje || 'x', L + w / 2, H - 6); }          // solo series de datos: el eje NO es la «x» de una fórmula (Hekatan LISP no rotula ejes de series); no se pone una «x» genérica
    }
  }

  // ---------------------------------------------------------------- resolver toda la hoja, de arriba abajo
  function limpiaMarcas(fila) { for (const it of fila) { if (it.t === 'c') { it._tint = null; it._vis = null; } else for (const h of HK.hijosDe(it)) limpiaMarcas(h); } }
  function marcaIgual(ed, tipo, vis) {          // verde = evalúa · azul = define (como en WPF)
    const f = ed.fila;
    if (tipo === 'evalua') { for (let i = f.length - 1; i >= 0; i--) if (f[i].t === 'c' && f[i].s === '=') { f[i]._tint = 'evalua'; if (vis) f[i]._vis = vis; return; } }
    else for (let i = 0; i < f.length; i++) if (f[i].t === 'c' && (f[i].s === '=' || f[i].s === '≔')) { f[i]._tint = 'define'; return; }
  }
  const valorRes = (v) => valorRes0(v);
  function valorRes0(v) {
    if (HK.M.esM(v)) {
      if (v.r === 1 && v.c === 1) return valorRes0(v.a[0]);
      if (v.a.every((q) => typeof q === 'number')) {          // a la VISTA, el ruido de redondeo es 0 (B·B⁻¹ = I y no 1.11E-16; LISP es exacto): |v| < 1e-12·máx|entrada|
        const mx = v.a.reduce((s, q) => Math.max(s, Math.abs(q)), 0), tol = 1e-12 * (mx || 1);
        if (v.a.some((q) => q !== 0 && Math.abs(q) < tol)) v = new HK.M.Mat(v.r, v.c, v.a.map((q) => Math.abs(q) < tol ? 0 : q));
      }
      return { kind: 'mat', mat: v };
    }
    let texto = HK.fmt(v); const q = HK.U && HK.U.esQ(v), i = q ? texto.indexOf(' ') : -1;
    if (HK.tema === 'mathcad') texto = texto.replace(/(^|[^A-Za-z])tonfus(?![A-Za-z])/g, '$1tonf');          // Mathcad llama «tonf» a la tonelada corta (2000 lbf) = tonfus
    return { kind: 'val', texto, cu: i };          // cu: dónde empieza la unidad (se dibuja en teal)
  }
  // Filas tecleadas (no abiertas de un .hmath): de un for/while/if hasta su «end» forman un programa; la sangría sigue la profundidad
  function agrupaProgramas() {
    for (const r of reg) if (r.t === 'eq' && r.tecleado) { r.prog = null; }
    let prof = 0, grupo = null;
    for (const r of reg) {
      if (r.t !== 'eq' || r.original) continue;
      const t = r.ed.texto().trim();
      const abre = /^(for|while|if|prog)\b|=\s*prog\s*$/.test(t), cierra = /^end\b/.test(t), sino = /^else\b/.test(t);
      if (abre && prof === 0) grupo = { tecleado: true };
      if (grupo) { r.prog = grupo; r.tecleado = true; r.ed.sangria = (cierra || sino ? Math.max(prof - 1, 0) : prof) * 4; r.el.style.marginLeft = r.ed.sangria * 5 + 'px'; }
      else if (r.tecleado) { r.tecleado = false; r.ed.sangria = 0; r.el.style.marginLeft = ''; }
      if (abre) prof++; else if (cierra && prof > 0) { prof--; if (prof === 0) grupo = null; }
    }
  }
  // Cálculo pesado: no se cuelga ni se oculta; se avisa y la persona decide si sigue (hasta 20 millones de pasos).
  function avisoPesado(msg) {
    let b = document.getElementById('aviso-pesado');
    if (!msg) { if (b) b.style.display = 'none'; return; }
    if (!b) {
      b = document.createElement('div'); b.id = 'aviso-pesado';
      b.style.cssText = 'position:fixed;left:50%;bottom:38px;transform:translateX(-50%);z-index:50;background:#fff4d6;color:#6b4a00;border:1px solid #d9a42b;border-radius:8px;padding:8px 12px;font:13px Segoe UI,sans-serif;box-shadow:0 2px 10px #0003;display:flex;gap:10px;align-items:center;max-width:92vw';
      b.innerHTML = '<span class="t"></span><button class="si">Continuar (hasta 20 millones)</button><button class="no">Cancelar</button>';
      document.body.appendChild(b);
      b.querySelector('.no').onclick = () => { b.style.display = 'none'; };
      b.querySelector('.si').onclick = () => { b.style.display = 'none'; HK.M.limite(2e7); try { resolver(true); } finally { HK.M.limite(1e6); } };
    }
    b.querySelector('.t').textContent = '⚠ ' + msg + '. Puede tardar y congelar la pestaña unos segundos.'; b.style.display = 'flex';
  }
  // Al abrir: primero se pinta la hoja (fórmulas, textos, dibujos) y DESPUÉS se calcula. Mientras calcula, arriba a la derecha
  // «calculando… N s»: un contador de CSS (tiras de dígitos con transform + steps) que pinta el compositor, así sigue corriendo
  // aunque el cálculo ocupe la página; al terminar, «listo en N s» unos segundos (como Hekatan LISP web).
  let avisoCalcT = 0;
  function calculaConAviso() {
    redibuja();
    let b = document.getElementById('hk-calc');
    if (!b) {
      const st = document.createElement('style');
      st.textContent = '#hk-calc .hkc{display:inline-block;height:1.25em;line-height:1.25em;overflow:hidden;vertical-align:-0.3em}' +
        '#hk-calc .hks{display:block;will-change:transform;animation-name:hkodo;animation-iteration-count:infinite;animation-timing-function:steps(10,end)}' +
        '#hk-calc .hks i{display:block;font-style:normal;height:1.25em}@keyframes hkodo{from{transform:translateY(0)}to{transform:translateY(-12.5em)}}';
      document.head.appendChild(st);
      b = document.createElement('div'); b.id = 'hk-calc';
      b.style.cssText = 'position:fixed;top:188px;right:26px;z-index:60;background:#b08a2e;color:#fff;font:600 13px Segoe UI,sans-serif;padding:4px 10px;border-radius:12px;display:none;font-variant-numeric:tabular-nums;box-shadow:0 1px 4px #0003';
      document.body.appendChild(b);
    }
    const tira = (dur) => '<span class="hkc"><span class="hks" style="animation-duration:' + dur + 's">' + '0123456789'.split('').map((d) => '<i>' + d + '</i>').join('') + '</span></span>';
    clearTimeout(avisoCalcT); b.innerHTML = 'calculando… ' + tira(100) + tira(10) + '.' + tira(1) + ' s'; b.style.display = 'block';
    requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(() => {          // dos cuadros: la hoja y el aviso ya pintados
      const t0 = performance.now();
      HK.M.limite(5e7);          // al ABRIR una hoja (con «calculando… N s» a la vista) un ejemplo pesado —p. ej. el suelo por FEM de la 176/177— termina solo, sin el aviso de «Continuar»
      try { resolver(); }
      finally {
        HK.M.limite(1e6);
        const s = (performance.now() - t0) / 1000;
        b.textContent = 'listo en ' + (s < 1 ? Math.round(s * 1000) + ' ms' : s.toFixed(1) + ' s');
        avisoCalcT = setTimeout(() => { b.style.display = 'none'; }, s > 1 ? 4000 : 1500);
      }
    }, 0)));
  }
  let calcManual = false;
  const conCadena = (a) => !!a && typeof a === 'object' && (a.t === 'str' || ['a', 'b'].some((k) => a[k] && conCadena(a[k])) || (a.args || []).some(conCadena) || (a.terms || []).some(conCadena));
  function resolver(forzar) {
    if (calcManual && !forzar) return;          // «Celdas a mano»: solo se calcula al ejecutar
    reg.sort((a, b) => (a === b || !a.el || !b.el) ? 0 : (a.el.compareDocumentPosition(b.el) & Node.DOCUMENT_POSITION_FOLLOWING) ? -1 : 1);          // las fórmulas dentro de un párrafo van en el orden del documento
    const env = { v: {}, f: {}, l: {}, sinC: document.body.classList.contains('lisp') }, S = HK.simb;          // sinC: hoja de Hekatan LISP, «∫ f dx» es la primitiva sin «+ C» (igual que su motor)
    HK.entorno = env; HK.M.reinicia(); let hayPesado = '';
    const sim = (e) => S.resuelve(e, env);
    const hechos = new Set();
    agrupaProgramas();          // for / while / if … end tecleados fila por fila en nodos
    function paso(r) { paso0(r); const f = r.ed.fila, u = f[f.length - 1]; if (u && u.t === 'c' && u.s === '=' && f.some((q) => q.t === 'sol')) u._vis = '→'; }          // «a = b → x»: el despeje lleva flecha (como Hekatan LISP)
    function paso0(r) {          // el cálculo de UNA fila (sale aparte para que tic … toc pueda repetir el tramo)
      const txt = r.ed.texto();
      const valorRes = (v) => valorRes0(r.uSal && v !== null && typeof v === 'object' ? HK.convierte(v, r.uSal) : v);          // «unidad» de la fila: el resultado se muestra en esa unidad (como el unitOverride de Mathcad)
      let s; try { s = HK.sentencia(txt); } catch (e) { s = { k: 'vacia' }; }
      try {
        if (s.k === 'simb') r.ed.resultado = { sim: '→', fila: HK.aFilas(sim(s.e)) };          // expr →  : evaluación simbólica
        else if (s.k === 'simbdef') {          // K = expr →  : el resultado simbólico queda como fórmula viva
          const res = sim(s.e); if (s.n.t === 'id') env.l[s.n.n] = res; r.ed.resultado = { sim: '→', fila: HK.aFilas(res) }; marcaIgual(r.ed, 'define');
        }
        else if (s.k === 'conv') { marcaIgual(r.ed, 'evalua'); r.ed.resultado = valorRes(HK.convierte(HK.evalua(s.e, env), HK.evalua(s.u, env))); }          // F ='kN : cambia la unidad en que se muestra
        else if ((s.k === 'muestra' || s.k === 'expr') && s.e.t === 'call' && s.e.f === 'fplot') { r.graf = fplot(s.e.args, env); }
        else if ((s.k === 'muestra' || s.k === 'expr') && s.e.t === 'call' && s.e.f === 'curvas') { r.graf = curvas(s.e.args, env); }
        else if ((s.k === 'muestra' || s.k === 'expr') && s.e.t === 'call' && HK.graf2 && HK.graf2.TIPOS[s.e.f]) { r.graf = HK.graf2.calcula(s.e.f, s.e.args, env); }          // friemann, fgauss, fgauss2d, fvolumen, fvoxeles
        else if ((s.k === 'muestra' || s.k === 'expr') && s.e.t === 'call' && (s.e.f === 'fmapa' || s.e.f === 'fsuperficie')) { r.graf = { tipo: s.e.f === 'fmapa' ? 'mapa' : 'sup', d: malla2(s.e.args, env) }; }
        else if ((s.k === 'muestra' || s.k === 'expr') && s.e.t === 'call' && s.e.f === 'mapa' && (s.e.args.length === 1 || s.e.args.length === 3)) { r.graf = { tipo: 'mapa', d: mapaMatriz(s.e.args, env) }; r.ed.resultado = { kind: 'val', texto: 'mapa  ' + marcaTxt(r.graf.d.mn) + ' … ' + marcaTxt(r.graf.d.mx), cu: -1 }; }          // mapa(M [, a, b]): la matriz de resultados (i = x, j = y)
        else if (s.k === 'expr' && conCadena(s.e)) { try { const v = HK.evalua(s.e, env); if (s.e.t !== 'str') r.ed.resultado = valorRes(v); } catch (e) { if (e.pesado) throw e; } }          // línea con texto entre comillas (docstring, curvas(…, "N1")): solo enseña algo si se puede calcular; si no, nada (como antes de admitir cadenas)
        else if (s.k === 'expr' && r.modo !== 1 && r.auto && !r.editado && !HK.simb.tieneSimb(s.e)) {          // solo filas cargadas de un .hmath y sin tocar          // fila numérica con solo una expresión («u», «dif»): muestra su valor, como en escritorio
          try { r.ed.resultado = valorRes(HK.evalua(s.e, env)); } catch (e) { if (!/^indef:/.test(e.message)) throw e; r.ed.resultado = { sim: '=', fila: HK.aFilas(sim(s.e)) }; }
        } else if (s.k === 'expr' && r.modo === 1 && r.auto && !r.editado) {          // fila simbólica: «expr» → resultado con flecha
          r.ed.resultado = { sim: '→', fila: HK.aFilas(sim(s.e)) };
        } else if (s.k === 'muestra') {
          marcaIgual(r.ed, 'evalua', r.modo === 1 ? '→' : null);
          let numInt = false;          // «∫ x² dx =» con límites: el «=» EJECUTA la integral (numérica, Gauss), como en el WPF; no hace falta «y = ∫…»
          if (env.sinC && !numHoja && r.auto && !r.editado && s.e.t === 'call' && s.e.f === 'integral' && s.e.args.length === 4) {          // «Area{f @ x = a : b}» suelta en una hoja SIMBÓLICA de Hekatan LISP: valor exacto (1/3, ln 2, 0); si el motor no puede, Gauss
            try { const x = sim(s.e), t = JSON.stringify(x); if (!/"(sin|cos|tan|integral)"/.test(t)) { r.ed.resultado = { sim: '=', fila: HK.aFilas(x) }; numInt = true; } } catch (e) { if (e.message === 'motor:cargando') throw e; }
          }
          if (!numInt && r.modo !== 1 && S.tieneSimb(s.e) && soloIntegral(s.e)) {
            env.numInt = true;
            try { r.ed.resultado = valorRes(HK.evalua(s.e, env)); numInt = true; } catch (e) { if (e.pesado) throw e; numInt = false; } finally { env.numInt = false; }
          }
          if (numInt) { /* ya tiene resultado numérico */ }
          else if (r.modo === 1 || S.tieneSimb(s.e)) r.ed.resultado = { sim: r.modo === 1 ? '→' : '=', fila: HK.aFilas(sim(s.e)) };
          else {
            try { r.ed.resultado = valorRes(HK.evalua(s.e, env)); }
            catch (e) { if (!/^indef:/.test(e.message)) throw e; r.ed.resultado = { sim: '=', fila: HK.aFilas(sim(s.e)) }; }          // lo no definido es un SÍMBOLO: resultado simbólico
          }
        } else if (s.k === 'def') {
          marcaIgual(r.ed, 'define');
          let simbolica = S.tieneSimb(s.r);
          if (env.sinC && !numHoja && simbolica && s.muestra && s.l.t === 'id' && r.auto && !r.editado && r.modo !== 1 && soloIntegral(s.r)) {          // «k = Area{…}» en una hoja SIMBÓLICA de Hekatan LISP: el valor EXACTO (11/20, 1/3), definido y a la vista
            try { const x = sim(s.r), t = JSON.stringify(x); if (!/"(sin|cos|tan|integral)"/.test(t)) { env.l[s.l.n] = x; delete env.v[s.l.n]; r.ed.resultado = { sim: '=', fila: HK.aFilas(x) }; return; } } catch (e) { if (e.message === 'motor:cargando') throw e; }
          }
          if (env.sinC && numHoja && simbolica && s.muestra && s.l.t === 'id' && r.auto && !r.editado && soloIntegral(s.r)) {          // hoja numérica, integral SIN variables de la hoja (∫ r² dr de 0 a 1): la fracción exacta, como Hekatan LISP (2/3 y no 0.666667)
            const ids = new Set(), de = new Set(); (function rec(n) { if (!n || typeof n !== 'object') return; if (n.t === 'id') ids.add(n.n); if (n.t === 'call' && n.f === 'integral') de.add(n.args[1].n); if (n.t === 'call' && n.f !== 'integral') ids.add('()'); for (const k in n) rec(n[k]); })(s.r);
            if ([...ids].every((q) => de.has(q))) try {
              const x = sim(s.r), q = x.t === 'neg' ? x.a : x, den = q.t === 'bin' && q.op === '/' && q.b.t === 'num' ? q.b.v : 1;
              if ((q.t === 'num' || (q.t === 'bin' && q.op === '/' && q.a.t === 'num' && q.b.t === 'num') || (q.t === 'bin' && q.op === '/' && q.a.t === 'neg' && q.b.t === 'num')) && den <= 5000) { env.v[s.l.n] = HK.evalua(x, env); delete env.l[s.l.n]; r.ed.resultado = { sim: '=', fila: HK.aFilas(x) }; return; }
            } catch (e) { if (e.message === 'motor:cargando') throw e; }
          }
          if (simbolica && s.l.t === 'id' && r.modo !== 1 && soloIntegral(s.r)) {          // «K = … integral(…)»: numérica (Gauss) si todo se puede evaluar; si no, queda simbólica
            env.numInt = true; try { env.v[s.l.n] = HK.evalua(s.r, env); delete env.l[s.l.n]; simbolica = null; } catch (e) { if (e.pesado) throw e; simbolica = true; } finally { env.numInt = false; }
          }
          if (simbolica === null) { if (s.muestra) r.ed.resultado = valorRes(env.v[s.l.n]); return; }          // «k = ∫… =»: define Y enseña el valor (antes no mostraba nada)
          if (s.muestra && s.l.t === 'id' && !simbolica) {          // «a = expr =»: define y enseña el valor
            try { const v = HK.evalua(s.r, env); env.v[s.l.n] = v; delete env.l[s.l.n]; r.ed.resultado = valorRes(v); marcaIgual(r.ed, 'define'); return; } catch (e) { if (e.pesado) throw e; }          // si el atajo no puede (funciones con cuerpo, simbólico…), sigue por la definición normal y muestra como lo hacía la línea de eco
          }
          let cuerpo = s.r;
          if (simbolica) {
            try { cuerpo = sim(s.r); }
            catch (e) { if (e.message === 'motor:cargando' || s.l.t !== 'id' || r.modo === 1) throw e; let v; env.numInt = true; try { v = HK.evalua(s.r, env); } catch (e2) { throw e2.pesado ? e2 : e; } finally { env.numInt = false; } env.v[s.l.n] = v; delete env.l[s.l.n]; return; }          // integral de una matriz (Nv, Bm…): el motor simbólico no puede → numérica (Gauss)
          }
          if (s.l.t === 'call' && s.l.args.every((a) => a.t === 'id')) env.f[s.l.f] = { p: s.l.args.map((a) => a.n), b: cuerpo };
          else if (s.l.t === 'id') {
            const usaSe = (n) => !!n && typeof n === 'object' && (n.t === 'id' && n.n === s.l.n || ['a', 'b'].some((k) => usaSe(n[k])) || (n.args || n.items || n.terms || []).some(usaSe) || (n.rows || []).some((f) => f.some(usaSe)));
            const olvida = () => { if (document.body.classList.contains('lisp') && !usaSe(cuerpo)) delete env.v[s.l.n]; };          // «f_p = 1.667» y después «f_p = P_u/(B·Y)» con letras: el número viejo ya no vale
            if (simbolica) { env.l[s.l.n] = cuerpo; olvida(); if (s.muestra) r.ed.resultado = { sim: r.modo === 1 ? '→' : '=', fila: HK.aFilas(cuerpo) }; }          // «k = ∫∫… =»: define Y enseña el resultado simbólico (antes quedaba sin nada)
            else { try { env.v[s.l.n] = HK.evalua(cuerpo, env); delete env.l[s.l.n]; } catch (e) { if (e.pesado) throw e; env.l[s.l.n] = cuerpo; olvida(); } if (s.muestra) { const idn = { t: 'id', n: s.l.n }; try { r.ed.resultado = valorRes(HK.evalua(idn, env)); } catch (e) { if (e.pesado) throw e; r.ed.resultado = { sim: '=', fila: HK.aFilas(sim(idn)) }; } } }          // «x = expr =»: el valor (o su forma simbólica) como lo mostraba la línea de eco «x»
          }
        }
      } catch (e) {
        const m = /^indef:(.*)$/.exec(e.message);
        const letraSola = (n) => !!n && typeof n === 'object' && (n.t === 'call' && /^(inv|det|adj|cof|transpose)$/.test(n.f) && !!n.args[0] && n.args[0].t === 'id' && !(n.args[0].n in env.v) && !(n.args[0].n in env.l) || ['a', 'b', 'e', 'r'].some((k) => letraSola(n[k])) || (n.args || []).some(letraSola));
        if (r.auto && !r.editado && document.body.classList.contains('lisp') && /simbólicos piden una matriz/.test(e.message) && letraSola(s)) { r.ed.resultado = null; return; }          // «F = K⁻¹» con K sin datos: es una fórmula de la explicación, se dibuja sin resultado
        r.ed.resultado = e.message === 'motor:cargando' ? { kind: 'aviso', texto: 'cargando el motor simbólico…' } : m ? { kind: 'aviso', texto: 'sin definir: ' + m[1] } : e.pesado ? { kind: 'aviso', texto: '⚠ ' + e.message } : { kind: 'err', texto: e.message };
        if (e.pesado) hayPesado = e.message;
      }
    }
    let tramo = null;
    function cronometra(filas) {          // 1 pasada de prueba y repite hasta ~2 s (máx. 10 000); la pasada normal ya fue el calentamiento
      const t1 = performance.now(); filas.forEach(paso); const una = performance.now() - t1;
      const n = Math.max(1, Math.min(10000, Math.floor(2000 / Math.max(una, 0.01))));
      const t2 = performance.now(); for (let i = 0; i < n; i++) filas.forEach(paso); const ms = (performance.now() - t2) / n;
      return { kind: 'val', texto: '⏱ ' + (ms >= 1 ? ms.toFixed(3) + ' ms' : (ms * 1000).toFixed(3) + ' µs') + ' por pasada (promedio de ' + n + (n === 1 ? ' pasada)' : ' pasadas)'), cu: -1 };
    }
    let sLocal = null;          // deslizador de «#slider/#anim fplot(…), n = …» (Hekatan LISP): n vale SOLO para su gráfica; después se devuelve lo que había
    for (const r of reg) {
      if (sLocal && sLocal.usado) { if (sLocal.habia) env.v[sLocal.n] = sLocal.v; else delete env.v[sLocal.n]; sLocal = null; }
      if (sLocal && r.t === 'eq') sLocal.usado = true;
      if (r.t === 'slider') { if (r.local) sLocal = { n: r.nombre, habia: Object.prototype.hasOwnProperty.call(env.v, r.nombre), v: env.v[r.nombre] }; env.v[r.nombre] = r.valor; continue; }
      if (r.t === 'raw' && r.dibuja) { r.vals = env.v; setTimeout(r.dibuja, 0); continue; }          // #dibujo: se redibuja con los valores de TODA la hoja (como Hekatan LISP: puede ir antes de las líneas que dibuja, p. ej. «lado = derecha» al lado de sus datos)
      if (r.t !== 'eq') continue;
      if (!r.prog) r.ed.resultado = null; r.graf = null; r.ed.modo = r.modo; limpiaMarcas(r.ed.fila);
      { const u = r.ed.fila[r.ed.fila.length - 1]; if (!r.prog && u && u.t === 'c' && u.s === '≔') continue; }          // «a ≔» sin lado derecho: definición a medias, no una evaluación «a =» (no muestra resultado)
      if (r.modo === 2 && !r.prog) continue;          // solo notación: se dibuja, no se calcula ni define nada
      if (r.prog) {          // programa: todas las líneas del bloque se ejecutan juntas
        if (hechos.has(r.prog)) continue; hechos.add(r.prog);
        const grupo = reg.filter((x) => x.prog === r.prog); grupo.forEach((x) => { x.ed.resultado = null; });
        grupo.forEach((x, i) => x.el.classList.toggle('progl', i > 0 && i < grupo.length - 1));          // barra vertical a la izquierda del cuerpo del programa (como el bloque de Mathcad/WPF)
        try {
          const ult = HK.M.programa(grupo.map((x) => x.ed.texto() + (x.sil ? ';' : '')), env);
          if (ult && !grupo[0].prog.tecleado && !/^(for|while|if)\b/.test(grupo[0].ed.texto().trim())) grupo[grupo.length - 1].ed.resultado = valorRes(ult.v);          // un bucle for/while/if no devuelve valor: sin «end = 10»
        } catch (e) { grupo[grupo.length - 1].ed.resultado = { kind: 'err', texto: e.message }; }
        continue;
      }
      const t0 = r.ed.texto().trim();
      if (t0 === 'tic') { tramo = []; continue; }          // tic … toc: cronómetro como el de Hekatan LISP (Jorge, 19-nov-2026)
      if (t0 === 'toc') { r.ed.resultado = tramo ? cronometra(tramo) : { kind: 'aviso', texto: 'toc sin tic' }; tramo = null; continue; }
      paso(r); if (tramo && !r.prog) tramo.push(r);
    }
    avisoPesado(hayPesado);
    redibuja();
  }
  let previo = null;
  const RX_FN = /(?:^|[^A-Za-z0-9_])(?:diff|pdiff|partial|integral|sum|prod|limit|taylor|sqrt)\s*\(/;
  function normaliza(ed) {          // al salir de una fórmula, lo tecleado como texto (diff(…), integral(…), limit(…), sum(…), sqrt(…)) se dibuja con los nodos del WPF: d/dx, ∫, lim, Σ, √
    try { const t = ed.texto(); if (RX_FN.test(t)) { const f = HK.codigoAFilas(t); if (f && f.some((x) => x.t !== 'c')) ed.cargar(f); } } catch (e) { /* se queda como está */ }
  }
  function redibuja() {
    if (previo && previo !== activo && reg.some((r) => r.ed === previo)) normaliza(previo);
    previo = activo;
    for (const r of reg) if (r.t === 'eq') { r.ed.foco = (r.ed === activo); if (r.oculto && r.el.offsetParent === null && r.ed !== activo) { r.sinDibujar = true; continue; } r.sinDibujar = false; r.ed.dibuja(); dibujaGraf(r); }          // las regiones OCULTAS (cientos de líneas de bucles en una hoja FEM) no se dibujan mientras no se vean: así la hoja no se cuelga
  }

  // ---------------------------------------------------------------- teclado
  document.addEventListener('keydown', (e) => {
    if (!activo) return;
    const t = e.target; if (t && (t.isContentEditable || t.tagName === 'INPUT' || t.tagName === 'TEXTAREA')) return;
    if (e.key === 'Dead') {          // teclado latino/español: «^» es una tecla muerta (Mayús + ¨ / ^): se toma como exponente
      e.preventDefault(); if (e.shiftKey || e.code === 'BracketLeft' || e.code === 'Quote') activo.tecla({ key: '^', preventDefault() {}, ctrlKey: false, metaKey: false, altKey: false });
      return;
    }
    if (HK.sug && HK.sug.tecla(e)) { e.preventDefault(); e.stopImmediatePropagation(); return; }          // lista de autocompletar abierta: ↑ ↓ Tab Esc
    if (e.key === 'Enter' || e.key === 'Tab') { if (HK.sug) HK.sug.oculta(); return; }          // los atiende el manejador de abajo
    if (activo.tecla(e)) e.preventDefault();
    if (HK.sug) { const ed = activo; setTimeout(() => { if (activo === ed) HK.sug.actualiza(ed); }, 0); }          // ya con el carácter puesto en el nodo
  });
  // ---------------------------------------------------------------- moverse entre ecuaciones, quitar una, copiar y pegar nodos
  function eqs() { return reg.filter((x) => x.t === 'eq'); }
  function salta(r, d) {          // ±1 horizontal, ±2 vertical: a la ecuación anterior (cursor al final) o a la siguiente (cursor al inicio)
    const l = eqs(), k = l.indexOf(r) + (d < 0 ? -1 : 1); if (k < 0 || k >= l.length) return;
    const o = l[k]; activo = o.ed; o.ed.quitaSel(); o.ed.cur = { fila: o.ed.fila, i: d < 0 ? o.ed.fila.length : 0 }; redibuja(); o.el.scrollIntoView({ block: 'nearest' });
  }
  function quita(r) {
    const l = eqs(); if (l.length <= 1) return; const k = l.indexOf(r), prev = l[k > 0 ? k - 1 : 1];
    const fila = r.el.parentElement.classList.contains('grupo') ? r.el.parentElement : r.el; r.el.remove(); const f = fila.parentElement; if (f && f.classList.contains('fila') && !f.children.length) f.remove();
    reg.splice(reg.indexOf(r), 1); activo = prev.ed; prev.ed.cur = { fila: prev.ed.fila, i: prev.ed.fila.length }; resolver(); prev.el.scrollIntoView({ block: 'nearest' });
  }
  const enTexto = () => { const t = document.activeElement; return t && (t.isContentEditable || t.tagName === 'INPUT' || t.tagName === 'TEXTAREA'); };
  document.addEventListener('copy', (e) => { if (!activo || enTexto()) return; if (multi && multi.eds.length > 1) { const cs = multi.eds.map((x) => x.copiaSel()).filter(Boolean); if (cs.length) { e.clipboardData.setData('text/plain', cs.map((x) => x.texto).join('  ')); e.clipboardData.setData('application/x-hekatan-nodos', cs[0].json); e.preventDefault(); return; } } const c = activo.copiaSel(); if (!c) return; e.clipboardData.setData('text/plain', c.texto); e.clipboardData.setData('application/x-hekatan-nodos', c.json); e.preventDefault(); });
  document.addEventListener('cut', (e) => { if (!activo || enTexto()) return; const c = activo.copiaSel(); if (!c) return; e.clipboardData.setData('text/plain', c.texto); e.clipboardData.setData('application/x-hekatan-nodos', c.json); e.preventDefault(); activo.borraSel(); activo.cambio(); });
  document.addEventListener('paste', (e) => {
    if (!activo || enTexto()) return; e.preventDefault(); const j = e.clipboardData.getData('application/x-hekatan-nodos');
    if (j) { try { activo.pega(JSON.parse(j)); return; } catch (x) { /* sigue con el texto */ } }
    const t = (e.clipboardData.getData('text/plain') || '').split(String.fromCharCode(10))[0].trim(); if (t) activo.pega(HK.codigoAFilas(t));
  });
  document.addEventListener('keydown', (e) => {          // selección que cruza ecuaciones: Supr/Retroceso la borra; teclear la reemplaza; flechas/Esc la quitan
    if (!multi || multi.eds.length < 2 || enTexto()) return;
    const k = e.key, borra = () => { const primero = multi.eds[0]; multi.eds.forEach((x) => x.borraSel()); multi.eds.forEach((x) => x.quitaSel()); multi = null; activo = primero; resolver(); redibuja(); };
    if (k === 'Backspace' || k === 'Delete') { e.preventDefault(); e.stopPropagation(); borra(); return; }
    if (k.length === 1 && !e.ctrlKey && !e.metaKey && !e.altKey) { borra(); return; }          // la tecla sigue su camino y se escribe en la primera
    if (/^Arrow|^Escape$|^Home$|^End$/.test(k)) { limpiaMulti(); redibuja(); }
  }, true);
  document.addEventListener('keydown', (e) => {
    if (!activo || enTexto()) return; const r = eqs().find((x) => x.ed === activo); if (!r) return;
    if (e.key === 'Enter' && !e.ctrlKey && !e.altKey) { e.preventDefault(); const f = r.el.closest('.fila'); aqui(f, () => nuevaEq('')); return; }
    if (e.key === 'Tab') { e.preventDefault(); if (e.shiftKey) salta(r, -1); else { const l = eqs(), nx = l[l.indexOf(r) + 1]; if (nx && !nx.ed.texto() && !r.el.nextElementSibling) salta(r, 1); else eqMisma(r); } }          // Tab: ecuación nueva en la MISMA línea (como el WPF); Mayús+Tab salta a la anterior
  });
  function eqMisma(r) {
    const n = agregaEq('', { tras: r, modo: r.modo, mismaLinea: true }); reg.splice(reg.indexOf(n), 1); reg.splice(reg.indexOf(r) + 1, 0, n);
    n.ed.cargar([]); activo = n.ed; if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); resolver(); redibuja(); n.el.scrollIntoView({ block: 'nearest' }); return n;
  }
  function uneConAnterior(r) {          // Retroceso al inicio: concatena el código con el de la ecuación anterior y deja el cursor en la unión
    if (r.enTexto) return false; const l = eqs().filter((x) => !x.enTexto), k = l.indexOf(r); if (k < 1) return false;
    const p = l[k - 1], t1 = p.ed.texto(), t2 = r.ed.texto(), n1 = HK.codigoAFilas(t1).length;
    quita(r); p.editado = true; p.ed.cargar(HK.codigoAFilas(t1 + t2)); p.ed.cur = { fila: p.ed.fila, i: Math.min(n1, p.ed.fila.length) }; activo = p.ed; resolver(); redibuja(); return true;
  }
  // Ctrl+D duplica (la selección o la región activa) debajo · Ctrl+J junta las seleccionadas en una línea · Ctrl+Mayús+J las separa
  const unidadDeEl = (el) => (el && el.closest) ? el.closest('#hoja > .fila > *') : null;
  const ordenDoc = (l) => l.slice().sort((a, b) => (a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING) ? -1 : 1);
  function clona(r, mismo) {
    if (r.t === 'eq') { const n = agregaEq(r.ed.texto(), { mismaLinea: mismo, modo: r.modo, oculto: r.oculto }); n.editado = true; n.gw = r.gw; n.gh = r.gh; return n; }
    if (r.t === 'txt') { const n = agregaTxt(r.el.textContent, r.titulo, r.nivel, mismo); if (r.el.querySelector('*') && !r.el.querySelector('.ifx')) limpioHtml(n.el, r.el.innerHTML); return n; }
    if (r.t === 'slider') return agregaSlider(r.nombre, r.min, r.max, r.valor, r.inc, mismo, r);
    if (r.t === 'cad') return agregaCad(r.ta.value, r.titulo, mismo);
    if (r.t === 'raw') return agregaRaw(r.ta.value, r.oculto, mismo);
    return null;
  }
  function duplica(us, dest) {
    us = ordenDoc(us); const ult = (dest || us[us.length - 1]).parentElement, nuevos = []; let fa = null;
    for (const u of us) { const mismo = u.parentElement === fa; fa = u.parentElement; for (const r of reg.filter((x) => !x.enTexto && u.contains(x.el))) { const n = clona(r, mismo); if (n) nuevos.push(n); } }
    if (!nuevos.length) return; const filas = [...new Set(nuevos.map((n) => n.el.closest('.fila')))]; let ref = ult; for (const f of filas) { ref.after(f); ref = f; }
    for (const n of nuevos) reg.splice(reg.indexOf(n), 1); let k = 0; for (let i = 0; i < reg.length; i++) if (ult.contains(reg[i].el)) k = i + 1; reg.splice(k, 0, ...nuevos);
    const e = nuevos.filter((n) => n.t === 'eq').pop(); if (e) activo = e.ed; resolver(); redibuja();
  }
  // Copiar / pegar REGIONES (como el WPF): Ctrl+A = toda la hoja (dentro de una fórmula o texto, el 2.º Ctrl+A seguido); Ctrl+C / Ctrl+X copian lo seleccionado
  // en el formato del .hmath (texto, párrafos, ecuaciones, gráficas, bloques LISP, CAD, deslizadores); Ctrl+V lo pega AL FINAL de la hoja, en esta u otra pestaña
  const TIPO_HOJA = 'application/x-hekatan-hoja'; let ultimoCtrlA = 0;
  function selRegiones() { const M = HK.mover; return M ? M.seleccion() : []; }
  function jsonSeleccion(us) { const en = (r) => us.some((u) => u.contains(r.el)); const d = JSON.parse(guarda(en)); if (d.items.length) delete d.items[0].mismaLinea; return d; }
  function textoSeleccion(us) { return ordenDoc(us).map((u) => { const ta = u.querySelector('textarea'); return ta ? ta.value : (u.innerText || '').trim(); }).filter(Boolean).join(String.fromCharCode(10)); }
  function pegaRegiones(json) {
    const d = typeof json === 'string' ? JSON.parse(json) : json; if (!d || !Array.isArray(d.items) || !d.items.length) return false;
    const antes = new Set(hoja.children); if (HK.mover) HK.mover.limpiaSel(); activo = null;
    abre(d, true);
    const nuevas = [...hoja.children].filter((f) => !antes.has(f)); if (HK.mover) for (const f of nuevas) for (const u of f.children) HK.mover.marca(u, true);          // lo pegado queda seleccionado (se puede mover o borrar)
    if (nuevas[0]) nuevas[0].scrollIntoView({ block: 'nearest' }); const s = document.getElementById('estado'); if (s) s.textContent = d.items.length + ' región(es) pegada(s)'; return true;
  }
  document.addEventListener('keydown', (e) => {
    if (!(e.ctrlKey || e.metaKey) || e.altKey || e.shiftKey || e.key.toLowerCase() !== 'a') return;
    const ahora = Date.now(), segundo = ahora - ultimoCtrlA < 1500; ultimoCtrlA = ahora;
    if ((enTexto() || activo) && !segundo) return;          // 1.er Ctrl+A dentro de una fórmula o un texto: selecciona su contenido
    if (!HK.mover) return; e.preventDefault(); e.stopImmediatePropagation();
    activo = null; if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); const g = getSelection(); if (g) g.removeAllRanges(); redibuja(); HK.mover.seleccionaTodo();
  }, true);
  function copiaRegiones(e, corta) {
    const us = selRegiones(); if (!us.length) return false;
    const d = jsonSeleccion(us); if (!d.items.length) return false;
    e.clipboardData.setData(TIPO_HOJA, JSON.stringify(d)); let txt = ''; try { txt = HK.hlisp && HK.hlisp.exporta ? HK.hlisp.exporta(JSON.stringify(d)) : ''; } catch (x) { txt = ''; } e.clipboardData.setData('text/plain', txt || textoSeleccion(us));          /* el TEXTO es script de Hekatan LISP: pegado en Hekatan LISP (web o escritorio) se calcula igual */ e.preventDefault();
    const s = document.getElementById('estado'); if (s) s.textContent = d.items.length + ' región(es) ' + (corta ? 'cortada(s)' : 'copiada(s)') + ': Ctrl+V las pega al final (en esta u otra hoja)';
    if (corta) { for (const u of us) { HK.hoja.quitaRegs(u); const f = u.parentElement; u.remove(); if (f && f.classList.contains('fila') && !f.children.length) f.remove(); } HK.mover.limpiaSel(); resolver(); }
    return true;
  }
  document.addEventListener('copy', (e) => { if (copiaRegiones(e, false)) e.stopImmediatePropagation(); }, true);
  document.addEventListener('cut', (e) => { if (copiaRegiones(e, true)) e.stopImmediatePropagation(); }, true);
  document.addEventListener('paste', (e) => {
    const t = document.activeElement; if (t && /^(INPUT|TEXTAREA)$/.test(t.tagName)) return;
    let j = e.clipboardData.getData(TIPO_HOJA);
    if (!j) { const tx = (e.clipboardData.getData('text/plain') || '').trim(); if (/^\{[\s\S]*"formato"\s*:\s*"hmath/.test(tx)) j = tx; }          // un .hmath pegado como texto (p. ej. abierto en el Bloc de notas) también entra como regiones
    if (!j) return;
    try { if (pegaRegiones(j)) { e.preventDefault(); e.stopImmediatePropagation(); } } catch (x) { /* no era una hoja: sigue el pegado normal */ }
  }, true);
  document.addEventListener('keydown', (e) => {
    if (!(e.ctrlKey || e.metaKey) || e.altKey) return; const k = e.key.toLowerCase(); if (k !== 'd' && k !== 'j') return;
    const M = HK.mover; let us = M ? M.seleccion() : [];
    if (!us.length) { const r = activo ? eqs().find((x) => x.ed === activo) : null; const u = r ? unidadDeEl(r.el) : unidadDeEl(document.activeElement); if (u) us = [u]; }
    if (!us.length) return; e.preventDefault(); e.stopImmediatePropagation();
    if (k === 'd') duplica(us);
    else if (e.shiftKey) { for (const u of ordenDoc(us).reverse()) if (u.parentElement.children.length > 1) M.aplica([u], { k: 'despues', fila: u.parentElement }); }
    else { us = ordenDoc(us); if (us.length > 1) M.aplica(us.slice(1), { k: 'lado', fila: us[0].parentElement, ref: us[0], desp: true }); }
  }, true);
  // clic en la hoja vacía: se crea (o se enfoca) una ecuación, lista para escribir; clic derecho: menú «aquí»
  const papel = document.getElementById('papel'), area = document.getElementById('area');
  // botones Repetir / Mientras / Condición / Programa / Devolver del WPF: filas del bloque, el cursor queda en el cuerpo
  function bloque(tipo) {
    const cab = { para: 'for i=1:n', mientras: 'while i<n', si: 'if i>0', prog: 'prog' }[tipo];
    if (tipo === 'devolver') { nuevaEq('return '); return; }
    nuevaEq(cab); const cuerpo = nuevaEq(''); nuevaEq('end'); activo = cuerpo.ed; resolver(); redibuja(); cuerpo.el.scrollIntoView({ block: 'nearest' });
  }
  function insertaMat(filas, cols) {          // vector fila / columna (botones del WPF)
    if (!activo) nuevaEq('');
    const it = { t: 'mat', corch: true, cells: Array.from({ length: filas }, () => Array.from({ length: cols }, () => [])) };
    activo.inserta(it); activo.entra(it.cells[0][0]); activo.cambio(); activo.dibuja();
  }
  function activaEq() { return reg.find((x) => x.t === 'eq' && x.ed === activo) || ultimaEq(); }
  function codigoLimpio(t) {          // el código que se ve: x^2/(y+1) y no (x^(2))/((y+1)); solo quita paréntesis que sobran
    let u = t.replace(/\^\(([\w.]+)\)/g, '^$1');
    for (let k = 0; k < 4; k++) u = u.replace(/\(\(([^()]*)\)\)/g, '($1)');          // ((…)) → (…)
    return u.replace(/\(([\w.^]+)\)\//g, '$1/').replace(/\/\(([\w.^]+)\)/g, '/$1');          // (x^2)/… → x^2/…   y   …/(y) → …/y
  }
  // Código ⇄ Nodos (Ctrl+K), como el WPF: la UNIDAD (todas las líneas del bloque: grupo abierto de archivo o programa for/while/if…end) se ve como un solo texto con sangría, y al volver cada línea es un nodo
  function unidadDe(r) {
    const g = r.el.parentElement; if (g && g.classList && g.classList.contains('grupo')) return reg.filter((x) => x.t === 'eq' && x.el.parentElement === g);
    if (r.prog) { const l = reg.filter((x) => x.t === 'eq' && x.prog === r.prog); if (l.length) return l; }
    return [r];
  }
  function alternaCodigo() {
    const act = activaEq(); if (!act) return false;
    const cod = reg.find((x) => x.cod && (x === act || (x.cod.unidad && x.cod.unidad.includes(act)))) || (act.cod ? act : null);
    if (cod) {          // código → nodos: una ecuación por línea (con la misma sangría) en el lugar del texto
      const ta = cod.cod, ux = ta.unidad, f0 = ta.fila, i0 = Math.max(0, reg.indexOf(ux[0]));
      const lineas = ta.value.replace(/\r/g, '').split('\n').filter((l) => l.trim());
      ux.forEach((x) => { const k = reg.indexOf(x); if (k >= 0) reg.splice(k, 1); const fx = x.el.closest('.fila'); x.el.remove(); if (fx && fx !== f0 && !fx.children.length) fx.remove(); });
      ta.remove(); cod.codRes.remove(); f0.querySelectorAll('.grupo').forEach((g) => { if (!g.children.length) g.remove(); });
      const n0 = reg.length; const it = { t: 'eq', codigo: lineas.join('\n') };
      const esProg = lineas.some((l) => /^\s*(for|while|if|prog|else|end|return)\b|=\s*prog\s*$/.test(l));
      let grupo = f0; if (lineas.length > 1) { grupo = document.createElement('div'); grupo.className = 'grupo'; f0.appendChild(grupo); }
      lineas.forEach((l) => { const sil = /;\s*$/.test(l), r = agregaEq(l.trim().replace(/;\s*$/, ''), { modo: ux[0].modo, grupo, oculto: ux[0].oculto }); r.original = it; r.sil = sil; r.auto = true; r.editado = true; if (esProg) { r.prog = it; r.ed.sangria = (l.match(/^\s*/)[0].length) * 2; r.el.style.marginLeft = r.ed.sangria * 5 + 'px'; } });
      const nuevas = reg.splice(n0); reg.splice(i0, 0, ...nuevas); f0.classList.remove('esCodigo');
      if (nuevas.length) activo = nuevas[nuevas.length - 1].ed; resolver(); redibuja(); return true;
    }
    const ux = unidadDe(act), f0 = ux[0].el.closest('.fila'); if (!f0) return false;
    const ta = document.createElement('textarea'); ta.className = 'cod'; ta.spellcheck = false;
    ta.value = ux.map((x) => ' '.repeat(Math.round((x.ed.sangria || 0) / 2)) + codigoLimpio(x.ed.texto()) + (x.sil ? ';' : '')).join('\n'); ta.rows = Math.max(1, ta.value.split('\n').length);
    const res = document.createElement('div'); res.className = 'cod-res';          // como el WPF: debajo del código, el resultado de cada línea
    const muestra = () => {          // se evalúa en una COPIA del entorno (sin pisar las variables de la hoja): sentencia por sentencia, los bloques for/while/if…end completos
      const out = []; let err = false, prof = 0, ini = -1; const E = HK.entorno || { v: {}, f: {}, l: {} }, env = { v: Object.assign({}, E.v), f: Object.assign({}, E.f), l: Object.assign({}, E.l) };
      ta.value.replace(/\r/g, '').split('\n').forEach((l, i) => {
        const t = l.split('%')[0].trim(); if (!t) return; const abre = /^(for|while|if|prog)\b|=\s*prog\s*$/.test(t), cierra = /^end\b/.test(t);
        if (abre) { if (prof === 0) ini = i; prof++; } else if (cierra && prof > 0) { prof--; if (prof === 0) { try { HK.M.programa(ta.value.split('\n').slice(ini, i + 1).map((s) => s.split('%')[0].trim()).filter(Boolean), env); } catch (e) { out.push('⚠ línea ' + (ini + 1) + ': ' + e.message); err = true; } } return; }
        if (prof > 0 || /^(else|elseif|function)\b/.test(t)) return;
        try { const u = HK.M.programa([t.replace(/;\s*$/, '') + (/;\s*$/.test(t) ? ';' : '')], env); if (!/;\s*$/.test(t) && u && u.v !== undefined && u.v !== null) { const v = valorRes(u.v); out.push('línea ' + (i + 1) + ':  ' + (v.kind === 'mat' ? 'matriz ' + v.mat.r + '×' + v.mat.c : v.texto)); } } catch (e) { out.push('⚠ línea ' + (i + 1) + ': ' + e.message); err = true; }
      });
      res.textContent = out.join('\n'); res.classList.toggle('err', err);
    };
    ta.unidad = ux; ta.fila = f0; act.cod = ta; act.codRes = res; ta.rep = act;
    ta.addEventListener('input', () => { ta.rows = Math.max(1, ta.value.split('\n').length); muestra(); if (HK.sug) HK.sug.enTextarea(ta); });
    ta.addEventListener('keydown', (e) => { e.stopPropagation(); if (e.ctrlKey && e.key.toLowerCase() === 'k') { e.preventDefault(); alternaCodigo(); } });
    ux.forEach((x) => { x.el.style.display = 'none'; });
    f0.appendChild(ta); f0.appendChild(res); f0.classList.add('esCodigo'); muestra(); ta.focus(); return true;
  }
  function nuevoCodigo(plantilla) {          // «＋ Código» (WPF): región nueva escrita directamente como script estilo MATLAB (for / while / if / function … end)
    const r = agregaEq('', {}); activo = r.ed; r.ed.cargar([]); alternaCodigo();
    if (r.cod) { r.cod.value = plantilla || '% escribe aquí un script (for / while / if / function … end)\n'; r.cod.rows = Math.max(2, r.cod.value.split('\n').length); r.cod.focus(); r.cod.select(); r.cod.dispatchEvent(new Event('input')); }
    r.el.scrollIntoView({ block: 'nearest' }); return r;
  }
  function ocultaBloque() {          // Ocultar bloque (Ctrl+H): la región con el cursor se esconde; Ctrl+Mayús+H muestra u oculta los bloques ocultos
    const r = activaEq(); if (!r) return false;
    r.oculto = !r.oculto; r.el.classList.toggle('oculto', r.oculto);
    if (r.oculto) { const l = eqs().filter((x) => !x.oculto); if (l.length) { const o = l[Math.max(0, l.indexOf(r) - 1)] || l[0]; activo = o.ed; } }
    redibuja(); return r.oculto;
  }
  function setModo(m) {          // Notación / Simbólica / Numérica de la región con el cursor (como en el WPF)
    const r = reg.find((x) => x.t === 'eq' && x.ed === activo) || ultimaEq(); if (!r) return false;
    r.modo = m; r.editado = true; resolver(); redibuja(); return true;
  }
  function ultimaEq() { for (let i = reg.length - 1; i >= 0; i--) if (reg[i].t === 'eq') return reg[i]; return null; }
  function eqEnFila(cv, x) { return eqDeFila(cv.closest('.fila'), x); }
  function eqDeFila(f, x) {          // la ecuación de la fila f más cercana en horizontal a x
    if (!f) return null; let mejor = null, dm = 1e9;
    for (const r of reg) { if (r.t !== 'eq' || r.enTexto || !f.contains(r.el)) continue; const b = r.ed.canvas.getBoundingClientRect(); if (!b.width) continue; const d = x < b.left ? b.left - x : x > b.right ? x - b.right : 0; if (d < dm) { dm = d; mejor = r; } }
    return mejor;
  }
  function filaEnY(y) {          // la fila (línea) del papel en cuya franja vertical cae y (con 4 px de holgura: también el hueco entre filas)
    let mejor = null, dm = 1e9;
    for (const f of document.querySelectorAll('#hoja .fila')) { const b = f.getBoundingClientRect(); if (!b.height) continue; const d = y < b.top ? b.top - y : y > b.bottom ? y - b.bottom : 0; if (d <= 4 && d < dm) { dm = d; mejor = f; } }
    return mejor;
  }
  function limpiaHuecos(excepto) {          // quita las ecuaciones VACÍAS que dejó un clic en un hueco (solo eran el indicador); si ya tienen algo, quedan
    for (const r of reg.slice()) {
      if (!r.huecoAuto || r === excepto) continue;
      if (r.ed.fila.length) { r.huecoAuto = false; r.el.classList.remove('hueco'); continue; }
      const pa = r.el.parentElement, fl = pa && pa.classList.contains('grupo') ? pa.parentElement : pa;          // la fila se toma ANTES de quitar el nodo (después ya no tiene padre y la fila vacía se quedaba, 16 px por clic)
      r.el.remove(); if (pa && pa.classList.contains('grupo') && !pa.children.length) pa.remove();
      if (fl && fl.classList.contains('fila') && !fl.children.length) fl.remove();
      reg.splice(reg.indexOf(r), 1); if (activo === r.ed) activo = null;
    }
  }
  function celda(c, orig, z) { return document.body.classList.contains('cuad') ? Math.floor(((c - orig) / z) / 20) * 20 : null; }          // con la cuadrícula visible (celdas de 20 px) el indicador cae en la celda del clic; sin ella, en el punto exacto
  // Deja el borde izquierdo/superior del LIENZO (lo que se ve) en (xd, yd) de la ventana. Se mide el lienzo, no el recuadro: al quedar seleccionado, el mover le suma 10 px de asa a la izquierda.
  function alineaIndicador(n, rx, ry, z, maxRelX, abajo, sube) {          // rx, ry: posición pedida RELATIVA a la hoja (sin zoom); la hoja se desplaza al aparecer el nodo (barra de desplazamiento), por eso se convierte con su rect de AHORA
    n.el.style.left = ''; n.el.style.marginTop = ''; n.el.style.top = '';
    const solo = n.el.classList.contains('hueco') && n.el.parentElement && n.el.parentElement.children.length === 1;          // indicador SOLO en su fila: la fila no ocupa alto (no empuja lo de abajo) y se coloca con `top`
    const h = hoja.getBoundingClientRect(), c = n.ed.canvas.getBoundingClientRect(), xd = h.left + rx * z, v = Math.min(Math.round((xd - c.left) / z), Math.round((h.left + maxRelX * z - c.left) / z - 18));
    let dy = 0;
    if (ry !== null) {
      const H = n.ed._yInk || c.height / z, nat = (c.top - h.top) / z;          // distancia del borde superior del lienzo a lo más bajo de lo dibujado, y posición natural del lienzo (no se puede subir más arriba que eso)
      let top = abajo ? ry - H : ry;          // con cuadrícula ry es la LÍNEA donde se apoya la parte inferior de la ecuación
      if (abajo && top < nat && !sube && !solo) top = document.body.classList.contains('cuad') ? Math.ceil((nat + H) / 20) * 20 - H : nat;          // no cabe encima: se apoya en la siguiente línea de la cuadrícula
      dy = Math.round(top - nat);
    }
    const g = document.body.classList.contains('cuad');          // con cuadrícula se ajusta hasta 1 px; sin ella, no se mueve por menos de 4–6 px
    if (v > (g ? 0 : 4)) n.el.style.left = v + 'px'; if (solo) { if (dy) n.el.style.top = dy + 'px'; } else if (dy > (g ? 0 : 6)) n.el.style.marginTop = dy + 'px'; else if (sube && dy < 0) n.el.style.top = dy + 'px';          // sube: el indicador puede quedar ENCIMA de su fila (sobre la parte libre de un texto), sin mover lo de debajo
    n.apoyo = abajo && ry !== null ? { rx, ry, z, maxRelX, left: n.el.style.left, mt: n.el.style.marginTop, tp: n.el.style.top, sube } : null;          // para volver a apoyarla en la línea cuando crece al teclear (si el usuario la mueve a mano, ya no)
  }
  function enHueco(e) { return e.target === papel || e.target === hoja || e.target === area || (e.target.classList && (e.target.classList.contains('fila') || e.target.classList.contains('pg'))); }
  function colocaHueco(filaRef, e, H0, Z0, sube) {          // indicador vacío EN el punto del clic, fuera de toda línea (o sobre la parte libre de un texto)
    const filas = [...hoja.querySelectorAll(':scope > .fila')], arriba = filaRef || filas.filter((fl) => fl.getBoundingClientRect().bottom <= e.clientY).pop() || null;
    let n = reg.find((r) => r.huecoAuto && r.t === 'eq' && r.ed.fila.length === 0 && r.el.parentElement && r.el.parentElement.children.length === 1);          // solo se reutiliza una vacía que esté SOLA en su línea (si comparte línea con otro nodo, moverla arrastraría esa línea entera)
    limpiaHuecos(n);
    if (!n) { n = sinSaltar(() => nuevaEq('')); n.huecoAuto = true; n.el.classList.add('hueco'); }          // nuevaEq la crea AL FINAL y la desplaza a la vista: sin sinSaltar, un clic arriba (p. ej. sobre el título) mandaba la hoja al final
    sinSaltar(() => insertaDespues(arriba, n));
    n.el.style.left = ''; n.el.style.marginTop = '';
    const z = Z0, hr = H0, sx = celda(e.clientX, hr.left, z), sy = celda(e.clientY, hr.top, z);
    const rx = sx === null ? (e.clientX - hr.left) / z : sx, ry = sy === null ? (e.clientY - hr.top) / z + 10 : sy + 20;
    activo = n.ed; n.ed.cur = { fila: n.ed.fila, i: 0 }; redibuja();
    const al = () => alineaIndicador(n, rx, ry, z, hr.width / z, true, sube); al(); requestAnimationFrame(() => requestAnimationFrame(al));
  }
  (papel || document).addEventListener('mousedown', (e) => {
    if (e.button !== 0) return;
    if (!enHueco(e)) {          // zona libre de una línea de SOLO texto (a la derecha de lo escrito, o bajo la última línea): también cuenta como hueco
      const t = e.target.closest ? e.target.closest('.txt') : null, fl = t && t.closest('.fila');
      if (!t || !fl || fl.parentElement !== hoja || [...fl.children].some((c) => !c.classList.contains('txt'))) return;
      const rg0 = document.createRange(); rg0.selectNodeContents(t);
      const tol = HK.tactil && HK.tactil.reciente() ? 12 : 2;          // con el DEDO (celular) se toca entre dos renglones del párrafo: eso es el texto, no un hueco para una ecuación nueva
      if ([...rg0.getClientRects()].some((q) => q.width > 0 && e.clientY >= q.top - tol && e.clientY <= q.bottom + tol && e.clientX <= q.right + 20)) return;
    }
    e.preventDefault(); if (document.activeElement && document.activeElement.blur && !esTeclado(document.activeElement)) document.activeElement.blur();
    const H0 = hoja.getBoundingClientRect(), Z0 = (H0.width / (hoja.offsetWidth || 1)) || 1;          // la hoja ANTES de crear nada: al aparecer el nodo puede salir la barra de desplazamiento y mover todo
    limpiaHuecos();          // el indicador anterior (ecuación vacía) se quita primero: así ocupa lo mismo que nada y no tapa las celdas de al lado
    let f = e.target.classList && e.target.classList.contains('fila') ? e.target : filaEnY(e.clientY); if (f && !f.isConnected) f = null;          // clic en la franja de una línea (hueco, margen izq./der., entre filas): el cursor se queda EN ESA LÍNEA, no baja a otra
    if (f) {
      const topF0 = f.getBoundingClientRect().top;
      const hijos = [...f.children].filter((c) => c.getBoundingClientRect().width > 0), dR = hijos.length ? Math.max(...hijos.map((c) => c.getBoundingClientRect().right)) : 0, frR = f.getBoundingClientRect().right;
      if (hijos.length && hijos.every((c) => !c.classList.contains('txt') || c.getBoundingClientRect().right < frR - 80) && e.clientX > dR + 6) {          // (una línea cuyo último elemento es un texto de ancho completo: el cursor se queda en ese texto)
                  // hueco libre DE LA MISMA LÍNEA, a la derecha de lo último (hasta el borde del papel): ahí aparece el indicador, como en Mathcad Prime; lo que se teclee nace en ese punto
        const enF = reg.filter((r) => r.el && f.contains(r.el));
        let n = enF.find((r) => r.t === 'eq' && !r.oculto && r.ed.fila.length === 0);
        limpiaHuecos(n);
        if (!n) { const ult = enF.slice().sort((a, b) => b.el.getBoundingClientRect().right - a.el.getBoundingClientRect().right)[0]; if (ult) { n = eqMisma(ult); n.huecoAuto = true; n.el.classList.add('hueco'); } }
        if (n) {
          const z = Z0, hr0 = H0, sx = celda(e.clientX, hr0.left, z), sy = celda(e.clientY, hr0.top, z);
          const rx = sx === null ? (e.clientX - hr0.left) / z : sx, ry = sy === null ? (e.clientY - hr0.top) / z + 10 : sy + 20;          // sin cuadrícula: el punto del clic queda a media altura del indicador; con cuadrícula: la parte inferior de la ecuación se apoya en la línea inferior de la celda del clic
          activo = n.ed; n.ed.cur = { fila: n.ed.fila, i: 0 }; redibuja();
          const al = () => alineaIndicador(n, rx, ry, z, (frR - hr0.left) / z, true); al(); requestAnimationFrame(() => requestAnimationFrame(al)); return;
        }
      }
      limpiaHuecos();
      const o = eqDeFila(f, e.clientX);
      if (o) { const b = o.ed.canvas.getBoundingClientRect(); activo = o.ed; o.ed.quitaSel(); o.ed.cur = { fila: o.ed.fila, i: e.clientX < b.left ? 0 : o.ed.fila.length }; redibuja(); return; }
      const t = [...f.querySelectorAll('.txt')].pop();          // la línea es solo texto: cursor al final de ese texto
      if (t) {
        const rg0 = document.createRange(); rg0.selectNodeContents(t); const rcs = [...rg0.getClientRects()].filter((q) => q.width > 0);
        const sobreTexto = rcs.some((q) => e.clientY >= q.top - 2 && e.clientY <= q.bottom + 2 && e.clientX <= q.right + 20);
        const tr = t.getBoundingClientRect();
        if (!sobreTexto && e.clientX >= tr.left && e.clientX <= tr.right) { colocaHueco(f, e, H0, Z0, true); return; }          // zona libre de un texto (a la derecha de lo escrito o bajo la última línea): ahí aparece el indicador
 t.focus(); const sel = getSelection(), rg = document.createRange(); rg.selectNodeContents(t); rg.collapse(e.clientX < t.getBoundingClientRect().left); sel.removeAllRanges(); sel.addRange(rg); return; }
    }
    // hueco libre fuera de toda línea (entre filas, debajo de todo): el indicador aparece EN ESE PUNTO (x e y del clic) y lo que se teclee nace ahí
    colocaHueco(null, e, H0, Z0, false);
  });
  let menuCtx = null;
  function cierraCtx() { if (menuCtx) { menuCtx.remove(); menuCtx = null; } }
  document.addEventListener('mousedown', (e) => { if (menuCtx && !menuCtx.contains(e.target)) cierraCtx(); });
  (papel || document).addEventListener('contextmenu', (e) => {
    e.preventDefault(); cierraCtx();
    const y = e.clientY, filas = [...hoja.querySelectorAll(':scope > .fila')]; let ref = null;
    for (const f of filas) if (f.getBoundingClientRect().bottom <= y + 2) ref = f;
    const m = document.createElement('div'); m.className = 'ctx'; m.style.left = e.clientX + 'px'; m.style.top = e.clientY + 'px';
    for (const [t, fn] of [['Ecuación aquí', () => aqui(ref, () => nuevaEq(''))], ['Texto aquí', () => aqui(ref, () => nuevoTxt('Texto…'))], ['Deslizador aquí', () => { const n = prompt('Nombre del deslizador', 'a'); if (n) { agregaSlider(n, 0, 10, 1, 0.1); insertaDespues(ref, reg[reg.length - 1]); resolver(); } }]]) {
      const b = document.createElement('button'); b.textContent = t; b.onmousedown = (ev) => ev.preventDefault(); b.onclick = () => { cierraCtx(); fn(); }; m.appendChild(b);
    }
    document.body.appendChild(m); menuCtx = m;
  });
  function sinSaltar(fn) { const st = area ? area.scrollTop : 0, sl = area ? area.scrollLeft : 0; const r = fn(); if (area) { area.scrollTop = st; area.scrollLeft = sl; } return r; }          // crea/mueve una región SIN desplazar la hoja (nuevaEq/nuevoTxt la añaden al final y hacen scrollIntoView/focus)
  function aqui(ref, crear) { const r = sinSaltar(crear); sinSaltar(() => insertaDespues(ref, r)); if (r && r.el) r.el.scrollIntoView({ block: 'nearest' }); return r; }          // región nueva EN su sitio (tras la fila ref) y a la vista, sin pasar por el final de la hoja
  function insertaDespues(ref, r) {          // mueve la región recién creada justo después de la fila de referencia (y en el orden de cálculo)
    if (!r) return; const fila = r.el.parentElement.classList.contains('grupo') ? r.el.parentElement.parentElement : r.el.parentElement;
    if (ref) hoja.insertBefore(fila, ref.nextSibling); else hoja.insertBefore(fila, hoja.firstChild);
    reg.splice(reg.indexOf(r), 1); let k = 0; for (let i = 0; i < reg.length; i++) { if (ref && ref.contains(reg[i].el)) k = i + 1; } if (!ref) k = 0; reg.splice(k, 0, r);
    resolver();
  }
  G.addEventListener('resize', redibuja);

  // ---------------------------------------------------------------- abrir / guardar .hmath
  var numHoja = false;          // var: limpia() (más arriba) también la usa
  function abre(json, anexa) {          // anexa: PEGAR regiones al final (no borra la hoja; el estilo solo se toma si la hoja está vacía)
    const d = typeof json === 'string' ? JSON.parse(json) : json;
    if (Array.isArray(d.items) && d.items.length > 3000) throw new Error('hoja demasiado grande (maximo 3000 regiones)');
    if ((d.items || []).some((q) => q && q.t === 'eq' && typeof q.codigo === 'string' && q.codigo.length > 100000)) throw new Error('una ecuacion es demasiado larga (maximo 100000 caracteres)');
    const vacia = reg.every((r) => r.bienvenida || (r.t === 'eq' && !r.enTexto && !r.ed.texto().trim())); if (!anexa || vacia) limpia();
    if (!anexa || vacia) numHoja = !!d.numerico;
    if (!anexa || vacia) { if (HK.ponTema) HK.ponTema(d.tema); if (HK.app && HK.app.ponDisposicion) HK.app.ponDisposicion(d); }          // tema «mathcad» (hoja de un .mcdx), papel, encabezado propio y numeración: viajan con la hoja          // hoja numérica (#numerico de Hekatan LISP): viaja al guardar, copiar y exportar
    if (!anexa || vacia) { const lisp = d.estilo === 'lisp'; document.body.classList.toggle('lisp', lisp); document.body.classList.remove('sinpag');          // hoja de Hekatan LISP: compacta (estilo «lisp») pero CON páginas: se ven el límite de hoja y los saltos de página (Jorge, 19-nov-2026); «Hoja con páginas» la vuelve continua
      if (HK.app) { if (lisp) { HK.app.setTxt(Math.round(d.txt || 15)); HK.app.setEq(Math.round(d.eq || 15)); } else if (HK.app.estiloLisp) { HK.app.setTxt(13); HK.app.setEq(14); } HK.app.estiloLisp = lisp; } }
    if (!anexa || vacia) { const gp = typeof d.gap === 'number' ? d.gap : 6; document.documentElement.style.setProperty('--gapfila', Math.max(0, gp + 8) + 'px'); document.documentElement.style.setProperty('--margfila', Math.min(2, 2 + (gp - 6) * 0.9) + 'px'); }          // interlineado de la hoja (campo «gap» del .hmath, como el WPF): 6 → 14 px (como antes), -4 → 4 px
    const dxs = [];
    const ultimoCom = (cod) => { let u = null; for (const l of String(cod || '').split('\n')) { const m = /\s%\s(.*)$/.exec(l.replace(/\r/g, '')); if (m) u = m[1].trim(); } return u; };
    // hojas guardadas antes del 2-dic-2026: cada vez que la página recuperaba la hoja, la nota de una fórmula («Logan 3.2.1») se añadía otra vez → se quitan las copias
    { const L = [], src = d.items || []; let com = null; for (const x of src) { if (x && x.t === 'texto' && x.mismaLinea && !x.titulo && com !== null && String(x.text || '').trim() === com) continue; L.push(x); com = x && x.t === 'eq' ? ultimoCom(x.codigo) : null; } if (L.length !== src.length) d.items = L; }
    for (let it of d.items || []) {
      if (it.dx || it.dy) dxs.push([reg.length, it.dx || 0, it.dy || 0]);
      if (it.t === 'texto') { const r = agregaTxt(it.text, it.titulo, it.nivel, it.mismaLinea); if (it.nota) r.el.classList.add('nota'); if (it.debajo) { r.debajo = true; r.el.parentElement.classList.add('debajo'); }          // «debajo»: va bajo el dibujo «lado = derecha» que tiene al lado (no al lado de él)
        if (it.html) { limpioHtml(r.el, it.html); r.fuente = it.fuente || it.text; r.htmlIni = r.el.innerHTML; } }          // r.fuente: el «#:» original (A_n, ^{-1}, det(A)…): si el texto no se toca, se exporta tal cual
      else if (it.t === 'parrafo') {          // párrafo del WPF: [{s:texto,b,i,u}, {eq:código,m:0|1|2}, {img:data:…}]
        const r = agregaTxt('', !!it.titulo, it.nivel, it.mismaLinea);
        for (const g of it.seg || []) {
          if (g.eq != null) { const q = agregaEqEnTexto(r.el, g.eq, g.m == null ? 2 : g.m, null); q.auto = true; continue; }
          if (Array.isArray(g.sis)) {          // sistema de ecuaciones con llave «{»: una ecuación editable por fila (como Hekatan LISP y el WPF)
            const caja = document.createElement('span'); caja.className = 'hk-sis'; caja.contentEditable = 'false'; caja.style.cssText = 'display:inline-flex;align-items:stretch;vertical-align:middle;margin:.25em 0';
            caja.innerHTML = '<svg viewBox="0 0 10 100" preserveAspectRatio="none" style="width:.65em;flex:none;overflow:visible"><path d="M9.5,1 C3.5,1 6.5,47 1,50 C6.5,53 3.5,99 9.5,99" fill="none" stroke="currentColor" stroke-width="1.3" vector-effect="non-scaling-stroke"/></svg>';
            const col = document.createElement('span'); col.style.cssText = 'display:inline-flex;flex-direction:column;row-gap:.3em;padding:.15em 0 .15em .35em'; caja.appendChild(col); r.el.appendChild(caja);
            for (const c of g.sis) { const fila = document.createElement('span'); fila.style.display = 'block'; col.appendChild(fila); const q = agregaEqEnTexto(fila, c, g.m == null ? 2 : g.m, null); q.auto = true; }
            continue;
          }
          if (g.img && /^data:image\//i.test(g.img)) { const im = document.createElement('img'); im.src = g.img; if (g.w > 0) im.style.width = Math.min(+g.w, 2000) + 'px'; im.style.maxWidth = '100%'; im.style.height = 'auto'; r.el.appendChild(im); continue; }          // g.w: ancho de la imagen (p. ej. «display-width» de un .mcdx); nunca más ancha que la hoja
          let nodo = document.createTextNode(g.s || ''); for (const [k, tg] of [['u', 'u'], ['i', 'i'], ['b', 'b']]) if (g[k]) { const w = document.createElement(tg); w.appendChild(nodo); nodo = w; }
          if (g.va === 'sup' || g.va === 'sub') { const w = document.createElement(g.va); w.appendChild(nodo); nodo = w; }          // «A^{-1}», «ε_{x}» del párrafo (HlispMixto.cs)
          r.el.appendChild(nodo);
        }
      }
      else if (it.t === 'slider') agregaSlider(it.nombre, it.min, it.max, it.valor, it.inc, it.mismaLinea, it);
      else if (it.t === 'cad') agregaCad(it.codigo || CAD_CAB, it.titulo, it.mismaLinea);
      else if (it.t === 'raw') agregaRaw(it.text, it.oculto, it.mismaLinea);
      else if (it.t === 'eq') {
        if (it.teclas != null && it.codigo == null) { const tc = HK.teclasACodigo(it.ini, it.teclas); it = Object.assign({}, it, { codigo: tc.codigo, modo: tc.notacion ? 2 : it.modo }); }          // formato nuevo del WPF: lo tecleado
        const todas = String(it.codigo || '').split(String.fromCharCode(10)).map((l) => l.split(String.fromCharCode(13)).join('')).filter((l) => l.trim());
        const esProg = todas.some((l) => /^\s*(for|while|if|prog|function|else|end|return)\b|=\s*prog\s*$/.test(l));
        const c = contenedor(it.mismaLinea); let grupo = c;
        if (todas.length > 1) { grupo = document.createElement('div'); grupo.className = 'grupo'; c.appendChild(grupo); }
        let comentario = null;
        todas.forEach((l, i) => {
          const mc = /\s%\s(.*)$/.exec(l); if (mc) { l = l.slice(0, mc.index); if (!esProg && !it.oculto) comentario = mc[1]; }          // «expr % comentario»: el comentario va en gris, en la misma línea
          const uRaw = it.unidades && typeof it.unidades === 'object' ? it.unidades[i] : (todas.length === 1 ? it.unidad : null);          // «unidades»: {"0":"cm"} por línea, el formato del WPF (UnidadRes: clic sobre el resultado y teclear la unidad, como Mathcad)
          let uS = typeof uRaw === 'string' && /^'?[A-Za-zµμΩ°%Å][A-Za-zµμΩ°%Å'^*\/·()0-9.\s-]*$/.test(uRaw.trim()) ? uRaw.trim().replace(/'/g, '') : null;
          { const mu = /^(.*=)\s*('[A-Za-zµμΩ°%Å][A-Za-zµμΩ°%Å'^*\/()0-9.\s-]*)$/.exec(l); if (!uS && mu && /[^=<>!]=[^=]/.test(mu[1].slice(0, -1)) && !/\s%\s/.test(l)) { l = mu[1]; uS = mu[2].trim().replace(/'/g, ''); } }          // «x = expr = 'cm^2» tecleado
          const sil = /;\s*$/.test(l), r = agregaEq(l.trim().replace(/;\s*$/, ''), { modo: it.modo, grupo, oculto: it.oculto });
          if (uS) r.uSal = uS;
          r.original = it; r.sil = sil; r.auto = true; if (esProg) { r.prog = it; r.ed.sangria = (l.match(/^\s*/)[0].length) * 2; r.el.style.marginLeft = r.ed.sangria * 5 + 'px'; }
        });
        if (comentario) { const tc = agregaTxt(comentario, false, 1, true); tc.el.contentEditable = 'true'; tc.el.classList.add('nota'); tc.notaDe = it; }          // nota de Hekatan LISP («x = 8 'centro…»): pegada a su ecuación, como el WPF
      }
    }
    for (const [i, x, y] of dxs) { const r = reg[i]; if (!r || !r.el) continue; const u = r.el.parentElement && r.el.parentElement.classList.contains('grupo') ? r.el.parentElement : r.el; if (x) { if (u.classList.contains('txt') || u.classList.contains('slider')) u.style.marginLeft = x + 'px'; else u.style.left = x + 'px'; } if (y) u.style.marginTop = y + 'px'; }
    apilaDibDer();
    calculaConAviso();          // la hoja se VE ya (fórmulas y textos); los resultados llegan después, con «calculando… N s» arriba
  }
  // formato del texto (negrita, tamaño, tabla…): solo etiquetas y estilos de una lista corta
  const ETQ = /^(B|I|U|S|STRIKE|SUB|SUP|A|BR|SPAN|FONT|DIV|P|UL|OL|LI|TABLE|TBODY|TR|TD|TH|IMG)$/;
  // solo propiedades de formato: nada de position/z-index/inset (taparían la interfaz con un aviso falso)
  const CSS_OK = /^(color|background|background-color|font|font-family|font-size|font-weight|font-style|text-decoration|text-align|vertical-align|line-height|border|border-collapse|border-left|border-right|border-top|border-bottom|border-radius|display|border-color|border-style|border-width|padding|margin|width|height|white-space)$/;
  function estiloSeguro(c) {
    const v = c.getAttribute('style') || '', ok = [];
    for (const par of v.split(';')) { const i = par.indexOf(':'); if (i < 0) continue; const k = par.slice(0, i).trim().toLowerCase(), val = par.slice(i + 1).trim(); if (CSS_OK.test(k) && (k !== 'display' || /^(inline|inline-block|inline-table|block)$/.test(val)) && !/url\(|expression|@import|javascript|[<>\\]/i.test(val)) ok.push(k + ':' + val); }
    c.setAttribute('style', ok.join(';')); return ok.length > 0;
  }
  function limpioHtml(el, html) {
    const t = document.createElement('template'); t.innerHTML = html;
    (function lim(n) {
      for (const c of [...n.children]) {
        if (!ETQ.test(c.tagName)) { c.replaceWith(document.createTextNode(c.textContent)); continue; }
        for (const a of [...c.attributes]) {
          const ok = (a.name === 'style' && estiloSeguro(c)) || (c.tagName === 'A' && a.name === 'href' && /^(https?:|#)/i.test(a.value)) || (c.tagName === 'IMG' && a.name === 'src' && /^data:image\//i.test(a.value)) || (c.tagName === 'FONT' && /^(face|size|color)$/.test(a.name)) || (c.tagName === 'SPAN' && c.className === 'coment' && /^(title|class)$/.test(a.name)) || (c.tagName === 'SUP' && /^(title|class)$/.test(a.name)) || /^(colspan|rowspan)$/.test(a.name);
          if (!ok) c.removeAttribute(a.name);
        }
        if (c.tagName === 'A') { c.setAttribute('rel', 'noopener noreferrer'); c.setAttribute('target', '_blank'); }
        lim(c);
      }
    })(t.content);
    el.innerHTML = ''; el.appendChild(t.content);
  }
  function codigoWpf(c, enTexto) {
    c = String(c || '').trim(); const fin = c.endsWith('→') ? '→' : (c.endsWith('=') && !c.endsWith('==') && !/[<>!≠≤≥]=$/.test(c)) ? '=' : '';
    if (!fin) return c;
    const cuerpo = c.slice(0, -1).trim(); let d = 0, ix = -1;
    for (let i = 0; i < cuerpo.length; i++) { const k = cuerpo[i]; if (k === '(' || k === '[') d++; else if (k === ')' || k === ']') d--; else if (k === '=' && d === 0 && cuerpo[i + 1] !== '=' && cuerpo[i - 1] !== '=' && !/[<>!]/.test(cuerpo[i - 1] || '')) { ix = i; break; } }
    if (ix < 1) return cuerpo;          // «expr =»  →  «expr» (en el WPF una línea con solo la expresión muestra su valor)
    return enTexto ? cuerpo : cuerpo + '\n' + cuerpo.slice(0, ix).trim();          // «a = expr =»  →  «a = expr» y debajo «a»
  }
  function mismaLineaDe(r) {          // ¿va en la misma línea que la región anterior? (lugar en su fila; una pieza de un grupo de varias líneas solo cuenta la primera)
    const g = r.el.parentElement; if (!g) return false;
    if (g.classList.contains('grupo')) return g.firstElementChild === r.el && g.parentElement.firstElementChild !== g;
    return g.firstElementChild !== r.el && g.classList.contains('fila');
  }
  function guarda(filtro) {          // filtro: solo esas regiones (copiar lo seleccionado)
    const items = [], origYa = new Set(), origTocado = new Set(reg.filter((x) => x.editado && x.original).map((x) => x.original));          // un grupo con UNA línea editada ya no se copia del original
    const emp = (r, o) => { const u = r.el && r.el.parentElement, g = u && u.classList && u.classList.contains('grupo') ? u : r.el, l = g && g.style ? parseFloat((g.classList.contains('txt') || g.classList.contains('slider')) ? g.style.marginLeft : g.style.left) : 0; if (l) o.dx = Math.round(l); const t = g && g.style ? parseFloat(g.style.marginTop) : 0; if (t) o.dy = Math.round(t); items.push(o); };          // posición horizontal libre (desplazar)
    const vaOriginal = (o) => reg.some((x) => x.original === o && !x.editado && (!filtro || filtro(x))) && !origTocado.has(o);          // ¿la fórmula de esta nota se guarda tal cual (con su «% comentario»)?
    for (const r of reg) {
      if (filtro && !filtro(r)) continue;
      if (r.t === 'txt' && r.notaDe && vaOriginal(r.notaDe)) continue;          // la nota ya va dentro del código de su fórmula: guardarla además como texto la duplicaba al recuperar la hoja
      if (r.t === 'txt' && r.el.querySelector('.ifx')) {          // párrafo con fórmulas dentro: segmentos como el WPF
        const seg = []; (function rec(n) {
          for (const c of n.childNodes) {
            if (c.nodeType === 3) { if (!c.nodeValue) continue; const p = c.parentElement, g = { s: c.nodeValue }; if (p.closest('b,strong')) g.b = 1; if (p.closest('i,em')) g.i = 1; if (p.closest('u')) g.u = 1; if (p.closest('sup')) g.va = 'sup'; else if (p.closest('sub')) g.va = 'sub'; seg.push(g); }
            else if (c.classList && c.classList.contains('hk-sis')) { const qs = [...c.querySelectorAll('.ifx')].map((sp) => reg.find((x) => x.enTexto && x.spanTxt === sp)).filter(Boolean); seg.push({ sis: qs.map((q) => codigoWpf(q.editado || !q.codigo ? q.ed.texto() : q.codigo, true)), m: 2 }); }          // sistema con llave: vuelve a ser UN «$ec1; ec2$»
            else if (c.classList && c.classList.contains('ifx')) { const q = reg.find((x) => x.enTexto && x.spanTxt === c); if (q) seg.push({ eq: codigoWpf(q.editado || !q.codigo ? q.ed.texto() : q.codigo, true), m: q.modo }); }
            else if (c.tagName === 'BR') seg.push({ s: '\n' }); else if (c.tagName === 'IMG' && /^data:image\//i.test(c.getAttribute('src') || '')) seg.push({ img: c.getAttribute('src') }); else rec(c);
          }
        })(r.el); const o = { t: 'parrafo', seg }; if (r.titulo) { o.titulo = true; o.nivel = r.nivel; } if (mismaLineaDe(r)) o.mismaLinea = true; emp(r, o);
      }
      else if (r.t === 'txt') { const o = { t: 'texto', text: r.el.textContent }; if (r.titulo) { o.titulo = true; o.nivel = r.nivel; } if (r.debajo) o.debajo = true; if (r.el.classList.contains('nota')) o.nota = true; if (mismaLineaDe(r)) o.mismaLinea = true; if (r.el.querySelector('*') || r.el.getAttribute('style')) o.html = r.el.innerHTML; if (r.fuente && r.el.innerHTML === r.htmlIni) o.fuente = r.fuente; emp(r, o); }
      else if (r.t === 'slider') emp(r, { t: 'slider', nombre: r.nombre, min: r.min, max: r.max, valor: r.valor, inc: r.inc, ...(r.anim ? { anim: true } : {}), ...(r.local ? { local: true } : {}), ...(r.paso ? { paso: true } : {}), ...(r.solo ? { solo: true } : {}), ...(mismaLineaDe(r) ? { mismaLinea: true } : {}) });
      else if (r.t === 'cad') emp(r, { t: 'cad', codigo: r.ta.value, ...(r.titulo ? { titulo: r.titulo } : {}), ...(mismaLineaDe(r) ? { mismaLinea: true } : {}) });
      else if (r.t === 'raw') emp(r, { t: 'raw', text: r.ta.value, ...(r.oculto ? { oculto: true } : {}), ...(mismaLineaDe(r) ? { mismaLinea: true } : {}) });
      else if (r.enTexto) continue;          // ya va dentro de su párrafo
      else if (!r.editado && r.original && r.original.t === 'eq' && !origTocado.has(r.original)) { if (!origYa.has(r.original)) { origYa.add(r.original); const o = Object.assign({}, r.original); delete o.mismaLinea; delete o.dx; delete o.dy;
        if (/\s%\s/.test(String(o.codigo || '')) && !o.oculto && !r.prog) {          // la nota se editó o se borró: el «% comentario» del código la sigue
          const nt = reg.find((x) => x.notaDe === r.original), tx = nt ? nt.el.textContent.replace(/\s+/g, ' ').trim() : '', ls = String(o.codigo).split('\n'); let k = -1; ls.forEach((l, i) => { if (/\s%\s/.test(l)) k = i; });
          const m = /^(.*?)\s%\s(.*)$/.exec(ls[k].replace(/\r/g, '')); if (m && m[2].replace(/\s+/g, ' ').trim() !== tx) { ls[k] = tx ? m[1] + ' % ' + tx : m[1]; o.codigo = ls.join('\n'); delete o.orig; }
        }
        if (mismaLineaDe(r)) o.mismaLinea = true; emp(r, o); } }
      else emp(r, { t: 'eq', codigo: codigoWpf(r.editado || !r.codigo ? r.ed.texto() : r.codigo), modo: r.modo, ...(r.uSal ? { unidades: { 0: r.uSal } } : {}), ...(r.oculto ? { oculto: true } : {}), ...(mismaLineaDe(r) ? { mismaLinea: true } : {}) });
    }
    const lisp = document.body.classList.contains('lisp');          // el estilo de Hekatan LISP viaja con la hoja (como el WPF)
    return JSON.stringify({ formato: 'hmath 1', eq: lisp && HK.app && HK.app.getEq ? HK.app.getEq() : 14, txt: lisp && HK.app && HK.app.getTxt ? HK.app.getTxt() : 16, gap: 6, fmt: 0, ...(lisp ? { estilo: 'lisp' } : {}), ...(numHoja ? { numerico: true } : {}), ...(HK.tema ? { tema: HK.tema } : {}), ...(HK.app && HK.app.disposicion ? HK.app.disposicion() : {}), items }, null, 1);
  }
  // ---------------------------------------------------------------- acciones que usa la cinta (app.js)
  function nuevaEq(codigo, mismo, modo) { const r = agregaEq(codigo || '', { mismaLinea: !!mismo, modo: modo || 0 }); activo = r.ed; r.ed.cargar(codigo ? HK.codigoAFilas(codigo) : []); if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); resolver(); r.el.scrollIntoView({ block: 'nearest' }); return r; }
  function nuevaTabla(filas, cols) {          // «Tabla»: bloque propio (se desplaza solo, como cualquier región); celdas editables
    const c = Math.max(1, cols || 3), f = Math.max(1, filas || 3), cel = '<td>&nbsp;</td>'.repeat(c);
    const r = agregaTxt('', false); r.el.innerHTML = '<table border="1" style="border-collapse:collapse">' + ('<tr>' + cel + '</tr>').repeat(f) + '</table>'; r.tabla = true;
    r.el.scrollIntoView({ block: 'nearest' }); const td = r.el.querySelector('td'); if (td) { r.el.focus(); const g = getSelection(), rg = document.createRange(); rg.selectNodeContents(td); rg.collapse(true); g.removeAllRanges(); g.addRange(rg); } return r;
  }
  function nuevoTxt(t) { const r = agregaTxt(t || 'Texto…', false); r.el.focus(); if (!t) { const g = getSelection(), rg = document.createRange(); rg.selectNodeContents(r.el); g.removeAllRanges(); g.addRange(rg); } return r; }
  function nuevoSlider(n) { n = n || prompt('Nombre del deslizador', 'a'); if (n) { agregaSlider(n, 0, 10, 1, 0.1); resolver(); } }
  function escribe(txt) {          // teclea en la ecuación activa (o crea una): «~» = Espacio
    if (!activo) nuevaEq('');
    for (const c of txt) activo.tecla({ key: c === '~' ? ' ' : c, preventDefault() {}, ctrlKey: false, metaKey: false });
    activo.dibuja();
  }
  function tam(clase, d) { const el = document.documentElement; const k = clase === 'txt' ? '--txt' : '--eq'; const v = Math.max(8, Math.min(30, (parseFloat(getComputedStyle(el).getPropertyValue(k)) || (clase === 'txt' ? 16 : 14)) + d)); el.style.setProperty(k, v); aplicaTam(); return v; }
  function aplicaTam() { const el = document.documentElement, t = parseFloat(getComputedStyle(el).getPropertyValue('--txt')) || 16, e = parseFloat(getComputedStyle(el).getPropertyValue('--eq')) || 14; el.style.setProperty('--txtpx', t + 'px'); reg.forEach((r) => { if (r.t === 'eq') r.ed.tam = e; }); redibuja(); }
  function descarga(nombre) { const a = document.createElement('a'); a.href = URL.createObjectURL(new Blob([guarda()], { type: 'application/json' })); a.download = (nombre || 'hoja') + '.hmath'; a.click(); }
  function nuevoCad(codigo) { const r = agregaCad(codigo == null ? CAD_CAB : codigo); r.el.scrollIntoView({ block: 'nearest' }); return r; }
  function cadAgrega(linea) {          // agrega una instrucción al bloque CAD con el foco, si no al último; si no hay ninguno, lo crea
    const cads = reg.filter((x) => x.t === 'cad'), r = cads.find((x) => x.ta === document.activeElement) || cads[cads.length - 1];
    if (!r) return nuevoCad(CAD_CAB + '\n' + linea);
    r.ta.value = r.ta.value.replace(/\s*$/, '') + '\n' + linea; r.dibuja(); r.el.scrollIntoView({ block: 'nearest' }); return r;
  }
  function cadExporta(tipo) { const r = reg.filter((x) => x.t === 'cad').pop(); if (!r) return false; if (tipo === 'dwg') { HK.cad.bajaDwg(r.ents).then((n) => HK.app.estado('DWG guardado: dibujo.dwg (' + n + ' bytes)')).catch((x) => HK.app.estado('No se pudo guardar el DWG: ' + x.message)); return true; } HK.cad.baja(tipo === 'lsp' ? 'dibujo.lsp' : 'dibujo.dxf', tipo === 'lsp' ? HK.cad.aLsp(r.ents, 'dibujo') : HK.cad.aDxf(r.ents), 'text/plain'); return true; }
  function siguienteEq() { const l = reg.filter((r) => r.t === 'eq' && !r.oculto), i = l.findIndex((r) => r.ed === activo); const n = l[i + 1] || l[0]; if (n) { activo = n.ed; n.ed.cur = { fila: n.ed.fila, i: n.ed.fila.length }; redibuja(); n.el.scrollIntoView({ block: 'nearest' }); } }
  function fracVar() { if (!activo) nuevaEq(''); escribe('/'); const p = activo.cur.fila._p; if (p && p.it.t === 'frac') { p.it.diag = true; activo.cambio(); } }          // «Var. fracción»: fracción diagonal a⁄b
  HK.hoja = { nuevaTabla, nuevoCodigo, fracVar, modoManual: (f) => { calcManual = !!f; if (!f) resolver(true); }, siguienteEq, nuevoCad, cadAgrega, cadExporta, abre, guarda, resolver, agregaEq, agregaTxt, agregaSlider, reg, limpia, activar: (r) => { activo = r.ed; redibuja(); }, nuevaEq, eqEnTexto, setModo, bloque, insertaMat, nuevoTxt, nuevoSlider, escribe, tam, descarga, hayActivo: () => !!activo, desactiva: () => { activo = null; if (document.activeElement && document.activeElement.blur) document.activeElement.blur(); redibuja(); }, quitaRegs: (u) => { for (let i = reg.length - 1; i >= 0; i--) if (u.contains(reg[i].el)) { if (reg[i].ed && reg[i].ed === activo) activo = null; reg.splice(i, 1); } }, activa: () => activo, alternaCodigo, ocultaBloque, redibuja: () => { redibuja(); } };
  if (!/[?&]vacia/.test(location.search)) { agregaTxt('Hekatan Math Studio', true, 1); agregaTxt('Pulsa «Ecuación» en la cinta, o haz clic en la hoja, y teclea: «/» fracción, «^» exponente, «_» subíndice, «\\» raíz, «(» paréntesis; Espacio sale del hueco. El resultado solo aparece cuando terminas con «=».', false); resolver(); nuevaEq(''); reg.forEach((r) => { r.bienvenida = true; }); }          // bienvenida: al pegar regiones se reemplaza (la hoja cuenta como vacía)
})(window);

// imprimir / PDF: las fórmulas se vuelven a dibujar a 4× (nítidas en papel) y luego a la resolución de pantalla
(function () {
  const redibuja = () => { const H = window.HK && window.HK.hoja; if (H && H.reg) H.reg.forEach((r) => { if (r.t === 'eq' && r.ed && r.ed.dibuja) r.ed.dibuja(); }); };
  window.addEventListener('beforeprint', () => { window.HK._imprimiendo = true; redibuja(); });
  window.addEventListener('afterprint', () => { window.HK._imprimiendo = false; redibuja(); });
})();
