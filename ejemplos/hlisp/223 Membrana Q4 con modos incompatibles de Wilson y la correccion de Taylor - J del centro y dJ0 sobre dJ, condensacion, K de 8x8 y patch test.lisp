# La membrana Q4 con modos incompatibles (Wilson 1973) y la corrección de Taylor, Beresford y Wilson (1976): K de 8 × 8 y el patch test
#numerico
#: **¿Qué sé?** Un cuadrilátero de membrana no rectangular, E, ν, t. **¿Qué quiero?** Su rigidez K de 8 × 8 ([u, v] por nudo) mejorada con **2 modos incompatibles** por dirección que se condensan. **¿Qué exijo?** Simetría, 3 modos rígidos sin fuerza, que flecte en su plano mucho mejor que el Q4, y **que pase el patch test en malla distorsionada**. **¿Qué sale?** La K, las comprobaciones y la razón de cada una de las dos mitades de la corrección de Taylor.
#: **La idea en una frase.** El Q4 bilineal no puede curvarse: al flectar en su plano aparece un cortante falso y sale demasiado rígido. Wilson le agrega desplazamientos internos **α₁(1 − ξ²)** y **α₂(1 − η²)**, que sí se curvan; como no son continuos entre elementos («incompatibles») se eliminan dentro del elemento. Para que en un elemento **distorsionado** el parche siga dando tensión constante, Taylor, Beresford y Wilson piden dos cosas: derivar los modos con el **Jacobiano del centro J₀** y **escalar por detJ₀/detJ**, de modo que **∫ B_{α} dA = 0**.
#: Referencias: E. L. Wilson, R. L. Taylor, W. P. Doherty, J. Ghaboussi, *Incompatible displacement models*, en Numerical and Computer Methods in Structural Mechanics (1973) 43-57; R. L. Taylor, P. J. Beresford, E. L. Wilson, *A non-conforming element for stress analysis*, IJNME 10 (1976) 1211-1219.

## 1 · Datos
Xn = [0, 0; 4, 0; 3.5, 3; 0.5, 2.5] 'nudos (x, y) antihorarios [m]
E = 30000 'módulo de elasticidad
ν = 0.25 'coeficiente de Poisson
t = 1 'espesor
D_m = E*t/(1 - ν^2)*[1, ν, 0; ν, 1, 0; 0, 0, (1 - ν)/2] 'tensión plana, con el espesor

## 2 · El objeto: la membrana y sus modos internos
#dibujo("La membrana Q4: 4 nudos con u, v; los modos internos curvan los lados (en rojo) y se eliminan dentro del elemento (pasa el cursor)", ud = m, escala = auto, cotas = m, alto = 200)
#  poligono([0, 4, 3.5, 0.5], [0, 0, 3, 2.5], "azul tenue")
#  polilinea([0, 4, 3.5, 0.5, 0], [0, 0, 3, 2.5, 0], "fina")
#  polilinea([0, 1, 2, 3, 4], [0, -0.26, -0.35, -0.26, 0], "rojo")
#  polilinea([0.5, 1.25, 2, 2.75, 3.5], [2.5, 2.42, 2.4, 2.53, 3], "rojo")
#  circulo(0, 0, 0.08, "azul")
#  circulo(4, 0, 0.08, "azul")
#  circulo(3.5, 3, 0.08, "azul")
#  circulo(0.5, 2.5, 0.08, "azul")
#  texto(-0.3, -0.3, "1", 3.5, "c")
#  texto(4.3, -0.3, "2", 3.5, "c")
#  texto(3.8, 3.2, "3", 3.5, "c")
#  texto(0.25, 2.8, "4", 3.5, "c")
#  hover([0, 4, 3.5, 0.5], [0, 0, 3, 2.5], "nudo: x = {#1:2} m, y = {#2:2} m (u, v)", [0, 4, 3.5, 0.5], [0, 0, 3, 2.5])
#fin

## 3 · Símbolos: los modos y la condición del patch test
M_1 = Expand{1 - xi^2}
dM1_ξ = Simplify{Partial{1 - xi^2 @ xi}}
dM2_η = Simplify{Partial{1 - eta^2 @ eta}}
#: **Por qué hace falta ∫ B_{α} dA = 0.** En el patch test el campo exacto es lineal, sus deformaciones son constantes ε₀ y los α deben salir 0. La ecuación de los α es K_{uα}ᵀ·u + K_{αα}·α = 0, con K_{uα}ᵀ·u = ∫ B_{α}ᵀ·D·ε₀ dA = (∫ B_{α} dA)ᵀ·D·ε₀. Solo da α = 0 si **∫ B_{α} dA = 0**. Con J₀ para derivar, ∂M₁/∂x ∝ −2ξ; integrado con detJ constante:
int_J0 = Integral{Integral{-2*xi*d_0 @ xi = -1 : 1} @ eta = -1 : 1}
#: (con detJ = d₀ constante sale 0). Pero dA = detJ·dξ·dη y en un elemento no paralelogramo **detJ varía** (es lineal, d₀ + d₁ξ + d₂η):
int_J = Integral{Integral{-2*xi*(d_0 + d_1*xi + d_2*eta) @ xi = -1 : 1} @ eta = -1 : 1}
#: ≠ 0 en cuanto d₁ ≠ 0. Con J₀ fijo para derivar **y** el factor detJ₀/detJ, lo que se integra es (∂M/∂ξ)·detJ₀, que vuelve a dar 0.
#: **Rigidez:** **K₁₂ = Σ_{2×2} detJ·Bᵀ·D·B** con B de 3 × 12 (8 nudos + 4 α) y **K = K_{uu} − K_{uα}·K_{αα}⁻¹·K_{uα}ᵀ**.

## 4 · Números: funciones de (ξ, η)
Eu = [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0] 'columnas de u
Ev = [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0] 'columnas de v
Ax = [0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0] 'α de u (modos 1 y 2)
Ay = [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1] 'α de v (modos 1 y 2)
ex = transpose([1; 0])
ey = transpose([0; 1])
dN_q(xi, eta) = 0.25*[-(1 - eta), (1 - eta), (1 + eta), -(1 + eta); -(1 - xi), -(1 + xi), (1 + xi), (1 - xi)]
J_q(xi, eta, X) = dN_q(xi, eta)*X
gx_q(xi, eta, X) = ex*inv(J_q(xi, eta, X))*dN_q(xi, eta)
gy_q(xi, eta, X) = ey*inv(J_q(xi, eta, X))*dN_q(xi, eta)
#: **Derivadas de los modos** (columna k = modo k; fila 1 = ∂/∂x, fila 2 = ∂/∂y): con J₀ **y** el factor detJ₀/detJ (m_q), o solo con J₀ (m0_q, la mitad de la corrección):
m_q(xi, eta, X) = det(J_q(0, 0, X))/det(J_q(xi, eta, X))*inv(J_q(0, 0, X))*[-2*xi, 0; 0, -2*eta]
m0_q(xi, eta, X) = inv(J_q(0, 0, X))*[-2*xi, 0; 0, -2*eta]
Bx_q(xi, eta, X) = gx_q(xi, eta, X)*Eu + ex*m_q(xi, eta, X)*Ax
By_q(xi, eta, X) = gy_q(xi, eta, X)*Ev + ey*m_q(xi, eta, X)*Ay
Bg_q(xi, eta, X) = gy_q(xi, eta, X)*Eu + gx_q(xi, eta, X)*Ev + ey*m_q(xi, eta, X)*Ax + ex*m_q(xi, eta, X)*Ay
B_q(xi, eta, X) = [Bx_q(xi, eta, X); By_q(xi, eta, X); Bg_q(xi, eta, X)]
Cx_q(xi, eta, X) = gx_q(xi, eta, X)*Eu + ex*m0_q(xi, eta, X)*Ax
Cy_q(xi, eta, X) = gy_q(xi, eta, X)*Ev + ey*m0_q(xi, eta, X)*Ay
Cg_q(xi, eta, X) = gy_q(xi, eta, X)*Eu + gx_q(xi, eta, X)*Ev + ey*m0_q(xi, eta, X)*Ax + ex*m0_q(xi, eta, X)*Ay
C_q(xi, eta, X) = [Cx_q(xi, eta, X); Cy_q(xi, eta, X); Cg_q(xi, eta, X)]

## 5 · Números: Gauss 2 × 2 y condensación
k_q(xi, eta, X) = det(J_q(xi, eta, X))*transpose(B_q(xi, eta, X))*D_m*B_q(xi, eta, X)
c_q(xi, eta, X) = det(J_q(xi, eta, X))*transpose(C_q(xi, eta, X))*D_m*C_q(xi, eta, X)
g = 1/sqrt(3)
K12(X) = k_q(-g, -g, X) + k_q(g, -g, X) + k_q(g, g, X) + k_q(-g, g, X)
C12(X) = c_q(-g, -g, X) + c_q(g, -g, X) + c_q(g, g, X) + c_q(-g, g, X)
K_12 = K12(Xn) '12 × 12 con los 4 α
Ke = K_12(1:8, 1:8) - K_12(1:8, 9:12)*inv(K_12(9:12, 9:12))*K_12(9:12, 1:8) 'rigidez 8 × 8 [u, v]
k_11 = Ke(1, 1)
k_22 = Ke(2, 2)
k_33 = Ke(3, 3)
k_12 = Ke(1, 2)
#: **∫ B_{α} dA** (suma de Gauss de detJ·B en las columnas α): con la corrección completa sale 0:
IB = det(J_q(-g, -g, Xn))*B_q(-g, -g, Xn) + det(J_q(g, -g, Xn))*B_q(g, -g, Xn) + det(J_q(g, g, Xn))*B_q(g, g, Xn) + det(J_q(-g, g, Xn))*B_q(-g, g, Xn)
IBa = norm(IB(1:3, 9:12)) 'debe ser 0
IC = det(J_q(-g, -g, Xn))*C_q(-g, -g, Xn) + det(J_q(g, -g, Xn))*C_q(g, -g, Xn) + det(J_q(g, g, Xn))*C_q(g, g, Xn) + det(J_q(-g, g, Xn))*C_q(-g, g, Xn)
ICa = norm(IC(1:3, 9:12)) 'solo con J₀: NO es 0

## 6 · Comprobaciones
#: **1. Contra la referencia** (`k_elemento_referencia.py`, `q4w`, con detJ₀/detJ):
d_11 = k_11 - 10827.7069218469
d_22 = k_22 - 15109.5550394981
d_12 = k_12 - 4680.7330232483
#: **2. Simétrica:**
asim = max(max(abs(Ke - transpose(Ke))))
#: **3. Modos rígidos** (u = 1; v = 1; giro u = −y, v = x):
U_x = [1; 0; 1; 0; 1; 0; 1; 0]
U_y = [0; 1; 0; 1; 0; 1; 0; 1]
U_r = [-Xn(1, 2); Xn(1, 1); -Xn(2, 2); Xn(2, 1); -Xn(3, 2); Xn(3, 1); -Xn(4, 2); Xn(4, 1)]
f_x = norm(Ke*U_x)
f_y = norm(Ke*U_y)
f_r = norm(Ke*U_r)
#: **4. Flexión en su plano** (u = x·y, v = −x²/2, la viga en flexión pura): energía del Q4 puro (K_{uu}, sin α) frente al de modos incompatibles. Si el cociente pasa de 1, el Q4 bloquea:
U_b = [Xn(1, 1)*Xn(1, 2); -Xn(1, 1)^2/2; Xn(2, 1)*Xn(2, 2); -Xn(2, 1)^2/2; Xn(3, 1)*Xn(3, 2); -Xn(3, 1)^2/2; Xn(4, 1)*Xn(4, 2); -Xn(4, 1)^2/2]
E_Q4 = transpose(U_b)*K_12(1:8, 1:8)*U_b/2
E_Q6 = transpose(U_b)*Ke*U_b/2
#: **5. Patch test** (4 elementos distorsionados, nudo 5 en (2.3, 1.7)): u = (2x + y)/1000, v = (x + 3y)/1000:
Uf(x, y) = [(2*x + y)/1000; (x + 3*y)/1000]
Ue(X) = [Uf(X(1, 1), X(1, 2)); Uf(X(2, 1), X(2, 2)); Uf(X(3, 1), X(3, 2)); Uf(X(4, 1), X(4, 2))]
X_1 = [0, 0; 2, 0; 2.3, 1.7; 0, 1.4]
X_2 = [2, 0; 4, 0; 4, 1.6; 2.3, 1.7]
X_3 = [0, 1.4; 2.3, 1.7; 2, 3; 0, 3]
X_4 = [2.3, 1.7; 4, 1.6; 4, 3; 2, 3]
Q_1 = K12(X_1)
Q_2 = K12(X_2)
Q_3 = K12(X_3)
Q_4 = K12(X_4)
F_1 = (Q_1(1:8, 1:8) - Q_1(1:8, 9:12)*inv(Q_1(9:12, 9:12))*Q_1(9:12, 1:8))*Ue(X_1)
F_2 = (Q_2(1:8, 1:8) - Q_2(1:8, 9:12)*inv(Q_2(9:12, 9:12))*Q_2(9:12, 1:8))*Ue(X_2)
F_3 = (Q_3(1:8, 1:8) - Q_3(1:8, 9:12)*inv(Q_3(9:12, 9:12))*Q_3(9:12, 1:8))*Ue(X_3)
F_4 = (Q_4(1:8, 1:8) - Q_4(1:8, 9:12)*inv(Q_4(9:12, 9:12))*Q_4(9:12, 1:8))*Ue(X_4)
R_5 = F_1(5:6, 1) + F_2(7:8, 1) + F_3(3:4, 1) + F_4(1:2, 1) 'con la corrección completa: 0
r_5 = norm(R_5)
#: **El mismo parche solo con J₀** (la mitad de la corrección): el nudo 5 **no** queda en equilibrio:
P_1 = C12(X_1)
P_2 = C12(X_2)
P_3 = C12(X_3)
P_4 = C12(X_4)
G_1 = (P_1(1:8, 1:8) - P_1(1:8, 9:12)*inv(P_1(9:12, 9:12))*P_1(9:12, 1:8))*Ue(X_1)
G_2 = (P_2(1:8, 1:8) - P_2(1:8, 9:12)*inv(P_2(9:12, 9:12))*P_2(9:12, 1:8))*Ue(X_2)
G_3 = (P_3(1:8, 1:8) - P_3(1:8, 9:12)*inv(P_3(9:12, 9:12))*P_3(9:12, 1:8))*Ue(X_3)
G_4 = (P_4(1:8, 1:8) - P_4(1:8, 9:12)*inv(P_4(9:12, 9:12))*P_4(9:12, 1:8))*Ue(X_4)
S_5 = G_1(5:6, 1) + G_2(7:8, 1) + G_3(3:4, 1) + G_4(1:2, 1) 'solo J₀: ≠ 0
s_5 = norm(S_5)

## 7 · Gráficas: el modo incompatible (3D) y la abertura en el lado (2D)
#: **3D.** El modo α₁·(1 − ξ²): el elemento se curva como una viga. Es cero en los lados ξ = ±1 pero **no** en los lados η = ±1.
#surf(1 - x^2, [-1 1], [-1 1])
#: **2D.** A lo largo del lado η = 1 el modo vale 1 − ξ² (curva) y el vecino tiene su propio α: ahí se abre una rendija (por eso «incompatible»). En las esquinas (puntos) vale 0 y la malla sigue unida en los nudos.
#fplot(modo_en_el_lado = 1 - x^2, puntos = [-1 0; 1 0], [-1 1])

## 8 · Lectura
#: K sale **simétrica**, los **3** modos rígidos no dan fuerzas, en flexión en su plano el Q4 puro guarda **más** energía (bloquea) y el de modos incompatibles no, y el parche distorsionado queda en **equilibrio solo con la corrección completa**: derivar con J₀ no basta, también hace falta **detJ₀/detJ**. Es la membrana que se propone a EasyFEA (issue #41); la versión de Hekatan Struct (`shell_q4_motor._k_membrana`) solo tiene la primera mitad y no pasa este parche.
