# Pórtico espacial de dos pisos: de la rigidez de la barra a los desplazamientos y los periodos, contra NumPy, OpenSees y Hekatan Struct
#numerico
#: **La idea.** Un computador solo suma, resta, multiplica y divide. Un pórtico se resuelve con esas cuatro operaciones si cada barra se escribe como una matriz de rigidez, las matrices se suman nudo por nudo y al final se resuelve un sistema de ecuaciones. Esta hoja hace esa cuenta completa en un pórtico de 12 nudos y 16 barras, y la compara con tres programas distintos.
#: Es el ejemplo de comprobación del artículo de Hekatan Struct: las mismas ecuaciones se escribieron en NumPy (Python), en OpenSees y aquí. Unidades: **kN, m, t**.

## 1 · El objeto: el pórtico
#: Un vano de 6 m en X y otro de 4 m en Y, dos pisos de 3 m. Columnas de 0,30 × 0,50 m y vigas de 0,25 × 0,45 m, de hormigón. Las cuatro bases están empotradas.
X_n = [0, 0, 0; 6, 0, 0; 0, 4, 0; 6, 4, 0; 0, 0, 3; 6, 0, 3; 0, 4, 3; 6, 4, 3; 0, 0, 6; 6, 0, 6; 0, 4, 6; 6, 4, 6] @@(coordenadas x, y, z de los 12 nudos, m)
e_n = [1, 5; 2, 6; 3, 7; 4, 8; 5, 6; 7, 8; 5, 7; 6, 8; 5, 9; 6, 10; 7, 11; 8, 12; 9, 10; 11, 12; 9, 11; 10, 12] @@(16 barras: por piso, 4 columnas y 4 vigas)
s_q = zeros(0, 4) @@(sin cáscaras: solo barras)
apoyo_n = [3; 3; 3; 3; 0; 0; 0; 0; 0; 0; 0; 0] @@(3 = empotrado: los 4 nudos de la base)
#hide
sin_diagrama = zeros(16, 2)
#show
#: El pórtico en 3D (arrastra para girar):
#modelo3d(X_n, s_q, e_n, apoyo_n, sin_diagrama)

## 2 · Con letras: la barra con deformación por corte
#: Cada nudo tiene 6 movimientos: 3 desplazamientos y 3 giros. Una barra une 2 nudos, así que su rigidez es de **12×12**. Se arma con cuatro piezas: estirar, torcer y doblar en dos planos.
#: El corte se mide con Φ. Si el área de corte A_s fuera infinita, Φ = 0 y vuelve la viga de Euler–Bernoulli.
Phi(E, I, G, A_s, L) = 12*E*I/(G*A_s*L^2) @@(Φ: cuánto pesa el corte frente a la flexión · ecuación 3 del artículo)
k_f(E, I, L, F) = E*I/(L^3*(1 + F))*[12, 6*L, -12, 6*L; 6*L, (4 + F)*L^2, -6*L, (2 - F)*L^2; -12, -6*L, 12, -6*L; 6*L, (2 - F)*L^2, -6*L, (4 + F)*L^2] @@(flexión en un plano: v_i, θ_i, v_j, θ_j · F = Φ · ecuación 4)
k_a(E, A, L) = E*A/L*[1, -1; -1, 1] @@(axial · ecuación 2)
k_t(G, J, L) = G*J/L*[1, -1; -1, 1] @@(torsión · ecuación 2)

## 3 · Con letras: de los ejes de la barra a los ejes del edificio
#: La matriz se escribe en los ejes de la barra (el 1 va a lo largo). Para sumarla con las demás se gira: K = Tᵀ·k·T, con T = diag(R, R, R, R) (ecuación 5).
#: Columnas: e₁ = Z, e₂ = X, e₃ = Y. Vigas: e₁ a lo largo, e₂ hacia arriba y e₃ = e₁ × e₂. Es la misma regla de SAP2000 y ETABS.

## 4 · Con letras: el sistema y la masa
#: Todas las barras se suman en una sola matriz K (ecuación 11). Se quitan las filas de las bases, que no se mueven, y queda K·u = f (ecuaciones 12 y 13).
#: La masa se concentra en los nudos: **la mitad de cada barra a cada punta** (ecuación 17). Los giros no llevan masa.
m_nudo(rho, A, L) = rho*A*L/2 @@(masa que cada barra le da a cada nudo)

## 5 · Con números (kN, m, t)
E = 25000000 @@(kN/m²)
nu = 0.2
G = E/(2*(1 + nu)) @@(kN/m²)
rho = 2.5 @@(t/m³)
S_e = [0.15, 0.001125, 0.003125, 0.0028173708, 0.125; 0.1125, 0.0005859375, 0.0018984375, 0.001529949405, 0.09375] @@(A, I₂₂, I₃₃, J, A_s · fila 1 = columna 0,30×0,50 · fila 2 = viga 0,25×0,45)
t_e = [1; 1; 1; 1; 2; 2; 2; 2; 1; 1; 1; 1; 2; 2; 2; 2] @@(sección de cada barra)
#: Se arma cada barra (12×12), se gira con T y se suma en la matriz del pórtico (12 nudos × 6 = 72 grados de libertad):
#hide
K = zeros(72, 72)
m_v = zeros(12, 1)
for e = 1:16
  a = e_n(e, 1)
  b = e_n(e, 2)
  s = t_e(e)
  dx = X_n(b, 1) - X_n(a, 1)
  dy = X_n(b, 2) - X_n(a, 2)
  dz = X_n(b, 3) - X_n(a, 3)
  L = sqrt(dx^2 + dy^2 + dz^2)
  A_e = S_e(s, 1)
  I_2 = S_e(s, 2)
  I_3 = S_e(s, 3)
  J_e = S_e(s, 4)
  A_s = S_e(s, 5)
  F_3 = 12*E*I_3/(G*A_s*L^2)
  F_2 = 12*E*I_2/(G*A_s*L^2)
  k = zeros(12, 12)
  k(1, 1) = E*A_e/L
  k(1, 7) = -E*A_e/L
  k(7, 7) = E*A_e/L
  k(4, 4) = G*J_e/L
  k(4, 10) = -G*J_e/L
  k(10, 10) = G*J_e/L
  c3 = E*I_3/(L^3*(1 + F_3))
  k(2, 2) = 12*c3
  k(2, 6) = 6*L*c3
  k(2, 8) = -12*c3
  k(2, 12) = 6*L*c3
  k(6, 6) = (4 + F_3)*L^2*c3
  k(6, 8) = -6*L*c3
  k(6, 12) = (2 - F_3)*L^2*c3
  k(8, 8) = 12*c3
  k(8, 12) = -6*L*c3
  k(12, 12) = (4 + F_3)*L^2*c3
  c2 = E*I_2/(L^3*(1 + F_2))
  k(3, 3) = 12*c2
  k(3, 5) = -6*L*c2
  k(3, 9) = -12*c2
  k(3, 11) = -6*L*c2
  k(5, 5) = (4 + F_2)*L^2*c2
  k(5, 9) = 6*L*c2
  k(5, 11) = (2 - F_2)*L^2*c2
  k(9, 9) = 12*c2
  k(9, 11) = 6*L*c2
  k(11, 11) = (4 + F_2)*L^2*c2
  for r = 1:12
    for q = r + 1:12
      k(q, r) = k(r, q)
    end
  end
  e1x = dx/L
  e1y = dy/L
  e1z = dz/L
  if abs(dz) > 0.5*L
    R = [e1x, e1y, e1z; 1, 0, 0; 0, e1z, -e1y]
    L_l = L
  else
    n3 = sqrt(e1x^2 + e1y^2)
    R = [e1x, e1y, 0; 0, 0, 1; e1y/n3, -e1x/n3, 0]
    L_l = L
  end
  T_r = zeros(12, 12)
  for p = 0:3
    for r = 1:3
      for q = 1:3
        T_r(3*p + r, 3*p + q) = R(r, q)
      end
    end
  end
  k_g = transpose(T_r)*k*T_r
  for r = 1:12
    if r <= 6
      g_r = 6*(a - 1) + r
    else
      g_r = 6*(b - 1) + r - 6
    end
    for q = 1:12
      if q <= 6
        g_q = 6*(a - 1) + q
      else
        g_q = 6*(b - 1) + q - 6
      end
      K(g_r, g_q) = K(g_r, g_q) + k_g(r, q)
    end
  end
  m_v(a) = m_v(a) + rho*A_e*L_l/2
  m_v(b) = m_v(b) + rho*A_e*L_l/2
end
#show
#: Por ejemplo, la columna (L = 3 m) en su eje fuerte:
Phi_col = Phi(E, 0.003125, G, 0.125, 3) @@(Φ de la columna)
k_c1 = k_f(E, 0.003125, 3, Phi_col) @@(la flexión de la columna, con números)
m_5 = m_v(5) @@(t: masa de un nudo del primer piso)
m_9 = m_v(9) @@(t: masa de un nudo de la cubierta)

## 6 · Las cargas y los desplazamientos
#: En cada nudo de los dos pisos, 100 kN hacia abajo. Además, fuerzas horizontales que empujan y tuercen la planta: 20 y 40 kN en X (nudos 5 y 9), 15 y 30 kN en Y (nudos 6 y 10).
#: Las bases son los primeros 24 grados de libertad; los otros 48 son libres. Se resuelve K_ll·u = f_l.
#hide
f_g = zeros(72, 1)
f_g(25) = 20
f_g(27) = -100
f_g(32) = 15
f_g(33) = -100
f_g(39) = -100
f_g(45) = -100
f_g(49) = 40
f_g(51) = -100
f_g(56) = 30
f_g(57) = -100
f_g(63) = -100
f_g(69) = -100
K_ll = zeros(48, 48)
f_l = zeros(48, 1)
for i = 1:48
  f_l(i) = f_g(24 + i)
  for j = 1:48
    K_ll(i, j) = K(24 + i, 24 + j)
  end
end
u_l = inv(K_ll)*f_l
R_z = 0
for b = 1:4
  for j = 1:48
    R_z = R_z + K(6*(b - 1) + 3, 24 + j)*u_l(j)
  end
end
#show
u_x9 = u_l(6*(9 - 5) + 1) @@(m: desplazamiento en X del nudo 9)
u_y10 = u_l(6*(10 - 5) + 2) @@(m: desplazamiento en Y del nudo 10)
u_z12 = u_l(6*(12 - 5) + 3) @@(m: desplazamiento vertical del nudo 12)
R_z @@(kN: suma de las reacciones verticales; debe dar 800)

## 7 · Los periodos: K·φ = ω²·M·φ
#: Los giros no tienen masa, así que se **condensan**: K_c = K_tt − K_tr·K_rr⁻¹·K_rt, solo con las 24 traslaciones (ecuación 18).
#hide
K_tt = zeros(24, 24)
K_tr = zeros(24, 24)
K_rr = zeros(24, 24)
m_t = zeros(24, 1)
for i = 1:8
  for di = 1:3
    for j = 1:8
      for dj = 1:3
        K_tt(3*(i - 1) + di, 3*(j - 1) + dj) = K_ll(6*(i - 1) + di, 6*(j - 1) + dj)
        K_tr(3*(i - 1) + di, 3*(j - 1) + dj) = K_ll(6*(i - 1) + di, 6*(j - 1) + 3 + dj)
        K_rr(3*(i - 1) + di, 3*(j - 1) + dj) = K_ll(6*(i - 1) + 3 + di, 6*(j - 1) + 3 + dj)
      end
    end
    m_t(3*(i - 1) + di) = m_v(4 + i)
  end
end
K_c = K_tt - K_tr*inv(K_rr)*transpose(K_tr)
D_m = zeros(24, 24)
for i = 1:24
  D_m(i, i) = 1/sqrt(m_t(i))
end
A_j = D_m*K_c*D_m
V_j = zeros(24, 24)
for i = 1:24
  V_j(i, i) = 1
end
for barrido = 1:14
  for p = 1:23
    for q = p + 1:24
      if abs(A_j(p, q)) > 1e-12*(abs(A_j(p, p)) + abs(A_j(q, q)))
        th = 0.5*atan2(2*A_j(p, q), A_j(q, q) - A_j(p, p))
        c = cos(th)
        s = sin(th)
        for r = 1:24
          x_p = A_j(r, p)
          x_q = A_j(r, q)
          A_j(r, p) = c*x_p - s*x_q
          A_j(r, q) = s*x_p + c*x_q
        end
        for r = 1:24
          x_p = A_j(p, r)
          x_q = A_j(q, r)
          A_j(p, r) = c*x_p - s*x_q
          A_j(q, r) = s*x_p + c*x_q
        end
        for r = 1:24
          x_p = V_j(r, p)
          x_q = V_j(r, q)
          V_j(r, p) = c*x_p - s*x_q
          V_j(r, q) = s*x_p + c*x_q
        end
      end
    end
  end
end
o_r = zeros(24, 1)
for i = 1:24
  o_r(i) = i
end
for i = 1:23
  for j = i + 1:24
    if A_j(o_r(j), o_r(j)) < A_j(o_r(i), o_r(i))
      t_o = o_r(i)
      o_r(i) = o_r(j)
      o_r(j) = t_o
    end
  end
end
#show
#: Con D = M^(−1/2) el problema queda simétrico, A = D·K_c·D, y sus valores propios son ω². Se sacan con **Jacobi**: giros que anulan uno por uno los términos de fuera de la diagonal.
T_1 = 2*pi/sqrt(A_j(o_r(1), o_r(1))) @@(s · modo 1)
T_2 = 2*pi/sqrt(A_j(o_r(2), o_r(2))) @@(s · modo 2)
T_3 = 2*pi/sqrt(A_j(o_r(3), o_r(3))) @@(s · modo 3)
T_4 = 2*pi/sqrt(A_j(o_r(4), o_r(4))) @@(s · modo 4)

## 8 · Contra NumPy, OpenSees y Hekatan Struct
#: El mismo pórtico se resolvió con un programa de 60 líneas en NumPy, con OpenSees (elemento de viga elástica de Timoshenko) y con Hekatan Struct.
#| Resultado | Esta hoja | NumPy | OpenSees | Hekatan Struct |
#|---|---:|---:|---:|---:|
#| u_x nudo 9 [m] | @{u_x9} | 0.00494741 | 0.00494741 | 0.00494741 |
#| u_y nudo 10 [m] | @{u_y10} | 0.00562532 | 0.00562532 | 0.00562532 |
#| u_z nudo 12 [m] | @{u_z12} | -0.00028163 | -0.00028163 | -0.00028163 |
#| T₁ [s] | @{T_1} | 0.177892 | 0.177892 | 0.177891 |
#| T₂ [s] | @{T_2} | 0.160239 | 0.160239 | 0.160239 |
#| T₃ [s] | @{T_3} | 0.148649 | 0.148649 | 0.148649 |
#| T₄ [s] | @{T_4} | 0.107898 | 0.107898 | 0.107899 |
#: **Lectura.** Los cuatro dan lo mismo. Entre NumPy, OpenSees y Hekatan Struct la mayor diferencia en desplazamientos es de 10⁻¹¹ %. Los periodos de Hekatan Struct cambian en la séptima cifra porque le pone a cada nudo una masa de giro muy pequeña en vez de cero.
#: **Por qué importa.** NumPy y OpenSees son abiertos: cualquiera puede repetir esta cuenta sin un programa comercial.
