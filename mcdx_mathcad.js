// .mcdx de Mathcad Prime → hoja de Math Studio con el TEMA «mathcad»: la misma hoja (textos con su formato, posiciones, páginas, encabezado),
// unidades nativas (tonf = tonelada corta como en Mathcad), la unidad de salida de cada resultado, cadenas «Ok», sin renombrar variables redefinidas,
// sin paréntesis de más y desigualdades encadenadas. Se apoya en el lector de mcdx.js (que no cambia: mismo resultado que el WPF) y en la región «R» de cada item.
(function (G) {
  const HK = G.HK = G.HK || {};
  const ML = 'http://schemas.mathsoft.com/math50';
  const N = (e) => e.localName, Els = (e) => e ? [...e.children] : [];
  const HP = 925.9843;          // alto útil de la página A4 de Mathcad Prime (px): medido en el PDF que exporta Mathcad

  // ------------------------------------------------------------------ texto (FlowDocument XAML) → HTML con negrita, colores, tamaño, sub/superíndice
  const esc = (t) => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
  const col = (c) => (c && /^#[0-9A-Fa-f]{8}$/.test(c) && c.slice(1, 3) !== '00') ? '#' + c.slice(3) : null;
  HK.mcdxXamlHtml = function (doc) {
    const out = [];
    function inl(e, st) {
      if (e.nodeType === 3) return esc(e.data);
      if (e.nodeType !== 1) return '';
      const t = N(e); st = Object.assign({}, st);
      if (t === 'LineBreak') return '<br>';
      if (t === 'Run' && !e.getAttribute('style') && e.textContent === ' ') return '⁣';          // hueco de una fórmula dentro del texto
      if (e.getAttribute('FontWeight') === 'Bold' || t === 'Bold') st.b = 1; if (e.getAttribute('FontStyle') === 'Italic' || t === 'Italic') st.i = 1;
      const bg = col(e.getAttribute('Background')); if (bg) st.bg = bg; const fg = col(e.getAttribute('Foreground')); if (fg && fg !== '#000000') st.fg = fg;
      const fs = parseFloat(e.getAttribute('FontSize')); if (fs && Math.abs(fs - 14.6667) > 0.1) st.fs = fs;
      let h = ''; for (const c of e.childNodes) h += inl(c, {});
      const css = [st.b ? 'font-weight:bold' : '', st.i ? 'font-style:italic' : '', st.bg ? 'background:' + st.bg : '', st.fg ? 'color:' + st.fg : '', st.fs ? 'font-size:' + st.fs.toFixed(2) + 'px' : ''].filter(Boolean).join(';');
      if (h && css) h = '<span style="' + css + '">' + h + '</span>';
      const ba = e.getAttribute('BaselineAlignment') || (/^Subscript/.test(t) ? 'Subscript' : /^Superscript/.test(t) ? 'Superscript' : '');
      if (h && ba === 'Subscript') h = '<sub>' + h + '</sub>'; else if (h && ba === 'Superscript') h = '<sup>' + h + '</sup>';
      return h;
    }
    (function bloque(e) {
      for (const c of Els(e)) {
        const t = N(c);
        if (t === 'Paragraph') { let h = ''; for (const x of c.childNodes) h += inl(x, {}); const bg = col(c.getAttribute('Background')), al = c.getAttribute('TextAlignment'); const css = [bg ? 'background:' + bg : '', al && al !== 'Left' ? 'text-align:' + al.toLowerCase() : ''].filter(Boolean).join(';'); out.push('<div' + (css ? ' style="' + css + '"' : '') + '>' + (h || '<br>') + '</div>'); }
        else if (t === 'List' || t === 'ListItem' || t === 'Section') bloque(c);
      }
    })(doc.documentElement);
    return out.join('');
  };

  // ------------------------------------------------------------------ región de cálculo: qué es y en qué unidad se muestra el resultado
  function unid(e) {
    const t = N(e);
    if (t === 'id') return e.textContent.trim();
    if (t === 'real') return e.textContent.trim();
    if (t === 'parens') return '(' + unid(Els(e)[0]) + ')';
    if (t === 'apply') { const [op, ...a] = Els(e); const s = a.map(unid); const o = N(op); if (o === 'pow') return s[0] + '^' + s[1]; if (o === 'mult' || o === 'scale') return s.join('*'); if (o === 'div') return s[0] + '/' + s[1]; }
    return '?';
  }
  HK.mcdxInfoMate = function (e, res, Ident) {
    const op = N(e), ev = op === 'eval' ? e : op === 'define' ? Els(e).find((x) => N(x) === 'eval') : null;
    const info = { op, eval: !!ev };
    if (op === 'define') { const l0 = Els(e)[0]; if (l0 && N(l0) === 'id') try { info.var = Ident(l0); } catch (x) { } }
    if (ev) { const uo = Els(ev).find((x) => N(x) === 'unitOverride'); const u0 = uo && Els(uo)[0]; if (u0 && N(u0) !== 'placeholder') info.unid = unid(u0); }
    if (res) {          // resultado guardado: unidades SI (si Mathcad no eligió una)
      const uv = res.getElementsByTagNameNS(ML, 'unitedValue')[0];
      if (uv) info.si = [...uv.getElementsByTagNameNS('http://schemas.mathsoft.com/units10', 'unitReference')].map((r) => [r.getAttribute('unit'), (+r.getAttribute('power-numerator')) / (+r.getAttribute('power-denominator') || 1)]);
      const st = res.getElementsByTagNameNS(ML, 'str')[0]; if (st) info.str = st.textContent;
    }
    return info;
  };

  // ------------------------------------------------------------------ código del importador → código del tema Mathcad
  const SIU = { meter: 'm', pascal: 'Pa', newton: 'N', kilogram: 'kg', second: 's', joule: 'J' };
  const ALIAS_U = { tonf: 'tonfus', hr: 'h' };          // Mathcad: tonf = tonelada corta (2000 lbf) = tonfus de Hekatan
  const nombreMS = (n) => n.replace(/´/g, 'ˊ').replace(/'/g, 'ʹ').replace(/\./g, '_').replace(/_+/g, '_');          // f´c → fˊ_c, f'c → fʹc, D.C → D_C, e__crit → e_crit
  function par(s, i) { let d = 0; for (let j = i; j < s.length; j++) { if (s[j] === '(') d++; else if (s[j] === ')') { d--; if (d === 0) return j; } } return -1; }
  function limpiaPar(s) {          // ((x)) = paréntesis que escribió el autor (se queda uno); (a·b)/c → a·b/c; (x^2) → x^2
    for (let g = 0; g < 40; g++) { let hecho = false; for (let i = 0; i < s.length - 1; i++) if (s[i] === '(' && s[i + 1] === '(') { const j = par(s, i), j2 = par(s, i + 1); if (j === j2 + 1) { s = s.slice(0, i) + '⟦' + s.slice(i + 2, j2) + '⟧' + s.slice(j + 1); hecho = true; break; } } if (!hecho) break; }
    for (let g = 0; g < 60; g++) {
      let cambio = false;
      for (let i = 0; i < s.length; i++) {
        if (s[i] !== '(') continue; const j = par(s, i); if (j < 0) continue;
        let k = i - 1; while (k >= 0 && s[k] === ' ') k--; const prev = k >= 0 ? s[k] : '';
        if (prev && /[\p{L}\p{N}_'ʹˊ]/u.test(prev)) continue;
        const dentro = s.slice(i + 1, j); let m2 = j + 1; while (m2 < s.length && s[m2] === ' ') m2++; const nxt = m2 < s.length ? s[m2] : '';
        let top = false, d = 0; for (let q = 0; q < dentro.length; q++) { const c = dentro[q]; if (c === '(' || c === '⟦') d++; else if (c === ')' || c === '⟧') d--; else if (d === 0 && q > 0 && '+-,<>=/'.includes(c)) top = true; }
        if (top || prev === '/' || prev === '^' || nxt === '^' || /^\s*-/.test(dentro)) continue;
        if (['/', '*', ')', ',', ''].includes(nxt) && ['', '(', '*', ',', '=', '+', '-'].includes(prev)) { s = s.slice(0, i) + dentro + s.slice(j + 1); cambio = true; break; }
      }
      if (!cambio) break;
    }
    return s.replace(/⟦/g, '(').replace(/⟧/g, ')');
  }
  function mathHtml(c) {          // fórmula de notación dentro de un texto → HTML al estilo Mathcad
    c = c.replace(/<=/g, ' ≤ ').replace(/>=/g, ' ≥ ').replace(/==/g, ' ＝ ');
    let h = ''; const re = /'([A-Za-z]+)'?|([\p{L}ʹˊ][\p{L}\p{N}ʹˊ]*)(?:_([\p{L}\p{N}_]+))?|(\d+(?:\.\d+)?)|(\s+)|(.)/gu; let m;
    while ((m = re.exec(c))) h += m[1] ? '<i>' + m[1] + '</i>' : m[2] ? '<i>' + esc(m[2]) + '</i>' + (m[3] ? '<sub><i>' + esc(m[3]) + '</i></sub>' : '') : m[4] ? m[4] + ' ' : m[5] ? ' ' : esc(m[6]);
    return '<span style="font-family:Cambria Math,Cambria,serif">' + h.replace(/ +/g, ' ').trim() + '</span>';
  }

  async function partirImagen(url, h, cortes) {          // imagen que cruza el corte de página: un trozo por página, como Mathcad
    const im = await new Promise((ok, mal) => { const i = new Image(); i.onload = () => ok(i); i.onerror = mal; i.src = url; });
    const esc = im.naturalHeight / h, out = [];
    for (const [a, b] of cortes) { const c = document.createElement('canvas'); c.width = im.naturalWidth; c.height = Math.max(1, Math.round((b - a) * esc)); c.getContext('2d').drawImage(im, 0, Math.round(a * esc), im.naturalWidth, c.height, 0, 0, im.naturalWidth, c.height); out.push(c.toDataURL('image/png')); }
    return out;
  }

  HK.mcdxHojaMathcad = async function (r, urlImagen) {
    const items = r.items.slice(); let cab = null;
    if (items[0] && items[0].Oculto && items[0].Tipo === 'eq' && !items[0].R) cab = items.shift();
    // unidades del importador (cabecera oculta «mm = 0.001») → unidades nativas 'mm'; las que Hekatan no conoce siguen como número
    const UNI = {}, sigue = [];
    if (cab) for (const l of cab.Texto.split('\n')) { const m = /^(\S+) = (.+)$/.exec(l.trim()); if (!m) continue; const base = ALIAS_U[m[1].replace(/^u_/, '')] || m[1].replace(/^u_/, ''); if (HK.U && HK.U.existe(base)) UNI[m[1]] = "'" + base + "'"; else sigue.push(l); }
    // nombres: el importador renombra lo que se redefine (D.Cv2…); la web sí admite redefinir → el nombre de Mathcad
    const mapa = {};
    for (const it of items) if (it.Tipo === 'eq' && it.R && it.R.mate && it.R.mate.op === 'define' && it.R.mate.var) { const lhs = it.Texto.split('\n')[0].split('=')[0].trim(); mapa[lhs] = nombreMS(it.R.mate.var); }
    const ID = /"[^"]*"|[A-Za-zͰ-Ͽ΄´][A-Za-zͰ-Ͽ0-9΄´ʰ-˿'_.]*/g;
    const traduce = (c) => {
      let s = c.replace(ID, (t) => t.startsWith('"') ? t : UNI[t] || mapa[t] || nombreMS(t));
      s = s.replace(/\/\('([A-Za-z]+)'?((?:\^\d+)?)\)/g, "/'$1'$2");
      s = s.replace(/(^|[^/\d.*^])(\d+(?:\.\d+)?)\*'/g, "$1$2'");
      s = limpiaPar(s);
      s = s.replace(/(\S+) <= (\S+) and \2 <= (\S+)/g, '$1 <= $2 <= $3');
      return s;
    };
    const salida = [];
    for (const it of items) {
      const R0 = it.R || {}, q = { R: R0 };
      if (it.Tipo === 'img') { q.t = 'parrafo'; q.seg = [{ img: urlImagen(it.Img), w: it.W > 0 ? it.W : 400 }]; }
      else if (it.Tipo === 'texto') { q.t = 'texto'; q.text = it.Texto; q.html = '<div style="font-family:Tahoma;font-size:14.67px;line-height:1.2;color:#000;white-space:normal;width:' + Math.round(R0.w || 600) + 'px">' + (R0.html || esc(it.Texto)) + '</div>'; }
      else {
        const mt = R0.mate || {}, l0 = it.Texto.split('\n')[0];
        if (it.Texto.startsWith('%;')) { q.t = 'eq'; q.codigo = it.Texto.split(' | ')[0].replace(' %%[Mathcad] ', ' % [Mathcad] '); q.modo = 0; q.oculto = it.Oculto; }
        else {
          let uni = mt.unid ? mt.unid.split('*').map((u) => u.split('/').map((x) => { const [b, e] = x.split('^'); return (ALIAS_U[b] || b) + (e ? '^' + e : ''); }).join('/')).join('*') : null;
          if (uni === 'm^2*ksi') uni = 'ksi';          // «1/m²·m²·ksi» de Mathcad = ksi
          if (!uni && mt.eval && mt.si && mt.si.length) uni = mt.si.map(([n, e]) => (SIU[n] || n) + (e === 1 ? '' : '^' + e)).join('*');          // sin unidad elegida: Mathcad muestra SI
          const modo = (mt.op && mt.op !== 'define' && mt.op !== 'eval') ? 2 : it.Modo;
          q.t = 'eq'; q.modo = modo;
          const lins = it.Texto.split(String.fromCharCode(10)), eco = lins.length === 2 && lins[1].trim() === l0.split('=')[0].trim();
          if (lins.length > 1 && !eco) { q.codigo = lins.map(traduce).join(String.fromCharCode(10)); q.modo = it.Modo; }          // programa / varias líneas (function … end, valores previos): se traduce línea a línea, sin tocar su forma
          else if (modo === 2) q.codigo = traduce(l0).replace(/\.\s*$/, '').trim();
          else if (mt.op === 'define' && mt.eval) { const i = l0.indexOf('='); q.codigo = traduce(l0.slice(0, i).trim()) + ' = ' + traduce(l0.slice(i + 1).trim()) + ' ='; }
          else if (mt.op === 'define') { const i = l0.indexOf('='); let rh = traduce(l0.slice(i + 1).trim()); if (/^'[^']+'(\s*[*\/^]\s*('[^']+'|\d+))*$/.test(rh)) rh = '1' + rh;          /* «tn := tonnef» (solo unidades): con «1» delante, si no se leería como cambio de unidad */ q.codigo = traduce(l0.slice(0, i).trim()) + ' = ' + rh; }
          else if (mt.op === 'eval') q.codigo = traduce(l0.trim());
          else q.codigo = traduce(it.Texto);
          if (uni) try { HK.U.deTexto(uni); } catch (e) { uni = null; }          // unidad de salida hecha con una variable de la hoja («tn/m^2»): no es una unidad de Hekatan → se muestra la de siempre
          if (uni && q.modo !== 2 && mt.eval) q.unidades = { 0: uni };
        }
      }
      salida.push(q);
    }
    // fórmulas dentro de un texto: van en su hueco, como notación
    const fin = [];
    for (let i = 0; i < salida.length; i++) {
      const q = salida[i];
      const dentroDe = (x) => x && x.R && x.R.nivel > (q.R.nivel || 0) && x.t === 'eq' && x.modo === 2;          // solo la NOTACIÓN va dentro del texto; lo que se calcula sigue siendo una ecuación aparte
      if (q.t === 'texto' && dentroDe(salida[i + 1])) {
        let j = i + 1; const an = []; while (j < salida.length && dentroDe(salida[j])) an.push(salida[j++]);
        an.sort((a, b) => (a.R.caret || 0) - (b.R.caret || 0)); let h = q.html;
        for (const a of an) h = h.includes('⁣') ? h.replace('⁣', mathHtml((a.codigo || '').replace(/\s*=\s*$/, '')) + ' ') : h.replace(/<\/div><\/div>$/, ' ' + mathHtml((a.codigo || '').replace(/\s*=\s*$/, '')) + '</div></div>');
        q.html = h.replace(/⁣/g, ' '); fin.push(q); i = j - 1; continue;
      }
      if (q.t === 'texto') q.html = q.html.replace(/⁣/g, ' ');
      fin.push(q);
    }
    // páginas: el lienzo de Mathcad se corta cada HP px; imágenes partidas; texto que no cabe → página siguiente; fórmula muy cortada → página siguiente
    const pag = [];
    for (const q of fin) {
      const R0 = q.R; if (!R0 || isNaN(R0.top)) { pag.push(q); continue; }
      const h = R0.h || 20;
      if (q.t === 'parrafo' && q.seg[0].img && Math.floor(R0.top / HP) !== Math.floor((R0.top + h - 1) / HP)) {
        const cortes = []; let y = R0.top; while (y < R0.top + h - 0.5) { const c = Math.min(R0.top + h, (Math.floor(y / HP) + 1) * HP); cortes.push([y - R0.top, c - R0.top]); y = c; }
        try { const trozos = await partirImagen(q.seg[0].img, h, cortes); trozos.forEach((u, k) => pag.push({ t: 'parrafo', seg: [{ img: u, w: q.seg[0].w }], R: Object.assign({}, R0, { top: R0.top + cortes[k][0], h: cortes[k][1] - cortes[k][0] }) })); continue; } catch (e) { }
      }
      pag.push(q);
    }
    const uds = pag.map((q) => { const R0 = q.R || {}; let p = Math.floor((R0.top || 0) / HP), loc = (R0.top || 0) - p * HP; const h = R0.h || 20;
      if (q.t === 'texto' && loc + h > HP) { p++; loc = 0; } else if (q.t === 'eq' && loc + h > HP + 15) { p++; loc = 0; }
      const alto = q.t !== 'eq' && h > 40; return { q, p, loc, ord: Math.round(((R0.top || 0) + (alto ? h : 0)) / 6) }; });
    const orden = uds.map((u, i) => [u, i]).sort((a, b) => a[0].p - b[0].p || a[0].ord - b[0].ord || a[1] - b[1]).map((x) => x[0]);
    const out = []; let pa = 0;
    for (const u of orden) {
      while (u.p > pa) { out.push({ t: 'texto', text: '', html: '<div style="height:1px;line-height:1px;font-size:1px">&#160;</div>', _mc: { sp: pa } }); pa++; }
      const q = u.q, R0 = q.R || {}; delete q.R;
      q._mc = { pag: u.p, y: u.loc, x: R0.left || 0, bloque: !!R0.bloque, rid: R0.id };
      out.push(q);
    }
    if (sigue.length) out.unshift({ t: 'eq', codigo: sigue.join('\n'), modo: 0, oculto: true });
    const hoja = { formato: 'hmath 1', eq: 14, txt: 13, gap: -8, fmt: 0, tema: 'mathcad', papel: 'A4', numeroPagina: false, maquetaMathcad: true, items: out };
    if (r.encabezado) hoja.encabezado = { texto: r.encabezado.texto, x: 119, y: 30, negrita: r.encabezado.negrita, fuente: 'Tahoma', tam: 14.67 };
    return hoja;
  };

  // ------------------------------------------------------------------ maqueta: cada región en su página y posición de Mathcad (se mide en la propia hoja, una vez)
  HK.mcdxMaqueta = function (lista) {          // lista = los items de la hoja (en el mismo orden que sus filas)
    const H = HK.hoja, papel = document.getElementById('papel'), hoja = document.getElementById('hoja'); if (!H || !papel || !lista) return 0;
    const items = []; for (const f of hoja.children) if (f.classList.contains('fila')) for (const c of f.children) items.push(c);
    if (items.length !== lista.length) return -1;          // la hoja ya no es la que salió del .mcdx: no se toca
    const mcDe = (el) => lista[items.indexOf(el)]._mc;
    const esc = () => (papel.getBoundingClientRect().height / (papel.offsetHeight || 1)) || 1;
    const yOf = (e) => (e.getBoundingClientRect().top - papel.getBoundingClientRect().top) / esc(), xOf = (e) => (e.getBoundingClientRect().left - hoja.getBoundingClientRect().left) / esc();
    const PGH = 1123, MT = 96, MB = 96; let S = null, n = 0; const puestos = [];
    document.body.classList.add('sinpag'); HK.app && HK.app.pagina();
    for (const e of items) {
      const d = mcDe(e); if (!d) continue; n++;
      if (d.sp != null) { const off = d.sp * PGH + MT - S; e.style.marginTop = '0px'; const fin = (d.sp + 1) * PGH - MB - off, y1 = (e.parentElement.getBoundingClientRect().bottom - papel.getBoundingClientRect().top) / esc(); e.style.marginTop = ((fin - 1.5) - y1) + 'px'; S = null; continue; }
      if (S === null) { e.style.marginTop = ''; S = d.pag === 0 ? MT : (e.parentElement.getBoundingClientRect().top - papel.getBoundingClientRect().top) / esc(); }
      e.style.marginTop = ''; e.style.left = ''; e.style.marginLeft = '';
      const esTxt = e.classList.contains('txt');
      let dy = S + d.y - (e.classList.contains('eq') ? 16 : 0) - yOf(e); e.style.marginTop = dy + 'px';
      if (esTxt) {          // texto: la primera línea de letras en su sitio (en Mathcad, el texto suelto se dibuja ~14 px más arriba que el borde de su región; el bloque de texto, en el borde)
        const w = document.createTreeWalker(e, NodeFilter.SHOW_TEXT); let tn; while ((tn = w.nextNode()) && !tn.nodeValue.trim()) { }
        if (tn) { const rg = document.createRange(); rg.selectNodeContents(tn); const gt = ((rg.getClientRects()[0] || rg.getBoundingClientRect()).top - papel.getBoundingClientRect().top) / esc(); dy += (S + d.y + (d.bloque ? 0 : -14.4)) - gt; e.style.marginTop = dy + 'px'; }
      }
      { const off = d.pag * PGH + MT - S, finC = (d.pag + 1) * PGH - MB - off - 2, yb = (e.parentElement.getBoundingClientRect().bottom - papel.getBoundingClientRect().top) / esc(); if (yb > finC) { dy -= yb - finC; e.style.marginTop = dy + 'px'; } }
      const tx = d.x - 10, dx = tx - xOf(e); if (esTxt) { e.style.marginLeft = dx + 'px'; e.style.marginLeft = (dx + tx - xOf(e)) + 'px'; } else e.style.left = dx + 'px';
      const caja = (x) => esTxt ? (x.querySelector(':scope > div > div, :scope > div, img') || x) : x;
      { const r = caja(e).getBoundingClientRect(), z = esc();          // lo que la fórmula de Math Studio tiene de más ancho que la de Mathcad no tapa lo de al lado
        for (const c of puestos) { if (c.pag !== d.pag) continue; const q = c.e.getBoundingClientRect(); let R0 = q.right; for (const x of c.e.querySelectorAll('*')) { const b = x.getBoundingClientRect(); if (b.width && b.right > R0) R0 = b.right; } const vy = Math.min(r.bottom, q.bottom) - Math.max(r.top, q.top), vx = R0 - r.left + 10 * z; if (vy > 0.5 * Math.min(r.bottom - r.top, q.bottom - q.top) && vx > 0 && r.left > q.left + 4 * z) { const m = vx / z; if (esTxt) e.style.marginLeft = (parseFloat(e.style.marginLeft) + m) + 'px'; else e.style.left = (parseFloat(e.style.left || 0) + m) + 'px'; } } }
      puestos.push({ e: caja(e), pag: d.pag });
    }
    document.body.classList.remove('sinpag'); HK.app && HK.app.pagina();
    return n;
  };
})(typeof window !== 'undefined' ? window : globalThis);
