# Wilson, Tabla 8.6 — viga en voladizo a torsión con placas: Wilson, Hekatan Struct y SAP2000
#: **Problema (Wilson §8.9.5, Fig. 8.7):** voladizo de largo L = 6, ancho b = 0.2, espesor t = 0.1, E = 10 000 000, ν = 0.3, par T = 1 en la punta. Se mide el giro de torsión en la punta.
#: **Qué se compara:** el valor impreso por Wilson, Hekatan Struct (elementos DKE y DSE) y SAP2000 (Shell-Thin y Shell-Thick), con la misma malla nudo a nudo.
#: **«Giro Y fijo»** aquí significa θy restringido en TODOS los nudos; **«libre»**, sin restringir.

## 1 · La cuenta a mano: torsión pura de una placa delgada
G = 10000000/(2·(1 + 0.3)) @@(módulo de corte)
J = 0.2·0.1^3/3 @@(constante de torsión de la sección delgada)
theta_mano = 1·6/(G·J) @@(giro θ = T·L/(G·J))
#: Sale **0.0234**. Es el valor al que deben acercarse los elementos de placa delgada con el giro Y libre.

## 2 · Malla 1 × 6, placa delgada (DKE) — la fila marcada
W_16_libre = 0.0284 @@(Wilson, DKE 1 × 6, libre)
H_16_libre = 0.023366 @@(Hekatan Struct, DKE 1 × 6, libre)
S_16_libre = 0.023366 @@(SAP2000 Shell-Thin 1 × 6, libre)
dif_H_Wilson = (H_16_libre - W_16_libre)/W_16_libre·100 @@(Hekatan contra Wilson, %)
dif_H_SAP = (H_16_libre - S_16_libre)/S_16_libre·100 @@(Hekatan contra SAP2000, %)
dif_H_mano = (H_16_libre - theta_mano)/theta_mano·100 @@(Hekatan contra la cuenta a mano, %)
#: **Lectura:** contra Wilson sale −17.7 %, pero contra SAP2000 sale 0 % y contra la cuenta a mano −0.15 %. El valor que no encaja es el 0.0284 impreso por Wilson: ni SAP2000 ni Hekatan lo reproducen, y el propio Wilson da 0.0233 con la malla 9 × 9.
W_16_fijo = 0.0227 @@(Wilson, DKE 1 × 6, fijo)
H_16_fijo = 0.022842 @@(Hekatan Struct, DKE 1 × 6, fijo)
S_16_fijo = 0.022842 @@(SAP2000 Shell-Thin 1 × 6, fijo)
dif_fijo_Wilson = (H_16_fijo - W_16_fijo)/W_16_fijo·100 @@(Hekatan contra Wilson, %)
dif_fijo_SAP = (H_16_fijo - S_16_fijo)/S_16_fijo·100 @@(Hekatan contra SAP2000, %)

## 3 · Malla 9 × 9, placa delgada (DKE)
W_99_libre = 0.0233 @@(Wilson, DKE 9 × 9, libre)
H_99_libre = 0.023302 @@(Hekatan Struct, DKE 9 × 9, libre)
S_99_libre = 0.023302 @@(SAP2000 Shell-Thin 9 × 9, libre)
dif_99_Wilson = (H_99_libre - W_99_libre)/W_99_libre·100 @@(Hekatan contra Wilson, %)
W_99_fijo = 0.0218 @@(Wilson, DKE 9 × 9, fijo)
H_99_fijo = 0.022012 @@(Hekatan Struct, DKE 9 × 9, fijo)
S_99_fijo = 0.022012 @@(SAP2000 Shell-Thin 9 × 9, fijo)
dif_99_fijo_Wilson = (H_99_fijo - W_99_fijo)/W_99_fijo·100 @@(Hekatan contra Wilson, %)

## 4 · Placa con cortante: DSE del libro, DSE de Hekatan y Shell-Thick de SAP2000
#: Se pidió considerar el «DSE de SAP2000». El elemento con cortante de SAP2000 es el **Shell-Thick**; se corrió con la misma malla nudo a nudo.
W_dse_16_libre = 0.2368 @@(Wilson, DSE 1 × 6, libre)
H_dse_16_libre = 0.231826 @@(Hekatan Struct, DSE 1 × 6, libre)
S_thick_16_libre = 0.022300 @@(SAP2000 Shell-Thick 1 × 6, libre)
dif_dse_16 = (H_dse_16_libre - W_dse_16_libre)/W_dse_16_libre·100 @@(Hekatan contra Wilson, %)
veces_16 = W_dse_16_libre/S_thick_16_libre @@(cuántas veces el libro supera a SAP2000)
W_dse_99_libre = 0.1249 @@(Wilson, DSE 9 × 9, libre)
H_dse_99_libre = 0.124290 @@(Hekatan Struct, DSE 9 × 9, libre)
S_thick_99_libre = 0.022655 @@(SAP2000 Shell-Thick 9 × 9, libre)
dif_dse_99 = (H_dse_99_libre - W_dse_99_libre)/W_dse_99_libre·100 @@(Hekatan contra Wilson, %)
veces_99 = W_dse_99_libre/S_thick_99_libre @@(cuántas veces el libro supera a SAP2000)
#: **Lectura:** el DSE de Hekatan reproduce el libro (−2.1 % y −0.5 %). El Shell-Thick de SAP2000 da 0.0223 y 0.0227: unas 10 y 5 veces menos. No es el mismo elemento que el DSE de la Tabla 8.6, aunque los dos incluyan cortante; en este problema el Shell-Thick se comporta como la placa delgada.
W_dse_16_fijo = 0.0849 @@(Wilson, DSE 1 × 6, fijo)
H_dse_16_fijo = 0.084654 @@(Hekatan Struct, DSE 1 × 6, fijo)
S_thick_16_fijo = 0.000145 @@(SAP2000 Shell-Thick 1 × 6, fijo)
dif_dse_16_fijo = (H_dse_16_fijo - W_dse_16_fijo)/W_dse_16_fijo·100 @@(Hekatan contra Wilson, %)
W_dse_99_fijo = 0.0756 @@(Wilson, DSE 9 × 9, fijo)
H_dse_99_fijo = 0.075687 @@(Hekatan Struct, DSE 9 × 9, fijo)
S_thick_99_fijo = 0.000107 @@(SAP2000 Shell-Thick 9 × 9, fijo)
dif_dse_99_fijo = (H_dse_99_fijo - W_dse_99_fijo)/W_dse_99_fijo·100 @@(Hekatan contra Wilson, %)
#: Con el giro Y fijo en todos los nudos el Shell-Thick queda casi bloqueado (0.0001): fijar θy le quita el giro de la sección que necesita para torcerse.
#: **El 0.23 es de malla gruesa.** Con malla fina (8 × 240) Hekatan DSE da 0.0342, junto al valor exacto con alabeo, 0.034.
exacto = 0.034 @@(giro exacto con alabeo, Wilson)
H_dse_fina = 0.034207 @@(Hekatan Struct, DSE 8 × 240, libre)
dif_fina = (H_dse_fina - exacto)/exacto·100 @@(Hekatan DSE malla fina contra el exacto, %)

## 5 · Calcpad — el mismo voladizo con el elemento DKQ
#: Hoja de Calcpad corrida por línea de comandos, con el elemento DKQ de Batoz (el DKE de Wilson, el Shell-Thin de SAP2000). Giro de la esquina de la punta:
C_16_libre = 0.02336595 @@(Calcpad DKQ 1 × 6, libre)
C_16_fijo = 0.02284217 @@(Calcpad DKQ 1 × 6, fijo)
C_99_libre = 0.0233019 @@(Calcpad DKQ 9 × 9, libre)
C_99_fijo = 0.02201203 @@(Calcpad DKQ 9 × 9, fijo)
dif_C_H_16 = (C_16_libre - H_16_libre)/H_16_libre·100 @@(Calcpad contra Hekatan, 1 × 6 libre, %)
dif_C_S_99 = (C_99_fijo - S_99_fijo)/S_99_fijo·100 @@(Calcpad contra SAP2000, 9 × 9 fijo, %)
#: Calcpad, SAP2000 y Hekatan Struct dan el mismo número en la placa delgada. En Calcpad no hay elemento DSE.

## 6 · Qué es el DSE, qué es el MITC4 y por qué el Shell-Thick de SAP2000 no coincide
#: **Mindlin-Reissner** es la teoría de placa con cortante. **MITC4** (Bathe y Dvorkin) y **DSE** (Wilson) son dos maneras de programarla en un cuadrilátero de 4 nudos. **DKE** es el DSE con el cortante anulado (placa delgada). El **Shell-Thick** de SAP2000 es una formulación propia de CSI.
#: **Exacto de torsión (Saint-Venant)** para la sección 0.2 × 0.1: J = β·b·t³ con β = 0.2287.
J_exacto = 0.2287·0.2·0.1^3 @@(constante de torsión exacta)
theta_exacto = 1·6/(G·J_exacto) @@(giro exacto)
#: Con malla fina (16 × 240, giro Y libre) cada elemento de Hekatan Struct da:
fina_DKE = 0.023224 @@(DKE, placa delgada)
fina_CSI = 0.023248 @@(Shell-Thick de SAP2000)
fina_MITC4 = 0.034377 @@(MITC4)
fina_DSE = 0.034515 @@(DSE de Wilson)
fina_DKMQ = 0.034235 @@(DKMQ de Katili)
fina_AT = 0.034428 @@(Auricchio-Taylor)
dif_MITC4_DSE = (fina_MITC4 - fina_DSE)/fina_DSE·100 @@(MITC4 contra DSE, %)
dif_DSE_exacto = (fina_DSE - theta_exacto)/theta_exacto·100 @@(DSE contra el exacto, %)
dif_CSI_exacto = (fina_CSI - theta_exacto)/theta_exacto·100 @@(Shell-Thick contra el exacto, %)
#: **Lectura:** hay dos grupos. Los cuatro elementos de Mindlin (MITC4, DSE, DKMQ, Auricchio-Taylor) convergen a 0.034; el DKE y el Shell-Thick de SAP2000, a 0.023. DSE y MITC4 difieren menos de 0.5 % con malla fina: la diferencia en malla gruesa (0.23 contra 0.030) es de convergencia.
#: **Comprobación de la causa.** El Shell-Thick lleva una penalización sobre los giros que el DSE y el MITC4 no tienen. Resolviendo el mismo voladizo con y sin ella:
con_penal_16 = 0.022300 @@(Shell-Thick 1 × 6, con penalización = SAP2000)
sin_penal_16 = 0.101492 @@(Shell-Thick 1 × 6, sin penalización)
con_penal_fina = 0.023241 @@(Shell-Thick 16 × 120, con penalización)
sin_penal_fina = 0.034867 @@(Shell-Thick 16 × 120, sin penalización)
dif_sin_penal = (sin_penal_fina - fina_MITC4)/fina_MITC4·100 @@(sin penalización contra MITC4, %)
#: Sin la penalización el Shell-Thick pasa al grupo de Mindlin. Esa penalización obliga a que, en torsión, los giros sigan a la flecha como en una placa delgada; el cortante para flexión se conserva.
#> Wilson, *Three-Dimensional Static and Dynamic Analysis of Structures*, §8.9.5, Tabla 8.6 · SAP2000 24 por OAPI y Hekatan Struct, misma malla.
