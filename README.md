# Hekatan Math Studio (web)

[![Demo en vivo](https://img.shields.io/badge/%E2%96%B6%20demo-en%20vivo-2ea44f)](https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/)

**Escribe ecuaciones como en papel —fracciones, raíces, matrices— y el motor simbólico las deriva, integra y grafica, todo dentro del navegador.**

### ▶ Pruébalo ya · Try it now
**https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/** — sin instalar nada; el motor simbólico (Hekatan LISP en WebAssembly) viaja con la página.

![Ejemplo 05: funciones de forma cuadráticas en Math Studio](docs/img/ej05_funciones_forma.png)

---

## Español

### Qué hace
- **Editor por nodos**: `/` fracción, `^` exponente, `_` subíndice, `\` raíz; autocompletar a las 2 letras (∫ ∑ ∏ d/dx, α β π…).
- **Simbólico en tu navegador**: derivar, integrar, despejar, límites y simplificar con el motor de Hekatan LISP (WASM); los resultados quedan como definiciones vivas.
- **Numérico**: matrices, `lsolve`, índices `A(i,j)`, `for`/`while`/`if`, deslizadores.
- **Gráficas** 2D/3D y pestaña **CAD** con AutoLISP: dibuja en la hoja y exporta `.lsp` o DXF.
- **Abre y guarda** `.hmath`; abre las hojas de Hekatan LISP y las pasa a nodos.
- **Idiomas**: interfaz en **español, inglés y ruso**; menú *Traducir esta hoja a…* (solo el texto, nunca las fórmulas).

### Ejemplos (enlace directo `#ej=número`)
| Hoja | Enlace |
|---|---|
| 01 · Derivadas | [#ej=01](https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/#ej=01) |
| 05 · Gráficas de funciones de forma | [#ej=05](https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/#ej=05) |
| 40 · Shell Thin, placa delgada como ETABS y SAP2000 | [#ej=40](https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/#ej=40) |
| 72 · Elemento ShellMITC4 de OpenSees | [#ej=72](https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/#ej=72) |
| 104 · Zapata aislada contra GEO5 Spread Footing | [#ej=104](https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/#ej=104) |

Otras hojas propias (`.hmath`: armadura de Logan, placa DKE, triángulo y jacobiano…) en el menú **Ejemplos**.

### Cómo se verifica
- Pruebas con navegador real en [`tests/`](tests/): CAD (`cad.mjs`, DXF), autocompletar, unidades, hover de gráficas y **todas las hojas de ejemplo de LISP** (`ejemplos_lisp_todos.mjs`).
- La armadura de Logan se compara con el valor de Hekatan Struct: diferencia ≈ 5e-20 (según las notas de desarrollo anteriores).
- Las hojas de ingeniería (las mismas de Hekatan LISP) terminan con su tabla contra GEO5, SAP2000, ETABS, Abaqus u OpenSees.

### Correrlo en tu PC
`python -m http.server 8000` en esta carpeta y abrir http://localhost:8000/ (el motor WASM no carga con `file://`).

Qué hace cada archivo: [docs/TECNICO.md](docs/TECNICO.md).

---

## English

**Write equations as on paper — fractions, roots, matrices — and the symbolic engine differentiates, integrates and plots them, all in the browser.**

**▶ Try it now:** https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/?lang=en

- Node-based equation editor with autocomplete; symbolic engine (Hekatan LISP compiled to WebAssembly) runs on your machine.
- Matrices, loops, sliders, 2D/3D plots, AutoLISP CAD tab (export `.lsp` / DXF); opens `.hmath` and Hekatan LISP sheets.
- Interface in **Spanish, English and Russian**; *Translate this sheet* menu (text only, never formulas).
- Deep links `#ej=<number>` (table above).
- **Verification:** real-browser tests in `tests/` (CAD, autocomplete, units, every LISP example sheet); Logan truss vs Hekatan Struct ≈ 5e-20; engineering sheets compare with GEO5, SAP2000, ETABS, Abaqus or OpenSees.

---

## Familia Hekatan · Hekatan family
| Programa | Para qué · What for | Abrir |
|---|---|---|
| **Hekatan Struct** | Estructuras FEM · structural FEM | [web](https://giorgioburbanelli89.github.io/hekatan-struct-lineal/workspace/) |
| **Hekatan Geotechnic** | Taludes y muros (GeoFEM) · slopes & walls | [web](https://giorgioburbanelli89.github.io/hekatan-geotechnic/) |
| **Hekatan CAE (demos)** | Conexiones y piezas, resultados ya calculados · connections, precomputed results | [web](https://giorgioburbanelli89.github.io/hekatan-cae-demos/) |
| **Hekatan LISP** | Hojas de cálculo simbólicas · symbolic worksheets | [web](https://giorgioburbanelli89.github.io/hekatan-lisp/) |
| **Hekatan Math Studio** | Ecuaciones por nodos, simbólico, CAD · node-based equations | [web](https://giorgioburbanelli89.github.io/hekatan-mathstudio-web/) |
| **Hekatan Lab** | MATLAB `.m` → reporte · MATLAB `.m` → report | [web](https://giorgioburbanelli89.github.io/hekatan-lab/) · [Windows](https://github.com/GiorgioBurbanelli89/hekatan-lab/releases/latest) |
| **Hekatan Code** | Una hoja en 20+ lenguajes · one sheet, 20+ languages | [web](https://giorgioburbanelli89.github.io/hekatan-code/) |
| **Hekatan Modelos** | Formatos de archivo para escribir modelos (también con IA) · file formats | [repo](https://github.com/GiorgioBurbanelli89/hekatan-modelos) |

## Canales · Channels
[YouTube @hekatanengineers](https://www.youtube.com/@hekatanengineers) ·
[Telegram Hekatan Struct](https://t.me/+O8LNWA-kfuszZmI5) ·
[Telegram Hekatan Engineers](https://t.me/+q4ncaHE85t43Yjgx) ·
[LinkedIn — Jorge Burbano](https://www.linkedin.com/in/jorge-burbano-037444113/) ·
[TikTok @hekatan.engineers](https://www.tiktok.com/@hekatan.engineers)

<!-- Escritorio: el instalador de Math Studio (beta) se reparte solo por el grupo de WhatsApp; NO poner enlace de descarga pública aquí. -->

## OpenSees

**ES.** Algunos archivos son traducciones/portes de OpenSees u otros programas con fines académicos y de verificación; conservan el aviso de copyright original © The Regents of the University of California y se rigen por la licencia de OpenSees (uso no comercial), no por la licencia de este repositorio (los de FEAPpv: © The Regents of the University of California, licencia de FEAPpv). El resto es código propio. OpenSees no está incluido (sin binarios); para correr los scripts, consigue OpenSees de la fuente oficial: [github.com/OpenSees/OpenSees](https://github.com/OpenSees/OpenSees) o [opensees.berkeley.edu](https://opensees.berkeley.edu), o `pip install openseespy`.

**EN.** Some files are translations/ports of OpenSees or other programs for academic and verification purposes; they keep the original copyright notice © The Regents of the University of California and are governed by the OpenSees license (non-commercial use), not by this repository's license (FEAPpv ones: © The Regents of the University of California, FEAPpv license). The rest is original code. OpenSees is not included (no binaries); to run the scripts, get OpenSees from the official source: [github.com/OpenSees/OpenSees](https://github.com/OpenSees/OpenSees) or [opensees.berkeley.edu](https://opensees.berkeley.edu), or `pip install openseespy`.

- `ejemplos/hlisp/72 Elemento ShellMITC4 de OpenSees (cascara de 4 nudos).lisp` y `ejemplos/hlisp/en/72 …` — es una traducción línea a línea de ShellMITC4.cpp, R3vectors.cpp y ElasticMembranePlateSection.cpp (ya lleva el aviso) · line-by-line translation (notice already in the sheet).
- Las demás hojas que nombran OpenSees solo comparan resultados o explican el método · other sheets only compare results or explain the method.

Abaqus®, SAP2000®, ETABS®, GEO5® son marcas de sus dueños; se nombran solo para comparar resultados, sin afiliación. · Abaqus®, SAP2000®, ETABS®, GEO5® are trademarks of their owners; named only to compare results, no affiliation.

## Licencia · License
Sin licencia declarada por ahora · No license file yet.
