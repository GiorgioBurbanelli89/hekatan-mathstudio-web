# Análisis isogeométrico (IGA) - por qué no son elementos finitos clásicos, B-splines y NURBS deducidas, y la cáscara de Kirchhoff-Love sin giros

## 0 · De dónde se parte
#: **¿Qué sé?** Una cáscara fina guarda energía al **estirarse** (ε) y al **doblarse** (κ). La curvatura κ lleva la **segunda derivada** del desplazamiento.
#: **¿Qué quiero?** Resolverla usando como incógnitas **solo desplazamientos**, sin giros en los nudos, y sobre la geometría exacta del dibujo CAD.
#: **¿Qué exijo?** Que la pendiente no salte entre elementos (continuidad C1): si salta, la curvatura es infinita en la junta.
#: **¿Qué sale?** Los polinomios de Lagrange de los elementos finitos clásicos no sirven. Hay que cambiar las funciones de forma por **B-splines** y, para círculos y cilindros, por **NURBS**. A eso se le llama análisis isogeométrico.
#> Fuente: J. L. García Zúñiga, *Análise isogeométrica de cascas finas baseada na teoria de Kirchhoff-Love*, UFPR, 2019. Los números (5.x) son sus ecuaciones.

## 1 · El objeto: una viga con puntos de control
#: En el elemento clásico la curva **pasa por los nudos** y cada nudo lleva flecha y giro. Aquí los puntos de control **tiran de la curva** como imanes: la curva no pasa por ellos, salvo en los extremos. Pasa el cursor por los puntos:
#dibujo("Voladizo con 2 tramos y 4 puntos de control (rojo). Los dos primeros quedan fijos: eso es el empotramiento. Flecha en unidades de P·h³/EI", ud = m, escala = auto, alto = 95)
#  linea(0, -0.5, 0, 0.5, "gruesa")
#  achurado([-0.12, 0, 0, -0.12], [-0.5, -0.5, 0.5, 0.5], "tierra")
#  linea(0, 0, 2, 0, "trazos")
#  polilinea([0.000, 0.050, 0.100, 0.150, 0.200, 0.250, 0.300, 0.350, 0.400, 0.450, 0.500, 0.550, 0.600, 0.650, 0.700, 0.750, 0.800, 0.850, 0.900, 0.950, 1.000, 1.050, 1.100, 1.150, 1.200, 1.250, 1.300, 1.350, 1.400, 1.450, 1.500, 1.550, 1.600, 1.650, 1.700, 1.750, 1.800, 1.850, 1.900, 1.950, 2.000], [-0.000, -0.001, -0.003, -0.006, -0.010, -0.016, -0.023, -0.031, -0.040, -0.051, -0.062, -0.076, -0.090, -0.106, -0.123, -0.141, -0.160, -0.181, -0.203, -0.226, -0.250, -0.275, -0.301, -0.327, -0.353, -0.380, -0.408, -0.435, -0.463, -0.492, -0.521, -0.550, -0.580, -0.610, -0.641, -0.672, -0.703, -0.735, -0.768, -0.800, -0.833], "gruesa azul")
#  polilinea([0.0, 0.5, 1.5, 2.0], [-0.000, -0.000, -0.500, -0.833], "trazos rojo")
#  circulo(0, 0, 0.035, "rojo relleno")
#  circulo(0.5, 0, 0.035, "rojo relleno")
#  circulo(1.5, -0.5, 0.035, "rojo relleno")
#  circulo(2, -0.8333, 0.035, "rojo relleno")
#  flecha(2, 0.45, 2, 0.05, "rojo")
#  texto(2.08, 0.3, "P", 2.6, "c")
#  texto(0.75, 0.16, "fijos: c₁ = c₂ = 0", 2.4, "c")
#  texto(1.3, -0.65, "c₃", 2.6, "c")
#  texto(2.15, -0.8333, "c₄", 2.6, "c")
#  hover([0, 0.5, 1.5, 2], [0, 0, -0.5, -0.8333], "punto de control en x = {#1:1}·h, vale {#2:1}·P·h³/EI", [0, 0.5, 1.5, 2], [0, 0, 1.5, 2.5])
#fin

## 2 · Por qué Lagrange no sirve: la pendiente salta
#: Dos elementos cuadráticos clásicos se tocan en x = 1. La función del nudo común tiene un pedazo a cada lado:
L_i = Expand{x*(2*x - 1)} @@(pedazo izquierdo, 0 ≤ x ≤ 1)
L_d = Expand{(2 - x)*(3 - 2*x)} @@(pedazo derecho, 1 ≤ x ≤ 2)
#: Los dos valen 1 en el nudo: el desplazamiento es continuo. Ahora la pendiente en x = 1 por cada lado:
s_i = Slope{2*x^2 - x @ x = 1} @@(pendiente por la izquierda)
s_d = Slope{2*x^2 - 7*x + 6 @ x = 1} @@(pendiente por la derecha)
#: **+3 por un lado y −3 por el otro**: hay un quiebre. En una cáscara con cortante (Mindlin) no importa, porque el giro es otra incógnita. En Kirchhoff-Love el giro **es** la pendiente, y un quiebre es una bisagra.

## 3 · La B-spline, deducida desde lo que exijo
#: Busco un polinomio de grado 2 por tramo que nazca en x = 0 sin valor ni pendiente. Solo queda un término:
#: $g_i = a*x^2$
v_1 = Simplify{a*1^2} @@(valor al llegar a x = 1)
p_1 = Slope{a*x^2 @ x = 1} @@(pendiente al llegar a x = 1)
#: En el segundo tramo escribo $g_d = v_1 + p_1*(x - 1) + b*(x - 1)^2$. Con eso el valor y la pendiente **ya son continuos**. Falta que en x = 2 valga cero:
b_s = Despejar{a + 2*a + b = 0 @ b} @@(el segundo tramo vale 0 en x = 2)
#: En x = 1 se cruzan esta función y su simétrica, con el mismo valor, y entre las dos deben sumar 1:
a_s = Despejar{2*a = 1 @ a} @@(partición de la unidad)
#: Con a = 1/2 y b = −3/2 el segundo tramo queda:
g_d = Expand{1/2 + (x - 1) - 3/2*(x - 1)^2} @@(segundo tramo de N₃)
#: La receta de los libros (Cox-de Boor) para los nudos 0, 0, 0, 1, 2, 2, 2 da el producto de abajo. Es **lo mismo** que acabo de deducir:
r_cb = Simplify{(2 - x)*(3*x - 2)/2 - (1/2 + (x - 1) - 3/2*(x - 1)^2)} @@(diferencia: debe dar 0)

### 3a · Las cuatro funciones y sus propiedades
#: Primer tramo (0 ≤ x ≤ 1): N_1 = (1 − x)², N_2 = 2x − 3x²/2, N_3 = x²/2 y N_4 = 0. El segundo tramo es el espejo. Las tres primeras suman uno en todo punto:
s_u = Simplify{(1 - x)^2 + (2*x - 3/2*x^2) + x^2/2} @@(suma en el primer tramo)
#: La pendiente de N_3 en x = 1, por la izquierda y por la derecha, ahora **coincide**:
t_i = Slope{x^2/2 @ x = 1} @@(izquierda)
t_d = Slope{(2 - x)*(3*x - 2)/2 @ x = 1} @@(derecha: igual, no hay quiebre)
#: Míralas juntas. Nunca son negativas, se apoyan unas en otras y la curva solo toca a los puntos de control de los extremos:
#fplot(N_1 = (1 - x)^2*(1 - sign(x - 1))/2, N_2 = (2*x - 1.5*x^2)*(1 - sign(x - 1))/2 + (2 - x)^2/2*(1 + sign(x - 1))/2, N_3 = x^2/2*(1 - sign(x - 1))/2 + (2 - x)*(3*x - 2)/2*(1 + sign(x - 1))/2, N_4 = (x - 1)^2*(1 + sign(x - 1))/2, [0 2])
#: La misma función de Lagrange tiene pico y se hace negativa; la B-spline es una loma suave:
#fplot(Lagrange = x*(2*x - 1)*(1 - sign(x - 1))/2 + (2 - x)*(3 - 2*x)*(1 + sign(x - 1))/2, B_spline = x^2/2*(1 - sign(x - 1))/2 + (2 - x)*(3*x - 2)/2*(1 + sign(x - 1))/2, [0 2])
#: En una superficie se multiplican dos funciones, una por dirección: N_2(x)·N_3(y). Gírala con el ratón:
#surf(((2*x - 1.5*x^2)*(1 - sign(x - 1))/2 + (2 - x)^2/2*(1 + sign(x - 1))/2)*(y^2/2*(1 - sign(y - 1))/2 + (2 - y)*(3*y - 2)/2*(1 + sign(y - 1))/2), [0 2], [0 2])

## 4 · NURBS: el círculo exacto
#: Ningún polinomio dibuja un círculo. Si a cada punto de control le doy un **peso** y divido entre la suma, sí se puede. Cuarto de círculo con puntos (1, 0), (1, 1) y (0, 1) y pesos 1, w, 1. **¿Cuánto vale w?** Se deduce exigiendo X² + Y² = W²:
#: $X = (1 - r)^2 + 2*w*r*(1 - r)$   ·   $Y = 2*w*r*(1 - r) + r^2$   ·   $W = (1 - r)^2 + 2*w*r*(1 - r) + r^2$
d_c = Simplify{((1 - r)^2 + 2*w*r*(1 - r))^2 + (2*w*r*(1 - r) + r^2)^2 - ((1 - r)^2 + 2*w*r*(1 - r) + r^2)^2 - r^2*(1 - r)^2*(4*w^2 - 2)} @@(da 0: X² + Y² − W² = r²(1−r)²(4w² − 2))
#: Todo el error está en un solo paréntesis, 4w² − 2. Lo anulo:
w_s = Despejar{4*w^2 - 2 = 0 @ w} @@(el peso: w = √2/2 = cos 45°)
#: **El peso es el coseno de la mitad del ángulo.** La geometría ya no se aproxima: es la del CAD.
#dibujo("Cuarto de círculo: NURBS exacta (azul) con su polígono de control (rojo). El elemento clásico de 3 nudos pasa por 3 puntos y entre ellos se sale", ud = m, escala = auto, alto = 80)
#  polilinea([1.0000, 0.9986, 0.9945, 0.9877, 0.9781, 0.9659, 0.9511, 0.9336, 0.9135, 0.8910, 0.8660, 0.8387, 0.8090, 0.7771, 0.7431, 0.7071, 0.6691, 0.6293, 0.5878, 0.5446, 0.5000, 0.4540, 0.4067, 0.3584, 0.3090, 0.2588, 0.2079, 0.1564, 0.1045, 0.0523, 0.0000], [0.0000, 0.0523, 0.1045, 0.1564, 0.2079, 0.2588, 0.3090, 0.3584, 0.4067, 0.4540, 0.5000, 0.5446, 0.5878, 0.6293, 0.6691, 0.7071, 0.7431, 0.7771, 0.8090, 0.8387, 0.8660, 0.8910, 0.9135, 0.9336, 0.9511, 0.9659, 0.9781, 0.9877, 0.9945, 0.9986, 1.0000], "gruesa azul")
#  polilinea([1, 1, 0], [0, 1, 1], "trazos rojo")
#  circulo(1, 0, 0.02, "rojo relleno")
#  circulo(1, 1, 0.02, "rojo relleno")
#  circulo(0, 1, 0.02, "rojo relleno")
#  linea(0, 0, 1, 0, "fina")
#  linea(0, 0, 0, 1, "fina")
#  texto(1.14, 1.04, "w = 0.7071", 2.4, "c")
#  texto(1.12, 0, "peso 1", 2.4, "c")
#  texto(0, 1.08, "peso 1", 2.4, "c")
#  hover([1.0000, 0.9934, 0.9849, 0.9746, 0.9624, 0.9484, 0.9325, 0.9149, 0.8953, 0.8740, 0.8508, 0.8257, 0.7988, 0.7701, 0.7395, 0.7071, 0.6729, 0.6368, 0.5988, 0.5590, 0.5174, 0.4740, 0.4287, 0.3815, 0.3325, 0.2817, 0.2291, 0.1746, 0.1182, 0.0600, 0.0000], [0.0000, 0.0600, 0.1182, 0.1746, 0.2291, 0.2817, 0.3325, 0.3815, 0.4287, 0.4740, 0.5174, 0.5590, 0.5988, 0.6368, 0.6729, 0.7071, 0.7395, 0.7701, 0.7988, 0.8257, 0.8508, 0.8740, 0.8953, 0.9149, 0.9325, 0.9484, 0.9624, 0.9746, 0.9849, 0.9934, 1.0000], "radio: NURBS = 1 · Lagrange de 3 nudos = {#1:5}", [1.00000, 0.99517, 0.99195, 0.99007, 0.98928, 0.98935, 0.99007, 0.99123, 0.99267, 0.99422, 0.99575, 0.99716, 0.99835, 0.99925, 0.99981, 1.00000, 0.99981, 0.99925, 0.99835, 0.99716, 0.99575, 0.99422, 0.99267, 0.99123, 0.99007, 0.98935, 0.98928, 0.99007, 0.99195, 0.99517, 1.00000])
#fin
#: El radio a lo largo del arco con los dos métodos (debe ser 1):
#fplot(NURBS = 1 + 0*x, Lagrange = sqrt(((1 - x)*(1 - 2*x) + 4*x*(1 - x)*0.70710678)^2 + (4*x*(1 - x)*0.70710678 + x*(2*x - 1))^2), [0 1])

## 5 · La cáscara de Kirchhoff-Love: todo sale de la superficie media
#: **La hipótesis:** una recta perpendicular a la superficie media sigue recta, perpendicular y del mismo largo. Entonces la normal a₃ **no es una incógnita**: se calcula con las tangentes, a₃ = a₁×a₂/|a₁×a₂| (5.48).
#: La deformación a una altura z es membrana más curvatura, ε + z·κ (5.61). La energía por metro cuadrado es la integral en el espesor:
e_n = Area{(e + z*k)^2 @ z = -t/2 : t/2} @@(integral en el espesor de (ε + z·κ)²)
#: **t·ε² + t³/12·κ²**: el término cruzado desaparece. Por eso la rigidez se parte en dos (5.107): una de membrana con t y otra de flexión con t³/12.

### 5a · Membrana y curvatura de un arco de radio R
#: Un punto del arco se mueve w_0 hacia afuera y u_0 a lo largo. Llamo w_1, w_2, u_1, u_2 a sus derivadas respecto al ángulo. Al derivar giran también los ejes (e_r′ = e_φ y e_φ′ = −e_r). La tangente de la curva deformada, con un factor s que hace crecer el movimiento, es:
#: $a_r = s*(w_1 - u_0)$   (hacia afuera)   ·   $a_f = R + s*(w_0 + u_1)$   (a lo largo)
#: **Membrana** (5.62): la mitad del cambio de a₁·a₁. Derivo respecto a s en s = 0:
e_11 = Slope{((s*(w_1 - u_0))^2 + (R + s*(w_0 + u_1))^2)/2 @ s = 0} @@(ε₁₁; dividida entre R² es (w + u′)/R)
#: **Normal** (5.88 a 5.95): sin normalizar es (a_f, −a_r) y su largo inicial es R. Cuánto cambia cada componente:
n_r = Simplify{((w_0 + u_1)*R - R*(w_0 + u_1))/R^2} @@(hacia afuera: no cambia)
n_f = Simplify{(-(w_1 - u_0)*R - 0)/R^2} @@(a lo largo: la normal gira)
#: **El giro sale solo de los desplazamientos**: −(w′ − u)/R. Por eso este elemento no lleva giros como incógnitas.
#: **Curvatura** (5.99 y 5.100): κ = −(a₁₁′·a₃ + a₁₁·a₃′). La segunda derivada hacia afuera cambia w_2 − 2·u_1 − w_0, y la inicial es −R:
k_11 = Simplify{-((w_2 - 2*u_1 - w_0)*1 + (-R)*0)} @@(κ₁₁ del arco)
#: Si R es muy grande queda **κ = −w″**: la viga y la placa de Kirchhoff de siempre. Aquí se ve por qué hace falta la segunda derivada.
#: La fórmula general de la tesis para la flexión (5.105) tiene tres sumandos. En el arco, el segundo y el tercero se anulan entre sí:
b_2 = Simplify{R*q/R + (-R)/R*q} @@(q = derivada de la función de forma; da 0)
#: Queda B_1 = −(segunda derivada de la función)·e_r, lo mismo que deduje a mano.

## 6 · Un ejemplo completo en letras: el voladizo del inicio
#: Dos tramos de largo h. Solo hay flexión: K_ij = EI·∫ N_i″·N_j″ dx. Las segundas derivadas (divididas entre h² por la regla de la cadena):
m_3 = Diff{Diff{x^2/2 @ x} @ x} @@(N₃″, primer tramo)
n_3 = Diff{Diff{(2 - x)*(3*x - 2)/2 @ x} @ x} @@(N₃″, segundo tramo)
n_4 = Diff{Diff{(x - 1)^2 @ x} @ x} @@(N₄″, segundo tramo; en el primero es 0)
#: **Empotramiento** (5.6): se fijan los **dos primeros** puntos de control. El primero fija la flecha; el segundo, la pendiente. Quedan dos incógnitas, c_3 y c_4:
#: Cada N″ es **constante** en su tramo, así que la integral es valor por valor por el largo h:
k_33 = Simplify{(1/h^2)*(1/h^2)*h + (-3/h^2)*(-3/h^2)*h} @@(por EI)
k_34 = Simplify{(-3/h^2)*(2/h^2)*h} @@(por EI)
k_44 = Simplify{(2/h^2)*(2/h^2)*h} @@(por EI)
K_v = (EI/h^3)*[10, -6; -6, 4] @@(rigidez reducida)
c_v = Simplify{inv(K_v)*[0; P]} @@(c₃ y c₄ con la carga P en la punta)
#: La punta es el último punto de control: w = 5/2·P·h³/EI. La exacta es P·L³/(3EI) con L = 2h, o sea 8/3. Cociente:
r_v = Simplify{5/2*3/8} @@(15/16 = 0.9375: falta el 6.25 %)
#: Con n tramos el cociente es 1 − 1/(4n²) (comprobado en Python con n = 1, 2, 3, 4 y 8). Y si **subo el grado a 3** con un solo tramo, también con dos incógnitas, N_3 = 3x²(1 − x) y N_4 = x³:
c_33 = Area{Diff{Diff{3*x^2*(1 - x) @ x} @ x}^2 @ x = 0 : 1} @@(por EI/L³)
c_34 = Area{Diff{Diff{3*x^2*(1 - x) @ x} @ x}*Diff{Diff{x^3 @ x} @ x} @ x = 0 : 1} @@(por EI/L³)
c_44 = Area{Diff{Diff{x^3 @ x} @ x}^2 @ x = 0 : 1} @@(por EI/L³)
w_3 = Simplify{36/(36*12 - 18^2)} @@(por P·L³/EI: es 1/3, la solución EXACTA)
#: **Subir el grado rinde más que partir en tramos**, porque la solución es una cúbica. La tesis lo aprovecha con el refinamiento k: primero sube el grado y después mete tramos, y así conserva la suavidad.

## 7 · Comprobación: la cubierta de Scordelis-Lo
#: Techo cilíndrico de R = 25, L = 50, t = 0.25 y 40° a cada lado, E = 4.32·10⁸, ν = 0 y peso 90 por m². Los extremos curvos se apoyan en diafragmas. Se mide cuánto baja el centro del borde libre.
#: Programé la ec. 5.107 aparte, en Python, con los mismos M y B de la tesis. La tesis converge a **0.3006** y mi cálculo a **0.3006**. La referencia con cortante (MacNeal y Harder) es 0.3024: el 0.6 % que falta es justo el cortante que Kirchhoff-Love desprecia.
n_e = [1; 2; 4; 8; 16] @@(elementos por lado)
u_2 = [0.02686; 0.07240; 0.24295; 0.29615; 0.30026] @@(grado 2)
u_3 = [0.25036; 0.28849; 0.30007; 0.30058; 0.30059] @@(grado 3)
#tabla("Elementos por lado:0","Grado 2 [m]:5","Grado 3 [m]:5")(n_e; u_2; u_3)
#: La línea «clasico» es nuestro elemento clásico de 4 nudos con 6 grados de libertad por nudo (flexión de Batoz y membrana con giro):
#fplot(grado_2 = [1 0.02686; 2 0.07240; 4 0.24295; 8 0.29615; 16 0.30026], grado_3 = [1 0.25036; 2 0.28849; 4 0.30007; 8 0.30058; 16 0.30059], grado_4 = [1 0.30018; 2 0.30056; 4 0.30058; 8 0.30059], clasico = [4 0.3178; 8 0.3041; 16 0.3014], referencia = 0.3024 + 0*x, [1 16])
#: **Lo que dice:** con grado 4 y **un solo elemento** ya sale 0.3002. Con grado 2 hay que afinar mucho la malla: es el bloqueo de membrana, que esta formulación no corrige por sí sola.

## 8 · Entonces, ¿son o no son elementos finitos?
#: **El método es el mismo**: trabajo virtual, K = ∫ Bᵀ·C·B, ensamblar y resolver K·u = F. **Lo que cambia son las funciones de forma**, y con ellas casi todo lo demás:
#: **Geometría:** aproximada en el clásico; exacta, la del CAD, en el isogeométrico.
#: **Incógnitas:** valores en los nudos de la malla; aquí, desplazamientos de puntos de control que no están sobre la superficie.
#: **Suavidad entre elementos:** C0 en el clásico; aquí la elijo, hasta el grado menos uno.
#: **Giros:** 3 por nudo en el clásico; ninguno en esta cáscara.
#: **Empotrar un borde:** fijar flecha y giro; aquí, fijar las dos primeras filas de puntos de control.
#: **Lo que cuesta:** la malla se afina por franjas completas y no en un solo lugar, cada elemento toca más puntos, y unir dos superficies exige un paso extra.
#: **En una frase:** es el método de los elementos finitos con las funciones del CAD en lugar de los polinomios de Lagrange.
