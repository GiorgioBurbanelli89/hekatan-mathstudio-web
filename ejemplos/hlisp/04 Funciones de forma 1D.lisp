# Funciones de forma 1D — qué son y de dónde salen
#: Explicado desde cero y **deducido por el motor** (no te las doy hechas: se calculan). Las ecuaciones llevan su número a la derecha, como en el libro.
#> Fuente: D. Logan, *A First Course in the Finite Element Method*, 6ª ed., §3.2 (elemento barra).

## 1 · La pregunta que responden
#: Tienes una barra con dos extremos: el **nudo 1** (en x=0) y el **nudo 2** (en x=L). Conoces el desplazamiento en cada extremo: {u_1} y {u_2}. La pregunta: ¿cuánto vale el desplazamiento **en el medio**, u(x)?
#: La **función de forma** N_i es el **peso** con que el nudo i aporta a cada punto. Interpolar = repartir el valor de los nudos a lo largo del elemento.

## 2 · La deducción de Logan, paso a paso
#: **Hipótesis 1 — el desplazamiento varía lineal dentro de la barra.**
#: **Qué se supone:** que entre los dos nudos u(x) es una recta. No sale de la física: es una elección.
#: **Por qué esa y no otra:** el elemento tiene 2 nudos, o sea 2 datos (u_1 y u_2). Con 2 datos solo se pueden fijar 2 constantes, y el polinomio con 2 constantes es la recta a_1 + a_2·x.
#: **Qué implica:** la deformación ε = du/dx = a_2 es la misma en toda la barra. Es exacto si la fuerza axial es constante; si hay carga repartida a lo largo, es una aproximación que mejora con más elementos.
u(x) = a_1 + a_2·x @@(Logan 3.2.1)
#: **Gráfica de la hipótesis** (ejemplo con L = 1, u_1 = 1, u_2 = 3): una recta, la forma más simple que puede unir dos valores.
#: **Cómo leerla:** el eje horizontal es la posición x en la barra y el vertical el desplazamiento. Arranca en 1 (el nudo 1), termina en 3 (el nudo 2) y en el medio, x = 0.5, vale 2: justo el promedio.
#fplot(u = 1 + 2·x, [0 1])
#: **Paso: obligar a la recta a pasar por los nudos.** Son 2 ecuaciones (una por nudo) con 2 incógnitas (a_1 y a_2). Lo evalúo en los dos nudos y despejo:
u(0) = u_1 = a_1 @@(Logan 3.2.3)
u(L) = u_2 = a_2·L + a_1 @@(Logan 3.2.4)
a_2 = (u_2 - u_1)/L @@(Logan 3.2.5)
#: **Qué significan las constantes:** a_1 es el desplazamiento del nudo 1 (la altura donde arranca la recta) y a_2 es la pendiente: cuánto se alarga la barra por unidad de longitud, es decir, la deformación ε.
#: **Gráfica**: con a_1 = u_1 = 1 y a_2 = (3 − 1)/1 = 2 la recta pasa por los dos nudos: vale 1 en x = 0 y 3 en x = L = 1. La línea horizontal es a_1; lo que la recta sube por encima de ella es a_2·x.
#fplot(u = 1 + 2·x, a_1 = 1 + 0·x, [0 1])
#: Sustituyo a_1, a_2 en u(x) y **reagrupo por u_1 y u_2**. El motor hace el álgebra:
u = Expand{(1 - x/L)·u_1 + (x/L)·u_2} @@(Logan 3.2.6)
#: **Por qué reagrupar:** a_1 y a_2 no dicen nada al ingeniero; u_1 y u_2 sí (son lo que se mueve cada extremo). Al reagrupar, u(x) queda escrito como «tanto del nudo 1 + tanto del nudo 2».
#: **Gráfica**: lo que aporta cada nudo y su suma. El aporte del nudo 1 se apaga hacia la derecha, el del nudo 2 crece, y sumados dan la misma recta u(x).
#: **Compruébalo en un punto:** en x = 0.25 el nudo 1 aporta (1 − 0.25)·1 = 0.75 y el nudo 2 aporta 0.25·3 = 0.75; suman 1.5, que es lo que marca la recta u ahí.
#fplot(aporte_1 = (1 - x)·1, aporte_2 = x·3, u = 1 + 2·x, [0 1])
#: Los pesos que multiplican a cada nudo **son** las funciones de forma:
N_1(x) = 1 - x/L @@(Logan 3.2.9)
N_2(x) = x/L @@(Logan 3.2.9)
#: **Gráfica** (L = 1): N_1 baja de 1 a 0 y N_2 sube de 0 a 1.
#: **Cómo leerla:** a un cuarto de la barra (x = 0.25) N_1 = 0.75 y N_2 = 0.25: ese punto «pertenece» 75 % al nudo 1 y 25 % al nudo 2. En el medio cada una vale 0.5.
#fplot(N_1 = 1 - x, N_2 = x, [0 1])
#: El motor lo confirma en el punto medio, x = L/2:
en_medio = N_1(L/2) @@(N_1 en el centro)

## 3 · Las 3 propiedades que SIEMPRE cumplen (las verifica el motor)
#: **Propiedad (a) — valen 1 en su nudo y 0 en el otro** (delta de Kronecker).
#: **Para qué sirve:** garantiza que al poner x en un nudo, u(x) devuelve exactamente el valor de ese nudo y nada del otro.
en_nudo1 = N_1(0) @@(N_1 en el nudo 1)
en_nudo2 = N_1(L) @@(N_1 en el nudo 2)
#: N_1 da **1** y **0**; por eso cada nudo controla su propio valor y no molesta al otro.
#: **Gráfica**: N_1 sola. Mira sus extremos: 1 en el nudo 1 (x = 0) y 0 en el nudo 2 (x = 1).
#fplot(N_1 = 1 - x, [0 1])
#: **Propiedad (b) — suman 1 en todo punto** (partición de la unidad).
#: **Para qué sirve:** los pesos reparten el 100 %: ni sobra ni falta. Si sumaran 1.1 en algún punto, el elemento inventaría desplazamiento ahí.
particion = Simplify{N_1(x) + N_2(x)} @@(partición de la unidad)
#: **Gráfica**: la suma es la línea horizontal en 1, en todo el elemento.
#fplot(N_1 = 1 - x, N_2 = x, suma = 1 + 0·x, [0 1])
#: **Propiedad (c) — movimiento de cuerpo rígido.** Consecuencia física de (b): si los dos nudos valen lo mismo (u_1=u_2=c), el elemento se mueve **rígido** sin deformarse:
cuerpo_rigido = Expand{(1 - x/L)·5 + (x/L)·5} @@(u_1=u_2=5 → u=5)
#: Da **5** (constante, sin x). Sin esta propiedad el elemento fallaría el patch test.
#: **Gráfica**: con u_1 = u_2 = 5 el desplazamiento es una línea plana: la barra se traslada entera y no se estira.
#: **Cómo leerla:** los dos aportes son rectas inclinadas (una baja de 5 a 0, la otra sube de 0 a 5), pero su suma es horizontal. Pendiente cero = deformación cero = ninguna tensión, como debe ser en una barra que solo se traslada.
#fplot(u = 5 + 0·x, aporte_1 = (1 - x)·5, aporte_2 = x·5, [0 1])

## 4 · La coordenada natural ξ (la que usarás en 2D)
#: **Hipótesis 2 — todo elemento se puede llevar a un elemento maestro.**
#: **Qué se supone:** que la barra real, mida lo que mida, es la imagen de una barra patrón que va de ξ = −1 a ξ = +1, con el cambio de variable x = L·(1 + ξ)/2.
#: **Por qué:** así las funciones de forma se escriben una sola vez, sin L, y sirven para cualquier barra. Además, los puntos de integración de Gauss están tabulados justo en el intervalo de −1 a +1.
#: **Gráfica del cambio de variable** (L = 1): una recta que lleva ξ = −1 al nudo 1 (x = 0), ξ = 0 al centro (x = 0.5) y ξ = +1 al nudo 2 (x = 1).
#fplot(x = (1 + xi)/2, [-1 1])
#: Para 2D conviene un elemento **maestro** con ξ de −1 a +1 (nudo 1 en ξ=−1, nudo 2 en ξ=+1). Las mismas funciones, ahora deducidas por **Lagrange**: N_i = producto de (ξ−ξ_j)/(ξ_i−ξ_j) sobre los otros nudos. El motor las saca:
N_1 = Expand{(xi - 1)/(-1 - 1)} @@(Lagrange, nudo ξ=−1)
N_2 = Expand{(xi + 1)/(1 + 1)} @@(Lagrange, nudo ξ=+1)
particion_nat = Simplify{(xi - 1)/(-1 - 1) + (xi + 1)/(1 + 1)} @@(también suman 1)
#: **Gráfica** en el elemento maestro: las mismas dos rectas, ahora de ξ = −1 a ξ = +1, y su suma igual a 1.
#: **Cómo leerla:** es el mismo dibujo de antes estirado al intervalo de −1 a +1. Lo único que cambió es la regla con que se mide la posición, no la física.
#fplot(N_1 = (1 - xi)/2, N_2 = (1 + xi)/2, suma = 1 + 0·xi, [-1 1])

## 5 · La derivada dN/dξ → la deformación
#: La deformación es ε = du/dx. Como u = Σ N_i·u_i, entonces ε depende de las **derivadas** de las N:
dN_1 = Slope{(1 - xi)/2 @ xi} @@(pendiente de N_1)
dN_2 = Slope{(1 + xi)/2 @ xi} @@(pendiente de N_2)
#: Dan **−1/2** y **+1/2**: **constantes**. Por eso la barra lineal tiene deformación (y tensión) **constante** en todo el elemento. En 2D a este tipo se le llama CST.
#: **Gráfica**: las dos pendientes son líneas horizontales, una en −½ y otra en +½.
#fplot(dN_1 = -1/2 + 0·xi, dN_2 = 1/2 + 0·xi, [-1 1])
#: **De ξ a x (regla de la cadena):** como x = L·(1 + ξ)/2, cada unidad de ξ equivale a L/2 de barra, así que dN/dx = (dN/dξ)·(2/L). Queda dN_1/dx = −1/L y dN_2/dx = +1/L.
#: **La deformación:** ε = (dN_1/dx)·u_1 + (dN_2/dx)·u_2 = (u_2 − u_1)/L: lo que se alarga dividido por lo que mide. Con el ejemplo (u_1 = 1, u_2 = 3, L = 1) da ε = 2 en toda la barra.
#: **Gráfica de la deformación del ejemplo**: una línea horizontal en 2. Es la pendiente de la primera gráfica de la hoja.
#fplot(epsilon = 2 + 0·x, [0 1])

## 6 · Dibujadas: las dos rectas
#fplot(N_1 = (1-xi)/2, N_2 = (1+xi)/2, [-1 1])
#: N_1 baja de 1 a 0; N_2 sube de 0 a 1. Se **cruzan en ξ=0**, donde cada una vale ½. Ahí está toda la idea: cada peso manda en su nudo y se desvanece en el otro.

## 7 · Con más nudos: la cuadrática (3 nudos)
#: **Hipótesis 3 — con 3 nudos, el desplazamiento varía como una parábola.**
#: **Qué se supone:** u(ξ) = a_1 + a_2·ξ + a_3·ξ². Ahora hay 3 datos (un valor por nudo), así que se pueden fijar 3 constantes.
#: **Qué se gana:** la deformación ya no es constante sino que varía en línea recta dentro del elemento; hacen falta menos elementos para seguir una carga repartida.
#: Si añades un nudo en el medio (ξ = −1, 0, +1), Lagrange da **parábolas**. El motor las deduce:
M_1 = Expand{(xi - 0)·(xi - 1)/((-1 - 0)·(-1 - 1))} @@(esquina ξ=−1)
M_2 = Expand{(xi + 1)·(xi - 1)/((0 + 1)·(0 - 1))} @@(centro ξ=0)
M_3 = Expand{(xi + 1)·(xi - 0)/((1 + 1)·(1 - 0))} @@(esquina ξ=+1)
particion_cuad = Expand{(xi - 0)·(xi - 1)/2 + (xi + 1)·(xi - 1)/(-1) + (xi + 1)·(xi - 0)/2} @@(suman 1)
#fplot(M_1 = xi·(xi-1)/2, M_2 = 1-xi^2, M_3 = xi·(xi+1)/2, suma = 1 + 0·xi, [-1 1])
#: La del medio (M_2 = 1−ξ²) es una campana que vale 1 en el centro; las de las esquinas valen 1 en su esquina y 0 en los otros dos nudos.
#: **Cómo leerla:** en cada nudo (ξ = −1, 0, +1) una sola curva vale 1 y las otras dos pasan por cero; y en cualquier ξ las tres suman 1 (la línea horizontal).
#: **Gráfica de sus pendientes**: ya no son constantes sino rectas, así que la deformación varía linealmente dentro del elemento.
#fplot(dM_1 = xi - 1/2, dM_2 = -2·xi, dM_3 = xi + 1/2, [-1 1])
#: **Ejemplo comparado:** con valores nodales 1, 2.5 y 3 la parábola es u = M_1·1 + M_2·2.5 + M_3·3 = 2.5 + ξ − ξ²/2. El elemento lineal, que solo conoce los extremos (1 y 3), daría la recta 2 + ξ y en el centro marcaría 2 en vez de 2.5.
#fplot(cuadratica = 2.5 + xi - xi^2/2, lineal = 2 + xi, [-1 1])

## 8 · El puente a 2D (lo que sigue)
#: **Hipótesis 4 — en 2D el desplazamiento se interpola con el producto de dos interpolaciones 1D.**
#: **Qué se supone:** que a lo largo de cualquier línea paralela a un lado el campo varía como en la barra (lineal), en cada dirección por separado.
#: En 2D el elemento maestro es un **cuadrado** con ξ, η ∈ [−1, 1]. La clave: las funciones de forma 2D son el **producto** de dos 1D, una en cada dirección:
N(ξ,η) = N_a(ξ)·N_b(η) @@(producto tensorial)
#: Ejemplo, la esquina (ξ=−1, η=−1):  N = (1−ξ)/2 · (1−η)/2 = ¼(1−ξ)(1−η). Las 4 funciones del cuadrilátero son estos productos. **Por eso entender 1D es entenderlo todo: 2D es 1D × 1D.**
#: **Gráfica** de esa función de esquina (x = ξ, y = η): vale 1 en su esquina y 0 en las otras tres.
#surf((1-x)*(1-y)/4, [-1 1], [-1 1])
#: **Cómo leerla:** sobre cada borde que toca la esquina la superficie baja en línea recta de 1 a 0 (es la N_1 de la barra); sobre los dos bordes opuestos vale 0. Por dentro no es un plano: tiene el término ξ·η, que la tuerce.
#: **Gráfica de la esquina opuesta** (ξ=+1, η=+1): la misma forma, girada. Las cuatro juntas suman 1 en todo el cuadrado.
#surf((1+x)*(1+y)/4, [-1 1], [-1 1])
#> Logan §3.2 · las mismas N valen en la barra, el resorte y (como producto) en el cuadrilátero.
