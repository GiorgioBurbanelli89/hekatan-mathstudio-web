# Soldaduras - filete, ranura (penetración completa y parcial), tapón y ranura alargada: garganta, resistencia AISC J2 con dibujo 3D, gráficas con hover y la soldadura por elementos finitos
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Dos placas de acero se unen fundiendo un metal de aporte (el electrodo) entre ellas. La fuerza pasa de una placa a la otra **a través del metal de aporte**, y ese metal tiene su propia resistencia: E70 = F_EXX = 70 ksi = 482.6 MPa.
#: **¿Qué quiero?** Saber qué tipos de soldadura hay, por dónde se rompe cada una y cuánto resiste, con AISC 360-22 sección J2 (y AWS D1.1 para la ejecución).
#: **¿Qué exijo?** Que cada fórmula salga de algo que se ve en el dibujo: el área que trabaja es **(espesor que resiste) × (largo)**, y el esfuerzo que aguanta el metal de aporte en corte es 0.60·F_EXX.
#: **¿Qué sale?** φRn = φ·F_nw·A_we. Lo único que cambia de un tipo a otro es **qué espesor cuenta** (la garganta efectiva) y qué metal manda (el de aporte o el de la placa).
#: **Nota de fuentes:** todo lo que dice «verificar en la norma» es un valor de tabla que hay que confirmar en AISC 360-22 / AWS D1.1 antes de usarlo en un proyecto.

## 1 · Los tipos de soldadura (primero el dibujo)

### 1a · Filete: el cordón triangular
#: Es la más usada (≈ 80 % de las soldaduras de obra). Se pone en la **esquina** entre dos placas, sin preparar los bordes: barata y rápida. Pasa el cursor por la raíz, la garganta y las piernas:
#dibujo("Filete en una unión en T: pierna w, garganta t_e (de la raíz a la cara) y raíz", ud = mm, cotas = mm, escala = 1:0.6, alto = 70)
#  achurado(-40, -12, 80, 12, "acero")
#  achurado(-6, 0, 12, 40, "acero")
#  poligono(6, 0, 16, 0, 6, 10, "rojo relleno")
#  poligono(-6, 0, -16, 0, -6, 10, "rojo relleno")
#  linea(6, 0, 11, 5, "gruesa azul")
#  circulo(6, 0, 0.8, "azul relleno")
#  texto(26, 6, "garganta t_e", 2.4, "c")
#  texto(6, -5, "raíz", 2.4, "c")
#  cota(6, 14, 16, 14, 0, "w")
#  cota(-20, 0, -20, 10, 0, "w")
#  texto(0, 44, "alma (placa 2)", 2.4, "c")
#  texto(-30, 4, "ala (placa 1)", 2.4, "c")
#  hover([6], [0], "raíz: donde se juntan las dos placas; de aquí sale la garganta · (x = {#1:1} mm, y = {#2:1} mm)", [6], [0])
#  hover([11], [5], "garganta t_e = 0.707·w: la distancia más corta de la raíz a la cara; por aquí se rompe · (x = {#1:1} mm, y = {#2:1} mm)", [11], [5])
#  hover([16], [0], "pie de la pierna horizontal (w) · (x = {#1:1} mm, y = {#2:1} mm)", [16], [0])
#  hover([6], [10], "pie de la pierna vertical (w) · (x = {#1:1} mm, y = {#2:1} mm)", [6], [10])
#fin
#: **Cuándo:** uniones en T, traslapes, ángulos a placas, rigidizadores. **Cómo falla:** por **corte en la garganta** (el plano más chico del triángulo), a 45° si las piernas son iguales. Si la carga es transversal al cordón, la rotura es más resistente pero menos dúctil (sección 4).

### 1b · Ranura de penetración completa (CJP)
#: Se biselan los bordes y el metal de aporte **llena todo el espesor**. Bien hecha (con respaldo o resanando la raíz), la unión es tan fuerte como la placa:
#dibujo("CJP: bisel en V, el aporte llena todo el espesor t", ud = mm, cotas = mm, escala = 1:0.8, alto = 55)
#  achurado(-50, 0, 47, 12, "acero")
#  achurado(3, 0, 47, 12, "acero")
#  poligono(-3, 0, 3, 0, 9, 12, -9, 12, "rojo relleno")
#  rect(-8, -3, 16, 3, "fina")
#  texto(0, -6, "respaldo", 2.4, "c")
#  cota(30, 0, 30, 12, 0, "t = garganta")
#  flecha(-70, 6, -52, 6, "rojo")
#  flecha(70, 6, 52, 6, "rojo")
#  hover([0], [6], "metal de aporte: llena los 12 mm del espesor · (x = {#1:1} mm, y = {#2:1} mm)", [0], [6])
#  hover([0], [-1.5], "respaldo: permite fundir bien la raíz · (x = {#1:1} mm, y = {#2:1} mm)", [0], [-1.5])
#  hover([-30], [6], "placa: si el aporte es compatible, manda la placa (φ·Fy·A) · (x = {#1:1} mm, y = {#2:1} mm)", [-30], [6])
#fin
#: **Cuándo:** empalmes de alas a tracción, uniones resistentes a momento, todo lo que deba transmitir la **resistencia completa** de la placa. **Cómo falla:** si el electrodo es compatible («matching», AWS D1.1), falla la **placa**, no la soldadura. Los defectos (falta de fusión, poros) se controlan con ensayo no destructivo (ultrasonido), no con el cálculo.

### 1c · Ranura de penetración parcial (PJP)
#: Igual que la CJP, pero el bisel **no llega** al fondo: queda una parte de la placa sin unir. Solo cuenta la profundidad soldada:
#dibujo("PJP: bisel de profundidad S, garganta efectiva E (menor que t)", ud = mm, cotas = mm, escala = 1:0.8, alto = 55)
#  achurado(-50, 0, 50, 12, "acero")
#  achurado(0, 0, 50, 12, "acero")
#  poligono(0, 4, 0, 12, 8, 12, "rojo relleno")
#  linea(0, 0, 0, 4, "trazos")
#  cota(-15, 4, -15, 12, 0, "S")
#  cota(15, 0, 15, 4, 0, "sin unir")
#  flecha(-70, 8, -52, 8, "rojo")
#  flecha(70, 8, 52, 8, "rojo")
#  hover([3], [10], "aporte de profundidad S; garganta efectiva E según la tabla J2.1 · (x = {#1:1} mm, y = {#2:1} mm)", [3], [10])
#  hover([0], [2], "la raíz sin unir: aquí NO pasa fuerza · (x = {#1:1} mm, y = {#2:1} mm)", [0], [2])
#  hover([0], [8], "interfaz placa-aporte · (x = {#1:1} mm, y = {#2:1} mm)", [0], [8])
#fin
#: **Cuándo:** placas gruesas donde no hace falta toda la resistencia (empalmes de columnas a compresión, cajones). **Cómo falla:** corte o tracción en la garganta E; la raíz sin unir es una **grieta de partida**, por eso AISC no la acepta para tracción con fatiga.

### 1d · Tapón (plug) y ranura alargada (slot)
#: Un agujero redondo (tapón) o alargado (ranura) en la placa de arriba, lleno de aporte, une las dos placas **en su cara**, no en el borde:
#dibujo("Tapón y ranura alargada: planta y corte", ud = mm, cotas = mm, ancho = 150, alto = 60)
#  achurado(-60, 20, 120, 12, "acero")
#  achurado(-60, 8, 120, 12, "acero")
#  rect(-40, 20, 20, 12, "gruesa")
#  poligono(-40, 20, -20, 20, -20, 32, -40, 32, "rojo relleno")
#  rect(15, 20, 40, 12, "gruesa")
#  poligono(15, 20, 55, 20, 55, 32, 15, 32, "rojo relleno")
#  rect(-60, -40, 120, 36, "fina")
#  circulo(-30, -22, 10, "rojo")
#  rect(15, -30, 40, 16, "rojo")
#  cota(-40, -44, -20, -44, 0, "d")
#  cota(15, -44, 55, -44, 0, "largo ≤ 10t")
#  texto(0, 40, "corte", 2.4, "c")
#  texto(0, -50, "planta", 2.4, "c")
#  hover([-30], [-22], "tapón: área efectiva = π d²/4 (el agujero en el plano de contacto) · (x = {#1:1} mm, y = {#2:1} mm)", [-30], [-22])
#  hover([35], [-22], "ranura: área = (largo × ancho) del agujero · (x = {#1:1} mm, y = {#2:1} mm)", [35], [-22])
#  hover([-30], [26], "el aporte trabaja a corte en el plano entre las dos placas · (x = {#1:1} mm, y = {#2:1} mm)", [-30], [26])
#fin
#: **Cuándo:** para coser placas grandes que se pandean (cubreplacas), o cuando no hay borde libre. **Cómo falla:** corte en el plano de contacto, sobre el área del agujero. No se usan para tracción perpendicular a las placas.

## 2 · El filete paso a paso (simbólico)
#: **Garganta.** El cordón es un triángulo rectángulo de catetos w y w. La garganta es la **altura sobre la hipotenusa**: área = (cateto·cateto)/2 = (hipotenusa·altura)/2, y la hipotenusa mide √(w² + w²) = w√2:
t_g = Simplify{w*w/(w*sqrt(2))} 'garganta efectiva de un filete de piernas iguales [mm]
#: Es w/√2 = **0.707·w**. Por eso un filete de 6 mm resiste como una tira de 4.24 mm.
#: **Resistencia (AISC 360-22, J2.4, ec. J2-3 y J2-4).** El esfuerzo nominal del aporte en corte es F_nw = 0.60·F_EXX y el área es A_we = t_e·L. Con φ = 0.75 (LRFD):
R_s = Simplify{0.75*0.60*F*w/sqrt(2)*L} 'resistencia de diseño del filete con carga longitudinal (θ = 0) [N si F en MPa y w, L en mm]
#: **Factor direccional (ec. J2-5).** Si la carga forma un ángulo θ con el eje del cordón, F_nw = 0.60·F_EXX·(1 + 0.50·sin^1.5 θ). Su derivada es siempre ≥ 0 entre 0 y 90°: el filete **gana resistencia** al girar la carga hacia el través:
k_d = Simplify{Diff{1 + sin(t)^(3/2)/2 @ t}} 'derivada del factor direccional respecto de θ
#: En θ = 90° (carga transversal) el factor vale 1.5: **50 % más** resistente que el longitudinal. Pero se deforma mucho menos antes de romper (sección 4c).
#: **Límites del tamaño (Tabla J2.4 y J2.2b).** Mínimo según la placa más delgada: t ≤ 6 mm → 3 mm; 6 < t ≤ 13 mm → 5 mm; 13 < t ≤ 19 mm → 6 mm; t > 19 mm → 8 mm (**verificar en la norma** los valores en mm). Máximo en el borde de una placa: t si t < 6 mm, y **t − 1/16″ (t − 1.6 mm)** si t ≥ 6 mm. Largo mínimo: **4w** (si no, el tamaño efectivo es L/4).
#: **Cordones largos (J2.2b).** Si L > 100w y el cordón está cargado por el extremo, se multiplica por β = 1.2 − 0.002·(L/w) ≤ 1.0; si L > 300w se toma L = 180w. La razón la da el modelo de elementos finitos de la sección 9.

## 3 · Ejemplo numérico: placa de 12 mm, filete de 6 mm, E70, L = 150 mm
t_p = 12 'espesor de la placa más delgada [mm]
w_6 = 6 'pierna del filete [mm]
F_E = 482.6 'resistencia del electrodo E70: 70 ksi [MPa]
L_c = 150 'largo del cordón [mm]
e_t = w_6/sqrt(2) 'garganta efectiva t_e = 0.707·w [mm]
w_min = 5 'tamaño mínimo para 6 < t ≤ 13 mm (Tabla J2.4, verificar en la norma) [mm]
w_max = t_p - 1.6 'tamaño máximo en el borde: t − 1/16″ [mm]
L_min = 4*w_6 'largo mínimo 4w [mm]
#: 5 ≤ 6 ≤ 10.4 mm y 150 ≥ 24 mm: el filete cumple. Además L/w = 25 < 100: β = 1.
r_0 = 0.75*0.60*F_E*e_t*L_c/1000 'φRn con la carga paralela al cordón (θ = 0°) [kN]
r_90 = r_0*(1 + 0.5*sin(pi/2)^1.5) 'φRn con la carga perpendicular al cordón (θ = 90°) [kN]
q_l = 0.75*0.60*F_E*e_t 'resistencia de diseño por milímetro de cordón (θ = 0°) [N/mm]
#: **Resultado:** el mismo cordón resiste **138.2 kN** si la carga va a lo largo y **207.3 kN** si va de través. Ojo: si el filete trabaja con otros cordones de distinta orientación, J2.4(c) no deja sumar las dos resistencias completas (**verificar en la norma** la regla de combinación 0.85/1.5).

## 4 · Gráficas: primero la 3D, después sus cortes 2D

### 4a · El cordón en 3D sobre la platina (unión en T)
#: El objeto es la unión en T del dibujo 1a, ahora en 3D: x = a lo largo del cordón, y = ancho, z = altura (mm). El plano z = 0 es el **ala**; la meseta central de 12 mm es el **alma** (cortada a 8 mm de alto); las dos rampas de 6 mm a cada lado son los **dos cordones de filete**. Con el cursor en y = 9 se lee z = 3: ahí la **garganta** toca la cara del cordón; de la raíz (y = 6, z = 0) a ese punto hay √(3² + 3²) = 0.707·6 = 4.24 mm. Gira con el ratón y pasa el cursor para leer la altura:
#surf(min(8, max(max(0, 12 - abs(y)), 40*(6 - abs(y)))), [0 40], [-20 20])

### 4b · Superficie φRn(w, θ)
#: Primero el objeto: un traslape con la carga P girada θ respecto del cordón (θ = 0: a lo largo; θ = 90°: de través):
#dibujo("Traslape: la carga P forma un ángulo θ con el eje del cordón", ud = mm, cotas = mm, ancho = 150, alto = 55)
#  achurado(-20, -40, 120, 80, "acero")
#  achurado(-80, -30, 80, 60, "acero denso")
#  linea(0, -30, 0, 30, "gruesa rojo")
#  flecha(40, 0, 90, 30, "rojo")
#  texto(95, 36, "P", 2.6, "c")
#  linea(40, 0, 95, 0, "trazos")
#  texto(80, 8, "θ", 2.6, "c")
#  cota(-6, -30, -6, 30, 0, "L")
#  hover([0], [0], "cordón de filete (rojo) de largo L · (x = {#1:1} mm, y = {#2:1} mm)", [0], [0])
#  hover([0], [30], "extremo del cordón · (x = {#1:1} mm, y = {#2:1} mm)", [0], [30])
#  hover([90], [30], "P a θ del eje: φRn = 0.75·0.60·F_EXX·t_e·L·(1 + 0.5 sin^1.5 θ) · (x = {#1:1} mm, y = {#2:1} mm)", [90], [30])
#fin
#: **3D:** φRn [kN] del cordón de L = 150 mm según la pierna w (x, de 3 a 16 mm) y el ángulo θ (y, de 0 a 90°). Pasa el cursor:
#surf(0.75*0.6*482.6*x/sqrt(2)*150/1000*(1 + 0.5*sin(y*pi/180)^1.5), [3 16], [0 90])
#: **Corte en w = 6 mm** (2D): resistencia contra θ. Crece rápido al principio y se aplana cerca de 90°:
#fplot(phi_Rn = 138.2061*(1 + 0.5*sin(x*pi/180)^1.5), [0 90])
#: **Corte en θ = 0** (2D): resistencia contra w para varios largos. Es lineal en w (la garganta es proporcional a w) y en L. Las rectas valen entre w = 5 mm (mínimo) y 10.4 mm (máximo) para la placa de 12 mm:
#fplot(L_100 = 0.75*0.6*482.6*x/sqrt(2)*100/1000, L_150 = 0.75*0.6*482.6*x/sqrt(2)*150/1000, L_200 = 0.75*0.6*482.6*x/sqrt(2)*200/1000, L_300 = 0.75*0.6*482.6*x/sqrt(2)*300/1000, [3 16])

### 4c · Carga contra deformación: el transversal resiste más pero es menos dúctil
#: Primero el objeto: el cordón se deforma Δ en la dirección de la carga antes de romper; Δ_m es la deformación con la carga máxima y Δ_u la de rotura:
#dibujo("El filete se deforma Δ en la dirección de la carga", ud = mm, cotas = mm, escala = 1:0.4, alto = 50)
#  achurado(-30, -12, 60, 12, "acero")
#  achurado(-6, 0, 12, 30, "acero")
#  poligono(6, 0, 16, 0, 6, 10, "rojo relleno")
#  poligono(6, 0, 16, 0, 9, 10, "trazos")
#  flecha(-6, 24, 4, 24, "rojo")
#  texto(-2, 28, "Δ", 2.6, "c")
#  hover([9], [10], "posición deformada del pie del cordón (Δ exagerada) · (x = {#1:1} mm, y = {#2:1} mm)", [9], [10])
#  hover([6], [10], "posición original · (x = {#1:1} mm, y = {#2:1} mm)", [6], [10])
#fin
#: **AISC 360-22, J2.4(b), método del centro instantáneo** (en el pedido «J2.5»; **verificar en la norma** la numeración). Con p = Δ/Δ_m:
#: F_nw(Δ) = 0.60·F_EXX·(1 + 0.50·sin^1.5 θ)·[p·(1.9 − 0.9·p)]^0.3   ·   Δ_m = 0.209·(θ + 2)^−0.32·w   ·   Δ_u = 1.087·(θ + 6)^−0.65·w ≤ 0.17·w   (θ en grados)
d_m0 = 0.209*(0 + 2)^(-0.32) 'Δ_m/w con θ = 0°
d_u0 = min(1.087*(0 + 6)^(-0.65), 0.17) 'Δ_u/w con θ = 0° (manda el tope 0.17)
d_m90 = 0.209*(90 + 2)^(-0.32) 'Δ_m/w con θ = 90°
d_u90 = min(1.087*(90 + 6)^(-0.65), 0.17) 'Δ_u/w con θ = 90°
r_du = d_u0/d_u90 'cuántas veces más se deforma el longitudinal antes de romper
#: Los puntos de cada curva (Δ/w de 0 a Δ_u/w en 10 pasos, F/(0.60·F_EXX·A_we)), calculados con las fórmulas de arriba:
#hide
C_0 = [0, 0; 0.017, 0.6014; 0.034, 0.729; 0.051, 0.8099; 0.068, 0.8677; 0.085, 0.9109; 0.102, 0.9434; 0.119, 0.9675; 0.136, 0.9846; 0.153, 0.9954; 0.17, 1.0004] 'θ = 0°: Δ/w, F relativa
C_45 = [0, 0; 0.0084, 0.8515; 0.0169, 1.0257; 0.0253, 1.1314; 0.0338, 1.2023; 0.0422, 1.2502; 0.0506, 1.2804; 0.0591, 1.2958; 0.0675, 1.2974; 0.076, 1.2856; 0.0844, 1.2592] 'θ = 45°: Δ/w, F relativa
C_90 = [0, 0; 0.0056, 0.9318; 0.0112, 1.1271; 0.0168, 1.2493; 0.0224, 1.3351; 0.028, 1.3974; 0.0336, 1.4424; 0.0392, 1.4735; 0.0448, 1.4926; 0.0503, 1.5008; 0.0559, 1.4985] 'θ = 90°: Δ/w, F relativa
#show
#fplot(theta_0 = C_0, theta_45 = C_45, theta_90 = C_90, [0 0.18])
#: **Lo que se lee:** a 90° la curva sube hasta **1.5** pero se corta en Δ = 0.056·w (0.34 mm para w = 6); a 0° llega solo a **1.0** pero aguanta hasta 0.17·w (1.02 mm), **3 veces** más. En un grupo de cordones mixtos el transversal rompe primero, antes de que el longitudinal dé todo: por eso no se suman las dos resistencias completas.

## 5 · Ejemplo CJP: empalme a tracción de una platina 150 × 12 mm
#: Con aporte compatible (E70 con acero A36), AISC Tabla J2.5 dice que la tracción normal al eje la gobierna el **metal base**: la soldadura no se calcula, se calcula la placa.
F_y = 250 'fluencia del acero A36 [MPa]
b_p = 150 'ancho de la platina [mm]
A_g = b_p*t_p 'área bruta de la platina [mm²]
R_cjp = 0.90*F_y*A_g/1000 'φ·Fy·A: resistencia de diseño del empalme CJP a tracción [kN]
#: **405 kN**, la misma que la platina sin empalme. Si el aporte fuera más débil que la placa («undermatching») ya no vale: **verificar en la norma** (Tabla J2.5 y AWS D1.1, Tabla de metales compatibles).

## 6 · Ejemplo PJP: la misma platina con bisel de 45° de un solo lado, S = 8 mm
#: La garganta efectiva depende del proceso, la posición y el ángulo del bisel (AISC Tabla J2.1). Para bisel de 45° con SMAW se toma E = S − 1/8″ (S − 3 mm); con 60° o más, E = S (**verificar en la norma**):
S_b = 8 'profundidad del bisel [mm]
E_g = S_b - 3 'garganta efectiva E = S − 3 mm (bisel 45°, SMAW; verificar Tabla J2.1)
E_min = 5 'garganta mínima para 6 < t ≤ 13 mm (Tabla J2.3, verificar en la norma) [mm]
R_pjp = 0.80*0.60*F_E*E_g*b_p/1000 'tracción normal al eje en el aporte: φ = 0.80, F_nw = 0.60·F_EXX (Tabla J2.5, verificar) [kN]
r_pc = R_pjp/R_cjp 'fracción de la resistencia del empalme CJP
#: Con 5 mm de garganta sobre 12 mm de placa la PJP da **174 kN**, el 43 % de la CJP. Además hay que revisar el metal base en la interfaz (Tabla J2.5) y la excentricidad de un bisel de un solo lado.

## 7 · Ejemplo tapón: placa de 12 mm
d_t = t_p + 8 'diámetro mínimo del agujero: t + 5/16″ ≈ t + 8 mm (J2.3b, verificar en la norma) [mm]
A_t = pi*d_t^2/4 'área efectiva del tapón: el círculo en el plano de contacto [mm²]
R_t = 0.75*0.60*F_E*A_t/1000 'φRn de un tapón a corte [kN]
#: Un tapón de 20 mm resiste **68 kN**: la mitad de 150 mm de filete de 6 mm. Por eso se usan para coser, no para la fuerza principal.

## 8 · Soldadura por elementos finitos: cinco niveles de modelo
#: **¿Qué sé?** AISC da la resistencia de un cordón **entero**. **¿Qué quiero?** Saber cómo se reparte la fuerza en una conexión real, donde las placas se deforman. **¿Qué exijo?** Que el modelo no invente resistencia: cada nivel agrega algo que el anterior no ve. **¿Qué sale?** De lo más simple (unión rígida) a lo más fino (sólidos con daño).

### 8a · Unión rígida (tie, nudos compartidos)
#dibujo("(a) Las dos placas comparten los nudos del cordón: unión perfecta", ud = mm, escala = 1:0.7, alto = 45)
#  linea(-40, 0, 40, 0, "gruesa")
#  linea(0, 0, 0, 40, "gruesa")
#  circulo(-20, 0, 1.5, "azul relleno")
#  circulo(0, 0, 2.5, "rojo relleno")
#  circulo(20, 0, 1.5, "azul relleno")
#  circulo(0, 20, 1.5, "azul relleno")
#  hover([0], [0], "nudo compartido: el alma y el ala se mueven juntas, la soldadura no existe como elemento · (x = {#1:1} mm, y = {#2:1} mm)", [0], [0])
#fin
#: **Cuándo:** análisis global de la estructura, rigidez de la conexión. **No captura:** la fuerza en el cordón (solo se lee como reacción), su flexibilidad ni su rotura.

### 8b · Resortes o conectores (zeroLength) con ley elastoplástica
#dibujo("(b) Un resorte por tramo de cordón entre las dos placas", ud = mm, escala = 1:0.7, alto = 45)
#  linea(-40, 0, 40, 0, "gruesa")
#  linea(-40, 10, 40, 10, "gruesa")
#  polilinea([-30, -28, -32, -28, -32, -30], [0, 2, 4, 6, 8, 10], "rojo")
#  polilinea([0, 2, -2, 2, -2, 0], [0, 2, 4, 6, 8, 10], "rojo")
#  polilinea([30, 32, 28, 32, 28, 30], [0, 2, 4, 6, 8, 10], "rojo")
#  hover([-30, 0, 30], [5, 5, 5], "resorte {#1:0}: ley F(Δ) de AISC J2.4(b), hasta Δ_u", [1, 2, 3])
#fin
#: **Cuándo:** placas de shell unidas por conectores con la curva F(Δ) de la sección 4c, cortada en Δ_u. Es lo que hace hoy **Hekatan CAE** en la capa 2 de la placa base con post-anclajes. **No captura:** el estado de esfuerzos dentro del cordón ni la interacción con la placa en la raíz; la rotura es la de la ley, no la del material.

### 8c · Elementos de soldadura entre shells (tipo IDEA StatiCa)
#dibujo("(c) Shells unidos por un elemento de soldadura elastoplástico en el borde", ud = mm, escala = 1:0.7, alto = 45)
#  linea(-40, 0, 40, 0, "gruesa")
#  linea(0, 3, 0, 40, "gruesa")
#  rect(-3, 0, 6, 3, "rojo")
#  hover([0], [1.5], "elemento de soldadura: restricción elastoplástica entre el borde del alma y la cara del ala · (x = {#1:1} mm, y = {#2:1} mm)", [0], [1.5])
#fin
#: **Cuándo:** diseño de conexiones (método CBFEM). Según la documentación de IDEA StatiCa, la soldadura es una restricción **elastoplástica** entre el borde de una placa y la superficie de la otra, con redistribución plástica a lo largo del cordón, y se revisa con el esfuerzo en la garganta según la norma elegida. Los detalles del elemento (rigidez, límite de deformación) **verificar en su manual teórico**. **No captura:** la geometría real del cordón ni la rotura del material.

### 8d · Cordón en sólidos con su geometría triangular (unido por tie)
#dibujo("(d) El triángulo del cordón mallado con sólidos, pegado a las placas", ud = mm, escala = 1:0.6, alto = 45)
#  achurado(-30, -8, 60, 8, "acero")
#  achurado(-4, 0, 8, 30, "acero")
#  poligono(4, 0, 14, 0, 4, 10, "rojo relleno")
#  linea(4, 5, 9, 0, "fina")
#  linea(4, 0, 9, 5, "fina")
#  hover([7], [3], "sólidos del cordón: se ve la concentración en la raíz · (x = {#1:1} mm, y = {#2:1} mm)", [7], [3])
#  hover([4], [10], "tie: el cordón y la placa comparten el desplazamiento en la cara de fusión · (x = {#1:1} mm, y = {#2:1} mm)", [4], [10])
#fin
#: **Cuándo:** estudiar la distribución de esfuerzos en la garganta y la raíz (fatiga, concentración). Elástico o elastoplástico. **No captura:** la rotura ni la pérdida de rigidez después del máximo.

### 8e · Sólidos con daño dúctil y borrado de elementos (tipo Abaqus)
#dibujo("(e) Sólidos con daño: los elementos de la garganta se rompen y se borran", ud = mm, escala = 1:0.6, alto = 45)
#  achurado(-30, -8, 60, 8, "acero")
#  achurado(-4, 0, 8, 30, "acero")
#  poligono(4, 0, 14, 0, 4, 10, "rojo relleno")
#  linea(4, 0, 10, 6, "gruesa azul")
#  hover([7], [3], "camino de la grieta: elementos con daño D = 1 borrados (inicio por deformación plástica equivalente según la triaxialidad) · (x = {#1:1} mm, y = {#2:1} mm)", [7], [3])
#fin
#: **Cuándo:** reproducir un ensayo hasta la rotura (curva F-Δ completa). Necesita una ley de daño **calibrada** con ensayos y una malla fina en la garganta; el resultado depende del tamaño de malla. **No captura** por sí solo: tensiones residuales ni la zona afectada por el calor, salvo que se modelen.

## 9 · Mini ejemplo FEM: un cordón largo como cadena de resortes
#: **¿Qué sé?** Dos placas iguales en traslape, unidas por un cordón longitudinal. La placa 1 tira con P por la izquierda; la placa 2 está sujeta a la derecha. **¿Qué quiero?** Saber si cada tramo del cordón carga lo mismo. **¿Qué exijo?** Equilibrio en cada nudo: K·u = F. **¿Qué sale?** Que no: los **extremos** cargan más.
#dibujo("Traslape con 3 resortes: nudos 1-2-3 en la placa 1, 4-5-6 en la placa 2 (6 fijo)", ud = mm, ancho = 150, alto = 60)
#  linea(0, 80, 600, 80, "gruesa")
#  linea(0, 0, 600, 0, "gruesa")
#  polilinea([0, 16, -16, 16, -16, 16, 0], [0, 12, 24, 40, 56, 68, 80], "rojo")
#  polilinea([300, 316, 284, 316, 284, 316, 300], [0, 12, 24, 40, 56, 68, 80], "rojo")
#  polilinea([600, 616, 584, 616, 584, 616, 600], [0, 12, 24, 40, 56, 68, 80], "rojo")
#  flecha(0, 80, -100, 80, "rojo")
#  texto(-60, 100, "P", 2.6, "c")
#  empotramiento(600, -20, 600, 20, 1)
#  texto(150, 100, "placa 1", 2.4, "c")
#  texto(150, -20, "placa 2", 2.4, "c")
#  texto(0, 100, "1", 2.4, "c")
#  texto(300, 100, "2", 2.4, "c")
#  texto(600, 100, "3", 2.4, "c")
#  texto(30, -20, "4", 2.4, "c")
#  texto(300, -20, "5", 2.4, "c")
#  texto(570, -20, "6", 2.4, "c")
#  cota(0, 130, 300, 130, 0, "a = 300")
#  cota(300, 130, 600, 130, 0, "a = 300")
#  hover([0, 300, 600], [40, 40, 40], "resorte {#1:0} (k_w): f = {#2:4}·P (con k_p = 800 000, k_w = 489 000 N/mm)", [1, 2, 3], [0.3816, 0.2368, 0.3816])
#fin
#: Cada tramo de placa es una barra de rigidez k_p = EA/a; cada resorte de soldadura tiene rigidez k_w. Se arma la matriz de rigidez de los 5 nudos libres (u₁ … u₅; u₆ = 0), sumando cada barra y cada resorte en su sitio:
K_s = [k_p + k_w, -k_p, 0, -k_w, 0; -k_p, 2*k_p + k_w, -k_p, 0, -k_w; 0, -k_p, k_p + k_w, 0, 0; -k_w, 0, 0, k_p + k_w, -k_p; 0, -k_w, 0, -k_p, 2*k_p + k_w] 'matriz de rigidez simbólica: placas (k_p) y resortes de soldadura (k_w)
u_s = Simplify{inv(K_s)*[P; 0; 0; 0; 0]} 'desplazamientos de los 5 nudos con P en el nudo 1
f_s = Simplify{k_w*[1, 0, 0, -1, 0; 0, 1, 0, 0, -1; 0, 0, 1, 0, 0]*u_s} 'fuerza en los 3 resortes: f_i = k_w·(u placa 1 − u placa 2)
f_t = Simplify{[1, 1, 1]*f_s} 'suma de las 3 fuerzas: debe dar P (equilibrio)
#: **Lo que dice la fórmula:** f₁ = f₃ = P(k_p + k_w)/(3k_p + 2k_w) y f₂ = P·k_p/(3k_p + 2k_w). La razón extremo/centro es **1 + k_w/k_p**: si el cordón es muy flexible (k_w → 0) todos cargan P/3; si es rígido frente a la placa, los extremos se llevan casi todo. Con números (placa 100 × 12 mm, E = 200 GPa, a = 300 mm; k_w de la pendiente secante 0.60·F_EXX·t_e/Δ_m de dos cordones):
R_pl = 200000*100*12/300 'rigidez axial de un tramo de placa EA/a [N/mm]
R_wd = 489000 'rigidez de un resorte: 2446 N/mm por mm (los dos cordones: 2 × 0.60·F_EXX·t_e/Δ_m) × 200 mm de tributario [N/mm]
f_n = [(R_pl + R_wd)/(3*R_pl + 2*R_wd); R_pl/(3*R_pl + 2*R_wd); (R_pl + R_wd)/(3*R_pl + 2*R_wd)] 'fuerza en cada resorte como fracción de P
#: **Con muchos resortes (el límite continuo).** Sea s = u₁ − u₂ el deslizamiento y q = k·s la fuerza por mm de cordón. El equilibrio de un trozo dx de cada placa da s″ = λ²·s con λ² = 2k/(EA). La solución simétrica es q(x) = C·cosh(λ(x − L/2)); comprobamos que cumple la ecuación (debe dar 0):
s_c = Simplify{Diff{Diff{(exp(l*(x - L/2)) + exp(-l*(x - L/2)))/2 @ x} @ x} - l^2*(exp(l*(x - L/2)) + exp(-l*(x - L/2)))/2} 's″ − λ²s con s = cosh(λ(x − L/2)): cero, la ecuación se cumple
#: Imponiendo ∫q dx = P sale C = Pλ/(2·sinh(λL/2)), y la razón **extremo/promedio** es (λL/2)·coth(λL/2): crece con L.
l_w = sqrt(2*2446/(200000*100*12)) 'λ para la placa 100 × 12 y dos cordones de 6 mm [1/mm]
p_30 = l_w*30*6 'λL con L = 30w
p_100 = l_w*100*6 'λL con L = 100w
p_200 = l_w*200*6 'λL con L = 200w
p_300 = l_w*300*6 'λL con L = 300w
e_100 = (p_100/2)*(exp(p_100/2) + exp(-p_100/2))/(exp(p_100/2) - exp(-p_100/2)) 'razón extremo/promedio con L = 100w
#: **3D:** q/q_promedio a lo largo del cordón (x = x/L) para λL de 0.5 a 8 (y). Cuanto más largo, más se hunde el centro y más suben los extremos. Pasa el cursor:
#surf((y/2)*(exp(y*(x - 0.5)) + exp(-y*(x - 0.5)))/(exp(y/2) - exp(-y/2)), [0 1], [0.5 8])
#: **Cortes 2D** para L/w = 30, 100, 200 y 300 (λL = 0.81, 2.71, 5.42, 8.13):
#fplot(L_30w = (0.813/2)*(exp(0.813*(x - 0.5)) + exp(-0.813*(x - 0.5)))/(exp(0.813/2) - exp(-0.813/2)), L_100w = (2.709/2)*(exp(2.709*(x - 0.5)) + exp(-2.709*(x - 0.5)))/(exp(2.709/2) - exp(-2.709/2)), L_200w = (5.418/2)*(exp(5.418*(x - 0.5)) + exp(-5.418*(x - 0.5)))/(exp(5.418/2) - exp(-5.418/2)), L_300w = (8.126/2)*(exp(8.126*(x - 0.5)) + exp(-8.126*(x - 0.5)))/(exp(8.126/2) - exp(-8.126/2)), [0 1])
#: **Eficiencia elástica contra β de AISC.** Si el cordón fuera elástico hasta romper, rompería cuando el extremo llega a su límite: resistiría solo promedio/extremo = tanh(λL/2)/(λL/2). AISC (J2.2b) da β = 1 hasta 100w y luego 1.2 − 0.002·L/w. La distancia entre las dos curvas es la **ductilidad**: los extremos fluyen y pasan la carga al centro:
#fplot(elastico = ((exp(0.02709*x) - 1)/(exp(0.02709*x) + 1))/(0.013545*x), beta_AISC = min(1, 1.2 - 0.002*x), [5 300])
#: **Lo que se lee:** el modelo elástico castiga el cordón largo mucho antes y mucho más que AISC (a 100w ya solo da 0.65). AISC recién reduce desde 100w porque los ensayos muestran redistribución plástica. Un modelo de resortes **elastoplásticos** (nivel b, con la ley de la sección 4c) recupera esa redistribución; el elástico no.

## 10 · Hekatan CAE y cierre
#: **En curso en Hekatan CAE:** el cordón de filete modelado en **sólidos con daño dúctil** (nivel e, como Abaqus), para calibrar la ley de daño contra los ensayos de filetes de **Ng, Driver y Grondin** (Universidad de Alberta) a varios ángulos θ. Cuando esté calibrado, la curva F-Δ del sólido se compara con la de AISC J2.4(b) de la sección 4c. Aún no hay resultados publicados en esta hoja.
#: **Resumen:** la resistencia de cualquier soldadura es φ·F_nw·(garganta × largo). El filete trabaja con 0.707·w y gana hasta 50 % de través, a cambio de ductilidad; la CJP iguala a la placa; la PJP solo cuenta su garganta E; el tapón, el área del agujero. En un cordón largo la fuerza no es uniforme: el elástico lo exagera y la ductilidad lo corrige.
#: **Fuentes:** AISC 360-22 *Specification for Structural Steel Buildings*, capítulo J, sección J2 (J2.1 ranuras, J2.2 filetes, J2.3 tapón y ranura, J2.4 resistencia, Tablas J2.1, J2.3, J2.4 y J2.5). AWS D1.1/D1.1M *Structural Welding Code - Steel* (precalificación, metales de aporte compatibles, inspección). Ng, Driver y Grondin, ensayos de filetes de la Universidad de Alberta (base de la ec. J2-5).
