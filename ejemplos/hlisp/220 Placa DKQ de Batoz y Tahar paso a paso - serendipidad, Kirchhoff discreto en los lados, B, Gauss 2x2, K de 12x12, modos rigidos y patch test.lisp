# La placa DKQ de Batoz y Tahar (1982) paso a paso: del Kirchhoff discreto a la matriz K de 12 × 12
#numerico
#: **¿Qué sé?** Un cuadrilátero de placa **no rectangular**, E, ν y t. **¿Qué quiero?** Su matriz de rigidez a flexión K (12 × 12, grados [w, θ_{x}, θ_{y}] por nudo, con θ_{x} = ∂w/∂y y θ_{y} = −∂w/∂x). **¿Qué exijo?** Que sea simétrica, que los 3 movimientos de cuerpo rígido no den fuerzas, que un parche de 4 elementos reproduzca una curvatura constante (patch test) y que coincida entrada a entrada con la implementación de Python de Hekatan Struct. **¿Qué sale?** La K y las cuatro comprobaciones.
#: **La idea en una frase.** No se interpola w: se interpolan los **giros** β_{x}, β_{y} con 8 funciones (4 esquinas + 4 medios de lado) y se impone **Kirchhoff (cortante nulo) solo en puntos**: en el medio de cada lado. Así desaparecen los 4 grados de los medios de lado y no puede haber bloqueo por cortante, porque el cortante no existe.
#: Referencia: J.-L. Batoz y M. Ben Tahar, *Evaluation of a new quadrilateral thin plate bending element*, IJNME 18 (1982) 1655-1677, ecs. 20-23.

## 1 · Datos
Xn = [0, 0; 4, 0; 3.5, 3; 0.5, 2.5] 'nudos (x, y) en sentido antihorario [m]
E = 30000 'módulo de elasticidad
ν = 0.25 'coeficiente de Poisson
t = 1 'espesor
D_f = E*t^3/(12*(1 - ν^2)) 'rigidez a flexión D = E t³/(12(1 − ν²))
D_b = D_f*[1, ν, 0; ν, 1, 0; 0, 0, (1 - ν)/2] 'momentos = D_b · curvaturas

## 2 · El objeto: la placa y sus 8 puntos de interpolación de los giros
#dibujo("El cuadrilátero de placa: esquinas 1-4 (w, θx, θy) y medios de lado 5-8 donde se impone Kirchhoff (pasa el cursor)", ud = m, escala = auto, cotas = m, alto = 200)
#  poligono([0, 4, 3.5, 0.5], [0, 0, 3, 2.5], "azul tenue")
#  polilinea([0, 4, 3.5, 0.5, 0], [0, 0, 3, 2.5, 0], "fina")
#  circulo(0, 0, 0.08, "azul")
#  circulo(4, 0, 0.08, "azul")
#  circulo(3.5, 3, 0.08, "azul")
#  circulo(0.5, 2.5, 0.08, "azul")
#  circulo(2, 0, 0.07, "rojo")
#  circulo(3.75, 1.5, 0.07, "rojo")
#  circulo(2, 2.75, 0.07, "rojo")
#  circulo(0.25, 1.25, 0.07, "rojo")
#  texto(-0.3, -0.3, "1", 3.5, "c")
#  texto(4.3, -0.3, "2", 3.5, "c")
#  texto(3.8, 3.2, "3", 3.5, "c")
#  texto(0.2, 2.75, "4", 3.5, "c")
#  texto(2, -0.35, "5", 3.5, "c")
#  texto(4.1, 1.5, "6", 3.5, "c")
#  texto(2, 3.1, "7", 3.5, "c")
#  texto(-0.15, 1.25, "8", 3.5, "c")
#  hover([0, 4, 3.5, 0.5, 2, 3.75, 2, 0.25], [0, 0, 3, 2.5, 0, 1.5, 2.75, 1.25], "punto: x = {#1:2} m, y = {#2:2} m", [0, 4, 3.5, 0.5, 2, 3.75, 2, 0.25], [0, 0, 3, 2.5, 0, 1.5, 2.75, 1.25])
#fin

## 3 · Símbolos: las 8 funciones de los giros
#: **Serendipidad de 8 nudos.** Una esquina y un medio de lado (las otras salen cambiando signos):
N_1 = Expand{(1 - xi)*(1 - eta)*(-xi - eta - 1)/4}
N_5 = Expand{(1 - xi^2)*(1 - eta)/2}
#: **Partición de la unidad** (las 8 suman 1, por eso un giro constante se reproduce):
suma_N = Simplify{(1 - xi)*(1 - eta)*(-xi - eta - 1)/4 + (1 + xi)*(1 - eta)*(xi - eta - 1)/4 + (1 + xi)*(1 + eta)*(xi + eta - 1)/4 + (1 - xi)*(1 + eta)*(-xi + eta - 1)/4 + (1 - xi^2)*(1 - eta)/2 + (1 + xi)*(1 - eta^2)/2 + (1 - xi^2)*(1 + eta)/2 + (1 - xi)*(1 - eta^2)/2}
#: **Derivadas** de la esquina 1 (el motor deriva; abajo se usan ya escritas):
dN1_ξ = Simplify{Partial{(1 - xi)*(1 - eta)*(-xi - eta - 1)/4 @ xi}}
dN1_η = Simplify{Partial{(1 - xi)*(1 - eta)*(-xi - eta - 1)/4 @ eta}}
#: **Kirchhoff discreto en el lado k (de i a j, longitud l).** En su punto medio se exige γ_{sz} = 0, o sea β_{s} = ∂w/∂s, y β_{n} lineal. Despejando, el giro del medio queda en función de w, θ_{x}, θ_{y} de las dos esquinas con cinco coeficientes por lado (Batoz, ec. 20), con x_{ij} = x_{i} − x_{j}:
#: **a_{k} = −x_{ij}/l²**, **b_{k} = ¾·x_{ij}·y_{ij}/l²**, **c_{k} = (¼x_{ij}² − ½y_{ij}²)/l²**, **d_{k} = −y_{ij}/l²**, **e_{k} = (¼y_{ij}² − ½x_{ij}²)/l²**
#: Una identidad que sirve de control (sale −1/4 en cualquier lado):
ce_suma = Simplify{(x^2/4 - y^2/2)/(x^2 + y^2) + (y^2/4 - x^2/2)/(x^2 + y^2)}
#: **El giro β_{x} visto por el w del nudo 1** (ec. 22): mezcla los dos lados que llegan al nudo, el 5 (que sale de 1) y el 8 (que llega a 1):
Hx_w1 = Expand{3/2*(a_5*(1 - xi^2)*(1 - eta)/2 - a_8*(1 - xi)*(1 - eta^2)/2)}
#: Así para los 12 grados: **β_{x} = H_{x}·U**, **β_{y} = H_{y}·U**, y las curvaturas **κ = [∂β_{x}/∂x; ∂β_{y}/∂y; ∂β_{x}/∂y + ∂β_{y}/∂x] = B·U**. La rigidez es **K = ∫ Bᵀ·D_{b}·B dA**; como B es bilineal en ξ, η, **Gauss 2 × 2 es exacto**.

## 4 · Números: los coeficientes de los 4 lados como matrices
#: Diagonal de un vector de 4 y la permutación «nudo siguiente»; con ellas x_{ij} e y_{ij} de los 4 lados salen de una vez:
Dg(v) = [v(1), 0, 0, 0; 0, v(2), 0, 0; 0, 0, v(3), 0; 0, 0, 0, v(4)]
Pm = [0, 1, 0, 0; 0, 0, 1, 0; 0, 0, 0, 1; 1, 0, 0, 0] 'el nudo siguiente
I4 = identity(4)
GX(X) = Dg((I4 - Pm)*X*[1; 0])
GY(X) = Dg((I4 - Pm)*X*[0; 1])
iL(X) = inv(GX(X)*GX(X) + GY(X)*GY(X))
#: **Dónde cae cada coeficiente.** El lado s va del nudo s al s + 1: lo que aporta a un nudo lo resta (o suma) al otro. Estas matrices de 0 y ±1 lo colocan en las columnas w, θ_{x}, θ_{y} de los dos nudos:
Sa = [1, 0, 0, -1, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 1, 0, 0, -1, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0, 0, -1, 0, 0; -1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0] 'columnas w
Sb = [0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0; 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0] 'columnas θx
Sc = [0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1; 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 1] 'columnas θy
Cx = [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1] 'β_x = N_i θy_i en las esquinas
Cy = -[0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0] 'β_y = −N_i θx_i
#: Las ecs. 22-23 de Batoz, de golpe: **M_{x} = a·S_{a} + b·S_{b} − c·S_{c}** y **M_{y} = d·S_{a} + e·S_{b} − b·S_{c}** (cada letra es la diagonal de los 4 lados):
Mx(X) = iL(X)*(-1.5*GX(X)*Sa + 0.75*GX(X)*GY(X)*Sb - (0.25*GX(X)*GX(X) - 0.5*GY(X)*GY(X))*Sc)
My(X) = iL(X)*(-1.5*GY(X)*Sa + (0.25*GY(X)*GY(X) - 0.5*GX(X)*GX(X))*Sb - 0.75*GX(X)*GY(X)*Sc)
Mx_e = Mx(Xn) 'los coeficientes de este elemento, 4 × 12

## 5 · Números: funciones de (ξ, η), Jacobiano y B
#: Derivadas de las 4 esquinas y de los 4 medios (fila 1: ∂/∂ξ; fila 2: ∂/∂η) y del mapeo bilineal:
dNc(xi, eta) = [(1 - eta)*(2*xi + eta)/4, (1 - eta)*(2*xi - eta)/4, (1 + eta)*(2*xi + eta)/4, (1 + eta)*(2*xi - eta)/4; (1 - xi)*(xi + 2*eta)/4, (1 + xi)*(-xi + 2*eta)/4, (1 + xi)*(xi + 2*eta)/4, (1 - xi)*(-xi + 2*eta)/4]
dNs(xi, eta) = [-xi*(1 - eta), (1 - eta^2)/2, -xi*(1 + eta), -(1 - eta^2)/2; -(1 - xi^2)/2, -eta*(1 + xi), (1 - xi^2)/2, -eta*(1 - xi)]
dN4(xi, eta) = 0.25*[-(1 - eta), (1 - eta), (1 + eta), -(1 + eta); -(1 - xi), -(1 + xi), (1 + xi), (1 - xi)]
J_q(xi, eta, X) = dN4(xi, eta)*X
#: Derivadas naturales de H_{x} y H_{y} (2 × 12) y su paso a x, y con J⁻¹:
Hx(xi, eta, X) = dNc(xi, eta)*Cx + dNs(xi, eta)*Mx(X)
Hy(xi, eta, X) = dNc(xi, eta)*Cy + dNs(xi, eta)*My(X)
Gi(xi, eta, X) = inv(J_q(xi, eta, X))
κx_q(xi, eta, X) = transpose([1; 0])*Gi(xi, eta, X)*Hx(xi, eta, X)
κy_q(xi, eta, X) = transpose([0; 1])*Gi(xi, eta, X)*Hy(xi, eta, X)
κxy_q(xi, eta, X) = transpose([0; 1])*Gi(xi, eta, X)*Hx(xi, eta, X) + transpose([1; 0])*Gi(xi, eta, X)*Hy(xi, eta, X)
B_q(xi, eta, X) = [κx_q(xi, eta, X); κy_q(xi, eta, X); κxy_q(xi, eta, X)]
g = 1/sqrt(3) 'punto de Gauss ±1/√3, peso 1
B_g = B_q(g, g, Xn) 'B en un punto de Gauss, 3 × 12
detJ_g = det(J_q(g, g, Xn))

## 6 · Números: K por Gauss 2 × 2
k_q(xi, eta, X) = det(J_q(xi, eta, X))*transpose(B_q(xi, eta, X))*D_b*B_q(xi, eta, X)
KD(X) = k_q(-g, -g, X) + k_q(g, -g, X) + k_q(g, g, X) + k_q(-g, g, X)
Ke = KD(Xn) 'rigidez a flexión 12 × 12, [w, θx, θy] de los 4 nudos
k_11 = Ke(1, 1)
k_22 = Ke(2, 2)
k_33 = Ke(3, 3)
k_12 = Ke(1, 2)

## 7 · Comprobaciones
#: **1. Contra Python** (hekatan_struct, `plate_dkq.k_placa_dkq`, mismo elemento; la tabla completa de 144 entradas está en la bitácora):
d_11 = k_11 - 3143.0173388418 'diferencia en K₁₁
d_22 = k_22 - 4835.6583047216 'diferencia en K₂₂
d_12 = k_12 - 2934.1653174723 'diferencia en K₁₂
#: **2. Simétrica:**
asim = max(max(abs(Ke - transpose(Ke)))) 'debe ser 0
#: **3. Los 3 movimientos de cuerpo rígido** (traslación w = 1; giro w = y con θ_{x} = 1; giro w = x con θ_{y} = −1) no producen fuerzas:
U_1 = [1; 0; 0; 1; 0; 0; 1; 0; 0; 1; 0; 0]
U_2 = [Xn(1, 2); 1; 0; Xn(2, 2); 1; 0; Xn(3, 2); 1; 0; Xn(4, 2); 1; 0]
U_3 = [Xn(1, 1); 0; -1; Xn(2, 1); 0; -1; Xn(3, 1); 0; -1; Xn(4, 1); 0; -1]
f_1 = norm(Ke*U_1) 'debe ser 0
f_2 = norm(Ke*U_2) 'debe ser 0
f_3 = norm(Ke*U_3) 'debe ser 0
#: Un 4.º modo **sí** cuesta energía: la torsión w = x·y (curvatura κ_{xy} constante) da fuerzas distintas de cero, o sea no hay mecanismos:
U_t = [Xn(1, 1)*Xn(1, 2); Xn(1, 1); -Xn(1, 2); Xn(2, 1)*Xn(2, 2); Xn(2, 1); -Xn(2, 2); Xn(3, 1)*Xn(3, 2); Xn(3, 1); -Xn(3, 2); Xn(4, 1)*Xn(4, 2); Xn(4, 1); -Xn(4, 2)]
E_t = transpose(U_t)*Ke*U_t/2 'energía de la torsión, > 0
#: **4. Patch test de 4 elementos distorsionados** (nudo interior 5 en (2.3, 1.7)). En los 9 nudos se impone la superficie de **curvatura constante** w = (x² + x·y + y²)/2000, con θ_{x} = ∂w/∂y y θ_{y} = −∂w/∂x. Si el elemento converge, el nudo interior queda en equilibrio sin carga: la suma de las fuerzas que le dan los 4 elementos es 0.
Uw(x, y) = [(x^2 + x*y + y^2)/2000; (x + 2*y)/2000; -(2*x + y)/2000]
Ue(X) = [Uw(X(1, 1), X(1, 2)); Uw(X(2, 1), X(2, 2)); Uw(X(3, 1), X(3, 2)); Uw(X(4, 1), X(4, 2))]
X_1 = [0, 0; 2, 0; 2.3, 1.7; 0, 1.4] 'elemento 1: nudos 1, 2, 5, 4
X_2 = [2, 0; 4, 0; 4, 1.6; 2.3, 1.7] 'elemento 2: nudos 2, 3, 6, 5
X_3 = [0, 1.4; 2.3, 1.7; 2, 3; 0, 3] 'elemento 3: nudos 4, 5, 8, 7
X_4 = [2.3, 1.7; 4, 1.6; 4, 3; 2, 3] 'elemento 4: nudos 5, 6, 9, 8
F_1 = KD(X_1)*Ue(X_1)
F_2 = KD(X_2)*Ue(X_2)
F_3 = KD(X_3)*Ue(X_3)
F_4 = KD(X_4)*Ue(X_4)
R_5 = F_1(7:9, 1) + F_2(10:12, 1) + F_3(4:6, 1) + F_4(1:3, 1) 'fuerza neta en el nudo 5: debe ser 0
r_5 = norm(R_5)
#dibujo("El parche de 4 elementos distorsionados; el nudo interior 5 (rojo) debe quedar en equilibrio (pasa el cursor)", ud = m, escala = auto, cotas = m, alto = 170)
#  poligono([0, 2, 2.3, 0], [0, 0, 1.7, 1.4], "azul tenue")
#  poligono([2, 4, 4, 2.3], [0, 0, 1.6, 1.7], "verde tenue")
#  poligono([0, 2.3, 2, 0], [1.4, 1.7, 3, 3], "verde tenue")
#  poligono([2.3, 4, 4, 2], [1.7, 1.6, 3, 3], "azul tenue")
#  circulo(2.3, 1.7, 0.09, "rojo")
#  texto(1, 0.7, "1", 3.5, "c")
#  texto(3.1, 0.7, "2", 3.5, "c")
#  texto(1, 2.2, "3", 3.5, "c")
#  texto(3.1, 2.3, "4", 3.5, "c")
#  hover([0, 2, 4, 0, 2.3, 4, 0, 2, 4], [0, 0, 0, 1.4, 1.7, 1.6, 3, 3, 3], "nudo: x = {#1:2} m, y = {#2:2} m", [0, 2, 4, 0, 2.3, 4, 0, 2, 4], [0, 0, 0, 1.4, 1.7, 1.6, 3, 3, 3])
#fin

## 8 · Gráficas: la superficie del patch test (3D) y su corte con los nudos (2D)
#: **3D.** La superficie impuesta w(x, y) sobre el parche, en mm: curvatura constante, el estado que todo elemento de placa debe reproducir exacto.
#surf((x^2 + x*y + y^2)/2, [0 4], [0 3])
#: **2D.** Corte por el borde inferior (y = 0): la parábola exacta y los 3 nudos del parche (x = 0, 2, 4) como puntos. El elemento no interpola w dentro: lo que garantiza son los nudos y los giros.
#fplot(w_exacta = x^2/2, puntos = [0 0; 2 2; 4 8], [0 4])

## 9 · Lectura
#: K sale **simétrica**, los **3** movimientos rígidos no dan fuerzas, la torsión sí cuesta energía, el parche distorsionado queda en **equilibrio** y las entradas coinciden con Python. Es la misma K que se pide a EasyFEA (issue #41): `Plate_DKQ_stiffness` del clon da 1.8·10⁻¹² de diferencia máxima.
