// Abrir .mcdx de Mathcad Prime en la web — SOLO LECTURA (el .mcdx nunca se escribe; la hoja importada se guarda, si acaso, como .hmath).
// Port 1:1 del lector nativo del WPF (HekatanMathStudio/McdxNativo.cs + McdxImport.cs): mismo recorrido del XML, mismas traducciones, mismos avisos.
// Un .mcdx es un ZIP (OPC) con XML; se descomprime con DecompressionStream('deflate-raw') del navegador: sin librerías ni CDN (sirve offline y en el APK).
(function (G) {
  const HK = G.HK = G.HK || {};

  // ------------------------------------------------------------------ ZIP mínimo (directorio central; métodos 0 = guardado y 8 = deflate)
  async function abreZip(buf) {
    const u8 = buf instanceof Uint8Array ? buf : new Uint8Array(buf), dv = new DataView(u8.buffer, u8.byteOffset, u8.byteLength);
    let eocd = -1; for (let i = u8.length - 22; i >= Math.max(0, u8.length - 65557); i--) if (dv.getUint32(i, true) === 0x06054b50) { eocd = i; break; }
    if (eocd < 0) throw new Error('no es un archivo ZIP (.mcdx dañado)');
    let n = dv.getUint16(eocd + 10, true), p = dv.getUint32(eocd + 16, true); const ent = new Map(), td = new TextDecoder('utf-8');
    for (let k = 0; k < n && dv.getUint32(p, true) === 0x02014b50; k++) {
      const met = dv.getUint16(p + 10, true), tam = dv.getUint32(p + 20, true), ln = dv.getUint16(p + 28, true), lx = dv.getUint16(p + 30, true), lc = dv.getUint16(p + 32, true), off = dv.getUint32(p + 42, true);
      ent.set(td.decode(u8.subarray(p + 46, p + 46 + ln)), { met, tam, off }); p += 46 + ln + lx + lc;
    }
    const cache = new Map();
    async function lee(nombre) {
      const e = ent.get(nombre); if (!e) return null; if (cache.has(nombre)) return cache.get(nombre);
      const ini = e.off + 30 + dv.getUint16(e.off + 26, true) + dv.getUint16(e.off + 28, true), datos = u8.subarray(ini, ini + e.tam);
      let r; if (e.met === 0) r = datos.slice(); else if (e.met === 8) r = new Uint8Array(await new Response(new Blob([datos]).stream().pipeThrough(new DecompressionStream('deflate-raw'))).arrayBuffer()); else throw new Error('ZIP: método de compresión ' + e.met + ' no soportado');
      cache.set(nombre, r); return r;
    }
    return { nombres: [...ent.keys()], lee };
  }

  // ------------------------------------------------------------------ XML como XDocument.Load (sin los espacios «insignificantes»)
  const XMLNS = 'http://www.w3.org/XML/1998/namespace';
  function xml(bytes) {
    if (!bytes) return null; let t;
    if (bytes[0] === 0xFF && bytes[1] === 0xFE) t = new TextDecoder('utf-16le').decode(bytes); else if (bytes[0] === 0xFE && bytes[1] === 0xFF) t = new TextDecoder('utf-16be').decode(bytes); else t = new TextDecoder('utf-8').decode(bytes);
    const d = new DOMParser().parseFromString(t.replace(/^﻿/, ''), 'application/xml'); if (d.getElementsByTagName('parsererror').length) throw new Error('XML mal formado'); return d;
  }
  const preserva = (n) => { for (let e = n.parentNode; e && e.nodeType === 1; e = e.parentNode) { const v = e.getAttributeNS(XMLNS, 'space'); if (v === 'preserve') return true; if (v === 'default') return false; } return false; };
  const esTexto = (n) => n.nodeType === 4 || (n.nodeType === 3 && (!/^[ \t\r\n]*$/.test(n.data) || preserva(n)));
  function textos(e) { const r = []; (function a(x) { for (let c = x.firstChild; c; c = c.nextSibling) { if (c.nodeType === 1) a(c); else if (esTexto(c)) r.push(c); } })(e); return r; }          // DescendantNodes() de XText (en orden de documento)
  const Valor = (e) => textos(e).map((t) => t.data).join('');
  const N = (e) => e.localName;
  const Els = (e) => e ? [...e.children] : [];
  const El = (e, ns, nom) => Els(e).find((x) => x.namespaceURI === ns && x.localName === nom) || null;
  const Desc = (e) => [...e.getElementsByTagName('*')];
  const DescNs = (e, ns, nom) => [...e.getElementsByTagNameNS(ns, nom)];
  const Attr = (e, a) => (e && e.hasAttribute(a)) ? e.getAttribute(a) : null;
  const Primer = (l) => { if (!l.length) throw new Error('Sequence contains no elements'); return l[0]; };
  const PrimerQ = (l, f) => { const x = l.find(f); if (x === undefined) throw new Error('Sequence contains no matching element'); return x; };
  const Ultimo = (l) => { if (!l.length) throw new Error('Sequence contains no elements'); return l[l.length - 1]; };
  const LetraDig = (c) => /^[\p{L}\p{Nd}]$/u.test(c);          // char.IsLetterOrDigit de C# (por unidad UTF-16)
  const XmlTexto = (e) => new XMLSerializer().serializeToString(e);
  const R = (x) => { const f = Math.floor(x), d = x - f; return d > 0.5 ? f + 1 : d < 0.5 ? f : (f % 2 === 0 ? f : f + 1); };          // Math.Round de .NET (al par)
  const Num = (s) => { if (s == null) return NaN; s = s.trim(); return /^[+-]?(\d+\.?\d*|\.\d+)([eE][+-]?\d+)?$/.test(s) ? parseFloat(s) : NaN; };
  const Ent = (s) => { s = s.trim(); if (!/^[+-]?\d+$/.test(s)) return null; const v = parseInt(s, 10); return v >= -2147483648 && v <= 2147483647 ? v : null; };

  const ML = 'http://schemas.mathsoft.com/math50', WS = 'http://schemas.mathsoft.com/worksheet50', RL = 'http://schemas.openxmlformats.org/package/2006/relationships';
  const FactorUnidad = {
    m: 1, mm: 1e-3, cm: 1e-2, km: 1e3, in: 0.0254, ft: 0.3048, yd: 0.9144, mi: 1609.344,
    kg: 1, g: 1e-3, lb: 0.45359237, tonne: 1000, N: 1, kN: 1e3, MN: 1e6, lbf: 4.4482216152605, kip: 4448.2216152605, kgf: 9.80665, tonnef: 9806.65,
    Pa: 1, kPa: 1e3, MPa: 1e6, GPa: 1e9, psi: 6894.757293168, ksi: 6894757.293168, J: 1, kJ: 1e3, W: 1, kW: 1e3,
    s: 1, min: 60, hr: 3600, day: 86400, rad: 1, deg: Math.PI / 180, Hz: 1, L: 1e-3
  };
  const tieneF = (u) => Object.prototype.hasOwnProperty.call(FactorUnidad, u);
  const UnidadRiesgosa = new Set(['min', 'deg', 'rad', 'day', 'hr', 'L', 'g', 's', 'in']);
  class NoTraduce extends Error { constructor(m, nombre, xml) { super(m); this.Nombre = nombre || null; this.Xml = xml || null; } }

  // estado (como los campos estáticos del C#)
  let _ver, _alias, _loc, _nuevoDe, _nuevo, _unidades, _nombresVar, _arrMat, _origen, Avisos, _res, _mostrar, _np, _previas, _rangos, _igualdad;
  const Nom = (n) => !_loc.has(n) && _alias.has(n) ? _alias.get(n) : n;
  const NombreUnidad = (n) => { _unidades.add(n); return UnidadRiesgosa.has(n) || _nombresVar.has(n) ? 'u_' + n : n; };
  const Item = (Tipo, Texto, Titulo = false, Modo = 0, Img = null, W = 0, Guardado = null, Oculto = false) => ({ Tipo, Texto, Titulo, Modo, Img, W, Guardado, Oculto, R: _reg });
  let _reg = null;          // región de Mathcad que se está leyendo (top/left/ancho/alto, unidad de salida, html del texto…): viaja en cada item como «R» (lo usa mcdx_mathcad.js)

  async function Lee(buf) {
    Avisos = []; _rangos = new Map(); _np = 0; _res = new Map(); _unidades = new Set(); _nombresVar = new Set(); _arrMat = new Set(); _ver = new Map(); _alias = new Map(); _loc = new Set(); _nuevoDe = _nuevo = null; _previas = []; _igualdad = false; _mostrar = false;
    const res = [], z = await abreZip(buf); const Doc = async (n) => xml(await z.lee(n));
    _origen = 1; const cfg = await Doc('mathcad/settings/calculation.xml');
    if (cfg) { const b = Desc(cfg).find((x) => N(x) === 'builtInVariables'); const ao = Attr(b, 'array-origin'); if (ao != null && Ent(ao) != null) _origen = Ent(ao); }
    const rels = new Map(), dr = await Doc('mathcad/_rels/worksheet.xml.rels');
    if (dr) for (const r of DescNs(dr, RL, 'Relationship')) rels.set(Attr(r, 'Id'), (Attr(r, 'Target') || '').replace(/^\/+/, ''));
    const dres = await Doc('mathcad/result.xml'); if (dres) for (const rd of Desc(dres).filter((x) => N(x) === 'resultData')) { const rr = Els(rd).find((x) => N(x) === 'result'); const rid = Attr(rd, 'result-id'); if (rr && rid != null) _res.set(rid, rr); }
    const ws = await Doc('mathcad/worksheet.xml'); if (!ws) throw new Error('el .mcdx no trae mathcad/worksheet.xml');
    for (const d of DescNs(ws, ML, 'define').concat(DescNs(ws, ML, 'localDefine'))) { const l0 = Els(d)[0]; if (l0 && N(l0) === 'id' && Attr(l0, 'labels') !== 'UNIT') _nombresVar.add(Ident(l0)); }
    for (const d of Desc(ws).filter((x) => N(x) === 'define')) {          // «ORIGIN := n» escrito en la propia hoja manda sobre la opción de cálculo
      const h = Els(d), di = h[0], dvv = h[1];
      if (di && N(di) === 'id' && Valor(di).trim() === 'ORIGIN' && dvv && N(dvv) === 'real' && Ent(Valor(dvv)) != null) { _origen = Ent(Valor(dvv)); break; }
    }
    const raiz = El(ws.documentElement, WS, 'regions'); const pr = { primero: true };
    if (raiz) for (const reg of Ordenadas(Els(raiz).filter((x) => x.namespaceURI === WS && N(x) === 'region'))) await Region(reg, z, rels, res, pr);
    if (_unidades.size > 0) {
      const pre = [], col = new Intl.Collator('es');
      for (const u of [..._unidades].sort((a, b) => col.compare(a, b))) { if (tieneF(u)) pre.push(NombreUnidad(u) + ' = ' + String(FactorUnidad[u])); else Avisos.push('unidad «' + u + '» desconocida: se toma como 1'); }
      for (const u of [..._unidades].filter((x) => !tieneF(x))) pre.push(NombreUnidad(u) + ' = 1');
      _reg = null; res.unshift(Item('eq', pre.join('\n'), false, 0, null, 0, null, true));
    }
    let encabezado = null;          // encabezado de página del .mcdx (header.xml)
    try { const dh = await Doc('mathcad/header.xml'), drh = await Doc('mathcad/_rels/header.xml.rels'); if (dh && drh) { const rh = new Map(); for (const r of DescNs(drh, RL, 'Relationship')) rh.set(Attr(r, 'Id'), (Attr(r, 'Target') || '').replace(/^\/+/, '')); for (const t of DescNs(dh, WS, 'text')) { const id = Attr(t, 'item-idref'); if (id && rh.has(id)) { const tx = await TextoXaml(z, rh.get(id)); if (tx && tx.trim()) { encabezado = { texto: tx.trim(), negrita: !!(_ultHtml && /font-weight:bold/.test(_ultHtml)) }; break; } } } } } catch (e) { }
    return { items: res, avisos: Avisos.slice(), encabezado };
  }

  function Ordenadas(l) {          // orden de lectura (arriba→abajo, izquierda→derecha) si todas traen posición
    const V = (e, a) => Num(Attr(e, a));
    if (l.length > 0 && l.every((e) => !isNaN(V(e, 'top')))) {
      const cmp = (a, b) => (isNaN(a) ? (isNaN(b) ? 0 : -1) : isNaN(b) ? 1 : a < b ? -1 : a > b ? 1 : 0);
      return l.map((e, i) => [e, i]).sort((x, y) => cmp(R(V(x[0], 'top') / 6), R(V(y[0], 'top') / 6)) || cmp(V(x[0], 'left'), V(y[0], 'left')) || x[1] - y[1]).map((x) => x[0]);
    }
    return l;
  }

  async function Region(reg, z, rels, res, pr, nivel = 0) {
    const math = El(reg, WS, 'math'), text = El(reg, WS, 'text');
    _reg = { id: Attr(reg, 'region-id'), top: Num(Attr(reg, 'top')), left: Num(Attr(reg, 'left')), w: Num(Attr(reg, 'actualWidth')), h: Num(Attr(reg, 'actualHeight')), nivel, caret: Num(Attr(reg, 'text-caret-position')), bloque: !!(text && Attr(text, 'is-text-block') === 'true') };
    if (math) { Mate(math, res); return; }
    if (text) {
      const id = Attr(text, 'item-idref'); let t = null;
      if (id != null && rels.has(id)) { t = await TextoXaml(z, rels.get(id)); _reg.html = _ultHtml; }
      if (t != null && t.trim()) { res.push(Item('texto', t.trim(), pr.primero)); pr.primero = false; }
      const anid = El(text, WS, 'regions'); if (anid) for (const r2 of Ordenadas(Els(anid).filter((x) => x.namespaceURI === WS && N(x) === 'region'))) await Region(r2, z, rels, res, pr, nivel + 1);
      return;
    }
    const pic = El(reg, WS, 'picture');
    if (pic) {          // imagen (PNG) de la hoja: se incrusta tal cual
      const png = Els(pic)[0], id = Attr(png, 'item-idref');
      if (id != null && rels.has(id)) { const b = await z.lee(rels.get(id)); if (b) { let w = Num(Attr(png, 'display-width')); if (isNaN(w)) w = 0; res.push(Item('img', '', false, 0, b64(b), w > 0 ? Math.min(w, 640) : 0)); return; } }
      Avisos.push('imagen sin importar (no encuentro el archivo dentro del .mcdx)'); return;
    }
    const k = Els(reg)[0]; const kn = k ? N(k) : '?';
    if (kn === 'plot') { Avisos.push('gráfica de Mathcad (plot 2D/3D) sin importar: Math Studio no lee las gráficas propietarias; se avisa aquí, la hoja sigue'); return; }
    if (kn === 'chartOleObject' || kn === 'excelComponent' || kn === 'excelTable') { Avisos.push('objeto «' + kn + '» (gráfico/Excel incrustado) sin importar'); return; }
    let contenedor = false;          // áreas, bloques de resolución, tablas, componentes: lo de dentro SÍ se importa
    for (const m2 of DescNs(reg, WS, 'math').filter((x) => x.parentNode === k)) { Mate(m2, res); contenedor = true; }
    for (const rg of DescNs(reg, WS, 'regions').filter((x) => x.parentNode === k)) { for (const r2 of Ordenadas(Els(rg).filter((x) => x.namespaceURI === WS && N(x) === 'region'))) await Region(r2, z, rels, res, pr); contenedor = true; }
    if (kn === 'chartComponent') Avisos.push('gráfica XY de Mathcad (chartComponent) sin importar; sus datos sí');
    else if (!contenedor) Avisos.push('región «' + kn + '» (objeto) sin importar');
  }
  function b64(u8) { let s = ''; for (let i = 0; i < u8.length; i += 0x8000) s += String.fromCharCode.apply(null, u8.subarray(i, i + 0x8000)); return btoa(s); }

  let _ultHtml = null;
  async function TextoXaml(z, dest) {
    const b = await z.lee(dest); if (!b) return null;
    try {
      const zp = await abreZip(b); const nx = zp.nombres.find((e) => e.toLowerCase().endsWith('.xaml')); if (nx == null) return null;
      const d = xml(await zp.lee(nx)); const sb = []; _ultHtml = HK.mcdxXamlHtml ? HK.mcdxXamlHtml(d) : null;
      for (const p of Desc(d).filter((e) => N(e) === 'Paragraph')) {
        let linea = ''; for (const t of textos(p)) linea += (t.parentNode && t.parentNode.nodeType === 1 && N(t.parentNode) === 'Subscript') ? '_' + t.data : t.data;
        sb.push(linea.replace(/ /g, ' ').trim());
      }
      return sb.join('\n');
    } catch (e) { return null; }
  }

  // ------------------------------------------------------------------ matemática
  function Mate(math, res) {
    const e = Els(math).find((x) => N(x) !== 'resultFormat' && N(x) !== 'formattingOverrides' && N(x) !== 'provenance'); if (!e) return;
    if ((N(e) === 'eval' || N(e) === 'define') && Els(e)[0] && N(Els(e)[0]) === 'id' && Valor(Els(e)[0]).trim() === 'ORIGIN')
    { _reg = Object.assign({}, _reg, { w: Math.max(_reg && _reg.w || 0, 460) });          // la nota es más larga que la región «ORIGIN := 1» (Prime guarda su ancho real, ~90 px): sin esto el texto se apretaba en una columna y pisaba lo de abajo
      res.push(Item('texto', 'Mathcad: ORIGIN = ' + _origen + (_origen === 1 ? ' (la misma base que Math Studio: los índices empiezan en 1)' : ' (los índices se pasaron a base 1, la de Math Studio)'), false)); return; }
    let s; _igualdad = false; _previas = []; _loc.clear(); let guard = null; const rref = Attr(math, 'resultRef'); if (rref != null && _res.has(rref)) guard = XmlTexto(_res.get(rref)); _mostrar = guard != null;
    if (HK.mcdxInfoMate) try { _reg = Object.assign({}, _reg, { mate: HK.mcdxInfoMate(e, rref != null && _res.has(rref) ? _res.get(rref) : null, Ident) }); } catch (ex0) { }          // qué es la región (definición, evaluación), unidad de salida, unidades SI del resultado
    try { s = Linea(e); }
    catch (ex) {
      if (ex instanceof NoTraduce) { Avisos.push(ex.message); res.push(Oculto(ex.Nombre, ex.message, ex.Xml || XmlTexto(math))); return; }
      const msg = ex instanceof TypeError ? 'Object reference not set to an instance of an object.' : ex.message;
      Avisos.push(msg); res.push(Oculto(null, 'región sin traducir: ' + msg, XmlTexto(math))); return;
    }
    if (s == null || !s.trim()) return;
    if (_previas.length > 0) { s = _previas.join('\n') + '\n' + s; _previas = []; }
    res.push(Item('eq', s, false, _igualdad ? 2 : 0, null, 0, guard));
  }
  function Oculto(nombre, aviso, x) {          // lo que no se traduce queda como línea APAGADA («%;») con el XML original en un comentario oculto («%%»)
    const nom = !nombre || !nombre.trim() ? 'mcdx_pendiente' : nombre; let lin = x.replace(/\r/g, ' ').replace(/\n/g, ' '); if (lin.length > 4000) lin = lin.slice(0, 4000) + '…';
    return Item('eq', '%;' + nom + ' = 0 %%[Mathcad] ' + aviso + ' | ' + lin, false, 0);
  }

  function Linea(e) {
    switch (N(e)) {
      case 'define': return Define(e);
      case 'eval': return Eval(e);
      case 'symEval': return M(Primero(e));
      default: _igualdad = EsIgual(e); return M(e);
    }
  }
  function EsIgual(e) { while (N(e) === 'parens') e = Primer(Els(e)); return N(e) === 'apply' && N(Primer(Els(e))) === 'equal'; }
  const Primero = (e) => PrimerQ(Els(e), (x) => N(x) !== 'command' && N(x) !== 'symResult' && N(x) !== 'unitOverride' && N(x) !== 'resultFormat');

  function Eval(e) { const x = Primero(e); if (N(x) === 'define') return Define(x); _igualdad = EsIgual(x); return M(x); }

  function Define(e) {
    const hh = Els(e).filter((x) => N(x) !== 'resultFormat'); let nm = null;
    if (_nuevoDe == null && _loc.size === 0 && hh.length >= 2) { const l0 = hh[0]; if (N(l0) === 'id') nm = Ident(l0); else if (N(l0) === 'function') nm = Ident(PrimerQ(Els(l0), (x) => N(x) === 'id')); }
    if (nm == null) return Define0(e);
    if (N(hh[0]) === 'function') for (const b of Els(El(hh[0], ML, 'boundVars'))) _loc.add(Ident(b));
    _nuevoDe = nm; _nuevo = _ver.has(nm) ? nm + 'v' + (_ver.get(nm) + 1) : nm;
    try { return Define0(e); }
    finally { _ver.set(nm, _ver.has(nm) ? _ver.get(nm) + 1 : 1); _alias.set(nm, _nuevo); _nuevoDe = _nuevo = null; }
  }
  function Define0(e) {
    const h = Els(e).filter((x) => N(x) !== 'resultFormat'); if (h.length < 2) throw new NoTraduce('definición incompleta');
    const lhs = h[0], rhs = h[1];
    if (N(rhs) === 'program') {
      if (N(lhs) !== 'function') return Izq(lhs) + ' = ' + M(rhs) + (_mostrar && N(lhs) === 'id' ? '\n' + Izq(lhs) : '');
      const cod = ['function res_ = ' + Izq(lhs), '  res_ = 0']; cod.push(...Prealoca(rhs, '  ')); cod.push(...Prog(rhs, '  ')); cod.push('end');
      return cod.join('\n');
    }
    if (N(lhs) === 'id' && N(rhs) === 'range') _rangos.set(Ident(lhs), M(Ultimo(Els(rhs))));
    if (_origen === 1 && N(lhs) === 'apply' && N(Primer(Els(lhs))) === 'indexer') {          // K[i,j] := … con i, j de rango → la matriz entera
      const ix = Els(lhs).slice(2).flatMap((x) => N(x) === 'sequence' ? Els(x) : [x]); const baseN = M(At(Els(lhs), 1)); const fN = baseN.replace(/_/g, '') + '_f';
      const dims = ix.map((x) => (N(x) === 'id' && _rangos.has(Ident(x))) ? _rangos.get(Ident(x)) : N(x) === 'real' ? '1' : null);
      if (ix.length === 1 && N(ix[0]) === 'real') {          // arreglo de matrices: se deja APAGADO
        const rr0 = N(rhs) === 'eval' ? Primero(rhs) : rhs; const refArr = DescNs(rr0, ML, 'id').some((x) => _arrMat.has(Ident(x)));
        if ((rr0.namespaceURI === ML && N(rr0) === 'matrix') || DescNs(rr0, ML, 'matrix').length > 0 || refArr) { _arrMat.add(M(At(Els(lhs), 1))); throw new NoTraduce('arreglo de matrices «' + baseN + '[' + M(ix[0]) + '] := …» sin traducir (el motor no tiene matrices dentro de matrices)', baseN + '_pend'); }
      }
      if (dims.every((d) => d != null) && !_ver.has(baseN)) { _ver.set(baseN, 1); _alias.set(baseN, baseN); }
      if (dims.length === 1 && dims[0] != null) {
        const cuerpo = N(rhs) === 'eval' ? M(Primero(rhs)) : M(rhs);
        return fN + '(' + M(ix[0]) + ', j_) = ' + cuerpo + '\n' + baseN + ' = matriz(' + dims[0] + ', 1, ' + fN + ')' + (_mostrar ? '\n' + baseN : '');
      }
      if (dims.length === 2 && dims.every((d) => d != null)) {
        const cuerpo = N(rhs) === 'eval' ? M(Primero(rhs)) : M(rhs);
        return fN + '(' + ix.map(M).join(', ') + ') = ' + cuerpo + '\n' + baseN + ' = matriz(' + dims[0] + ', ' + dims[1] + ', ' + fN + ')' + (_mostrar ? '\n' + baseN : '');
      }
    }
    const muestra = (N(rhs) === 'eval' || _mostrar) && N(lhs) === 'id';
    const rs = N(rhs) === 'eval' ? M(Primero(rhs)) : M(rhs);
    return Izq(lhs) + ' = ' + rs + (muestra ? '\n' + Izq(lhs) : '');
  }
  const At = (l, i) => { if (i >= l.length) throw new Error('Index was out of range. Must be non-negative and less than the size of the collection.'); return l[i]; };

  function Prog(p, ind) {          // programa de Mathcad → código: cada expresión suelta guarda su valor en res_
    const l = [];
    for (const st of Els(p))
      switch (N(st)) {
        case 'if': l.push(...SiSino(st, ind)); break;
        case 'for': {
          const h = Els(st); Ultimo(h); const rg = PrimerQ(h, (x) => N(x) === 'range');
          const rr = Els(rg); M(Primer(rr)); M(Ultimo(rr));
          _loc.add(Ident(h[0])); l.push(ind + 'for ' + M(h[0]) + ' = ' + Rango(rg)); l.push(...Prog(PrimerQ(h, (x) => N(x) === 'program'), ind + '  ')); l.push(ind + 'end'); break;
        }
        case 'localDefine': { const h = Els(st); if (N(h[0]) === 'id') _loc.add(Ident(h[0])); l.push(ind + Izq(h[0]) + ' = ' + M(At(h, 1))); break; }
        case 'return': l.push(ind + 'res_ = ' + M(Primer(Els(st)))); break;
        case 'program': l.push(...Prog(st, ind)); break;
        default: l.push(ind + 'res_ = ' + M(st)); break;
      }
    return l;
  }
  function Prealoca(prog, ind) {          // Mathcad hace crecer una matriz al asignar un elemento; aquí se reserva antes: a = zeros(max(…), max(…))
    const dims = new Map(), def = new Set();
    function Anda(p, bucles) {
      for (const st of Els(p))
        switch (N(st)) {
          case 'if': for (const q of Els(st).flatMap((x) => Els(x)).filter((x) => N(x) === 'program')) Anda(q, bucles); break;
          case 'for': {
            const h = Els(st); const rg = PrimerQ(h, (x) => N(x) === 'range'); const nb = new Map(bucles); try { const k = M(h[0]); nb.set(k, M(Ultimo(Els(rg)))); } catch (e) { }
            const cu = h.find((x) => N(x) === 'program'); if (cu) Anda(cu, nb); break;
          }
          case 'program': Anda(st, bucles); break;
          case 'localDefine': {
            const h = Els(st); const l = h[0];
            if (N(l) === 'id') { def.add(Ident(l)); break; }
            if (N(l) === 'apply' && N(Primer(Els(l))) === 'indexer') {
              try {
                const nom = M(At(Els(l), 1)); if (def.has(nom)) break;
                const ix = Els(l).slice(2).flatMap((x) => N(x) === 'sequence' ? Els(x) : [x]).map((x) => Desplaza(x));
                const ex = ix.map((t) => { for (const [k, v] of bucles) t = t.replace(new RegExp('(?<![\\p{L}\\p{N}_])' + k.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '(?![\\p{L}\\p{N}_])', 'gu'), () => '(' + v + ')'); return t; });
                let lst = dims.get(nom); if (!lst) { lst = ex.map(() => []); dims.set(nom, lst); }
                if (lst.length === ex.length) for (let i = 0; i < ex.length; i++) if (!lst[i].includes(ex[i])) lst[i].push(ex[i]);
              } catch (e) { }
            }
            break;
          }
        }
    }
    try { Anda(prog, new Map()); } catch (e) { }
    const l2 = [], D = (e) => e.length === 1 ? e[0] : 'max(' + e.join(', ') + ')';
    for (const [k, v] of dims) l2.push(ind + k + ' = zeros(' + D(v[0]) + ', ' + (v.length > 1 ? D(v[1]) : '1') + ')');
    return l2;
  }
  function SiSino(st, ind) {          // if / elseif / else → if … else if … end … end
    const l = []; let abiertos = 0; const test = El(st, ML, 'test'), th = El(st, ML, 'then');
    l.push(ind + 'if ' + M(Primer(Els(test)))); if (th) l.push(...Prog(Primer(Els(th)), ind + '  '));
    for (const ei of Els(st).filter((x) => x.namespaceURI === ML && N(x) === 'elseif')) {
      abiertos++; l.push(ind + 'else'); ind += '  '; l.push(ind + 'if ' + M(Primer(Els(El(ei, ML, 'test')))));
      const t2 = El(ei, ML, 'then'); if (t2) l.push(...Prog(Primer(Els(t2)), ind + '  '));
    }
    const el = El(st, ML, 'else'); if (el) { l.push(ind + 'else'); l.push(...Prog(Primer(Els(el)), ind + '  ')); }
    l.push(ind + 'end'); for (let i = 0; i < abiertos; i++) { ind = ind.slice(2); l.push(ind + 'end'); }
    return l;
  }
  function Izq(l) {
    if (N(l) === 'function') { const bv = Els(El(l, ML, 'boundVars')).map(Ident); for (const b of bv) _loc.add(b); const fn = Ident(PrimerQ(Els(l), (x) => N(x) === 'id')); return (fn === _nuevoDe ? _nuevo : fn) + '(' + bv.join(', ') + ')'; }
    if (N(l) === 'id') { const n0 = Ident(l); return n0 === _nuevoDe ? _nuevo : n0; }
    return M(l);
  }
  function Ident(id) {
    let nombre;
    if (!id.children.length) nombre = Valor(id);
    else nombre = textos(id).map((t) => (t.parentNode && N(t.parentNode) === 'Subscript' ? '_' + t.data : t.data)).join('');
    nombre = nombre.replace(/ /g, '').replace(/ /g, '').replace(/'/g, 'p');          // l' → lp
    if (nombre.length === 0) return '_';
    return Attr(id, 'labels') === 'UNIT' && !id.children.length ? NombreUnidad(nombre) : nombre;
  }

  const Equilibrado = (s) => { let d = 0; for (let i = 0; i < s.length; i++) { if (s[i] === '(') d++; else if (s[i] === ')') { d--; if (d === 0 && i < s.length - 1) return false; } } return d === 0; };
  const Simple = (s) => (s.length > 0 && [...s.split('')].every((c) => LetraDig(c) || c === '_' || c === '.' || c === "'")) || (s.startsWith('(') && Equilibrado(s));
  const P = (s) => Simple(s) ? s : '(' + s + ')';
  function EsSuma(e) { while (N(e) === 'parens') e = Primer(Els(e)); return N(e) === 'apply' && (N(Primer(Els(e))) === 'plus' || N(Primer(Els(e))) === 'minus'); }
  const Args = (ap) => Els(ap).slice(1).flatMap((x) => N(x) === 'sequence' ? Els(x) : [x]);

  function M(e) {
    switch (N(e)) {
      case 'id': return Nom(Ident(e));
      case 'real': return Valor(e).trim().replace(/−/g, '-');
      case 'str': return '"' + Valor(e) + '"';
      case 'placeholder': return '';
      case 'parens': return '(' + M(Primer(Els(e))) + ')';
      case 'apply': return Apply(e);
      case 'matrix': return Matriz(e);
      case 'range': return Rango(e);
      case 'sequence': return Els(e).map(M).join(', ');
      case 'lambda': return M(Ultimo(Els(e)));
      case 'eval': return M(Primero(e));
      case 'define': return Define(e);
      case 'program': {
        const nom = 'prog_' + (++_np); const cod = ['function res_ = ' + nom + '(d_)', '  res_ = 0']; cod.push(...Prealoca(e, '  ')); cod.push(...Prog(e, '  ')); cod.push('end'); _previas.push(cod.join('\n')); return nom + '(0)';
      }
      case 'symEval': return M(Primero(e));
      case 'function': return Ident(PrimerQ(Els(e), (x) => N(x) === 'id')) + '(' + Els(El(e, ML, 'boundVars')).map(Ident).join(', ') + ')';
      default: throw new NoTraduce('elemento «' + N(e) + '» sin traducir');
    }
  }
  function Apply(e) {
    const h = Els(e); const op = Primer(h); const a = h.slice(1);
    switch (N(op)) {
      case 'plus': return a.map(M).join(' + ');
      case 'minus': return a.length === 1 ? '-' + P(M(a[0])) : M(a[0]) + ' - ' + (EsSuma(At(a, 1)) ? '(' + M(a[1]) + ')' : M(a[1]));
      case 'neg': return '-' + P(M(At(a, 0)));
      case 'mult': return Producto(a);
      case 'div': { const x = P(M(At(a, 0))); return x + '/' + P(M(At(a, 1))); }
      case 'pow': { const x = P(M(At(a, 0))); return x + '^' + P(M(At(a, 1))); }
      case 'equal': { const x = M(At(a, 0)); return x + ' == ' + M(At(a, 1)); }
      case 'notEqual': { const x = M(At(a, 0)); return x + ' != ' + M(At(a, 1)); }
      case 'lessThan': return Cmp(a, '<');
      case 'lessOrEqual': return Cmp(a, '<=');
      case 'greaterThan': return Cmp(a, '>');
      case 'greaterOrEqual': return Cmp(a, '>=');
      case 'and': return a.map(M).join(' and ');
      case 'or': return a.map(M).join(' or ');
      case 'transpose': return 'transpose(' + M(At(a, 0)) + ')';
      case 'determinant': return 'det(' + M(At(a, 0)) + ')';
      case 'nthRoot': if (a.length < 2) return 'sqrt(' + M(At(a, 0)) + ')'; if (N(a[0]) === 'placeholder') return 'sqrt(' + M(a[1]) + ')'; { const r = M(a[1]); return '(' + r + ')^(1/' + P(M(a[0])) + ')'; }
      case 'scale': return Producto(a);
      case 'crossProduct': { const x = M(At(a, 0)); return 'cross(' + x + ', ' + M(At(a, 1)) + ')'; }
      case 'percent': return P(M(At(a, 0))) + '/100';
      case 'vectorize': return M(At(a, 0));
      case 'matrow': { const x = M(At(a, 0)); return 'row(' + x + ', ' + Desplaza(At(a, 1)) + ')'; }
      case 'matcol': { const x = M(At(a, 0)); return 'col(' + x + ', ' + Desplaza(At(a, 1)) + ')'; }
      case 'indexer': return Indice(a);
      case 'derivative': return Derivada(a, false);
      case 'partDerivative': return Derivada(a, true);
      case 'integral': return Integral(a);
      case 'summation': return SumProd('sum', a);
      case 'product': return SumProd('prod', a);
      case 'functionDerivative': throw new NoTraduce("derivada de función (f') sin traducir");
      case 'id': { let nm = Nom(Ident(op)); const ar = Args(e); if (nm === 'matrix' && ar.length === 3 && N(ar[2]) === 'id') nm = 'matriz'; return nm + '(' + ar.map(M).join(', ') + ')'; }
      default: throw new NoTraduce('operador «' + N(op) + '» sin traducir');
    }
  }
  function Cmp(a, sim) {          // 0 ≤ x ≤ L/2 (comparación encadenada) → 0 <= x and x <= L/2
    const izq = At(a, 0); if (N(izq) === 'apply' && ['lessOrEqual', 'lessThan', 'greaterOrEqual', 'greaterThan'].includes(N(Primer(Els(izq))))) { const ia = Els(izq).slice(1); const x = M(izq), y = M(Ultimo(ia)); return x + ' and ' + y + ' ' + sim + ' ' + M(At(a, 1)); }
    const x = M(a[0]); return x + ' ' + sim + ' ' + M(At(a, 1));
  }
  function Producto(a) {
    a = a.filter((x) => N(x) !== 'placeholder');
    if (a.length === 1) return M(a[0]);
    let sb = '';
    for (let i = 0; i < a.length; i++) {
      let s = M(a[i]); const unidad = N(a[i]) === 'id' && Attr(a[i], 'labels') === 'UNIT';
      if (EsSuma(a[i])) s = '(' + s + ')';
      if (i > 0) sb += (unidad && N(a[i - 1]) === 'real') ? '' : '*';
      sb += s;
    }
    return sb;
  }
  function Indice(a) {
    const baseS = M(At(a, 0));
    if (a.length === 2 && N(a[1]) === 'apply' && N(Primer(Els(a[1]))) === 'equal') { const q = Els(a[1]).slice(1); const x = M(At(q, 0)); return P(baseS) + '_(' + x + ' == ' + M(At(q, 1)) + ')'; }
    const idx = a.slice(1).flatMap((x) => N(x) === 'sequence' ? Els(x) : [x]).map((x) => Desplaza(x));
    const ident = baseS.length > 0 && baseS.split('').every((c) => LetraDig(c) || c === '_');
    return ident ? baseS + '(' + idx.join(', ') + ')' : 'el(' + baseS + ', ' + idx.join(', ') + ')';
  }
  function Desplaza(x) { const s = M(x); if (_origen === 1) return s; const k = N(x) === 'real' ? Ent(s) : null; return k != null ? String(k + 1 - _origen) : s + ' + ' + (1 - _origen); }
  function Lambda(l) { const bv = El(l, ML, 'boundVars'); for (const b of Els(bv)) _loc.add(Ident(b)); const v = Els(bv).map(Ident).join(', '); return [v, Ultimo(Els(l))]; }
  function Grado(a) { const d = a.find((x) => N(x) === 'degree'); if (!d) return ''; const h = Els(d)[0]; if (!h || N(h) === 'placeholder') return ''; return M(h); }
  function Derivada(a, parcial) { const [v, cuerpo] = Lambda(At(a, 0)); const g = Grado(a), f = M(cuerpo); return (parcial ? 'pdiff(' : 'diff(') + f + ', ' + v + (g.length > 0 && g !== '1' ? ', ' + g : '') + ')'; }
  function Integral(a) {
    const [v, cuerpo] = Lambda(At(a, 0)); const lb = a.find((x) => N(x) === 'lowerBound'), ub = a.find((x) => N(x) === 'upperBound'); const lo = lb ? (Els(lb)[0] || null) : null, hi = ub ? (Els(ub)[0] || null) : null;
    const indef = lo == null || N(lo) === 'placeholder' || hi == null || N(hi) === 'placeholder';
    if (indef) return 'integral(' + M(cuerpo) + ', ' + v + ')';
    const c = M(cuerpo), x = M(lo); return 'integral(' + c + ', ' + v + ', ' + x + ', ' + M(hi) + ')';
  }
  function SumProd(nombre, a) {
    const [v, cuerpo] = Lambda(At(a, 0)); const lo = Primer(Els(PrimerQ(a, (x) => N(x) === 'lowerBound'))), hi = Primer(Els(PrimerQ(a, (x) => N(x) === 'upperBound')));
    const c = M(cuerpo), x = M(lo); return nombre + '(' + c + ', ' + v + ' = ' + x + ', ' + M(hi) + ')';
  }
  function Matriz(e) {
    const r = parseInt(Attr(e, 'rows'), 10), c = parseInt(Attr(e, 'cols'), 10); if (isNaN(r) || isNaN(c)) throw new Error('Input string was not in a correct format.');
    const el = Els(e).map(M); const filas = [];
    for (let i = 0; i < r; i++) { const f = []; for (let j = 0; j < c; j++) f.push(At(el, j * r + i)); filas.push(f.join(', ')); }          // el XML guarda las matrices POR COLUMNAS
    return '[' + filas.join('; ') + ']';
  }
  function Rango(e) {
    const h = Els(e); const ini = Primer(h); const s0 = (N(ini) === 'sequence' ? Els(ini) : [ini]).map(M); const fin = M(Ultimo(h));
    if (s0.length === 1) return s0[0] + ':' + fin; return s0[0] + ':(' + s0[1] + ' - ' + s0[0] + '):' + fin;
  }

  // La «picture» de Mathcad suele ser un BMP de 32 bits con alfa = 0 (Mathcad ignora el alfa). Chrome de Android lo pinta TRANSPARENTE (la imagen
  // ocupa su sitio pero no se ve): se pasa a PNG opaco con un canvas. PNG/JPEG/GIF van tal cual con su tipo real.
  function urlImagen(b) {
    const h = atob(b.slice(0, 16)); const tipo = h.startsWith('\x89PNG') ? 'png' : h.startsWith('\xFF\xD8') ? 'jpeg' : h.startsWith('GIF') ? 'gif' : h.startsWith('BM') ? 'bmp' : 'png';
    if (tipo !== 'bmp' || typeof document === 'undefined') return 'data:image/' + tipo + ';base64,' + b;
    try {
      const bin = atob(b), u8 = new Uint8Array(bin.length); for (let i = 0; i < bin.length; i++) u8[i] = bin.charCodeAt(i);
      const dv = new DataView(u8.buffer), off = dv.getUint32(10, true), hs = dv.getUint32(14, true), w = dv.getInt32(18, true), h0 = dv.getInt32(22, true), bpp = dv.getUint16(28, true), comp = dv.getUint32(30, true);
      const hh = Math.abs(h0), arriba = h0 < 0, fila = Math.ceil(w * bpp / 32) * 4;
      if (w <= 0 || hh <= 0 || w * hh > 4e7 || !(comp === 0 || (comp === 3 && bpp === 32)) || ![8, 24, 32].includes(bpp)) return 'data:image/bmp;base64,' + b;
      let ncol = bpp === 8 ? (dv.getUint32(46, true) || 256) : 0; const pal = 14 + hs;
      const c = document.createElement('canvas'); c.width = w; c.height = hh; const x = c.getContext('2d'), im = x.createImageData(w, hh), d = im.data;
      for (let y = 0; y < hh; y++) {
        const o = off + (arriba ? y : hh - 1 - y) * fila;
        for (let i = 0; i < w; i++) {
          const k = (y * w + i) * 4; let bb, g, r;
          if (bpp === 8) { const q = pal + Math.min(u8[o + i], ncol - 1) * 4; bb = u8[q]; g = u8[q + 1]; r = u8[q + 2]; }
          else { const q = o + i * (bpp / 8); bb = u8[q]; g = u8[q + 1]; r = u8[q + 2]; }
          d[k] = r; d[k + 1] = g; d[k + 2] = bb; d[k + 3] = 255;
        }
      }
      x.putImageData(im, 0, 0); return c.toDataURL('image/png');
    } catch (e) { return 'data:image/bmp;base64,' + b; }
  }

  // items → hoja .hmath (como McdxImport.cs del WPF). La imagen va como párrafo con <img> (la web no tiene región «imagen»).
  function aHmath(items) {
    const lst = []; let nT = 0, nE = 0, nI = 0;
    for (const it of items) {
      if (it.Tipo === 'img') { lst.push({ t: 'parrafo', seg: [{ img: urlImagen(it.Img), w: it.W > 0 ? it.W : 400 }] }); nI++; }
      else if (it.Tipo === 'texto') { lst.push({ t: 'texto', text: it.Texto, titulo: it.Titulo }); nT++; }
      else {          // línea APAGADA «%;x = 0 %%[Mathcad] aviso | <xml>»: la web no tiene comentario oculto «%%» y enseñaba el XML entero → solo el aviso
        const cod = it.Texto.startsWith('%;') ? it.Texto.split(' | ')[0].replace(' %%[Mathcad] ', ' % [Mathcad] ') : it.Texto;
        lst.push({ t: 'eq', codigo: cod, modo: it.Modo, oculto: it.Oculto }); nE++;
      }
    }
    return { hoja: { formato: 'hmath 1', eq: 15.5, txt: 11, gap: -4, fmt: 0, items: lst }, nT, nE, nI };
  }

  HK.mcdx = { lee: Lee, aHmath, urlImagen, esMcdx: (nombre, bytes) => /\.mcdx$/i.test(nombre || '') || !!(bytes && bytes[0] === 0x50 && bytes[1] === 0x4B && /\.mcdx/i.test(nombre || '')) };
})(typeof window !== 'undefined' ? window : globalThis);
