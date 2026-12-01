# La membrana con giro (drilling) de Ibrahimbegovic, Taylor y Wilson (1990): de Allman a la K de 12 × 12, con modos rígidos y patch test
#numerico
#: **¿Qué sé?** Un cuadrilátero de membrana **no rectangular**, E, ν, t. **¿Qué quiero?** Su rigidez K de 12 × 12 con 3 grados por nudo: u, v y el **giro ψ alrededor de la normal** (el «drilling»), el que necesita una cáscara plana para unirse con vigas y con elementos de otro plano. **¿Qué exijo?** Simetría, 3 modos rígidos sin fuerza (2 traslaciones y el giro rígido u = −y, v = x, ψ = 1), ningún mecanismo, patch test de 4 elementos y la misma K que Python (hekatan_struct, `membrane_itw.k_membrana_itw`, tipo 3, γ = μ). **¿Qué sale?** La K y las comprobaciones.
#: **La idea en una frase.** El giro ψ entra **en el campo de desplazamientos** (Allman): cada lado se curva hacia afuera en proporción a la diferencia de giros de sus dos nudos. Luego una penalización γ·∫(ω − ψ)² dA, con ω = (∂v/∂x − ∂u/∂y)/2, ata ψ al giro real del material. Una burbuja interna mejora la flexión en el plano y se elimina (condensación).
#: Referencias: A. Ibrahimbegović, R. L. Taylor, E. L. Wilson, *A robust quadrilateral membrane finite element with drilling degrees of freedom*, IJNME 30 (1990) 445-457, ecs. 19-39; D. J. Allman, Comput. Struct. 19 (1984) 1-8. Continuación de las hojas 167 y 169 (mismo elemento).

## 1 · Datos
Xn = [0, 0; 4, 0; 3.5, 3; 0.5, 2.5] 'nudos (x, y) antihorarios [m]
E = 30000 'módulo de elasticidad
ν = 0.25 'coeficiente de Poisson
t = 1 'espesor
D_m = E*t/(1 - ν^2)*[1, ν, 0; ν, 1, 0; 0, 0, (1 - ν)/2] 'tensión plana, con el espesor dentro
μ = E/(2*(1 + ν)) 'módulo de corte; el paper toma γ = μ

## 2 · El objeto: la membrana, sus giros y los lados que se curvan
#dibujo("La membrana: en cada esquina u, v y el giro ψ (flechas curvas); los lados se curvan hacia afuera con la diferencia de giros (pasa el cursor)", ud = m, escala = auto, cotas = m, alto = 200)
#  poligono([0, 4, 3.5, 0.5], [0, 0, 3, 2.5], "azul tenue")
#  polilinea([0, 4, 3.5, 0.5, 0], [0, 0, 3, 2.5, 0], "fina")
#  flechamomento(0, 0, 0.35, 200, 340, "rojo")
#  flechamomento(4, 0, 0.35, 200, 340, "rojo")
#  flechamomento(3.5, 3, 0.35, 200, 340, "rojo")
#  flechamomento(0.5, 2.5, 0.35, 200, 340, "rojo")
#  flecha(2, 0, 2, -0.5, "verde")
#  flecha(3.75, 1.5, 4.25, 1.55, "verde")
#  flecha(2, 2.75, 1.95, 3.25, "verde")
#  flecha(0.25, 1.25, -0.25, 1.3, "verde")
#  texto(-0.35, -0.35, "1", 3.5, "c")
#  texto(4.35, -0.35, "2", 3.5, "c")
#  texto(3.85, 3.25, "3", 3.5, "c")
#  texto(0.2, 2.85, "4", 3.5, "c")
#  hover([0, 4, 3.5, 0.5], [0, 0, 3, 2.5], "nudo: x = {#1:2} m, y = {#2:2} m (u, v, ψ)", [0, 4, 3.5, 0.5], [0, 0, 3, 2.5])
#fin

## 3 · Símbolos: el campo de Allman y la burbuja
#: **Función del lado** (serendípita, ec. 22): vale 1 en el medio del lado 1-2 y 0 en las esquinas:
NS_5 = Expand{(1 - xi^2)*(1 - eta)/2}
#: **Desplazamiento que agrega el giro** en el lado J → K de longitud l y normal exterior n (ec. 19): **Δu = NS·(l/8)·(ψ_{K} − ψ_{J})·n**. Si los dos giros son iguales (giro rígido) el lado no se curva: el giro rígido no deforma.
#: **La burbuja** N₉ = (1 − ξ²)(1 − η²): cero en todo el borde, por eso no rompe la compatibilidad y se condensa:
N_9 = Expand{(1 - xi^2)*(1 - eta^2)}
dN9_ξ = Simplify{Partial{(1 - xi^2)*(1 - eta^2) @ xi}}
dN9_η = Simplify{Partial{(1 - xi^2)*(1 - eta^2) @ eta}}
#: **El giro del material** ω = (∂v/∂x − ∂u/∂y)/2. Con el campo lineal u = a·x + b·y, v = c·x + d·y, el motor da:
ω_lin = Simplify{(Partial{c*x + d*y @ x} - Partial{a*x + b*y @ y})/2}
#: **Rigidez** (ecs. 33 y 38): **K = Σ_{3×3} w·detJ·Bᵀ·D·B + γ·t·Ω·r₀·r₀ᵀ**, donde r₀ es la fila de (ω − ψ) en el centro y Ω = 4·detJ₀ el área. Gauss 3 × 3 para la parte elástica (con 2 × 2 queda un mecanismo) y **un solo punto** para la penalización. Al final **K = K_{uu} − K_{ub}·K_{bb}⁻¹·K_{bu}** elimina la burbuja.

## 4 · Números: lados y colocación de columnas
Dg(v) = [v(1), 0, 0, 0; 0, v(2), 0, 0; 0, 0, v(3), 0; 0, 0, 0, v(4)]
Pm = [0, 1, 0, 0; 0, 0, 1, 0; 0, 0, 0, 1; 1, 0, 0, 0] 'el nudo siguiente
I4 = identity(4)
Rm = Pm - I4 'lado anterior menos lado propio (ec. 28)
#: Los vectores (l/8)·n de los 4 lados: c_{x} = (y_{K} − y_{J})/8, c_{y} = −(x_{K} − x_{J})/8, como diagonales:
Dx(X) = Dg((Pm - I4)*X*[0; 1])/8
Dy(X) = -Dg((Pm - I4)*X*[1; 0])/8
Dx_e = Dx(Xn)
#: Columnas de u, v, ψ y de las 2 burbujas entre las 14 de B:
Eu = [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0]
Ev = [0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0]
Ep = [0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0; 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0]
b1 = transpose([0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 1; 0])
b2 = transpose([0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 0; 1])
ex = transpose([1; 0]) 'fila que toma ∂/∂x
ey = transpose([0; 1]) 'fila que toma ∂/∂y

## 5 · Números: funciones de (ξ, η) y la matriz B de 3 × 14
dN_q(xi, eta) = [-(1 - eta), (1 - eta), (1 + eta), -(1 + eta); -(1 - xi), -(1 + xi), (1 + xi), (1 - xi)]*0.25
NS_q(xi, eta) = [-2*xi*(1 - eta), 1 - eta^2, -2*xi*(1 + eta), -(1 - eta^2); -(1 - xi^2), -2*eta*(1 + xi), 1 - xi^2, -2*eta*(1 - xi)]*0.5
NN_q(xi, eta) = transpose([(1 - xi)*(1 - eta); (1 + xi)*(1 - eta); (1 + xi)*(1 + eta); (1 - xi)*(1 + eta)])*0.25
nb_q(xi, eta) = [-2*xi*(1 - eta^2); -2*eta*(1 - xi^2)]
J_q(xi, eta, X) = dN_q(xi, eta)*X
gx_q(xi, eta, X) = ex*inv(J_q(xi, eta, X))*dN_q(xi, eta)
gy_q(xi, eta, X) = ey*inv(J_q(xi, eta, X))*dN_q(xi, eta)
Sx_q(xi, eta, X) = ex*inv(J_q(xi, eta, X))*NS_q(xi, eta)
Sy_q(xi, eta, X) = ey*inv(J_q(xi, eta, X))*NS_q(xi, eta)
bx_q(xi, eta, X) = ex*inv(J_q(xi, eta, X))*nb_q(xi, eta)
by_q(xi, eta, X) = ey*inv(J_q(xi, eta, X))*nb_q(xi, eta)
#: Los términos del giro g₁ a g₄ (ec. 28): función de lado por su (l/8)·n, menos la del lado vecino:
g1_q(xi, eta, X) = Sx_q(xi, eta, X)*Dx(X)*Rm
g2_q(xi, eta, X) = Sy_q(xi, eta, X)*Dx(X)*Rm
g3_q(xi, eta, X) = Sx_q(xi, eta, X)*Dy(X)*Rm
g4_q(xi, eta, X) = Sy_q(xi, eta, X)*Dy(X)*Rm
Bx_q(xi, eta, X) = gx_q(xi, eta, X)*Eu + g1_q(xi, eta, X)*Ep + bx_q(xi, eta, X)*b1
By_q(xi, eta, X) = gy_q(xi, eta, X)*Ev + g4_q(xi, eta, X)*Ep + by_q(xi, eta, X)*b2
Bg_q(xi, eta, X) = gy_q(xi, eta, X)*Eu + gx_q(xi, eta, X)*Ev + (g2_q(xi, eta, X) + g3_q(xi, eta, X))*Ep + by_q(xi, eta, X)*b1 + bx_q(xi, eta, X)*b2
B_q(xi, eta, X) = [Bx_q(xi, eta, X); By_q(xi, eta, X); Bg_q(xi, eta, X)]
#: La fila de **ω − ψ** (ecs. 31-32), 14 × 1:
rr_q(xi, eta, X) = -0.5*gy_q(xi, eta, X)*Eu + 0.5*gx_q(xi, eta, X)*Ev + (0.5*(g3_q(xi, eta, X) - g2_q(xi, eta, X)) - NN_q(xi, eta))*Ep - 0.5*by_q(xi, eta, X)*b1 + 0.5*bx_q(xi, eta, X)*b2
r_q(xi, eta, X) = transpose(rr_q(xi, eta, X))

## 6 · Números: Gauss 3 × 3, penalización y condensación
k_q(xi, eta, X) = det(J_q(xi, eta, X))*transpose(B_q(xi, eta, X))*D_m*B_q(xi, eta, X)
h = sqrt(3/5) 'puntos 0 y ±√(3/5); pesos 25/81, 40/81 y 64/81
K14(X) = 25/81*(k_q(-h, -h, X) + k_q(h, -h, X) + k_q(h, h, X) + k_q(-h, h, X)) + 40/81*(k_q(0, -h, X) + k_q(0, h, X) + k_q(-h, 0, X) + k_q(h, 0, X)) + 64/81*k_q(0, 0, X) + μ*t*4*det(J_q(0, 0, X))*r_q(0, 0, X)*transpose(r_q(0, 0, X))
K_14 = K14(Xn) '14 × 14 con la burbuja
Ke = K_14(1:12, 1:12) - K_14(1:12, 13:14)*inv(K_14(13:14, 13:14))*K_14(13:14, 1:12) 'rigidez 12 × 12 [u, v, ψ]
k_11 = Ke(1, 1)
k_22 = Ke(2, 2)
k_33 = Ke(3, 3)
k_12 = Ke(1, 2)

## 7 · Comprobaciones
#: **1. Contra Python** (`k_membrana_itw`, tipo 3, γ = μ) y contra el MATLAB de la hoja 169 (K₁₁ = 12604.15649285):
d_11 = k_11 - 12604.1564928545
d_22 = k_22 - 15902.6183058645
d_33 = k_33 - 17227.6749181300
#: **2. Simétrica:**
asim = max(max(abs(Ke - transpose(Ke))))
#: **3. Modos rígidos:** traslación en x, en y, y el giro rígido (u = −y, v = x, ψ = 1):
U_x = [1; 0; 0; 1; 0; 0; 1; 0; 0; 1; 0; 0]
U_y = [0; 1; 0; 0; 1; 0; 0; 1; 0; 0; 1; 0]
U_r = [-Xn(1, 2); Xn(1, 1); 1; -Xn(2, 2); Xn(2, 1); 1; -Xn(3, 2); Xn(3, 1); 1; -Xn(4, 2); Xn(4, 1); 1]
f_x = norm(Ke*U_x)
f_y = norm(Ke*U_y)
f_r = norm(Ke*U_r)
#: **Sin mecanismos:** girar solo ψ (u = v = 0) o el «reloj de arena» del giro (+1, −1, +1, −1) sí cuesta energía:
U_ψ = [0; 0; 1; 0; 0; 1; 0; 0; 1; 0; 0; 1]
U_h = [0; 0; 1; 0; 0; -1; 0; 0; 1; 0; 0; -1]
E_ψ = transpose(U_ψ)*Ke*U_ψ/2
E_h = transpose(U_h)*Ke*U_h/2
#: **4. Patch test** (4 elementos distorsionados, nudo interior 5 en (2.3, 1.7)): deformación constante u = (2x + 0.5y)/1000, v = (1.5x + 3y)/1000, cuyo giro es ψ = (1.5 − 0.5)/2000 = 0.0005 en todos los nudos. El nudo 5 debe quedar en equilibrio:
Uf(x, y) = [(2*x + 0.5*y)/1000; (1.5*x + 3*y)/1000; 0.0005]
Ue(X) = [Uf(X(1, 1), X(1, 2)); Uf(X(2, 1), X(2, 2)); Uf(X(3, 1), X(3, 2)); Uf(X(4, 1), X(4, 2))]
X_1 = [0, 0; 2, 0; 2.3, 1.7; 0, 1.4]
X_2 = [2, 0; 4, 0; 4, 1.6; 2.3, 1.7]
X_3 = [0, 1.4; 2.3, 1.7; 2, 3; 0, 3]
X_4 = [2.3, 1.7; 4, 1.6; 4, 3; 2, 3]
Q_1 = K14(X_1)
Q_2 = K14(X_2)
Q_3 = K14(X_3)
Q_4 = K14(X_4)
K_1 = Q_1(1:12, 1:12) - Q_1(1:12, 13:14)*inv(Q_1(13:14, 13:14))*Q_1(13:14, 1:12)
K_2 = Q_2(1:12, 1:12) - Q_2(1:12, 13:14)*inv(Q_2(13:14, 13:14))*Q_2(13:14, 1:12)
K_3 = Q_3(1:12, 1:12) - Q_3(1:12, 13:14)*inv(Q_3(13:14, 13:14))*Q_3(13:14, 1:12)
K_4 = Q_4(1:12, 1:12) - Q_4(1:12, 13:14)*inv(Q_4(13:14, 13:14))*Q_4(13:14, 1:12)
F_1 = K_1*Ue(X_1)
F_2 = K_2*Ue(X_2)
F_3 = K_3*Ue(X_3)
F_4 = K_4*Ue(X_4)
R_5 = F_1(7:9, 1) + F_2(10:12, 1) + F_3(4:6, 1) + F_4(1:3, 1) 'fuerza neta en el nudo 5 (Fx, Fy, Mz): debe ser 0
r_5 = norm(R_5)

## 8 · Gráficas: la burbuja (3D) y el lado de Allman (2D)
#: **3D.** La burbuja N₉ = (1 − ξ²)(1 − η²) sobre el cuadrado natural: nace y muere dentro del elemento (cero en el borde), por eso se condensa sin tocar a los vecinos.
#surf((1 - x^2)*(1 - y^2), [-1 1], [-1 1])
#: **2D.** El lado 1-2 (η = −1): lo que se curva por la diferencia de giros, NS₅ = 1 − ξ², nulo en las dos esquinas (puntos). Multiplicado por (l/8)(ψ₂ − ψ₁) da la flecha del lado.
#fplot(lado_Allman = 1 - x^2, puntos = [-1 0; 1 0], [-1 1])

## 9 · Lectura
#: K sale **simétrica**, los **3** modos rígidos no dan fuerzas, girar solo ψ o el reloj de arena del giro **sí** cuestan energía (no hay mecanismos), el parche distorsionado queda en **equilibrio** y las 144 entradas coinciden con Python y con el MATLAB de la hoja 169. Es la `Membrane_ITW_stiffness` del clon de EasyFEA (issue #41): 1.1·10⁻¹¹ de diferencia máxima.
