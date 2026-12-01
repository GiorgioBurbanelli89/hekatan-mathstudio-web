# Secuencia constructiva: por qué la viga de arriba «cambia de signo» - acortamiento de columnas por etapas, 6EIδ/L² y Struct contra ETABS
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Un edificio se calcula con **K·u = F**. Si la carga muerta se pone «de una vez» sobre el edificio completo, las columnas se acortan N·h/(EA) y la de menor EA (o mayor carga) se acorta más: los apoyos de las vigas **bajan distinto**.
#: **¿Qué quiero?** Explicar por qué en los pisos altos el momento de apoyo de la viga sale **positivo** (invertido) y calcular el caso real, donde el edificio se construye **piso a piso**.
#: **¿Qué exijo?** Que la viga del piso k nazca **sin esfuerzo**: se cuela nivelada sobre columnas que ya se acortaron. Y que cada número coincida con otro programa (ETABS «Auto Construction Sequence» y una rigidez directa por etapas escrita aparte).
#: **¿Qué sale?** Etapa k = pisos 1..k cargados SOLO con el piso k; el resultado es la **suma** de las etapas. La diferencia con «de una vez» es un **asiento diferencial** δ que la viga nunca vio, y un asiento tuerce la viga con **6EIδ/L²**.

## 1 · El objeto
#: Pórtico de 2 vanos de 6 m: eje A = muro (EA muy grande), eje B = columna chica con el **doble** de área tributaria, eje C = columna. Carga muerta w en todas las vigas (pasa el cursor por los nudos del eje B):
h_z = [3; 6; 9] 'cota de cada piso [m]
h_d = [0.54; 0.90; 1.08] 'acortamiento acumulado del eje B «de una vez» [mm] (sección 3)
h_s = [0.54; 0.72; 0.54] 'el mismo, construyendo piso a piso [mm]
#dibujo("El objeto: 3 pisos, muro A, columna chica B (doble tributario), columna C, carga w en cada viga", ud = m, escala = auto, cotas = m, alto = 85)
#  achurado([-2, 14, 14, -2], [-0.8, -0.8, 0, 0], "terreno")
#  rect(-0.3, 0, 0.6, 9, "gruesa")
#  achurado(-0.3, 0, 0.6, 9, "concreto")
#  linea(6, 0, 6, 9, "fina")
#  linea(12, 0, 12, 9, "gruesa")
#  linea(0.3, 3, 12, 3, "gruesa")
#  linea(0.3, 6, 12, 6, "gruesa")
#  linea(0.3, 9, 12, 9, "gruesa")
#  carga(0.3, 3.15, 12, 3.15, 0.6, 0.6, "w", "rojo", n = 12)
#  carga(0.3, 6.15, 12, 6.15, 0.6, 0.6, "w", "rojo", n = 12)
#  carga(0.3, 9.15, 12, 9.15, 0.6, 0.6, "w", "rojo", n = 12)
#  texto(0, -1.4, "A: muro (EA grande)", 2.4, "c")
#  texto(6, -1.4, "B: columna chica", 2.4, "c")
#  texto(12, -1.4, "C: columna", 2.4, "c")
#  cota(0, 10.6, 6, 10.6, 0, "L = 6 m")
#  cota(6, 10.6, 12, 10.6, 0, "L = 6 m")
#  cota(13.2, 0, 13.2, 3, 0, "h = 3 m")
#  hover([6, 6, 6], h_z, "piso z = {#1:0} m: δ_B de una vez = {#2:2} mm · por etapas = {#3:2} mm", h_z, h_d, h_s)
#fin

## 2 · Un asiento tuerce la viga: 6EIδ/L² y 3EIδ/L²
#: Viga de luz L empotrada en los dos extremos; el extremo j **baja δ sin girar**. La elástica es la función de forma de Hermite N₃ multiplicada por δ: v(x) = δ·(3x²/L² − 2x³/L³). El momento es EI·v″:
v_2 = Simplify{Diff{Diff{3*x^2/L^2 - 2*x^3/L^3 @ x} @ x}} 'v″/δ con los dos extremos empotrados
#: En x = 0 vale 6/L²: **M = 6EIδ/L²**. Si el extremo lejano está **articulado** la elástica es δ·(3x²/(2L²) − x³/(2L³)):
v_3 = Simplify{Diff{Diff{3*x^2/(2*L^2) - x^3/(2*L^3) @ x} @ x}} 'v″/δ con el extremo lejano articulado
#: En x = 0 vale 3/L²: **M = 3EIδ/L²**. Ese momento se **suma** al de la carga, wL²/12:
E_c = 25000000 'concreto [kPa]
I_v = 0.3*0.6^3/12 'viga 30 × 60 [m⁴]
L_v = 6 'luz [m]
w_v = 40 'carga muerta + sobrecarga muerta [kN/m]
M_w = w_v*L_v^2/12 'momento de empotramiento de la carga [kN·m]
d_B = 0.010 'asiento diferencial del apoyo B [m] (10 mm)
M_d = 6*E_c*I_v*d_B/L_v^2 'momento del asiento [kN·m]
#: El asiento (10 mm) da **más** momento que la propia carga: el apoyo que baja pasa de −120 a **positivo**. Primero el objeto, la viga con su apoyo B hundido:
#dibujo("La viga A-B: empotrada en A, el apoyo B baja δ sin girar (la columna B se acortó más que el muro A)", ud = m, escala = auto, alto = 55)
#  rect(-0.4, -1.2, 0.4, 2.4, "gruesa")
#  achurado(-0.4, -1.2, 0.4, 2.4, "concreto")
#  linea(0, 0, 6, 0, "trazos")
#  polilinea([0, 0.6, 1.2, 1.8, 2.4, 3, 3.6, 4.2, 4.8, 5.4, 6], [0, -0.0168, -0.0624, -0.1296, -0.2112, -0.3, -0.3888, -0.4704, -0.5376, -0.5832, -0.6], "gruesa azul")
#  rect(5.8, -1.6, 0.4, 1.0, "gruesa")
#  flecha(6.7, 0, 6.7, -0.6, "rojo")
#  texto(7.4, -0.3, "δ", 2.8, "c")
#  carga(0, 0.15, 6, 0.15, 0.5, 0.5, "w", "rojo", n = 9)
#  texto(3, -1.3, "M_B = −wL²/12 + 6EIδ/L²", 2.4, "c")
#fin
#: El diagrama de la viga empotrada: solo la carga, solo el asiento y la suma (kN·m; negativo = tracción arriba, como ETABS):
#fplot(solo_carga = -M_w + w_v*L_v*x/2 - w_v*x^2/2, solo_asiento = -M_d + 2*M_d*x/L_v, suma = -M_w - M_d + w_v*L_v*x/2 - w_v*x^2/2 + 2*M_d*x/L_v, [0 6])
#: En x = 6 m (el apoyo B que bajó) la suma vale −120 + 225: **el momento de apoyo se invierte**. No es un error del programa: es lo que pasaría si el edificio se construyera entero y recién entonces se cargara.

## 3 · Por etapas: la suma que «de una vez» hace mal
#: Columna B, n pisos, cada piso le pone una carga P. Un piso de columna se acorta c = P·h/(EA) por cada piso de carga que tiene encima. En la **etapa s** se construye el piso s y se carga: el nudo del piso k (k ≤ s) baja **min(k, s)·c**; los pisos k > s todavía **no existen** (0).
P_B = 240 'carga por piso en la columna B: w·L, dos medios vanos [kN]
h_p = 3 'altura de piso [m]
EA_B = 25000000*0.16 'columna 40 × 40 [kN]
c_B = P_B*h_p/EA_B*1000 'acortamiento de un piso por un piso de carga [mm]
#: La matriz de las etapas para n = 3 (fila k = nudo del piso k, columna s = etapa):
D_s = c_B*[1, 1, 1; 1, 2, 2; 1, 2, 3] 'lo que bajaría cada nudo en cada etapa SI ya existiera [mm]
U_s = [1, 1, 1; 0, 1, 1; 0, 0, 1] 'existe el nudo k en la etapa s (s ≥ k)
u_1 = D_s*[1; 1; 1] '«de una vez»: suma de TODAS las columnas [mm]
u_s = (D_s.*U_s)*[1; 1; 1] 'por etapas: solo desde que el nudo existe [mm]
d_x = u_1 - u_s 'lo que bajó ANTES de que existiera la viga del piso k [mm]
#: Lo que «de una vez» cuenta de más es la parte de **abajo** de la diagonal: c·k(k−1)/2. En el piso 3 son 0.54 mm de 1.08: la mitad. Con n pisos:
#: δ_una_vez(k) = c·(k(n+1) − k(k+1)/2)  ·  δ_por_etapas(k) = c·k·(n − k + 1)  ·  δ_de_más(k) = c·k(k − 1)/2
#dibujo("Las 3 etapas: en cada una existe solo lo construido (negro) y se carga solo el piso nuevo (rojo)", ud = m, escala = auto, alto = 60)
#  linea(0, 0, 0, 3, "gruesa")
#  linea(3, 0, 3, 3, "gruesa")
#  linea(0, 3, 3, 3, "gruesa")
#  carga(0, 3.1, 3, 3.1, 0.4, 0.4, "etapa 1", "rojo", n = 6)
#  linea(5, 0, 5, 6, "gruesa")
#  linea(8, 0, 8, 6, "gruesa")
#  linea(5, 3, 8, 3, "gruesa")
#  linea(5, 6, 8, 6, "gruesa")
#  carga(5, 6.1, 8, 6.1, 0.4, 0.4, "etapa 2", "rojo", n = 6)
#  linea(10, 0, 10, 9, "gruesa")
#  linea(13, 0, 13, 9, "gruesa")
#  linea(10, 3, 13, 3, "gruesa")
#  linea(10, 6, 13, 6, "gruesa")
#  linea(10, 9, 13, 9, "gruesa")
#  carga(10, 9.1, 13, 9.1, 0.4, 0.4, "etapa 3", "rojo", n = 6)
#  texto(6.5, -0.8, "resultado = etapa 1 + etapa 2 + etapa 3", 2.4, "c")
#fin
#: **3D:** acortamiento del eje B (en unidades de c) según el piso k (x) y el número de pisos n (y): arriba «de una vez», abajo por etapas. Gira y pasa el cursor; la distancia vertical entre las dos superficies es lo que tuerce la viga:
#surf(x*(y + 1) - x*(x + 1)/2, x*(y - x + 1), [1 15], [1 15])
#: **Corte en n = 15** (2D): de una vez crece hasta el techo; por etapas es una **parábola** con máximo a media altura y vuelve a ser chico arriba, porque el piso 15 solo carga su propio peso después de nacer:
#fplot(de_una_vez = 0.18*(16*x - x*(x + 1)/2), por_etapas = 0.18*x*(16 - x), [1 15])

## 4 · El edificio de 15 pisos: Hekatan Struct = rigidez directa = ETABS
#: Mismo pórtico con 15 pisos (muro A 0.30 × 2.00, columna B 0.40 × 0.40, C 0.50 × 0.50, vigas 0.30 × 0.60, E = 25 GPa, Dead 30 + SDL 10 kN/m). Momento de la viga A-B en el apoyo B, por piso (kN·m, negativo = tracción arriba). Pasa el cursor:
#hide
M_1v = [1, -100.2773; 2, -78.8547; 3, -60.8841; 4, -44.6243; 5, -30.2550; 6, -17.6025; 7, -6.5403; 8, 3.0447; 9, 11.2462; 10, 18.1354; 11, 23.7505; 12, 28.1668; 13, 30.5405; 14, 35.7801; 15, 26.8699] 'piso, M de apoyo B «de una vez» [kN·m] (Struct = ETABS)
M_sc = [1, -98.5928; 2, -75.8691; 3, -56.5211; 4, -41.4840; 5, -30.6402; 6, -23.7481; 7, -20.5151; 8, -20.6540; 9, -23.9083; 10, -30.0624; 11, -38.9412; 12, -50.3941; 13, -64.4047; 14, -79.8643; 15, -101.1184] 'piso, M de apoyo B con secuencia constructiva [kN·m]
M_em = [1, -120; 15, -120] 'viga empotrada sin asiento: −wL²/12
#show
#fplot(de_una_vez = M_1v, secuencia_constructiva = M_sc, empotrada = M_em, [1 15])
#: **Lo que se lee:** «de una vez» el momento de apoyo **cambia de signo desde el piso 8** (+35.8 en el 14, +26.9 en el 15). Con la secuencia constructiva **siempre es negativo**, y arriba vuelve a acercarse a −wL²/12 = −120 (el techo casi no tiene pisos encima que lo tuerzan); el mínimo queda a media altura. Es exactamente la parábola de la sección 3.
#: El asiento diferencial B − A de cada piso (mm), el que tuerce la viga:
#hide
d_1v = [1, -1.4776; 3, -4.0036; 5, -6.0314; 7, -7.6311; 9, -8.8567; 11, -9.7490; 13, -10.3374; 15, -10.6422] 'piso, asiento B − A «de una vez» [mm]
d_sc = [1, -1.8259; 3, -4.5637; 5, -6.2056; 7, -6.8930; 9, -6.7422; 11, -5.8315; 13, -4.1963; 15, -1.8293] 'piso, asiento B − A por etapas [mm]
#show
#fplot(de_una_vez = d_1v, por_etapas = d_sc, [1 15])
#tabla("piso:0","de una vez [kN·m]:4","secuencial Struct [kN·m]:4","secuencial juez [kN·m]:4","secuencial ETABS 22 [kN·m]:4")({1, 8, 14, 15}; {-100.2773, 3.0447, 35.7801, 26.8699}; {-98.5928, -20.6540, -79.8643, -101.1184}; {-98.5928, -20.6540, -79.8643, -101.1184}; {-98.5928, -20.6540, -79.8643, -101.1184})
#: Jueces: (1) rigidez directa 2D por etapas escrita aparte (Timoshenko, As = 5/6·A) y (2) **ETABS 22** con el mismo pórtico nudo a nudo, caso lineal y «staged construction» por pisos sin P-Δ. M, N y Uz de las 75 barras y 48 nudos: diferencia máxima con ETABS **2·10⁻⁶ kN·m, 3·10⁻⁶ kN y 2·10⁻⁸ mm** (de una vez y secuencial). También la combinación 1.2·SECCONS + 1.6·Live, a 0.0000.
#: Desplazamiento del techo en B: de una vez −14.5557 mm, por etapas −2.3189 mm (ETABS igual): cada nudo cuenta solo lo que bajó **desde que existe**.

## 5 · Cómo se usa en Hekatan Struct y qué falta
#: **Struct:** caso «Secuencia constructiva (auto, por niveles)» (panel 🏗, o en el `.heks`: `secuencia SECCONS Dead 1 SDL 1`). Detecta los niveles, arma una etapa por piso, carga solo los elementos del piso y **suma**. Es un caso más: entra en combinaciones (`combo U1 SECCONS 1.2 Live 1.6`), en los diagramas con cursor y en las tablas.
#: **Qué es y qué no:** es la versión **lineal** (el «Auto Construction Sequence» de ETABS sin no linealidad geométrica). Con P-Δ se cambia K_k por K_k + K_G(N acumulado) en cada etapa y se itera; la fluencia y la retracción del concreto (que siguen acortando las columnas con el tiempo) son del módulo Pro.
#: **Lo que hay que recordar:** el «de una vez» no está mal calculado, está mal **planteado** para la carga muerta de un edificio alto. La carga viva sí actúa sobre el edificio entero: va «de una vez» y se combina.
