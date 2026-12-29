# La regla de Kronecker — las funciones de forma leídas en porcentaje
#: Para ingenieros: **cada nudo manda el 100 % en su sitio y el 0 % en el sitio de los demás**. Todo lo demás es consecuencia. El motor hace cada cuenta; nada va dado de memoria.
#> Fuente: D. Logan, *A First Course in the Finite Element Method*, 6ª ed., §3.2 (elemento barra). Sigue al ejemplo 04.

## 0 · La barra dibujada: mueve el punto con el deslizador
#: **La barra de verdad.** Abajo está la barra dibujada con sus dos nudos. El deslizador **p** mueve el punto azul: p es la posición en porcentaje del largo (p = 0 es el nudo 1, p = 100 el nudo 2).
#: **Las dos columnas** sobre los nudos son el peso de cada uno: la del nudo 1 mide 100 − p % y la del nudo 2 mide p %. Las dos siempre suman 100.
#slider p = 0:5:100
#dibujo("La barra, sus nudos y el punto que se mueve", ud = m, escala = auto, alto = 70)
#  linea(0, 0, 1, 0, "gruesa")
#  circulo(0, 0, 0.012, "rojo relleno")
#  circulo(1, 0, 0.012, "rojo relleno")
#  texto(-0.04, -0.07, "nudo 1", 2.8, "i")
#  texto(0.96, -0.07, "nudo 2", 2.8, "i")
#  circulo(p/100, 0, 0.015, "azul relleno")
#  texto(p/100 - 0.05, -0.07, "punto: {p:0} % del largo", 2.6, "i")
#  linea(0, 0.03, 0, 0.03 + 0.3·(100 - p)/100, "gruesa rojo")
#  linea(1, 0.03, 1, 0.03 + 0.3·p/100, "gruesa rojo")
#  linea(0, 0.33, 1, 0.33, "trazos")
#  texto(0.42, 0.36, "100 %", 2.4, "i")
#  texto(0.03, 0.12, "peso del nudo 1 = {100 - p:0} %", 2.6, "i")
#  texto(0.70, 0.12, "peso del nudo 2 = {p:0} %", 2.6, "i")
#fin
#: **Primero con letras** (x = posición del punto, L = largo de la barra):
peso_1 = Simplify{(L - x)/L} @@(peso del nudo 1: el tramo que falta, entre el largo)
peso_2 = x/L @@(peso del nudo 2: el tramo recorrido, entre el largo)
suma_de_pesos = Simplify{(L - x)/L + x/L} @@(siempre 1, para cualquier x)
#: **Ahora con el número del deslizador** (x = p/100·L, en porcentaje):
peso_nudo_1 = Simplify{100·(L - (p/100)·L)/L} @@(% del nudo 1)
peso_nudo_2 = Simplify{100·((p/100)·L)/L} @@(% del nudo 2)
suma = peso_nudo_1 + peso_nudo_2
#: **Cuidado: la posición no es N_1.** Es fácil creer que «el punto está al p % de la barra» quiere decir «N_1 vale p %». No: sale **al revés**. Con el punto en la posición 0 (encima del nudo 1) el porcentaje de barra recorrido es 0, pero N_1 vale 100.
#: **Por qué.** La posición se mide **desde** el nudo 1. El peso de un nudo crece cuando el punto se le **acerca**, o sea cuando queda más barra del **otro lado**. Regla: cada nudo pesa lo que mide el tramo del **lado contrario**.
#: **Míralo en el dibujo** (mismo deslizador p de arriba): el tramo rojo, del punto al nudo 2, es N_1. El tramo verde, del nudo 1 al punto, es N_2 y es el único que coincide con la posición.
#dibujo("Cada nudo pesa lo que mide el tramo del lado contrario", ud = m, escala = auto, alto = 60)
#  rect(0, -0.015, p/100, 0.03, "verde relleno")
#  rect(p/100, -0.015, 1 - p/100, 0.03, "rojo relleno")
#  circulo(0, 0, 0.015, "rojo relleno")
#  circulo(1, 0, 0.015, "verde relleno")
#  circulo(p/100, 0, 0.015, "azul relleno")
#  texto(-0.04, -0.08, "nudo 1", 2.8, "i")
#  texto(0.96, -0.08, "nudo 2", 2.8, "i")
#  texto(p/100 - 0.03, 0.06, "punto", 2.6, "i")
#  texto(0, 0.2, "posición del punto = {p:0} % (se mide desde el nudo 1)", 2.6, "i")
#  texto(0, 0.14, "tramo verde = {p:0} % = N2 (peso del nudo 2): igual que la posición", 2.6, "i", estilo = "verde")
#  texto(0, -0.16, "tramo rojo = {100 - p:0} % = N1 (peso del nudo 1): lo que FALTA para llegar al nudo 2", 2.6, "i", estilo = "rojo")
#fin
#: **Con letras:** la posición es x/L. Compárala con los dos pesos:
posicion_del_punto = x/L @@(lo recorrido desde el nudo 1)
N2_es_la_posicion = x/L @@(igual que la posición)
N1_es_lo_que_falta = Simplify{1 - x/L} @@(1 menos la posición: invertido)
#: **Con el número del deslizador:**
posicion = p @@(% recorrido)
N2_si_es_la_posicion = posicion @@(%)
N1_no_es_la_posicion = 100 - posicion @@(%)
#: **Ahora lo mismo como gráfica.** El deslizador n de abajo hace igual que p, pero sobre las rectas N_1 y N_2.
#: **Qué estás viendo.** La línea gruesa de abajo (a la altura 0) **es la barra**. Sus dos extremos marcados son los nudos: «nudo_1» a la izquierda (x = 0) y «nudo_2» a la derecha (x = 1, con L = 1).
#: **El deslizador n** mueve un punto sobre la barra. n es la posición en porcentaje del largo: n = 0 es el nudo 1, n = 50 el centro, n = 100 el nudo 2.
#: **Las dos líneas verticales** salen del punto de la barra hacia arriba. Una llega hasta la recta N_1 y la otra hasta la recta N_2: su altura es **cuánto pesa cada nudo en ese punto**, en porcentaje.
#: **Lectura:** el nudo 1 pesa 100 − n % y el nudo 2 pesa n %. Lleva el punto a un extremo: una vertical mide 100 y la otra 0. Eso es la regla de Kronecker.
#slider fplot(N_1 = 100·(1 - x), N_2 = 100·x, barra = [0 0; 1 0], nudo_1 = [0 0], nudo_2 = [1 0], peso_nudo_1 = [n/100 0; n/100 100-n], peso_nudo_2 = [n/100 0; n/100 n], ejex = "la barra: nudo 1 en x = 0 y nudo 2 en x = 1", ejey = "peso de cada nudo en %", [0 1]), n = 0:5:100
#: **Solo la función del nudo 1 sobre la barra.** El mismo dibujo con una sola función, para verla sin la otra: la vertical es N_1 en el punto.
#slider fplot(N_1 = 100·(1 - x), barra = [0 0; 1 0], nudo_1 = [0 0], nudo_2 = [1 0], peso_nudo_1 = [n/100 0; n/100 100-n], ejex = "la barra: nudo 1 en x = 0 y nudo 2 en x = 1", ejey = "peso del nudo 1 en %", [0 1]), n = 0:5:100
#: **Solo la función del nudo 2 sobre la barra.** Aquí la vertical es N_2 en el punto: crece al acercarte al nudo 2.
#slider fplot(N_2 = 100·x, barra = [0 0; 1 0], nudo_1 = [0 0], nudo_2 = [1 0], peso_nudo_2 = [n/100 0; n/100 n], ejex = "la barra: nudo 1 en x = 0 y nudo 2 en x = 1", ejey = "peso del nudo 2 en %", [0 1]), n = 0:5:100

## 1 · La barra y sus dos funciones de forma
#: Una barra de largo L. El **nudo 1** está en x = 0 y el **nudo 2** en x = L. La posición de cualquier punto es x, medida desde el nudo 1.
#: Cada nudo tiene su función de forma: el **peso** con que ese nudo aporta al punto x.
N_1(x) = 1 - x/L @@(peso del nudo 1)
N_2(x) = x/L @@(peso del nudo 2)
#: **Gráfica** (L = 1, así x va de 0 a 1 y se lee como fracción del largo): N_1 baja de 1 a 0 y N_2 sube de 0 a 1.
#: **Cómo leerla:** el eje horizontal es la posición x sobre la barra; el vertical es el peso. Multiplica el peso por 100 y tienes el porcentaje.
#fplot(N_1 = 1 - x, N_2 = x, ejex = "posición x en la barra: 0 es el nudo 1 y 1 es el nudo 2", ejey = "peso de cada nudo: de 0 a 1", [0 1])

## 2 · La regla de Kronecker, dicha en una línea
#: **La función de forma de un nudo vale 1 en su propio nudo y 0 en todos los demás.** En símbolos: N_i(x_j) = δ_ij, donde δ (la delta de Kronecker) vale 1 si i = j y 0 si i ≠ j.
#: El motor evalúa las dos funciones en los dos nudos. Son 4 cuentas:
N1_en_nudo1 = N_1(0) @@(i = j → 1)
N1_en_nudo2 = N_1(L) @@(i ≠ j → 0)
N2_en_nudo1 = N_2(0) @@(i ≠ j → 0)
N2_en_nudo2 = N_2(L) @@(i = j → 1)
#: Salen **1, 0, 0, 1**. Ordenadas en una tabla (fila = función, columna = nudo) forman la matriz identidad: unos en la diagonal, ceros fuera.
#: **Gráfica**: N_1 sola. Mira solo sus dos extremos: arriba (1) en el nudo 1, abajo (0) en el nudo 2.
#fplot(N_1 = 1 - x, ejex = "posición x en la barra: 0 es el nudo 1 y 1 es el nudo 2", ejey = "peso de cada nudo: de 0 a 1", [0 1])
#: **Gráfica**: N_2 sola. Al revés: abajo (0) en el nudo 1, arriba (1) en el nudo 2.
#fplot(N_2 = x, ejex = "posición x en la barra: 0 es el nudo 1 y 1 es el nudo 2", ejey = "peso de cada nudo: de 0 a 1", [0 1])

## 3 · Lo mismo en porcentaje, punto por punto de la barra
#: Porcentaje = 100 × peso. Recorro la barra en 5 posiciones: x = 0, L/4, L/2, 3L/4 y L. En cada una el motor da el porcentaje de cada nudo.
#: **Posición x = 0 (el nudo 1):**
p1_en_0 = 100·N_1(0) @@(% del nudo 1 en x = 0)
p2_en_0 = 100·N_2(0) @@(% del nudo 2 en x = 0)
#: 100 % y 0 %: aquí manda solo el nudo 1. **Esto es Kronecker.**
#: **Posición x = L/4 (a un cuarto):**
p1_en_cuarto = 100·N_1(L/4) @@(% del nudo 1 en x = L/4)
p2_en_cuarto = 100·N_2(L/4) @@(% del nudo 2 en x = L/4)
#: 75 % y 25 %: el punto está más cerca del nudo 1, así que el nudo 1 pesa más.
#: **Posición x = L/2 (el centro):**
p1_en_medio = 100·N_1(L/2) @@(% del nudo 1 en x = L/2)
p2_en_medio = 100·N_2(L/2) @@(% del nudo 2 en x = L/2)
#: 50 % y 50 %: a igual distancia, igual peso.
#: **Posición x = 3L/4 (a tres cuartos):**
p1_en_trescuartos = 100·N_1(3·L/4) @@(% del nudo 1 en x = 3L/4)
p2_en_trescuartos = 100·N_2(3·L/4) @@(% del nudo 2 en x = 3L/4)
#: 25 % y 75 %: ahora pesa más el nudo 2.
#: **Posición x = L (el nudo 2):**
p1_en_L = 100·N_1(L) @@(% del nudo 1 en x = L)
p2_en_L = 100·N_2(L) @@(% del nudo 2 en x = L)
#: 0 % y 100 %: aquí manda solo el nudo 2. **Otra vez Kronecker.**
#: **Regla práctica para cualquier x:** el porcentaje del nudo 2 es 100·x/L (qué fracción de la barra llevas recorrida) y el del nudo 1 es lo que falta para 100.
#: **Gráfica en porcentaje** (L = 1): las mismas rectas, ahora con el eje vertical de 0 a 100. Lee en x = 0, 0.25, 0.5, 0.75 y 1 los valores de arriba.
#fplot(pct_nudo1 = 100·(1 - x), pct_nudo2 = 100·x, ejex = "posición x en la barra: 0 es el nudo 1 y 1 es el nudo 2", ejey = "peso de cada nudo en %", [0 1])

## 4 · En todo punto el reparto suma 100 %
#: Kronecker habla solo de los nudos. Entre nudos hay otra propiedad, la **partición de la unidad**: los pesos siempre suman 1, o sea 100 %.
suma_pct = Simplify{100·N_1(x) + 100·N_2(x)} @@(suma de porcentajes en cualquier x)
#: Da **100**, sin x: vale en toda la barra. Ni sobra ni falta desplazamiento.
#: **Gráfica**: los dos porcentajes y su suma, una línea horizontal en 100.
#fplot(pct_nudo1 = 100·(1 - x), pct_nudo2 = 100·x, suma = 100 + 0·x, ejex = "posición x en la barra: 0 es el nudo 1 y 1 es el nudo 2", ejey = "peso de cada nudo en %", [0 1])

## 5 · Ejemplo con números: 10 mm y 30 mm
#: Dato del ejemplo (inventado para la cuenta): el nudo 1 se mueve u_1 = 10 mm y el nudo 2 se mueve u_2 = 30 mm. El desplazamiento en x es «tanto por ciento del nudo 1 + tanto por ciento del nudo 2»:
u(x) = N_1(x)·10 + N_2(x)·30 @@(u = N_1·u_1 + N_2·u_2)
#: El motor lo evalúa en las mismas 5 posiciones:
u_en_0 = u(0) @@(100 %·10 + 0 %·30)
u_en_cuarto = u(L/4) @@(75 %·10 + 25 %·30)
u_en_medio = u(L/2) @@(50 %·10 + 50 %·30)
u_en_trescuartos = u(3·L/4) @@(25 %·10 + 75 %·30)
u_en_L = u(L) @@(0 %·10 + 100 %·30)
#: Salen **10, 15, 20, 25 y 30 mm**. En cada nudo sale exactamente su propio valor (10 y 30): el otro nudo no se mete. Eso es lo que garantiza Kronecker.
#: **Gráfica** (L = 1): lo que aporta cada nudo y la suma. El aporte del nudo 1 baja de 10 a 0; el del nudo 2 sube de 0 a 30; la suma u va de 10 a 30.
#: **Cómo leerla:** en x = 0.25 el nudo 1 aporta 7.5 mm (75 % de 10) y el nudo 2 aporta 7.5 mm (25 % de 30); suman 15 mm.
#fplot(aporte_1 = (1 - x)·10, aporte_2 = x·30, u = 10 + 20·x, ejex = "posición x en la barra: 0 es el nudo 1 y 1 es el nudo 2", ejey = "desplazamiento en mm", [0 1])

## 6 · Por qué le importa al ingeniero
#: **(a) El valor del nudo es el desplazamiento real del nudo.** Lo que resuelve el programa en un nudo se lee tal cual; no hay que convertirlo.
#: **(b) Los apoyos se imponen directo.** Empotrar el nudo 1 es escribir u_1 = 0. Compruébalo: con u_1 = 0 y u_2 = 30, el desplazamiento en el nudo 1 debe dar 0.
apoyo = Expand{(1 - x/L)·0 + (x/L)·30} @@(u con el nudo 1 fijo)
#: Queda 30·x/L: vale 0 en x = 0 (el apoyo) y 30 en x = L.
#: **Gráfica** (L = 1): arranca en 0 en el apoyo y sube en línea recta hasta 30.
#fplot(u = 30·x, ejex = "posición x en la barra: 0 es el nudo 1 y 1 es el nudo 2", ejey = "desplazamiento en mm", [0 1])
#: **(c) Dos elementos que comparten un nudo coinciden ahí.** Cada uno da en ese nudo el 100 % del mismo valor, así que la malla no se abre.
#: **Gráfica** (dos barras de largo 1 unidas en x = 1; nudos con 10, 30 y 20 mm): la primera barra llega a 30 y la segunda arranca en 30. La línea quiebra pero no se rompe.
#fplot(barra_1 = 10 + 20·x, ejex = "posición x: 0 es el nudo 1 y 1 es el nudo compartido", ejey = "desplazamiento en mm", [0 1])
#fplot(barra_2 = 30 - 10·(x - 1), ejex = "posición x: 1 es el nudo compartido y 2 es el nudo 3", ejey = "desplazamiento en mm", [1 2])

## 7 · De dónde salen: el polinomio de Lagrange (ec. 3.11 a 3.13)
#: Hasta aquí las funciones venían dadas. Se pueden **fabricar para n nudos** con una receta que lleva la regla de Kronecker dentro: el polinomio de Lagrange de grado n − 1, en la coordenada natural ξ (de −1 a +1).
#: **La receta (ec. 3.11):** N_i(ξ) = producto, para todos los nudos j distintos de i, de (ξ − ξ_j)/(ξ_i − ξ_j).
#: **Por qué cumple Kronecker sin más:** arriba hay un factor (ξ − ξ_j) por cada nudo ajeno, así que en cualquier nudo ajeno un factor vale 0 y todo da 0 %. Y en el nudo propio (ξ = ξ_i) cada fracción es (ξ_i − ξ_j)/(ξ_i − ξ_j) = 1, así que da 100 %.
#: **Deducción de la expresión, desde cero.** Meta: llegar a N_2(ξ) = (ξ − ξ_1)/(ξ_2 − ξ_1) sin dar nada por sabido. Solo se usa la regla de Kronecker.
#: **Paso A — qué forma tiene.** Con 2 nudos hay 2 datos, así que la función es una recta con 2 constantes por hallar: N_2(ξ) = a + b·ξ.
#: **Paso B — las dos condiciones (Kronecker).** N_2 es la función del nudo 2: debe valer 0 en el nudo 1 y 1 en el nudo 2.
#: En el nudo 1 (ξ = ξ_1): a + b·ξ_1 = 0. En el nudo 2 (ξ = ξ_2): a + b·ξ_2 = 1.
#: **Paso C — hallar b.** Resto la primera ecuación de la segunda; la a se cancela: b·ξ_2 − b·ξ_1 = 1 − 0, o sea b·(ξ_2 − ξ_1) = 1. Entonces b = 1/(ξ_2 − ξ_1).
#: **Paso D — hallar a.** De la primera ecuación a = −b·ξ_1 = −ξ_1/(ξ_2 − ξ_1).
#: **Paso E — sustituir en la recta.** N_2(ξ) = a + b·ξ = −ξ_1/(ξ_2 − ξ_1) + ξ/(ξ_2 − ξ_1). Mismo denominador, se suman los de arriba:
#: **N_2(ξ) = (ξ − ξ_1)/(ξ_2 − ξ_1).** Es la expresión buscada.
#: **Paso F — que lo compruebe el motor.** Con los nudos del elemento maestro (ξ_1 = −1, ξ_2 = +1) las constantes son:
b_recta = 1/(1 - (-1)) @@(b = 1/(ξ_2 − ξ_1))
a_recta = -(-1)/(1 - (-1)) @@(a = −ξ_1/(ξ_2 − ξ_1))
D_2(xi) = 1/2 + xi/2 @@(N_2 = a + b·ξ)
D2_en_nudo1 = D_2(-1) @@(debe dar 0)
D2_en_nudo2 = D_2(1) @@(debe dar 1)
#: Salen a = ½ y b = ½, y la recta da **0 en el nudo 1 y 1 en el nudo 2**: cumple las dos condiciones de las que partimos.
#: **Gráfica de lo deducido.** La recta N_2 con sus dos nudos marcados: el punto del nudo 1 está abajo (vale 0) y el del nudo 2 arriba (vale 1).
#fplot(N_2 = 1/2 + xi/2, nudo_1 = [-1 0], nudo_2 = [1 1], ejex = "coordenada ξ: -1 es el nudo 1 y +1 es el nudo 2", ejey = "peso de cada nudo: de 0 a 1", [-1 1])
#: **Lo mismo para el nudo 1.** Cambian solo las condiciones: N_1 vale 1 en ξ_1 y 0 en ξ_2. Repitiendo los pasos A–E sale N_1(ξ) = (ξ − ξ_2)/(ξ_1 − ξ_2).
#: **Cómo leer el resultado:** arriba, (ξ − ξ_1) es «cuánto me alejé del otro nudo»; abajo, (ξ_2 − ξ_1) es «la distancia entre los dos nudos». La fracción es qué parte del camino llevo: 0 al salir del nudo 1, 1 al llegar al nudo 2.
#: **De 2 nudos a n nudos (ec. 3.11).** Con más nudos se repite la idea: por cada nudo ajeno j se pone un factor (ξ − ξ_j) arriba, que vale 0 en ese nudo, y su (ξ_i − ξ_j) abajo, para que en el nudo propio todo dé 1.
#: **Cómo se lee la receta, despacio:** (1) elige el nudo i del que quieres la función; (2) recorre los demás nudos j, uno por uno, saltándote j = i; (3) por cada j escribe una fracción: arriba (ξ − ξ_j), abajo (ξ_i − ξ_j); (4) multiplica todas las fracciones. Con n nudos salen n − 1 fracciones, por eso el polinomio es de grado n − 1.
#: **Elemento lineal (3.2.1): n = 2 nudos, grado n − 1 = 1 (una recta).**
#: **Paso 1 — los datos.** Nudo 1 en ξ_1 = −1 (extremo izquierdo). Nudo 2 en ξ_2 = +1 (extremo derecho).
#: **Paso 2 — función del nudo 1 (i = 1).** Los demás nudos: solo j = 2. Una sola fracción:
#: N_1(ξ) = (ξ − ξ_2)/(ξ_1 − ξ_2)
#: **Paso 3 — sustituir los nudos.** ξ_2 = +1 arriba; ξ_1 = −1 y ξ_2 = +1 abajo:
#: N_1(ξ) = (ξ − 1)/((−1) − 1) = (ξ − 1)/(−2)
#: **Paso 4 — ordenar.** Dividir entre −2 cambia el signo de arriba: (ξ − 1)/(−2) = (1 − ξ)/2 = ½(1 − ξ). El motor lo confirma (ec. 3.12):
L_1 = Expand{(xi - 1)/((-1) - 1)} @@(ec. 3.12 → ½(1 − ξ))
#: **Paso 5 — comprobar Kronecker a mano.** En su nudo, ξ = −1: (1 − (−1))/2 = 2/2 = 1 → 100 %. En el otro nudo, ξ = +1: (1 − 1)/2 = 0 → 0 %.
#: **Gráfica de N_1** en porcentaje: 100 en ξ = −1, 0 en ξ = +1.
#fplot(pct_1 = 50·(1 - xi), ejex = "coordenada ξ: -1 es el nudo 1 y +1 es el nudo 2", ejey = "peso de cada nudo en %", [-1 1])
#: **Paso 6 — función del nudo 2 (i = 2).** Los demás nudos: solo j = 1. Una sola fracción:
#: N_2(ξ) = (ξ − ξ_1)/(ξ_2 − ξ_1)
#: **Paso 7 — sustituir los nudos.** ξ_1 = −1 arriba; ξ_2 = +1 y ξ_1 = −1 abajo:
#: N_2(ξ) = (ξ − (−1))/(1 − (−1)) = (ξ + 1)/2
#: **Paso 8 — ordenar.** (ξ + 1)/2 = ½(1 + ξ). El motor lo confirma (ec. 3.13):
L_2 = Expand{(xi - (-1))/(1 - (-1))} @@(ec. 3.13 → ½(1 + ξ))
#: **Paso 9 — comprobar Kronecker a mano.** En su nudo, ξ = +1: (1 + 1)/2 = 1 → 100 %. En el otro nudo, ξ = −1: (1 − 1)/2 = 0 → 0 %.
#: **Gráfica de N_2** en porcentaje: 0 en ξ = −1, 100 en ξ = +1.
#fplot(pct_2 = 50·(1 + xi), ejex = "coordenada ξ: -1 es el nudo 1 y +1 es el nudo 2", ejey = "peso de cada nudo en %", [-1 1])
#: **Paso 10 — que lo compruebe el motor.** Defino las dos funciones y las evalúo.
#: Son las mismas dos rectas de la barra, ahora medidas con ξ:
G_1(xi) = (1 - xi)/2 @@(N_1 en ξ)
G_2(xi) = (1 + xi)/2 @@(N_2 en ξ)
#: **Kronecker en porcentaje, en los dos nudos:**
G1_en_nudo1 = 100·G_1(-1) @@(100 %)
G1_en_nudo2 = 100·G_1(1) @@(0 %)
G2_en_nudo1 = 100·G_2(-1) @@(0 %)
G2_en_nudo2 = 100·G_2(1) @@(100 %)
#: **Y en puntos intermedios** (ξ = −0.5 es un cuarto de la barra, ξ = 0 el centro, ξ = +0.5 tres cuartos):
G1_en_cuarto = 100·G_1(-1/2) @@(75 %)
G1_en_centro = 100·G_1(0) @@(50 %)
G1_en_trescuartos = 100·G_1(1/2) @@(25 %)
#: **Paso de ξ a x:** x = L·(1 + ξ)/2. Así ξ = −1 es x = 0, ξ = 0 es x = L/2 y ξ = +1 es x = L. Los porcentajes son los mismos de la sección 3; solo cambió la regla con que se mide la posición.
#: **Gráfica** en ξ, en porcentaje: N_1 baja de 100 a 0 y N_2 sube de 0 a 100; la suma es 100.
#fplot(pct_1 = 50·(1 - xi), pct_2 = 50·(1 + xi), suma = 100 + 0·xi, ejex = "coordenada ξ: -1 es el nudo 1 y +1 es el nudo 2", ejey = "peso de cada nudo en %", [-1 1])

## 8 · Con 3 nudos la regla es la misma
#: Elemento cuadrático: nudos en ξ = −1, 0 y +1. La receta de Lagrange da, por ejemplo para el nudo 1, (ξ − 0)(ξ − 1)/((−1 − 0)(−1 − 1)) = ξ(ξ − 1)/2. Las tres funciones:
M_1(xi) = xi·(xi - 1)/2 @@(nudo 1, ξ = −1)
M_2(xi) = 1 - xi^2 @@(nudo 2, ξ = 0)
M_3(xi) = xi·(xi + 1)/2 @@(nudo 3, ξ = +1)
#: El motor evalúa M_1 en los tres nudos, en porcentaje:
M1_en_nudo1 = 100·M_1(-1) @@(en su nudo)
M1_en_nudo2 = 100·M_1(0) @@(en otro nudo)
M1_en_nudo3 = 100·M_1(1) @@(en otro nudo)
#: **100, 0, 0.** Lo mismo pasa con M_2 en su nudo:
M2_en_nudo2 = 100·M_2(0) @@(en su nudo)
M2_en_nudo1 = 100·M_2(-1) @@(en otro nudo)
#: **Entre nudos, ojo:** en ξ = 0.5 los porcentajes son
M1_entre = 100·M_1(1/2) @@(% del nudo 1 en ξ = 0.5)
M2_entre = 100·M_2(1/2) @@(% del nudo 2 en ξ = 0.5)
M3_entre = 100·M_3(1/2) @@(% del nudo 3 en ξ = 0.5)
#: Salen **−12.5 %, 75 % y 37.5 %**. Un peso puede ser negativo entre nudos (no es un error), pero la suma sigue siendo 100 %.
#: **Gráfica**: las tres curvas en porcentaje. En cada nudo (ξ = −1, 0, +1) una sola está en 100 y las otras dos pasan por 0. Fíjate que la azul baja de 0 entre ξ = 0 y ξ = +1.
#fplot(pct_1 = 50·xi·(xi - 1), pct_2 = 100·(1 - xi^2), pct_3 = 50·xi·(xi + 1), suma = 100 + 0·xi, ejex = "coordenada ξ: nudo 1 en -1; nudo 2 en 0; nudo 3 en +1", ejey = "peso de cada nudo en %", [-1 1])

## 9 · En 2D: cuatro esquinas, la misma regla
#: Cuadrilátero de 4 nudos, con ξ y η de −1 a +1. La función de la esquina 1 (ξ = −1, η = −1) es el producto de dos de barra:
Q_1(xi, eta) = (1 - xi)·(1 - eta)/4 @@(esquina 1)
#: En porcentaje, en su esquina, en la esquina vecina, a mitad del lado y en el centro:
Q1_en_su_esquina = 100·Q_1(-1, -1) @@(100 %)
Q1_en_esquina_2 = 100·Q_1(1, -1) @@(0 %)
Q1_mitad_del_lado = 100·Q_1(0, -1) @@(50 %)
Q1_en_el_centro = 100·Q_1(0, 0) @@(25 %)
#: **100, 0, 50 y 25.** En el centro las cuatro esquinas pesan 25 % cada una; a mitad de un lado solo pesan las dos esquinas de ese lado, 50 % y 50 %.
#: **Gráfica** (x = ξ, y = η): la superficie vale 1 (100 %) en su esquina y 0 en las otras tres.
#surf((1-x)*(1-y)/4, [-1 1], [-1 1])

## 10 · Resumen
#: **100 %** — cada función de forma, en su propio nudo.
#: **0 %** — esa misma función, en todos los demás nudos.
#: **Suma 100 %** — en cualquier punto del elemento (partición de la unidad, otra propiedad).
#: Las dos primeras líneas son la regla de Kronecker: N_i(x_j) = δ_ij.
#> Logan §3.2 · la misma regla vale para la barra, la viga cuadrática y el cuadrilátero.
