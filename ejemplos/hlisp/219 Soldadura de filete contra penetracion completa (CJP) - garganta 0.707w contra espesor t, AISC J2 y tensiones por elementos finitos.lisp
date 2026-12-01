# Soldadura de filete contra penetración completa (CJP): garganta 0.707·w contra espesor t, AISC J2, cuántos mm de filete igualan la CJP y el flujo de tensiones por elementos finitos
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Una platina de t = 19.1 mm tira de una placa (unión en T, la probeta C1-1 de los ensayos de filetes de la Universidad de Alberta, la misma del caso de Hekatan CAE). Se puede soldar de dos maneras: con **dos filetes** pegados por fuera, o con **penetración completa (CJP)**, biselando la platina y llenando el bisel.
#: **¿Qué quiero?** Entender por qué la CJP resiste como la platina y el filete no: qué área trabaja en cada una, cuánto da cada una con AISC 360-16 (J2) y cuánto filete haría falta para igualar a la CJP.
#: **¿Qué exijo?** Que cada fórmula salga del dibujo (área que trabaja = espesor que cruza la fuerza × largo) y que el modelo de elementos finitos lo confirme: σ = P/A lejos de la soldadura y equilibrio exacto.
#: **¿Qué sale?** El filete trabaja por su **garganta a = 0.707·w** (corte en el metal de aporte); la CJP trabaja por el **espesor completo t** (la soldadura ES parte de la placa, manda el metal base).
#: **Nota de fuentes:** el PDF de AISC 360-16 **no está en esta PC** (y la descarga de aisc.org pide un desafío de navegador). Los factores usados son los del pedido: filete φ = 0.75, F_nw = 0.60·F_EXX·(1 + 0.50·sin^1.5 θ) (sección J2.4, ec. J2-4 y J2-5); CJP en tracción normal al eje: «la resistencia la controla el metal base» (Tabla J2.5) → φ = 0.90, F_y·A (sección J4.1). **Verificar en la norma** la numeración y los factores antes de usarlos en un proyecto.

## 1 · El objeto primero

### 1a · Filete: dos triángulos pegados por fuera, la raíz sin fundir
#: La platina solo **apoya** sobre la placa: su base no se funde (línea roja). Para pasar de la platina a la placa, la fuerza tiene que **doblar** y meterse por los dos cordones triangulares. El plano más chico de cada triángulo es la **garganta** (azul):
#dibujo("Filete en T: platina t = 19.1 mm, 2 cordones de pierna w = 6.4 mm, raíz sin fundir", ud = mm, cotas = mm, escala = 1:0.45, alto = 75)
#  achurado(-35, -19.1, 70, 19.1, "acero")
#  achurado(-9.55, 0, 19.1, 32, "acero")
#  poligono(9.55, 0, 15.95, 0, 9.55, 6.4, "naranja denso")
#  poligono(-9.55, 0, -15.95, 0, -9.55, 6.4, "naranja denso")
#  linea(-9.55, 0, 9.55, 0, "muygruesa rojo")
#  linea(9.55, 0, 12.75, 3.2, "gruesa azul")
#  linea(-9.55, 0, -12.75, 3.2, "gruesa azul")
#  flecha(0, 36, 0, 46, "rojo")
#  texto(4, 44, "P", 2.6, "c")
#  texto(0, -4, "raíz sin fundir", 2.2, "c")
#  texto(24, 6, "garganta a", 2.2, "c")
#  cota(9.55, -6, 15.95, -6, 0, "w")
#  cota(-9.55, 34, 9.55, 34, 0, "t")
#  hover([0], [0], "base de la platina: solo apoya, NO está fundida → aquí no pasa tracción (es una grieta) · (x = {#1:1} mm, y = {#2:1} mm)", [0], [0])
#  hover([12.75], [3.2], "garganta a = w/√2: el camino más corto de la raíz a la cara del cordón; por aquí se corta · (x = {#1:1} mm, y = {#2:1} mm)", [12.75], [3.2])
#  hover([9.55], [0], "raíz del cordón: aquí se amontona la tensión · (x = {#1:1} mm, y = {#2:1} mm)", [9.55], [0])
#  hover([0], [20], "platina: σ = P/(t·L) lejos de la soldadura · (x = {#1:1} mm, y = {#2:1} mm)", [0], [20])
#fin

### 1b · CJP: se bisela la platina y el aporte llena todo el espesor
#: Se cortan los dos bordes de la platina a 45° (**bisel en V doble**, o «en K» en una T) y se rellena desde los dos lados. La raíz queda **fundida** (verde): la platina sigue sin cortes dentro de la placa. Por eso la fuerza **no dobla**: cruza derecho el mismo ancho t:
#dibujo("CJP en T: bisel en V doble a 45°, el aporte (naranja) llena el espesor t", ud = mm, cotas = mm, escala = 1:0.45, alto = 75)
#  achurado(-35, -19.1, 70, 19.1, "acero")
#  achurado(-9.55, 9.55, 19.1, 22.45, "acero")
#  poligono(-9.55, 9.55, 9.55, 9.55, 0, 0, "gris tenue")
#  poligono(0, 0, 9.55, 0, 9.55, 9.55, "naranja denso")
#  poligono(0, 0, -9.55, 0, -9.55, 9.55, "naranja denso")
#  poligono(9.55, 0, 12.5, 0, 9.55, 2.95, "naranja trazos")
#  poligono(-9.55, 0, -12.5, 0, -9.55, 2.95, "naranja trazos")
#  linea(-9.55, 0, 9.55, 0, "muygruesa verde")
#  flecha(0, 36, 0, 46, "rojo")
#  texto(4, 44, "P", 2.6, "c")
#  texto(0, -4, "fundida en todo t", 2.2, "c")
#  texto(22, 6, "bisel 45°", 2.2, "c")
#  cota(-9.55, 34, 9.55, 34, 0, "t")
#  hover([5], [2], "metal de aporte: rellena el bisel, queda pegado a la platina y a la placa → es parte de la placa · (x = {#1:1} mm, y = {#2:1} mm)", [5], [2])
#  hover([0], [0], "raíz fundida: la fuerza cruza por todo el ancho t · (x = {#1:1} mm, y = {#2:1} mm)", [0], [0])
#  hover([0], [6], "cuña de la platina (lo que queda después de biselar) · (x = {#1:1} mm, y = {#2:1} mm)", [0], [6])
#  hover([10.5], [1], "filete de refuerzo (trazos): AWS lo pide en CJP en T para suavizar la esquina; no se cuenta en la resistencia · (x = {#1:1} mm, y = {#2:1} mm)", [10.5], [1])
#fin

### 1c · Las preparaciones de bisel más comunes (empalme a tope)
#: **V simple con respaldo:** se suelda de un solo lado; la placa de respaldo deja fundir bien la raíz. **Doble V:** se suelda de los dos lados; usa la mitad de aporte y no tuerce la pieza. En las dos se ve lo mismo: el aporte ocupa **todo** el espesor y queda un **refuerzo** (la «corona») que se puede esmerilar:
#dibujo("Bisel en V simple con respaldo y en doble V: raíz fundida y refuerzo", ud = mm, cotas = mm, escala = 1:0.7, alto = 45)
#  achurado(-70, 0, 36, 16, "acero")
#  achurado(-26, 0, 36, 16, "acero")
#  poligono(-34, 0, -26, 0, -21, 16, -39, 16, "naranja denso")
#  poligono(-39, 16, -21, 16, -30, 18.5, "naranja trazos")
#  rect(-38, -3, 16, 3, "fina")
#  texto(-30, -6, "respaldo", 2.2, "c")
#  texto(-30, 24, "V simple", 2.4, "c")
#  achurado(20, 0, 36, 16, "acero")
#  achurado(64, 0, 36, 16, "acero")
#  poligono(56, 8, 64, 8, 69, 16, 51, 16, "naranja denso")
#  poligono(56, 8, 64, 8, 69, 0, 51, 0, "naranja denso")
#  poligono(51, 16, 69, 16, 60, 18.5, "naranja trazos")
#  poligono(51, 0, 69, 0, 60, -2.5, "naranja trazos")
#  texto(60, 24, "doble V", 2.4, "c")
#  cota(104, 0, 104, 16, 0, "t")
#  hover([-30], [8], "V simple: el aporte llena los 16 mm desde un solo lado · (x = {#1:1} mm, y = {#2:1} mm)", [-30], [8])
#  hover([-30], [17.5], "refuerzo (corona): sobra de aporte, no suma resistencia · (x = {#1:1} mm, y = {#2:1} mm)", [-30], [17.5])
#  hover([60], [8], "doble V: raíz al centro, se funde desde los dos lados · (x = {#1:1} mm, y = {#2:1} mm)", [60], [8])
#fin

### 1d · Los dos cordones en 3D (dibujo): prisma triangular por fuera contra bisel lleno por dentro
#: El mismo largo de cordón visto en perspectiva. A la izquierda los **filetes**: dos prismas triangulares (naranja) **pegados por fuera** de la platina; la base de la platina (rojo) solo apoya. A la derecha la **CJP**: el aporte llena los dos biseles **dentro** del espesor de la platina y la base queda fundida (verde): por fuera ni se nota que hay soldadura, la platina sigue dentro de la placa:
#dibujo("Filete (izquierda) contra CJP (derecha): el cordón a lo largo, en perspectiva", ud = mm, cotas = mm, escala = 1:0.6, alto = 70)
#  poligono(-86, -8, -38, -8, -13.25, 9.1, -61.25, 9.1, "gris tenue")
#  poligono(-38, -8, -38, 0, -13.25, 17.1, -13.25, 9.1, "gris tenue")
#  poligono(-38, 0, -86, 0, -61.25, 17.1, -13.25, 17.1, "gris tenue")
#  poligono(-86, 0, -86, -8, -61.25, 9.1, -61.25, 17.1, "gris tenue")
#  poligono(-86, -8, -38, -8, -38, 0, -86, 0, "gris tenue")
#  poligono(-71.55, 0, -52.45, 0, -27.7, 17.1, -46.8, 17.1, "gris tenue")
#  poligono(-52.45, 0, -52.45, 26, -27.7, 43.1, -27.7, 17.1, "gris tenue")
#  poligono(-52.45, 26, -71.55, 26, -46.8, 43.1, -27.7, 43.1, "gris tenue")
#  poligono(-71.55, 26, -71.55, 0, -46.8, 17.1, -46.8, 43.1, "gris tenue")
#  poligono(-71.55, 0, -52.45, 0, -52.45, 26, -71.55, 26, "gris tenue")
#  poligono(-52.45, 0, -46.05, 0, -21.3, 17.1, -27.7, 17.1, "naranja relleno")
#  poligono(-46.05, 0, -52.45, 6.4, -27.7, 23.5, -21.3, 17.1, "naranja relleno")
#  poligono(-52.45, 6.4, -52.45, 0, -27.7, 17.1, -27.7, 23.5, "naranja relleno")
#  poligono(-52.45, 0, -46.05, 0, -52.45, 6.4, "naranja denso")
#  poligono(-71.55, 0, -71.55, 6.4, -46.8, 23.5, -46.8, 17.1, "naranja relleno")
#  poligono(-71.55, 6.4, -77.95, 0, -53.2, 17.1, -46.8, 23.5, "naranja relleno")
#  poligono(-77.95, 0, -71.55, 0, -46.8, 17.1, -53.2, 17.1, "naranja relleno")
#  poligono(-71.55, 0, -71.55, 6.4, -77.95, 0, "naranja denso")
#  linea(-71.55, 0, -52.45, 0, "muygruesa rojo")
#  poligono(-6, -8, 42, -8, 66.75, 9.1, 18.75, 9.1, "gris tenue")
#  poligono(42, -8, 42, 0, 66.75, 17.1, 66.75, 9.1, "gris tenue")
#  poligono(42, 0, -6, 0, 18.75, 17.1, 66.75, 17.1, "gris tenue")
#  poligono(-6, 0, -6, -8, 18.75, 9.1, 18.75, 17.1, "gris tenue")
#  poligono(-6, -8, 42, -8, 42, 0, -6, 0, "gris tenue")
#  poligono(8.45, 26, 8.45, 9.55, 33.2, 26.65, 33.2, 43.1, "gris tenue")
#  poligono(8.45, 9.55, 18, 0, 42.75, 17.1, 33.2, 26.65, "gris tenue")
#  poligono(18, 0, 27.55, 9.55, 52.3, 26.65, 42.75, 17.1, "gris tenue")
#  poligono(27.55, 9.55, 27.55, 26, 52.3, 43.1, 52.3, 26.65, "gris tenue")
#  poligono(27.55, 26, 8.45, 26, 33.2, 43.1, 52.3, 43.1, "gris tenue")
#  poligono(8.45, 26, 8.45, 9.55, 18, 0, 27.55, 9.55, 27.55, 26, "gris tenue")
#  poligono(18, 0, 27.55, 0, 52.3, 17.1, 42.75, 17.1, "naranja relleno")
#  poligono(27.55, 0, 27.55, 9.55, 52.3, 26.65, 52.3, 17.1, "naranja relleno")
#  poligono(27.55, 9.55, 18, 0, 42.75, 17.1, 52.3, 26.65, "naranja relleno")
#  poligono(18, 0, 27.55, 0, 27.55, 9.55, "naranja denso")
#  poligono(18, 0, 8.45, 9.55, 33.2, 26.65, 42.75, 17.1, "naranja relleno")
#  poligono(8.45, 9.55, 8.45, 0, 33.2, 17.1, 33.2, 26.65, "naranja relleno")
#  poligono(8.45, 0, 18, 0, 42.75, 17.1, 33.2, 17.1, "naranja relleno")
#  poligono(18, 0, 8.45, 9.55, 8.45, 0, "naranja denso")
#  linea(8.45, 0, 27.55, 0, "muygruesa verde")
#  texto(-62, 36, "(a) 2 filetes", 2.6, "c")
#  texto(18, 36, "(b) CJP, bisel en V doble", 2.6, "c")
#  hover([-50.25], [3.2], "filete: prisma triangular de pierna w = 6.4 mm, por fuera de la platina · (x = {#1:1} mm, y = {#2:1} mm)", [-50.25], [3.2])
#  hover([-62], [0], "base de la platina sin fundir (rojo): no pasa tracción · (x = {#1:1} mm, y = {#2:1} mm)", [-62], [0])
#  hover([24], [3], "CJP: el aporte rellena el bisel DENTRO del espesor t = 19.1 mm · (x = {#1:1} mm, y = {#2:1} mm)", [24], [3])
#  hover([18], [0], "raíz fundida en todo t (verde): la platina sigue dentro de la placa · (x = {#1:1} mm, y = {#2:1} mm)", [18], [0])
#fin

## 2 · Por qué trabajan distinto (simbólico)
#: **Filete.** El cordón es un triángulo de catetos w y w. Área = w·w/2 = (hipotenusa · altura)/2 con hipotenusa w√2: la altura sobre la hipotenusa es la **garganta**:
a_g = Simplify{w*w/(w*sqrt(2))} 'garganta de un filete de piernas iguales [mm]
#: **Factor direccional** de la ec. J2-5 con la carga a θ del eje del cordón. Aquí la platina tira **de través** (θ = 90°):
k_90 = Simplify{1 + 0.5*sin(pi/2)^(3/2)} 'factor con θ = 90°
#: **Resistencia de los dos filetes** (F = F_EXX del electrodo, L = largo): φ·F_nw·a·L con φ = 0.75, F_nw = 0.60·F·1.5, por 2 cordones:
R_fil = Simplify{2*0.75*0.6*F*1.5*(w/sqrt(2))*L} 'φRn de los 2 filetes [N]
#: **CJP.** En tracción normal al eje, con aporte compatible, manda el metal base (Tabla J2.5): fluencia de la platina en todo su espesor, φ = 0.90 (J4.1), con Y = F_y:
R_cjp = Simplify{0.9*Y*t*L} 'φRn de la CJP [N]
#: **¿Cuánto filete hace falta para igualar la CJP?** Igualo R_fil = R_cjp. Como R_fil es proporcional a w, despejo w = R_cjp / (R_fil por cada mm de w). El largo L se va (las dos son proporcionales a L):
w_igual = Simplify{(0.9*Y*t*L)/(2*0.75*0.6*F*1.5*L/sqrt(2))} 'pierna de filete que iguala a la CJP
#: Compruebo metiendo ese w en R_fil y restando R_cjp: tiene que dar cero:
e_w = Simplify{2*0.75*0.6*F*1.5*((0.9*Y*t/(2*0.75*0.6*F*1.5/sqrt(2)))/sqrt(2))*L - 0.9*Y*t*L} 'R_fil(w_igual) − R_cjp
#: El número 0.9428 es **2√2/3**: el motor lo confirma (la diferencia da cero):
c_w = Simplify{0.9/(2*0.75*0.6*1.5/sqrt(2)) - 2*sqrt(2)/3} 'tiene que dar 0
#: **Cuánto suma cada milímetro.** Derivo las dos resistencias: el filete crece con w (pierna), la CJP con t (espesor de la platina). Por milímetro, la CJP vale 0.9·Y·L y el filete 0.9546·F·L: parecido, **pero el filete se mide en w y la CJP en t** (que es mucho más grande):
d_fil = Simplify{Diff{2*0.75*0.6*F*1.5*(w/sqrt(2))*L @ w}} 'dR_fil/dw [N/mm]
d_cjp = Simplify{Diff{0.9*Y*t*L @ t}} 'dR_cjp/dt [N/mm]
#: **Tensión que ve cada una** con la misma P (lo que muestra el modelo de la sección 5). Garganta: P/(2·a·L); CJP: P/(t·L). El cociente:
r_s = Simplify{(P/(2*(w/sqrt(2))*L))/(P/(t*L))} 'σ garganta / σ CJP

## 3 · Números: la platina de la probeta C1-1
t_p = 19.1 'espesor de la platina [mm]
F_y = 392 'fluencia de la platina (medida en la probeta; la nominal 350W daría 350) [MPa]
F_u = 527 'resistencia a tracción de la platina (medida) [MPa]
F_E = 482 'electrodo E70: F_EXX = 70 ksi ≈ 482 MPa
w_f = 6.4 'pierna del filete de C1-1 (1/4″) [mm]
L_s = 75.5 'largo del cordón de C1-1 [mm]
a_f = w_f/sqrt(2) 'garganta [mm]
Rn_f = 2*0.75*0.6*F_E*1.5*a_f*L_s/1000 'φRn de los 2 filetes, θ = 90° [kN]
Rn_c = 0.9*F_y*t_p*L_s/1000 'φRn de la CJP: fluencia de la platina [kN]
Rn_cu = 0.75*F_u*t_p*L_s/1000 'rotura de la platina (J4.1 b, φ = 0.75, A_e = A_g): no manda [kN]
n_rc = Rn_c/Rn_f 'cuántas veces resiste más la CJP
w_eq = 2*sqrt(2)/3*F_y*t_p/F_E 'filete que iguala a la CJP, θ = 90° [mm]
w_cero = sqrt(2)*F_y*t_p/F_E 'igual pero sin factor direccional (carga a lo largo, θ = 0) [mm]
v_fil = w_eq^2 'área de aporte de esos 2 filetes: 2·w²/2 [mm²]
v_cjp = t_p^2/4 'área de aporte del bisel en V doble a 45°: 2·(t/2)²/2 [mm²]
#: **Resultado:** con el mismo largo de 75.5 mm, los dos filetes de 6.4 mm dan **222.3 kN** y la CJP **508.8 kN**: la CJP resiste **2.29 veces** más. Para igualarla harían falta filetes de **14.6 mm** de pierna (22.0 mm si la carga fuera a lo largo del cordón), con **2.4 veces** más metal de aporte (214 mm² contra 91 mm² por mm de cordón). La CJP gasta menos aporte, pero cuesta biselar y hay que inspeccionarla con ultrasonido.

## 4 · Gráficas: primero la 3D, después el corte 2D

### 4a · Superficie 3D: resistencia de los filetes y de la CJP
#: x = pierna del filete w (mm), y = espesor de la platina t (mm), z = φRn (kN) con L = 75.5 mm. El plano de los **filetes** sube con w (no le importa t); el de la **CJP** sube con t (no le importa w). Donde se cortan está w = 0.9428·(F_y/F_EXX)·t: debajo de esa línea manda el filete, encima la CJP. Pasa el cursor:
#surf(filetes = 2*0.75*0.6*482*1.5*x/sqrt(2)*75.5/1000, CJP = 0.9*392*y*75.5/1000, [3 25], [6 30])

### 4b · Corte 2D en t = 19.1 mm: resistencia contra el tamaño del filete
#: Es el corte de la superficie de arriba en el espesor de la platina de C1-1. Las rectas son los dos filetes (θ = 90° y θ = 0) según su pierna w; la horizontal es la CJP (no depende de w). Donde se cruzan está el filete que la iguala:
#hide
M_c11 = [6.4, 0; 6.4, 222.3283]
M_ig = [14.6452, 0; 14.6452, 508.7553]
#show
#fplot(filetes_90 = 2*0.75*0.6*482*1.5*x/sqrt(2)*75.5/1000, filetes_0 = 2*0.75*0.6*482*x/sqrt(2)*75.5/1000, CJP = 508.7553 + 0*x, filete_C1_1 = M_c11, iguala_CJP = M_ig, [3 24])
#: **Lo que se lee:** el filete de C1-1 (6.4 mm) está muy por debajo de la CJP. La recta de θ = 90° la alcanza en w = 14.6 mm; la de θ = 0, recién en 22 mm (más grueso que la propia platina de 19.1 mm). Con filetes, para dar la resistencia completa de la platina hay que poner cordones enormes.

## 5 · Lo que muestra el modelo de elementos finitos (Hekatan CAE, lineal)
#: **El modelo.** La misma platina y placa en una rebanada de 1 mm (deformación plana), sólidos C3D8R elásticos (E = 200 000 MPa, ν = 0.3), P = 1000 N por mm de cordón. (a) Dos filetes de 6.4 mm con la base de la platina **sin fundir** (nudos duplicados); (b) CJP con el bisel en V doble **fundido** (nudos compartidos en toda la sección). Hekatan CAE: `src/soldadura_cjp.py`.
#dibujo("El camino de la fuerza: en el filete dobla y se amontona en la raíz; en la CJP sigue derecho", ud = mm, cotas = mm, escala = 1:0.6, alto = 60)
#  achurado(-75, -12, 60, 12, "acero")
#  achurado(-51, 0, 12, 28, "acero")
#  poligono(-39, 0, -35, 0, -39, 4, "naranja denso")
#  poligono(-51, 0, -55, 0, -51, 4, "naranja denso")
#  linea(-51, 0, -39, 0, "muygruesa rojo")
#  flecha(-45, 26, -45, 8, "azul")
#  flecha(-45, 8, -38, 2, "azul")
#  flecha(-45, 8, -52, 2, "azul")
#  texto(-45, 34, "(a) filete", 2.4, "c")
#  achurado(15, -12, 60, 12, "acero")
#  achurado(39, 0, 12, 28, "acero")
#  poligono(45, 0, 51, 0, 51, 6, "naranja denso")
#  poligono(45, 0, 39, 0, 39, 6, "naranja denso")
#  linea(39, 0, 51, 0, "muygruesa verde")
#  flecha(42, 26, 42, -8, "azul")
#  flecha(48, 26, 48, -8, "azul")
#  texto(45, 34, "(b) CJP", 2.4, "c")
#  hover([-38], [1], "filete: la fuerza da la vuelta por la garganta y se amontona en la raíz · (x = {#1:1} mm, y = {#2:1} mm)", [-38], [1])
#  hover([45], [0], "CJP: la fuerza cruza derecho todo el espesor t · (x = {#1:1} mm, y = {#2:1} mm)", [45], [0])
#fin
#: **Verificación** (oráculos: P/A analítico y equilibrio):
#tabla("control:0","(a) filete:4","(b) CJP:4","oráculo:4")({1, 2, 3, 4}; {52.3560, 1000.0000, 111.4256, 5.3787}; {52.3560, 1000.0000, 0, 52.2891}; {52.3560, 1000.0000, 110.4854, 52.3560})
#: Filas: **1** σ_yy media de la platina lejos del cordón (y = 45.7 mm) = P/(t·1 mm) = 1000/19.1 = **52.3560 MPa** a 4 decimales en las dos (error 1e-14); **2** reacción en el tope y en el fondo = 1000 N (ΣF = 1e-11 N); **3** tensión media en la garganta del filete: 111.43 MPa contra **P/(2·a·1 mm) = 110.49** de AISC (0.9 % de diferencia); **4** σ_yy media justo encima de la base de la platina: en la CJP 52.29 ≈ P/A (pasa todo el ancho), en el filete **5.38** (casi nada: la base no está fundida).
#: **Tensión a lo largo de la garganta del filete** (de la raíz s = 0 a la cara s = a = 4.53 mm). AISC supone la tensión **uniforme** (la recta); el modelo muestra que en la raíz es casi **3 veces** la media y en la cara la quinta parte:
#hide
G_fem = [0.004, 296.0; 0.373, 296.0; 0.750, 153.7; 1.128, 118.8; 1.505, 104.3; 1.882, 104.3; 2.259, 88.5; 2.636, 82.7; 3.013, 77.6; 3.390, 67.1; 3.767, 55.2; 4.145, 40.6; 4.522, 21.6]
#show
#fplot(FEM = G_fem, AISC_uniforme = 110.4854 + 0*x, [0 4.6])
#: **Tensión en la base de la platina de la CJP** (de −t/2 a t/2). Casi **uniforme** e igual a P/A en el centro; solo sube en las dos esquinas (donde AWS pide el filete de refuerzo):
#hide
B_cjp = [-9.53, 105.6; -9.29, 105.6; -9.05, 62.9; -8.57, 62.0; -7.62, 54.2; -5.71, 48.5; -3.80, 47.8; -1.89, 47.5; 0.02, 47.5; 1.93, 47.5; 3.84, 47.8; 5.75, 48.5; 7.66, 54.2; 8.62, 62.0; 9.34, 105.6; 9.53, 105.6]
#show
#fplot(CJP = B_cjp, P_sobre_A = 52.356 + 0*x, [-9.55 9.55])
#: **Lo que se lee:** las **medias** coinciden con AISC (garganta) y con P/A (CJP). Los **picos** no: al afinar la malla el de la raíz del filete sube de 191 a 362 MPa (la raíz sin fundir es una **grieta**) y el de la esquina de la CJP de 80 a 120 MPa (esquina de 90°, más suave). Por eso se diseña con la media (AISC) y no con el pico elástico; y por eso la raíz del filete es donde empieza la rotura en el ensayo (el caso con daño de Hekatan CAE).

#: **Fuentes:** AISC 360-16 *Specification for Structural Steel Buildings*, J2.4 (ec. J2-4, J2-5), Tabla J2.5, J4.1 (**PDF no disponible en esta PC: verificar**). Probeta C1-1: Ng, Driver y Grondin (2002), Universidad de Alberta (SER 245). Modelo: Hekatan CAE, `hekatan-cae/src/soldadura_cjp.py`.
