# La placa MITC4 de Bathe y Dvorkin (1985) paso a paso: el cortante atado en 4 puntos y la matriz K de 12 × 12
#numerico
#: **¿Qué sé?** Un cuadrilátero de placa **gruesa** (Reissner-Mindlin) no rectangular, E, ν, t y κ = 5/6. **¿Qué quiero?** Su rigidez K de 12 × 12 con [w, β_{x}, β_{y}] por nudo (β = pendientes: β_{x} ≈ ∂w/∂x, β_{y} ≈ ∂w/∂y). **¿Qué exijo?** Simetría, 3 modos rígidos sin fuerza, sin mecanismos, patch test de curvatura constante y la misma K que Python (hekatan_struct, `shell_q4_motor._k_flexion` sin modos incompatibles). **¿Qué sale?** La K y las comprobaciones.
#: **La idea en una frase.** El Q4 de Mindlin con integración completa **bloquea** en placa delgada: al flectar aparece un cortante γ = ∂w/∂x − β que no existe (es un error de interpolación) y se come la energía. El MITC4 no toma el cortante de los desplazamientos en cada punto de Gauss: lo **mide en 4 puntos de atadura** (los medios de lado A, B, C, D), donde ese error vale cero, y lo **interpola** desde ahí en componentes **covariantes** (ejes ξ, η del elemento).
#: Referencia: K. J. Bathe y E. N. Dvorkin, *A four-node plate bending element based on Mindlin/Reissner plate theory and a mixed interpolation*, IJNME 21 (1985) 367-383. (Hoja 164: el ShellMITC4 de OpenSees.)

## 1 · Datos
Xn = [0, 0; 4, 0; 3.5, 3; 0.5, 2.5] 'nudos (x, y) antihorarios [m]
E = 30000 'módulo de elasticidad
ν = 0.25 'coeficiente de Poisson
t = 1 'espesor
κ = 5/6 'corrección de cortante
D_b = E*t^3/(12*(1 - ν^2))*[1, ν, 0; ν, 1, 0; 0, 0, (1 - ν)/2] 'momento-curvatura
G_s = κ*E/(2*(1 + ν))*t 'rigidez a cortante κ·G·t

## 2 · El objeto: la placa y los 4 puntos de atadura del cortante
#dibujo("La placa: esquinas con w, βx, βy; en verde los puntos de atadura A, C (miden γξ) y B, D (miden γη) (pasa el cursor)", ud = m, escala = auto, cotas = m, alto = 200)
#  poligono([0, 4, 3.5, 0.5], [0, 0, 3, 2.5], "azul tenue")
#  polilinea([0, 4, 3.5, 0.5, 0], [0, 0, 3, 2.5, 0], "fina")
#  circulo(0, 0, 0.08, "azul")
#  circulo(4, 0, 0.08, "azul")
#  circulo(3.5, 3, 0.08, "azul")
#  circulo(0.5, 2.5, 0.08, "azul")
#  rect(1.92, -0.08, 0.16, 0.16, "verde")
#  rect(1.92, 2.67, 0.16, 0.16, "verde")
#  rect(0.17, 1.17, 0.16, 0.16, "verde")
#  rect(3.67, 1.42, 0.16, 0.16, "verde")
#  texto(2, -0.4, "A", 3.5, "c")
#  texto(2, 3.1, "C", 3.5, "c")
#  texto(-0.15, 1.25, "B", 3.5, "c")
#  texto(4.15, 1.5, "D", 3.5, "c")
#  texto(-0.3, -0.3, "1", 3.5, "c")
#  texto(4.3, -0.3, "2", 3.5, "c")
#  texto(3.8, 3.2, "3", 3.5, "c")
#  texto(0.25, 2.8, "4", 3.5, "c")
#  hover([2, 2, 0.25, 3.75], [0, 2.75, 1.25, 1.5], "punto de atadura: x = {#1:2} m, y = {#2:2} m", [2, 2, 0.25, 3.75], [0, 2.75, 1.25, 1.5])
#fin

## 3 · Símbolos: por qué bloquea el Q4 y por qué el MITC4 no
#: **Flexión pura** de un Q4 en el cuadrado natural: el giro exacto es β_{x} = ξ (lineal, el Q4 lo reproduce) pero w = ξ²/2 no cabe en un bilineal: en los nudos vale ½ en todos y el bilineal da w = ½ constante. El cortante del elemento sale:
γ_Q4 = Simplify{Partial{1/2 @ xi} - xi}
#: Es **−ξ**: un cortante falso, lineal, que con G·t grande frente a D/L² se lleva toda la energía (bloqueo). **Pero vale 0 en ξ = 0**, justo donde están A y C. El MITC4 mide γ_{ξ} solo ahí e interpola en η:
γ_MITC4 = Simplify{(1 - eta)/2*(Partial{1/2 @ xi} - 0) + (1 + eta)/2*(Partial{1/2 @ xi} - 0)}
#: → **0**: sin cortante falso, sin bloqueo. Lo mismo con γ_{η} en B y D.
#: **En un elemento distorsionado** hay que interpolar las componentes **covariantes** γ_{ξ}, γ_{η} (las de los ejes del elemento): **γ_{cov} = J·γ_{cart}** en cada punto de atadura y **γ_{cart} = J⁻¹·γ_{cov}** en el punto de Gauss.
#: **Rigidez:** **K = Σ_{2×2} detJ·(B_{b}ᵀ·D_{b}·B_{b} + κ·G·t·B̄_{s}ᵀ·B̄_{s})**.

## 4 · Números: funciones de (ξ, η)
Ew = [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0] 'columnas de w
Ebx = [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0] 'columnas de βx
Eby = [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1] 'columnas de βy
ex = transpose([1; 0])
ey = transpose([0; 1])
dN_q(xi, eta) = 0.25*[-(1 - eta), (1 - eta), (1 + eta), -(1 + eta); -(1 - xi), -(1 + xi), (1 + xi), (1 - xi)]
NN_q(xi, eta) = transpose([(1 - xi)*(1 - eta); (1 + xi)*(1 - eta); (1 + xi)*(1 + eta); (1 - xi)*(1 + eta)])*0.25
J_q(xi, eta, X) = dN_q(xi, eta)*X
gx_q(xi, eta, X) = ex*inv(J_q(xi, eta, X))*dN_q(xi, eta)
gy_q(xi, eta, X) = ey*inv(J_q(xi, eta, X))*dN_q(xi, eta)
#: **Flexión:** κ = [∂β_{x}/∂x; ∂β_{y}/∂y; ∂β_{x}/∂y + ∂β_{y}/∂x]:
Bb_q(xi, eta, X) = [gx_q(xi, eta, X)*Ebx; gy_q(xi, eta, X)*Eby; gy_q(xi, eta, X)*Ebx + gx_q(xi, eta, X)*Eby]
#: **Cortante cartesiano** (γ_{xz} = ∂w/∂x − β_{x}, γ_{yz} = ∂w/∂y − β_{y}) y **covariante** (J·γ):
sx_q(xi, eta, X) = gx_q(xi, eta, X)*Ew - NN_q(xi, eta)*Ebx
sy_q(xi, eta, X) = gy_q(xi, eta, X)*Ew - NN_q(xi, eta)*Eby
Bs_q(xi, eta, X) = [sx_q(xi, eta, X); sy_q(xi, eta, X)]
Bc_q(xi, eta, X) = J_q(xi, eta, X)*Bs_q(xi, eta, X)
#: **La interpolación MITC4:** γ_{ξ} desde A(0, −1) y C(0, 1), γ_{η} desde B(−1, 0) y D(1, 0); y de vuelta a x, y con J⁻¹ del punto:
cξ_q(xi, eta, X) = (1 - eta)/2*ex*Bc_q(0, -1, X) + (1 + eta)/2*ex*Bc_q(0, 1, X)
cη_q(xi, eta, X) = (1 - xi)/2*ey*Bc_q(-1, 0, X) + (1 + xi)/2*ey*Bc_q(1, 0, X)
Bm_q(xi, eta, X) = inv(J_q(xi, eta, X))*[cξ_q(xi, eta, X); cη_q(xi, eta, X)]

## 5 · Números: K por Gauss 2 × 2
k_q(xi, eta, X) = det(J_q(xi, eta, X))*(transpose(Bb_q(xi, eta, X))*D_b*Bb_q(xi, eta, X) + G_s*transpose(Bm_q(xi, eta, X))*Bm_q(xi, eta, X))
g = 1/sqrt(3)
KM(X) = k_q(-g, -g, X) + k_q(g, -g, X) + k_q(g, g, X) + k_q(-g, g, X)
Ke = KM(Xn) 'rigidez 12 × 12 [w, βx, βy]
k_11 = Ke(1, 1)
k_22 = Ke(2, 2)
k_33 = Ke(3, 3)
k_12 = Ke(1, 2)

## 6 · Comprobaciones
#: **1. Contra Python** (`_k_flexion` con `BENDING_MODOS_INCOMPATIBLES = False`):
d_11 = k_11 - 6412.4749126393
d_22 = k_22 - 10912.0258869017
d_12 = k_12 - 5432.2549297928
#: **2. Simétrica:**
asim = max(max(abs(Ke - transpose(Ke))))
#: **3. Modos rígidos:** w = 1; w = x con β_{x} = 1; w = y con β_{y} = 1:
U_1 = [1; 0; 0; 1; 0; 0; 1; 0; 0; 1; 0; 0]
U_2 = [Xn(1, 1); 1; 0; Xn(2, 1); 1; 0; Xn(3, 1); 1; 0; Xn(4, 1); 1; 0]
U_3 = [Xn(1, 2); 0; 1; Xn(2, 2); 0; 1; Xn(3, 2); 0; 1; Xn(4, 2); 0; 1]
f_1 = norm(Ke*U_1)
f_2 = norm(Ke*U_2)
f_3 = norm(Ke*U_3)
#: **Sin mecanismos:** la torsión w = x·y, β_{x} = y, β_{y} = x sí cuesta energía, y también el reloj de arena de w (+1, −1, +1, −1) con giros nulos:
U_t = [Xn(1, 1)*Xn(1, 2); Xn(1, 2); Xn(1, 1); Xn(2, 1)*Xn(2, 2); Xn(2, 2); Xn(2, 1); Xn(3, 1)*Xn(3, 2); Xn(3, 2); Xn(3, 1); Xn(4, 1)*Xn(4, 2); Xn(4, 2); Xn(4, 1)]
U_h = [1; 0; 0; -1; 0; 0; 1; 0; 0; -1; 0; 0]
E_t = transpose(U_t)*Ke*U_t/2
E_h = transpose(U_h)*Ke*U_h/2
#: **4. Patch test** (4 elementos distorsionados, nudo 5 en (2.3, 1.7)): w = (x² + x·y + y²)/2000 con β = ∇w (curvatura constante, cortante nulo):
Uw(x, y) = [(x^2 + x*y + y^2)/2000; (2*x + y)/2000; (x + 2*y)/2000]
Ue(X) = [Uw(X(1, 1), X(1, 2)); Uw(X(2, 1), X(2, 2)); Uw(X(3, 1), X(3, 2)); Uw(X(4, 1), X(4, 2))]
X_1 = [0, 0; 2, 0; 2.3, 1.7; 0, 1.4]
X_2 = [2, 0; 4, 0; 4, 1.6; 2.3, 1.7]
X_3 = [0, 1.4; 2.3, 1.7; 2, 3; 0, 3]
X_4 = [2.3, 1.7; 4, 1.6; 4, 3; 2, 3]
F_1 = KM(X_1)*Ue(X_1)
F_2 = KM(X_2)*Ue(X_2)
F_3 = KM(X_3)*Ue(X_3)
F_4 = KM(X_4)*Ue(X_4)
R_5 = F_1(7:9, 1) + F_2(10:12, 1) + F_3(4:6, 1) + F_4(1:3, 1) 'fuerza neta en el nudo 5: debe ser 0
r_5 = norm(R_5)

## 7 · Gráficas: el cortante falso del Q4 (3D) y su corte (2D)
#: **3D.** Energía de cortante falsa del Q4 en flexión pura, γ² = ξ², sobre el cuadrado natural: crece hacia los bordes ξ = ±1, donde están los nudos.
#surf(x^2, [-1 1], [-1 1])
#: **2D.** Corte en η = 0: el cortante del Q4, γ = −ξ (recta), contra el del MITC4 (0). Los puntos son las ataduras A y C (ξ = 0), donde los dos coinciden: ahí el Q4 no miente.
#fplot(Q4 = -x, MITC4 = 0*x, puntos = [0 0], [-1 1])

## 8 · Lectura
#: K sale **simétrica**, los **3** modos rígidos no dan fuerzas, la torsión y el reloj de arena **sí** cuestan energía (2 × 2 completo, sin mecanismos), el parche distorsionado queda en **equilibrio** con curvatura constante y la K coincide con Python. Es la flexión que se propone a EasyFEA (issue #41) como `Plate_MITC4_stiffness` (pendiente en el clon).
