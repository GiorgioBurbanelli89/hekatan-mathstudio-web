# Prueba de contacto - dos bloques que se aprietan, resbalan y se despegan, y una varilla que resbala en el hormigón: a mano contra Hekatan CAE
#numerico

## 0 · De dónde se parte
#: **¿Qué sé?** Dos bloques que solo se tocan pueden **empujarse**, pero no **jalarse**. De lado, el rozamiento aguanta hasta μ·N y después resbala.
#: **¿Qué quiero?** Una prueba tan simple que la respuesta salga a mano, para saber si el contacto de un programa dice la verdad.
#: **¿Qué exijo?** Que al apretar la presión salga igual en todos los puntos, que resbale justo en T = μ·N y que al levantar la fuerza sea cero.
#: **¿Qué sale?** Tres números a mano y los mismos tres en Hekatan CAE (pestaña «Prueba de contacto»).

## 1 · El objeto: dos bloques, uno encima de otro
#: Cada bloque mide 200 × 200 × 100 mm y es de acero. El de abajo está fijo. Al de arriba le hago tres cosas, en orden: **1)** lo aprieto 0.05 mm, **2)** lo empujo de lado, **3)** lo levanto.
#dibujo("Dos bloques que solo se tocan (línea roja = superficie de contacto)", ud = mm, escala = auto, cotas = mm, alto = 75)
#  achurado(0, 0, 200, 100, "acero")
#  rect(0, 0, 200, 100, "gruesa")
#  rect(0, 100, 200, 100, "gruesa")
#  linea(0, 100, 200, 100, "gruesa rojo")
#  achurado(-25, -15, 250, 15, "tierra")
#  flecha(100, 265, 100, 204, "azul")
#  texto(112, 245, "1) apretar: N", 2.6, "i")
#  flecha(-70, 150, -4, 150, "rojo")
#  texto(-125, 163, "2) empujar: T", 2.6, "i")
#  flecha(160, 204, 160, 235, "verde")
#  texto(168, 222, "3) levantar", 2.6, "i")
#  cota(0, 0, 200, 0, -35, "200")
#  cota(200, 0, 200, 100, -35, "H = 100")
#  cota(200, 100, 200, 200, -35, "H = 100")
#  hover([100, 100], [100, 200], "{#1:0}", [1, 2], [1, 2])
#fin

## 2 · En símbolos: cuánto aprieta
#: Los dos bloques y el contacto trabajan **en fila**: la misma fuerza N pasa por los tres y los acortamientos se suman. Cada bloque se acorta N·H/(E·A) y el contacto N/(k·A), donde k es la rigidez del contacto:
d_t = Simplify{N*H/(E*A) + N*H/(E*A) + N/(k*A)} 'acortamiento total
#: Igualo ese acortamiento a lo que aprieto, d, y despejo N:
N_s = Despejar{N*(2*H/(E*A) + 1/(k*A)) = d @ N} 'fuerza que aprieta
#: La presión es esa fuerza repartida en el área:
p_s = Simplify{d/(2*H/(E*A) + 1/(k*A))/A} 'presión: no depende del área
#: **Lo que dice la fórmula:** el área desaparece de la presión. Aprieta igual en el centro y en la esquina.

## 3 · Con números
E_s = 200000 'acero [MPa]
H_s = 100 'alto de cada bloque [mm]
A_s = 200*200 'área de contacto [mm²]
k_s = 50000 'rigidez del contacto [N/mm³]
d_s = 0.05 'cuánto aprieto [mm]
m_s = 0.3 'rozamiento μ
#: **1) Apretar:**
N_1 = d_s/(2*H_s/(E_s*A_s) + 1/(k_s*A_s))/1000 'fuerza N [kN]
p_1 = 1000*N_1/A_s 'presión [MPa]
#: **2) Empujar de lado:** el rozamiento aguanta hasta μ·N. Más allá, resbala y la fuerza ya no sube:
T_2 = m_s*N_1 'fuerza T al resbalar [kN]
#: **3) Levantar:** nada los une, así que N = 0 y T = 0.

## 4 · Lo mismo en Hekatan CAE
#: 150 hexaedros y 36 pares de puntos en contacto. Lo calcula en una décima de segundo. Abaqus usa el mismo modelo, con la misma malla:
#tabla("magnitud","a mano:3","Abaqus 2017:3","Hekatan CAE:3")({"Apretar: N [kN]", "Apretar: presión [MPa]", "Resbala a T [kN]", "Levantado: N y T [kN]"}; {1960.784, 49.020, 588.235, 0}; {1960.785, 49.020, 588.235, 0}; {1960.784, 49.020, 588.235, 0})
h_1 = 100*(1960.784314/N_1 - 1) 'diferencia en N [%]
h_2 = 100*(588.235294/T_2 - 1) 'diferencia en T [%]

## 5 · Gráficas
### 5a · La fuerza para que resbale, según μ y cuánto aprieto (3D)
#: El objeto son los mismos dos bloques. Más rozamiento o más apriete piden más fuerza, y crece en proporción a los dos:
#surf(x*y/0.0000255, [0 1], [0 0.1])
#: Eje x: rozamiento μ. Eje y: cuánto aprieto, en mm. Altura: T al resbalar, en kN.

### 5b · El corte con apriete d = 0.05 mm: pega y después resbala (2D)
#: Empujo el bloque de arriba y miro la fuerza T. Sube mientras está **pegado** y se queda plana cuando **resbala**. Los puntos son los pasos de Hekatan CAE y la línea plana es μ·N:
#fplot(mu_N = 588.235 + 0*x, Hekatan = [0, 0; 0.0214, 233.0; 0.0429, 463.4; 0.0643, 587.8; 0.0857, 588.2; 0.1286, 588.2; 0.1714, 588.2; 0.2143, 588.2; 0.2571, 588.2; 0.3, 588.2], [0 0.3])

## 6 · La varilla dentro del hormigón
#: Es la misma idea con otra superficie: el **costado** de la varilla. El hormigón la agarra con una adherencia τ, como un rozamiento, en todo el contorno π·d y en todo el largo L.
#dibujo("Varilla metida en el hormigón: se tira de ella y resbala", ud = mm, escala = auto, cotas = mm, alto = 70)
#  achurado(0, 0, 160, 80, "concreto")
#  rect(0, 0, 160, 80, "gruesa")
#  achurado(72, 0, 16, 125, "acero")
#  rect(72, 0, 16, 125, "gruesa")
#  flecha(80, 127, 80, 165, "rojo")
#  texto(90, 152, "F", 2.8, "i")
#  flecha(64, 60, 64, 25, "azul")
#  flecha(96, 60, 96, 25, "azul")
#  texto(102, 42, "τ", 2.8, "i")
#  cota(160, 0, 160, 80, -25, "L = 80")
#fin
#: **Varilla corta:** casi no se estira, así que resbala toda a la vez y la fuerza es adherencia por superficie:
F_c = Simplify{t*(pi*d*L)} 'fuerza con adherencia t
#: Con f'c = 21 MPa, el fib Model Code 2010 da τ máx = 2.5·√f'c para una varilla corrugada con buena adherencia:
t_m = 2.5*sqrt(21) 'adherencia máxima [MPa]
F_m = t_m*pi*16*80/1000 'fuerza máxima [kN]: varilla de 16 mm metida 80 mm
#: Hekatan CAE da **46.07 kN**.

### 6a · Varilla larga: ya no resbala toda a la vez
#: Si es larga, se estira: arriba resbala más que abajo. Con una adherencia proporcional al deslizamiento, τ = q·u, el equilibrio de un pedacito es E·A·u'' = q·π·d·u. Pruebo con u = C·(e^(λ·x) + e^(−λ·x)), que es un coseno hiperbólico:
u_1 = Derivate{C*(exp(w*x) + exp(-w*x)) @ x} 'primera derivada, con w = λ
u_2 = Derivate{C*w*(exp(w*x) - exp(-w*x)) @ x} 'segunda derivada: vuelve a salir u, por w²
r_e = Simplify{C*w^2*(exp(w*x) + exp(-w*x)) - w^2*C*(exp(w*x) + exp(-w*x))} 'u″ − w²·u = 0: cumple si λ² = q·π·d/(E·A)
#: La fuerza en la boca es E·A·u'(L), y con u(L) = δ queda F = δ·E·A·λ·tanh(λ·L):
A_v = pi*16^2/4 'área de la varilla [mm²]
w_v = sqrt(50*pi*16/(200000*A_v)) 'λ con q = 50 N/mm³ [1/mm]
F_l = 0.5*200000*A_v*w_v*tanh(w_v*600)/1000 'fuerza con δ = 0.5 mm y L = 600 mm [kN]
h_3 = 100*(159.0383/F_l - 1) 'diferencia de Hekatan CAE con 64 tramos [%]
h_4 = 100*(160.6650/F_l - 1) 'con 16 tramos [%]: al afinar la malla, baja

## 7 · Qué queda demostrado
#: El contacto y la adherencia de Hekatan CAE dan la respuesta exacta donde la hay. Con esas **mismas piezas** se calcula el nudo pedestal–columna, que se comparó nudo por nudo con un programa de referencia.
#: **Límite de la prueba:** aquí los bloques son elásticos, con ν = 0, y se mueven poco. No prueba contactos que giren o resbalen mucho.
