---
marp: true
title: Criptografía - Cifrado simétrico
author: Juan Vera
keywords: criptografía,simétrica,aes,chacha,salsa
paginate: true
footer: '[Inicio](index.html)'
headingDivider: 2
theme: marp-viu
math: mathjax
---

<style>
    /* You can add custom style here. VSCode supports this.
    Other editor might need these custom code in
    the YAML header: section: | */
	/* section header { display: none; } */
	/* section footer { display: none; } */
</style>

<!--
Nota: este tema suelo presentarlo en DOS sesiones, cortando después de ChaCha
-->

# Cifrado simétrico o de clave secreta
<!-- _class: first-slide -->

**AES y ChaCha**

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

# Como decíamos ayer...

Sabemos conseguir **confidencialidad perfecta** que nadie puede descifrar 

Pero implica claves de un solo uso tan grandes como el mensaje: $\|k\|=\|m\|$

Hasta los '70 la criptografía o era "muy imperfecta" o no era "práctica"

A partir de 1976:

- **Criptografía simétrica**: es "casi perfecta" con claves cortas
- **Criptografía asimétrica**: distribución de claves de cualquier tamaño


> Más ejemplos: https://www.cryptomuseum.com/covert/conceal/index.htm

![bg right:40% w:100%](images/historia/cryptomuseum2.jpg)

<!--
La confidencialidad es perfecta en cifrados tipo Vernam si la clave:

- Es perfectamente aleatoria
- Solo se usa una vez
- Es tan larga como el mensaje

Es decir: hay que distribuir claves tan grandes como mensajes de una forma secreta antes de poder distribuir un mensaje. Esto no es práctico.

Hoy veremos como solucionarlo:

- Relajando la confidencialidad perfecta a la confidencialidad computacional
- Usando algoritmos de cifrado simétrico
-->

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Confidencialidad computacional](#4)
1. [Criptogafía simétrica](#15)
1. [Cifrado de flujo](#19)
1. [ChaCha20](#34)
1. [Cifrado de bloque](#44)
1. [Cifrado AES](#52)
1. [Resumen y referencias](#79)

# Confidencialidad computacional
<!-- _class: lead
header: Confidencialidad computacional -->

---
<!-- _class: with-warning -->

**Confidencialidad perfecta** (*perfect secrecy*): un sistema es perfectamente seguro si y solo si para cualquier distribución de probabilidad sobre el espacio de mensajes en claro, y para todos los mensajes en claro y para todos los textos cifrados posibles, la probabilidad condicionada de $m$ dado $c$ y la probabilidad de $m$ coinciden:

$$
P[m|c] = P[m]
$$

Puede demostrarse matemáticamente que es necesario:

- Que la clave sea tan larga como el mensaje
- Que la clave sea totalmente aleatoria
- Que la clave se use solo una vez, y después se descarte

La confidencialidad perfecta no es práctica

<!--
Transparencia recordatorio

Desde que los matemáticos entraron en la criptografía, existen definiciones de todos los términos tan exactas y formales como incomprensibles para un profano

Para este curso, no es necesario aprenderse las formalidades matemáticas, solo saber que existen y qué implica.

Cosas que implica la definición formal:

- Dado un texto cifrado, no conocemos nada de su texto en claro
- Dado un texto cifrado, el mensaje en claro podría ser cualquiera:

Si el cifrado es XHAJSJXXNFHFDOIOJUMNF existe una clave que descifra "ATACADALASOCHOENPUNTO" y otra que descifra "SEHAQUEDADOBUENATARDE", así que un atacante no puede distinguir el mensaje real de todos los mensajes falsos posibles.

Es decir: ni siquiera por fuerza bruta podemos atacar el sistema de cifrado, porque no sabremos si el mensaje que hemos obtenido es el bueno
-->


## Relajando la perfección

<!-- _class: with-success -->

- **Confidencialidad perfecta**: a partir del texto cifrado no es posible deducir ninguna propiedad del texto en claro aunque el atacante tenga **capacidad computacional infinita**
- **Confidencialidad computacional**: a partir del texto cifrado no es posible deducir ninguna propiedad del texto en claro aunque el atacante tenga **capacidad computacional razonable**

![bg right:35% w:80%](images/simetrica/computational-vs-information-theoretic.png)

>  Imagen: Nitin Jain, Birgit Stiller, Imran Khan, Dominique Elser, Christoph Marquardt & Gerd Leuchs (2016) "Attacks on practical quantum key distribution systems (and how to prevent them)". [DOI: 10.1080/00107514.2016.1148333](https://www.tandfonline.com/doi/abs/10.1080/00107514.2016.1148333)

<!--
Como conseguir confidencialidad perfecta es difícil o poco práctico, lo que hacemos es "relajar" los requisitos y definir cuál es nuestro objetivo: la confidencialidad computacional
-->

---


**Seguridad computacional**: un sistema es seguro computacionalmente si cualquier algoritmo probabilístico en tiempo polinomial solo puede romper el algoritmo con probabilidad despreciable (*negligible*) en $n$

Informalmente: un atacante no puede descifrar el mensaje:

- en un tiempo razonable
- con la tecnología actual
- ...probablemente

Con la seguridad computacional hay que definir el objetivo: "quiero un sistema criptográfico que mantenga este mensaje secreto durante los próximos 100 años"

El parámetro $n$ suele estar relacionado con la **longitud en bits de la clave**

<!-- Desde que los matemáticos entraron en la criptografía, existen definiciones de todos los términos tan exactas y formales como incomprensibles para un profano

Lo importante es que relajamos el sistema lo suficiente como para que, por un tiempo determinado, ningún atacante con unos recursos razonables pueda descifrar el mensaje -->

## Ataques de fuerza bruta
<!-- _class: with-success -->

La criptografía computacionalmente segura permite $n \ll \|m\|$

- Es un cifrado práctico: la clave es mucho más pequeña que el mensaje y por tanto es fácil de distribuir
- Pero si es demasiado pequeña, es posible hacer fuerza bruta
- No es criptografía perfecta: en teoría será posible descifrar un mensaje, pero queremos que sea demasiado caro descifrarlo
- **Fortaleza de un sistema criptográfico** (*security strength*): número de operaciones, en bits, que necesita el mejor ataque conocido. Si el mejor ataque es la fuerza bruta, coincide con el tamaño en bits del espacio de claves

Hay que usar una clave lo suficientemente grande como para que no sea posible hacer fuerza bruta pero lo suficientemente pequeña como para que el sistema sea práctico

<!-- Recordad: en el cifrado de Vernam no sabíamos si habíamos encontrado una clave porque, dado un mensaje cifrado, existe una clave que puede dar cualquier mensaje imaginable con la misma longitud que el original

Ahora no sucede así: si al descifrar por fuerza bruta encontramos algo con sentido, con gran probabilidad hemos encontrado la clave y el mensaje es el original
-->

---

![center h:22em](images/generic/hitchhikers_guide.jpg)

<!-- Recordad: los ordenadores mejoran constantemente.

Los algoritmos se diseñan para que, con la tecnología actual, se tarde miles de años en hacer fuerza bruta. Pero la tecnología mejora con el tiempo, y eso también se tiene en cuenta: aunque "se venda" que un cifrado "no puede romperse en miles de años", en realidad eso es relativo a la tecnología actual y el algoritmo tiene una caducidad de unas pocas décadas.

La mejor estrategia puede ser simplemente esperar 20 años para tener un PC que haga esa misma fuerza bruta de forma instantánea

-->

---

La criptografía es una de las ramas más pesimistas de la ciencia. Asume la existencia de adversarios con capacidad ilimitada de ataque, los cuales pueden leer todos tus mensajes, generar información ilegítima o modificar tus claves aleatorias a su antojo.

Curiosamente, también es una de las ramas más optimistas, mostrando cómo incluso en el peor escenario inimaginable el poder de las matemáticas y la algoritmia puede sobreponerse a cualquier dificultad.

[Alfonso Muñoz, Evasión de antivirus y seguridad perimetral usando esteganografía, 2021](https://github.com/mindcrypt/libros/blob/master/Libro%20Estegomalware%20-%20Evasi%C3%B3n%20de%20antivirus%20y%20seguridad%20perimetral%20usando%20esteganograf%C3%ADa%20-%20Dr.%20Alfonso%20Munoz%20-%20mindcrypt%2028-10-2023.pdf)

## Tamaños recomendados de clave
<!-- _class: with-success -->

[El NIST recomienda](https://doi.org/10.6028/NIST.SP.800-57pt1r5) (SP 800-57 parte 1 rev. 5, 2020, sección 5.6.3) una fortaleza mínima de 112 bits: que un atacante tenga que hacer $2^{112}$ pruebas.

Es decir, según el NIST, hasta 2030 las claves simétricas han de tener una longitud mínima de $\|k\|=112$ bits

A partir de 2030, el mínimo pasa a ser $\|k\|=128$ bits

Es decir: con una clave de 128 bits podemos cifrar un mensaje de **cualquier longitud**, y es razonable que nadie pueda descifrarlo en un futuro previsible

En un cifrado simétrico que no esté roto, el tamaño en bits de su clave es igual a su **fortaleza** (con excepciones, como 3DES: clave de 168 bits y fortaleza de 112)

---

![bg left:60%](images/simetrica/clave-recomendada.png)

Diferentes institutos de estandarización recomiendan longitudes diferentes (pero similares)

Observa que las recomendaciones tienen una fecha de caducidad

> <https://www.keylength.com/en/compare/>

<!-- algunos sistemas necesitan claves mucho más largas que la media de claves que tiene que probar un atacante para descifrarlos. Esto sucede en los sistemas asimétricos, por ejemplo. La fortaleza en estos sistemas es menor que la longitud de la clave -->

## Rompiendo algoritmos

Recuerda: definimos que un algoritmo está **criptográficamente roto** si se conoce un ataque más eficiente que la fuerza bruta

Para la criptografía simétrica, buscaremos **algoritmos computacionalmente seguros y que no estén rotos**

Cuando la comunidad criptográfica rompe un algoritmo, se sustituye por otro

... pero es mejor prevenir: los algoritmos caducan y se cambian antes de que estén rotos

---

NIST: *The most important approach is to be flexible; the use of implementations and applications that can most easily be adapted to the cryptographic security offerings and a plan for transitioning to them offer the best solution*

![w:22em center](images/simetrica/nist-usage.png)

La amenaza conocida que puede modificar el calendario es la **computación cuántica** ([tema 10](10-postcuantica.html))

<!-- ¿Qué pasa con la computación cuántica? El cifrado asimétrico se verá más afectado que el simétrico


https://csrc.nist.gov/projects/post-quantum-cryptography

-->

# Criptografía simétrica
<!--
_class: lead
header: 'Criptografia simétrica'
-->

## Criptografía simétrica o de clave secreta (SKC)
<!-- _class: with-info -->

![center w:20em](images/simetrica/simetrica.svg)

- Ventajas: muy rápido
- Desventajas: ¿cómo compartimos la clave?
- Ejemplos actuales: AES, ChaCha
- Ejemplos rotos u obsoletos: RC4, DES, 3DES

Una sola clave cifra y descifra. **Ambas partes tienen que conocer la clave**


<!-- Se llama cifrado simétrico o de clave secreta porque cifrar y descifrar es lo mismo, y con la misma clave, que tiene que permanecer secreta para todas las personas que no estén en la conversación -->

## Criptografía simétrica: tipos

- **Cifrado de flujo**. Heredero de "la idea" *one-time-pad*: el mensaje llega como un flujo de bytes que se cifra según va llegando.
- **Cifrado de bloque**. Heredero de "la tradición" Vigenère: el mensaje se divide en bloques que se cifran por separado


---
<!-- _class: center  with-info -->

Flujo|Bloque
--|--
Muy rápido en software, sin ayuda del hardware|Muy rápido con aceleración por hardware (AES-NI, ARMv8)
Necesita un *nonce* que no se repita|Necesita un modo de operación (y a veces *padding*)
Un error afecta al bit concreto|Un error afecta al bloque entero,
Relativamente reciente|Estandarizados desde hace décadas
RC4, **ChaCha20**|3DES, **AES**

En la práctica, la diferencia se difumina: AES-CTR puede usarse como algoritmo de flujo, y ChaCha20-Poly1305 usa bloques.

> https://crypto.stackexchange.com/questions/101184/why-block-ciphers


<!--
Nosotros veremos en detalle los algoritmos ChaCha20 y AES, que son los dos más utilizados actualmente. Un cifrado de bloque en modo CTR, que veremos al final, se comporta como un cifrado de flujo

En realidad los algoritmos de flujo y de bloque sirven para los mismo así que, ¿por qué tenemos dos familias? Por razones históricas: los criptógrafos encontraron antes algoritmos de bloque seguros que algoritmos de flujo, así que su implementación y soporte software/hardware tiene años de ventaja con respecto a los algoritmos de flujo
-->

# Cifrado de flujo
<!-- _class: lead
header: Cifrado de flujo -->

---
<!-- _class: center -->

Es una implementación práctica de *one-time-pad* (cifrado perfecto, Vernam)

Recuerda: para cifrado perfecto necesitábamos una clave tan larga como el mensaje

$$\|k\|=\|m\|$$

Para después hacer:

$$c=e(k,m) = k \oplus m$$

---
<!-- _class: center -->

En cifrado de flujo lo que haremos es generar una $k_{\text{generada}}$

$\|k_{\text{generada}}\| = \|m\|$

...a partir de una clave $k$ de longitud corta...

$k \overset{PRNG}{\longrightarrow} k_{\text{generada}}$

para después hacer:

$c = k_{\text{generada}} \oplus m$

## Generadores de números aleatorios

La función *PRNG* (*Pseudo Random Number Generator*) es un generador de bits que tiene como entrada una **semilla** (que será la clave de cifrado $k$) y tiene como salida el flujo de bits que aplicaremos sobre el mensaje para cifrarlo con *XOR*

La velocidad del cifrado depende totalmente de la velocidad del PRNG, porque el XOR es instantáneo

![bg right:50%](images/simetrica/6sided_dice.jpg)

---

![bg left:50%](images/historia/Lorenz-SZ42-2.jpg)

La seguridad del cifrado depende del generador PRNG utilizado...

...**y de que nunca se envíen dos mensajes cifrados con la misma clave**

(vamos a repetir esto muchas veces en el curso)

[Lorenz SZ](https://en.wikipedia.org/wiki/Lorenz_cipher#Cryptanalysis) fue una máquina alemana de cifrado de flujo. En agosto de 1941 un operador reenvió casi el mismo mensaje con la misma clave: los británicos recuperaron el flujo de clave y, a partir de él, dedujeron cómo funcionaba la máquina.

## Cifrado de flujo: algoritmo

![w:20em center](images/simetrica/symmetric-example.png)

Idea de diseño: generamos un flujo pseudoaleatorio de bytes tan largo como el mensaje a cifrar y hacemos un XOR

¿Cómo generamos un flujo pseudo-aleatorio a partir de una clave corta que podamos reutilizar varias veces?

## Intento 1: mismo flujo para cada mensaje
<!-- _class: smaller-font with-success -->

Supongamos que tenemos una función PRNG, y usamos una clave k como semilla del PRNG para cifrar un flujo de datos en una conexión

Si ciframos dos mensajes $m_1$ y $m_2$ con la misma clave (semilla) y obtenemos $c_1$ y $c_2$, un atacante puede hacer:

$$
\begin{aligned}
c_1 \oplus c_2  &= (k_{\text{g}} \oplus m_1) \oplus (k_{\text{g}} \oplus m_2) \\
                &= k_{\text{g}} \oplus m_1 \oplus k_{\text{g}} \oplus m_2 \\
                &= k_{\text{g}} \oplus k_{\text{g}} \oplus m_1 \oplus m_2 \\
                &= (k_{\text{g}} \oplus k_{\text{g}}) \oplus (m_1 \oplus m_2) \\
                &= (\{000\cdots000\}) \oplus (m_1 \oplus m_2) \\
                &= m_1 \oplus m_2
\end{aligned}
$$

¡Un atacante puede hacer XOR de los dos textos cifrados y obtener el XOR de los textos en claro!

Nunca hay que usar el mismo flujo de clave $k_{\text{g}}$ con dos mensajes diferentes

> Información adicional: [reutilización de clave](https://en.wikipedia.org/wiki/Stream_cipher_attacks#Reused_key_attack), [chosen plaintext attacks](https://en.wikipedia.org/wiki/Chosen-plaintext_attack)

<!--
Qué puede hacer un atacante con el xor de los textos en claro:

- Análisis frecuencia: La "clave para cifrar m2" es m1, que ya no es aleatorio y permite el análisis de frecuencias.
- Si partes de m1 son conocidas, es aún más sencillo descifrar partes de m2

Es decir, este esquema falla ante ataques de "chosen plaintext attacks": si el enemigo puede forzarnos a cifrar algo, el sistema está roto.

Los algoritmos se diseñan para ser resistentes a ciertos problemas. Por ejemplo, ese "chosen plaintext attack", que es un juego como el que hemos visto antes. Puedes encontrar otros ataques en: https://en.wikipedia.org/wiki/Attack_model

Mira el ejemplo de ataque japonés en el Pacífico de wikipedia
-->

## Intento 2: clave diferente para cada mensaje

Cambiamos la clave (la semilla del PRNG) en cada transmisión

Esto es correcto pero costoso, y volvemos a los problemas de la confidencialidad perfecta: cómo distribuimos una clave diferente para cada mensaje

## Intento 3: la clave tiene una parte constante y otra variable

Generar **variaciones de las claves en cada transmisión**

Supongamos que la semilla no es directamente la clave, sino una función de la clave y otro parámetro $r$

$$
k_{g} = PRNG(f(k, r))
$$

Y $r$ lo enviamos con cada transmisión: $c' = c \| r$

Ahora la semilla "es diferente" con cada transmisión

Pero tenemos que asumir que un atacante conoce $r$ porque monitoriza nuestras comunicaciones

---
<!-- _class: with-success -->

Curiosamente: **¡esto es correcto!** La clave $k$ es secreta y fija, y la acompañamos de un valor **público** llamado nonce $r$ que **cambia en cada mensaje**, por ejemplo un contador

Es como si la clave fuese SESAMO y las semillas, SESAMO_1, SESAMO_2, SESAMO_3...: el atacante conoce el número, pero no SESAMO

El *nonce* no tiene que ser secreto ni aleatorio: solo tiene que **no repetirse nunca** con la misma clave

$$
k_{g} = PRNG(f(k, r))
$$

[Nonce](https://es.wikipedia.org/wiki/Nonce): número arbitrario que se puede usar una única vez en una comunicación criptográfica

## Seguridad de los algoritmos de flujo

Debemos generar un $r$ (*nonce*) diferente para cada mensaje

Si tenemos una comunicación bidireccional como HTTPS (TLS) hace falta:

- o bien generar un *nonce* diferente para cada sentido
- o bien generar una clave $k$ diferente para cada sentido
- o ambas, que es lo mejor

---

El cifrado de flujo es tan seguro como:

- La hipótesis de que la función PRNG sea realmente un buen PRNG
- Que el espacio de claves (de semillas) sea tan grande que un ataque de fuerza bruta no sea factible
- Que se cumplan las hipótesis de uso:
	- la clave $k$, escogida totalmente al azar
	- el par ($k$, *nonce*) no se repite nunca

<!--

**Nota**: hasta hace poco, un buen algoritmo PRNG no es sencillo de hacer, o no es rápido. Hasta la aparición de Salsa20, la falta de buenos algoritmos PRNG hacían preferir el cifrado simétrico de bloque que veremos en un momento.

-->

## Ejemplos
<!-- _class: with-info -->

- RC4 (histórico): obsoleto
- ChaCha20: derivado de Salsa20 y la única alternativa a AES en TLS 1.3 (como ChaCha20-Poly1305)
    - Parte constante: $\|k\|=256$ bits
    - Parte variable: $\|nonce\|=64$ bits (original) o 96 bits (RFC 8439, TLS)

![bg right:40%](images/simetrica/Salsa_round_function.svg)

ChaCha es el algoritmo de cifrado simétrico de flujo más usado

---

Un comentario rápido sobre [RC4/ARC4/RCFOUR](https://en.wikipedia.org/wiki/RC4):

- Creado por Ron Rivest de RSA en 1987 (volveremos a hablar de Ron Rivest y de RSA)
- Secreto comercial hasta 1994
- Muy rápido y simple de implementar
- Muy utilizado hasta 2015: WEP, WPA, SSL, TLS...
- Claves de 40 a 2048 bits
- Hoy en día considerado roto y **no se recomienda su uso**.

![bg left:30%](images/simetrica/Ronald_L_Rivest_photo.jpg)

## PRNG: seguridad

La seguridad del cifrado de flujo y de otros sistemas criptográficos está basada en que podamos generar números aleatorios que un atacante no pueda adivinar... y esto no es sencillo

Como los generadores aleatorios son importantes en criptografía, tenemos un anexo hablando de ellos:

- [Anexo: Números aleatorios y HSM](A5-rng.html)
- [Ejercicio práctico](https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/03/4%20-%20Random%20numbers.ipynb)

> Información adicional: https://www.incibe-cert.es/blog/comprobando-aleatoriedad


<!--
Curiosidad: "un atacante no puede distinguir... con una probabilidad..." En análisis criptográfico, se analiza el protocolo como un juego. Los atacantes o los usuarios plantean un juego e intentan adivinar algo. Aquí el usuario le da al atacante un número y le pregunta "¿esto lo he sacado de un RNG o de un PRNG?". La pregunta se hace muchas veces. El atacante gana si puede adivinarlo más de la mitad de las veces.

Seguimos.

Un algoritmo, por sí solo, no puede generar números realmente aleatorios. Para eso hace falta una fuente física de entropía: pulsaciones de teclado, movimiento de ratón, ruido eléctrico... Las CPU modernas (instrucciones RDRAND/RDSEED) y los TPM incluyen generadores físicos de este tipo. Lo vemos en el anexo.

Fíjate que incluso las pulsaciones de teclado no son del todo aleatorias: después de una vocal es posible que venga una consonante. Por la noche habrá menos pulsaciones que durante el día... Son fuentes mejores de aleatoriedad, pero no perfectas

-->


# ChaCha20
<!-- _class: lead
header: ChaCha20 -->

## ChaCha20: características

Basado en [Salsa20 (2005)](https://cr.yp.to/snuffle/spec.pdf), de Daniel J. Bernstein.

[ChaCha20 (RFC 8439, 2018)](https://www.rfc-editor.org/rfc/rfc8439), es la variante estandarizada

Cifrado simétrico de flujos de bytes. Claves de 256 bits.

Sustituto "de facto" para el antes ubicuo RC4. Se usa en:

- TLS, sobre todo en dispositivos sin aceleración de AES por hardware
- El generador `/dev/urandom` de Linux
- VPNs como WireGuard, y SSH

![bg right:30%](images/simetrica/Dan_Bernstein_27C3.jpg)

<!-- ChaCha20 tuvo un éxito rápido: Google lo adoptó en 2014 para Chrome en Android.

Es especialmente interesante en procesadores sin instrucciones específicas para AES (muchos móviles antiguos, dispositivos IoT). Los procesadores ARM modernos ya tienen aceleración de AES -->

## Cifrado con Python

```python
import json
from base64 import b64encode
from Crypto.Cipher import ChaCha20
from Crypto.Random import get_random_bytes

# Configuración
plaintext = b'Attack at dawn'
key = get_random_bytes(32)
cipher = ChaCha20.new(key=key)
nonce = b64encode(cipher.nonce).decode('utf-8')

# Cifrado
ciphertext = cipher.encrypt(plaintext)
ct = b64encode(ciphertext).decode('utf-8')
result = json.dumps({'nonce':nonce, 'ciphertext':ct})

# Mensaje
{"nonce": "IZScZh28fDo=", "ciphertext": "ZatgU1f30WDHriaN8ts="}
```

<!-- Cosas para fijarse: la salida se codifica en Base64 y el nonce se envía con la comunicación

Base64 **NO ES UN CIFRADO**. Es una **CODIFICACIÓN** para representar cadenas binarias como texto. A veces se usa también para representar texto (ej: correos electrónicos) y ahorrar problemas con letras acentuadas.


- Encontrar Base64 no significa que algo esté cifrado
- Pero es común cifrar algo y después enviarlo codificado como Base64

-->

## Descifrado con Python

```python
import json
from base64 import b64decode
from Crypto.Cipher import ChaCha20

# La clave key se obtiene por un canal seguro
# el receptor recibe el mensaje anterior {nonce, ciphertext}
received = json.loads(result)
nonce = b64decode(received['nonce'])
ciphertext = b64decode(received['ciphertext'])

cipher = ChaCha20.new(key=key, nonce=nonce)
plaintext = cipher.decrypt(ciphertext)
print("The message was " + plaintext.decode())
```

## ChaCha20: algoritmo

En las páginas siguientes veremos algunos detalles internos del algoritmo. No hace falta que los aprendas todos, solo lo importante: es un algoritmo muy rápido porque contiene solo funciones sencillas. ¡Podrías implementarlo en unos pocos minutos!

![w:95% bg left:60%](images/simetrica/ChaCha20.png)

<!--

ChaCha20 es el algoritmo generador PRNG, y su salida después hace XOR con el mensaje

El algoritmo es así:

- Creación de una matriz de 512 bits: constante, clave, pos=0, nonce
- 10 veces:
	- QR(columnas)
	- QR(diagonales)
- Al final se suma la matriz inicial a la resultante: la salida son 512 bits

Cada ejecución de ChaCha20 genera un flujo de 512 bits. El primero con pos=0. Si se necesita un nuevo flujo porque el mensaje es más largo, entonces se genera otra matriz con pos=1 y se generan otros 512 bits. Y después pos=2, pos=3....

Los bits que no hemos usado pueden descartarse.
-->

## Estado inicial
<!-- _class: two-columns with-header -->

.|.|.|.
--|--|--|--
"expa"|"nd 3"|"2-by"|"te k"
Key|Key|Key|Key
Key|Key|Key|Key
Pos.|Pos.|Nonce|Nonce

- Matriz 4x4 de 16 palabras de 32 bits
- **Key**: 256 bits
- **Pos**: contador de bloques de 64 bits (en la RFC, 32 bits)
- **Nonce**: valor aleatorio de 64 bits (en la RFC, 96 bits)
- "expand 32-byte k" = `0x657870616e642033322d62797465206b` es [un número "*no llevo nada en la manga*"](https://es.wikipedia.org/wiki/N%C3%BAmeros_sin-nada-sacado-de-la-manga)

## Función quarter round QR

![bg left:40%](images/simetrica/ChaCha_Quarter_Round.svg)

Aplicada sobre 4 palabras de 32 bits, las difunde:

```
QR(a, b, c, d)
a += b; d ^= a; d <<<= 16;
c += d; b ^= c; b <<<= 12;
a += b; d ^= a; d <<<= 8;
c += d; b ^= c; b <<<= 7;
```

Solo tiene sumas, rotaciones y XOR: es una [función ARX](https://en.wikipedia.org/wiki/Block_cipher#Operations), que facilita implementaciones en tiempo constante, resistentes a ataques de canal lateral por *timing*.

---

```c
#define ROTL(a,b) (((a) << (b)) | ((a) >> (32 - (b))))
#define QR(a, b, c, d) (			\
	a += b,  d ^= a,  d = ROTL(d,16),	\
	c += d,  b ^= c,  b = ROTL(b,12),	\
	a += b,  d ^= a,  d = ROTL(d, 8),	\
	c += d,  b ^= c,  b = ROTL(b, 7))
#define ROUNDS 20
 
void chacha_block(uint32_t out[16], uint32_t const in[16])
{
	int i;
	uint32_t x[16];

	for (i = 0; i < 16; ++i)	
		x[i] = in[i];
	// 10 loops × 2 rounds/loop = 20 rounds
	for (i = 0; i < ROUNDS; i += 2) {
		// Odd round
		QR(x[0], x[4], x[ 8], x[12]); // column 0
		QR(x[1], x[5], x[ 9], x[13]); // column 1
		QR(x[2], x[6], x[10], x[14]); // column 2
		QR(x[3], x[7], x[11], x[15]); // column 3
		// Even round
		QR(x[0], x[5], x[10], x[15]); // diagonal 1 (main diagonal)
		QR(x[1], x[6], x[11], x[12]); // diagonal 2
		QR(x[2], x[7], x[ 8], x[13]); // diagonal 3
		QR(x[3], x[4], x[ 9], x[14]); // diagonal 4
	}
	for (i = 0; i < 16; ++i)
		out[i] = x[i] + in[i];
}
```

> Fuente: [Wikipedia](https://en.wikipedia.org/wiki/Salsa20#ChaCha_variant)

<!--
Este es el algoritmos completo de ChaCha. Fíjate: es tan sencillo que cabe en una sola página.
-->

## Variantes

El tamaño del *nonce* cambia según la versión:

*Nonce*|Versión|Datos máx. por mensaje|Mensajes máx. con *nonce* aleatorio y la misma clave
--|--|--|--
8 bytes|ChaCha20 original de Bernstein|Sin límite práctico|~200 000
12 bytes|ChaCha20 de TLS (RFC 8439)|256 GB|~13 000 millones
24 bytes|XChaCha20 (borrador del IETF)|256 GB|Sin límite práctico

Con *nonces* aleatorios, el límite lo pone la probabilidad de que se repita un *nonce* (paradoja del cumpleaños)

> Fuente: [documentación de PyCryptodome](https://pycryptodome.readthedocs.io/en/latest/src/cipher/chacha20.html)

## Vulnerabilidades

Ninguna conocida, siempre que se cumplan las condiciones de uso: no se puede repetir clave y *nonce*.

Pero ChaCha20 solo ofrece **confidencialidad**: un atacante puede modificar bits del cifrado sin que se pueda detectar.

En la práctica se usa **ChaCha20-Poly1305** (RFC 8439), que añade autenticación al cifrado. Veremos al final de esta sesión un caso parecido, con los modos autenticados de AES.


# Cifrado de bloque
<!-- _class: lead
header: Cifrado de bloque -->

## Criptografía moderna

Combinación de varias capas de sustitución (s-boxes) y permutación (p-boxes)

![center](images/historia/modern-algorithms.png)

Cada caja completa cifra $n$ bits (normalmente 128 bits) en paralelo mediante una combinación de sustitución y permutación

<!--
Gracias a la ayuda de los computadores modernos podemos hacer redes complejas pero, en esencia, seguimos haciendo permutaciones y sustituciones
-->

---


Si tenemos mensajes más largos que $n$ deberemos de segmentarlos en **bloques**

![center w:25em](images/simetrica/ECB_encryption.svg)

Formalmente, un cifrado de bloque es una **permutación pseudoaleatoria** (PRP, *pseudorandom permutation*): cada clave escoge una permutación de los $2^n$ bloques posibles.

<!--
Nota importante: la figura muestra un cifrado de bloque totalmente inseguro, como veremos en un momento

Fíjate: los bloques no tienen memoria, al contrario de lo que pasaba en el cifrado de flujo. Veremos que esto es una de sus debilidades.
-->

## Construcción de cifrados de bloque

Cada una de las cajas de un cifrado de bloque se construye con dos operaciones básicas:

- **Sustitución**: da **confusión**, que permite dificultar la obtención de la clave a partir del texto cifrado.
- **Transposición**: da **difusión**, que permite difundir las redundancias del texto en claro, de forma que no aparezca en el cifrado.

Etapas o rounds: los cifrados de **sustitución** y **transposición** se agrupan en parejas y se aplican varias veces (con diferentes claves) hasta obtener un cifrado seguro

## Sustitución polialfabética
<!-- _class: center -->

Para un bloque de longitud $t$ elementos, usamos $t$ permutaciones diferentes.

m | c $=e(k, m)$
--|--
$pos_1$|$f_a(pos_1)$
$pos_2$|$f_b(pos_2)$
$pos_3$|$f_c(pos_3)$
$pos_4$|$f_d(pos_4)$

Igual que en Vigenère, podríamos recuperar el texto con análisis frecuencial

## Transposición

Para un bloque de longitud $t$ elementos, intercambiamos los elementos entre sí.

m | c $=e(k, m)$
--|--
$pos_1$|$pos_2$
$pos_2$|$pos_4$
$pos_3$|$pos_3$
$pos_4$|$pos_1$

No solo la frecuencia de los símbolos de entrada se mantiene, sino que los propios símbolos se mantienen (aunque en posiciones diferentes)

## Composición

Si componemos el cifrado total como una sucesión de varias etapas de sustitución/transposición, poremos escribir

$$
\begin{aligned}
c_1 &= e_1(k_1, m)\\
c_2 &= e_2(k_2, c_1)\\
...\\
c_n &= e_n(k_n, c_{n-1})\\
\end{aligned}
$$

La clave de cada etapa $k_i$ podría ser independiente, pero habitualmente se genera mediante un proceso llamado **expansión de clave** a partir de la clave principal $k$

$$
k \xrightarrow{\text{PRNG}} \{k_1, k_2, \dotsc, k_n\}
$$


## Cifrado TDES / 3DES
<!-- _class: smaller-font -->

Unas palabras sobre [TDES (NIST SP 800-67 rev. 2, 2017, retirado en 2024)](https://csrc.nist.gov/publications/detail/sp/800-67/rev-2/final)

- Estandarizado en 1998-1999 (ANSI X9.52, FIPS 46-3).
- Es un [DES (FIPS 46-3, 1999, retirado)](https://csrc.nist.gov/publications/detail/fips/46/3/archive/1999-10-25) aplicado tres veces, con tres claves diferentes ($DES'$ es descifrar):

$$
c = DES(k_3, DES'(k_2, DES(k_1, m)))
$$

- DES tiene claves de 56 bits, pero al aplicarlo tres veces subimos la longitud de la clave hasta que alcanzamos una fortaleza válida de 112 bits (nota que no es $3 \cdot 56=168$ bits: ataque [Meet in the middle](https://en.wikipedia.org/wiki/Meet-in-the-middle_attack))
- Más débil que AES: claves más cortas y bloque de 64 bits, vulnerable a [Sweet32](https://sweet32.info/) (2016)
- Se usó temporalmente para poder aprovechar todo el hardware DES que existía desde 1977
- Hoy está prohibido: el NIST no permite cifrar con 3DES desde 2024


<!--
DES es un algoritmo de IBM que lo empezó todo: probó que era posible la confidencialidad computacional, es decir, conseguir un sistema que un atacante no pudiese romper en un tiempo razonable.

DES ha quedado obsoleto sobre todo porque su espacio de claves es muy pequeño: se pueden probar todas las claves de 56 bits en menos de un día. Existen ataques teóricos mejores que la fuerza bruta (criptoanálisis lineal y diferencial), así que con nuestra definición también está roto, pero en la práctica el ataque que se usa es la fuerza bruta.

Al combinarlo tres veces, con tres claves diferentes, 3DES alcanza una fortaleza de 112 bits. Aun así, su bloque de 64 bits lo hace vulnerable (Sweet32), y el NIST prohíbe cifrar con 3DES desde el 1 de enero de 2024 (SP 800-131A rev. 2). Solo se permite descifrar datos antiguos.
-->

# Cifrado AES
<!-- _class: lead
header: AES -->

## Advanced Encryption Standard (AES)

Desarrollado por Vincent Rijmen y Joan Daemen (aka: Rijndael), que ganaron el concurso que el NIST convocó para sustituir a DES: seleccionado en 2000 y publicado en 2001.

[AES (FIPS 197, 2001, actualizado en 2023)](https://doi.org/10.6028/NIST.FIPS.197-upd1) es un cifrado de bloque:

- longitud de bloque: 128 bits (16 Bytes)
- longitud de clave: 128, 192 ó 256 bits

![bg left:40%](images/simetrica/leuven.jpg)

> background: https://whatsupcourtney.com/wp-content/uploads/2017/10/Things-to-do-in-Leuven-52-e1560945504897.jpeg

<!--
AES fue desarrollado por Vincent Rijmen y Joan Daemen en el COSIC de la KU Leuven, Bélgica.

Es totalmente ubicuo en la seguridad actual: se usa para todo, en todos lados. ChaCha20 es el único algoritmo que puede hacerle sombra.

Hay hardware especializado en cifrar y descifrar AES, entre ellas las CPUs de computadora de sobremesa.
-->

## Algoritmo
<!-- _class: smaller-font with-warning -->

Parte de una matriz de estado que se va modificando durante 10, 12 o 14 rondas según sea el tamaño de clave. Inicialmente: la matriz de estado es el texto en claro.

1. `KeyExpansion`: se derivan *round keys* a partir de la clave de cifrado usando el algoritmo *AES key schedule*. Necesarias: una por etapa, y una más.
1. `AddRoundKey`:  $bloque \oplus k_i$
1. Cada etapa:
	- `SubBytes`: sustitución de bytes en función de una tabla fija de 256 entradas
	- `ShiftRows`: transposición de bytes fija
	- `MixColumns`: cada columna de 4 bytes se multiplica por una matriz fija (en GF($2^8$))
	- `AddRoundKey`: $bloque \oplus k_i$ (subclave $k_i$ )

La última etapa no tiene `MixColumns`

Las siguientes páginas estas etapas en detalle. No es necesario aprender estos detalles, simplemente se muestran para ver "como funciona" AES

## Fase 1 de una etapa: SubBytes

![center w:30em](images/simetrica/AES-SubBytes.svg)

"sustitución de bytes en función de una tabla fija de 256 entradas"

## Fase 2 de una etapa: ShiftRows

![center w:30em](images/simetrica/AES-ShiftRows.svg)

"transposición de bytes fija"

<!--
Añade **difusión**: los bits de salida dependerán de varios bits de entrada.
-->

## Fase 3 de una etapa: MixColumns

![center  w:30em](images/simetrica/AES-MixColumns.svg)

"cada columna de 4 bytes se multiplica por una matriz fija"

## Fase 4 de una etapa: AddRoundKey

![center w:20em](images/simetrica/AES-AddRoundKey.svg)

"$\text{bloque} \oplus k_{i}$ (subclave $k_{i}$)"

<!--
Aquí es donde entran las subclaves, diferentes en cada una de las etapas, y la operación XOR que finalmente cifra el bloque. El nuevo estado se pasa entonces a la siguiente etapa.
-->

## Etapas: repite todo lo anterior varias veces

![center w:20em](images/simetrica/aes-algorithm.png)

En total 10, 12 o 14 etapas según el tamaño de la clave (128, 192 o 256 bits)

<!--
Fíjate:

- el algoritmo de cifrado es diferente del algoritmo de descifrado. Se diseñó para optimizar el cifrado.
- Hay una etapa de expansión de clave: de una clave con un tamaño determinado sacamos "subclaves" para cada una de las etapas.
-->


## Expansión de clave

Cada una de las etapas (*rounds*) utiliza una subclave $k_i$ diferente

Cada una de las subclaves $k_i$ [se deriva](https://en.wikipedia.org/wiki/Rijndael_key_schedule) de la clave $k$


Nota 1: las subclaves se aplican ($\oplus$) "alrededor" de las etapas por tanto hace falta una subclave más que etapas hay (11|13|15)

Nota 2: hacen falta más etapas en los AES de clave larga para "aplicar" el mayor espacio de claves sobre el mensaje en claro

## Problema: bloques iguales, cifrados iguales

La estadística del mensaje en claro aparece en el texto cifrado.

Ahora los bloques son de 16 B, no de 1 B por tanto la estadística es menos importante
(hay $2^{128}$ bloques posibles), pero en secuencias constantes (por ejemplo, como las de un gráfico) se pueden dar bloques enteros idénticos

![bg right](images/simetrica/Tux_ecb.jpg)

---
<!-- _class: center -->

Un cifrado debe parecerse a esto: entropía máxima

![center](images/simetrica/bio-c.png)

---

Práctica:

<https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/03/Demo_AES.ipynb>

## Modos de operación
<!-- _class: with-success -->

Este "problema" es una propiedad de todos los cifrados de bloque

La contramedida es la misma para todos: no cifrar nunca cada bloque por separado, sino añadir un elemento variable: encadenar cada bloque con el anterior o cifrar un contador.

Este encadenamiento se denomina **modo de operación** y no es opcional

**Modo de operación**: receta que indica cómo aplicar un cifrado de bloque (que solo sabe cifrar un trozo fijo a la vez, por ejemplo de 128 bits) a un mensaje largo, y cómo conectar unos trozos con otros.

---
<!-- _class: with-info -->

- **ECB**: *Electronic Code-Book*,
    - Cada bloque se cifra por separado. No debe usarse
- **CBC**: *Cipher Block Chaining*
    - el bloque anterior $i-1$ se combina con XOR ($\oplus$) con el bloque actual $i$
- **OFB**: *Output Feedback*
    - cifras el cifrado anterior, y el resultado se combina con el bloque actual
- **CTR**: *Counter*
    - cifras un contador, y el resultado $\oplus$ del mensaje en claro

Los modos de funcionamiento (excepto ECB) combinan bloques anteriores con el actual, o introducen contadores para evitar que los patrones del mensaje en claro se muestren también en el mensaje cifrado

## ECB: Electronic Code-Book

![center Wikipedia w:35em](images/simetrica/ECB_encryption.svg)

---
<!-- _class: center with-warning -->

Fallo obvio: es determinista. Con la misma clave y sin ningún elemento variable, bloques iguales dan cifrados iguales.

**Eso nunca se puede hacer.**

![](images/simetrica/Tux.jpg) ![](images/simetrica/Tux_ecb.jpg)

No se debe usar un cifrado de bloque en modo ECB

## Elemento aleatorio: vector de inicialización

Si siempre ciframos igual el mismo mensaje, ¡un atacante sabrá que estamos repitiendo lo mismo que antes!

**Vector de inicialización**: valor al azar **no secreto** que añadimos al mensaje para hacerlo diferente cada vez

Los bloques siguientes dependen de los anteriores, o de un contador: **modos de operación** 

![bg right](images/simetrica/loro.png)

## CBC: Cipher Block Chaining

![center Wikipedia w:35em](images/simetrica/CBC_encryption.svg)

Desventajas: el cifrado es secuencial (no se puede paralelizar) y necesita *padding*, que ha permitido ataques de [*padding oracle*](https://en.wikipedia.org/wiki/Padding_oracle_attack)

## OFB: Output Feedback

![center Wikipedia w:35em](images/simetrica/OFB_encryption.svg)

Ventaja: el flujo de clave puede prepararse antes de necesitarlo

## CTR: Counter

![center Wikipedia w:35em](images/simetrica/CTR_encryption.svg)

Ventajas: cifrado y descifrado paralelizables, acceso directo a cualquier bloque, y perder bloques no afecta al resto


## Vector de Inicialización (IV)

El vector de inicialización (IV) cumple una función parecida a la de un *nonce*: semilla inicial

Impide que el mismo mensaje se cifre de la misma manera

Se tiene que transmitir al receptor, y no hace falta que sea secreto: puede enviarse en el primer mensaje sin cifrar

- IV en CBC: es el hipotético bloque cifrado $-1$. Tiene que ser **impredecible**: un IV predecible permitió el ataque [BEAST](https://en.wikipedia.org/wiki/Transport_Layer_Security#BEAST_attack) contra TLS 1.0
- IV en OFB: es el bloque que se cifra constantemente $e(e(e(...e(IV))))$ y se aplica sobre los bloques en claro (con $\oplus$)
- IV en CTR: es el valor inicial del contador que se cifra ECB, y se aplica sobre los bloques en claro (con $\oplus$). No debe repetirse nunca con la misma clave

`AES_128_CTR` es efectivamente un cifrado de flujo, siendo $k$ la semilla, y el IV el *nonce*


## Modos autenticados (AEAD)
<!-- _class: smaller-font -->

AES puede usarse también con modos autenticados (AEAD, *Authenticated Encryption with Associated Data*): además de cifrar, detectan si el atacante ha cambiado algún byte durante la comunicación

- [GCM](https://en.wikipedia.org/wiki/Galois/Counter_Mode): el más usado (TLS, IPsec...)
- [CCM](https://en.wikipedia.org/wiki/CCM_mode)
- [OCB](https://en.wikipedia.org/wiki/OCB_mode)

El equivalente con ChaCha20 es ChaCha20-Poly1305 (RFC 8439)

TLS 1.3 solo admite cifrados AEAD: AES-GCM, AES-CCM y ChaCha20-Poly1305

![bg right w:80%](images/simetrica/GCM.svg)

>Información adicional, de la librería que usamos en los ejercicios: https://pycryptodome.readthedocs.io/en/latest/src/cipher/aes.html
> Explicación del modo GCM: <https://www.youtube.com/watch?v=-fpVv_T4xwA&t=747>

<!--
La autenticación es un servicio que aún no hemos visto, pero tenemos casi toda la segunda parte de la asignatura para ello.

Hasta ahora solo nos preocupábamos de mantener la información secreta. Los modos AEAD garantizan además la integridad y el origen del mensaje: lo ha escrito alguien que conoce la clave. No identifican a una persona concreta: para eso hacen falta firmas digitales y certificados, que veremos más adelante.
-->

## AEAD: nunca repetir el *nonce*

En AES-GCM y ChaCha20-Poly1305, repetir un *nonce* con la misma clave es catastrófico:

- Se repite el flujo de clave: el atacante obtiene $m_1 \oplus m_2$ (como en el *Intento 1*)
- Además, el atacante puede recuperar la clave de autenticación y **falsificar mensajes**

Contramedidas:

- *Nonce* como contador (TLS lo deriva del número de secuencia de cada registro)
- Con *nonces* aleatorios de 96 bits, cambiar de clave antes de $2^{32}$ mensajes ([NIST SP 800-38D](https://doi.org/10.6028/NIST.SP.800-38D))
- Modos resistentes a la repetición del *nonce*: AES-GCM-SIV ([RFC 8452](https://www.rfc-editor.org/rfc/rfc8452))
- XChaCha20-Poly1305: *nonce* de 192 bits, que sí puede escogerse al azar

## Comparación de algunos modos AES
<!-- _class: with-info -->

- No hay razón para usar AES-ECB, nunca
- Unos modos necesitan *padding* (rellenar el último bloque): ECB y CBC
- Otros permiten paralelizar el descifrado (CBC) o tanto el cifrado como el descifrado (CTR, GCM). OFB no se paraleliza, pero su flujo de clave puede precalcularse
- Otros permiten recuperarse ante fallos en la comunicación (CBC, OFB)
- Otros están especializados en aplicaciones concretas: [XTS](https://en.wikipedia.org/wiki/Disk_encryption_theory#XTS) para cifrado de discos (BitLocker, VeraCrypt...; ver [tema 14](14-disk.html))

En la actualidad, el modo más usado en comunicaciones es [AES-GCM](https://en.wikipedia.org/wiki/Galois/Counter_Mode)

> https://www.highgo.ca/2019/08/08/the-difference-in-five-modes-in-the-aes-encryption-algorithm/
> https://stackoverflow.com/questions/1220751/how-to-choose-an-aes-encryption-mode-cbc-ecb-ctr-ocb-cfb

## Vulnerabilidades de AES
<!-- _class: smaller-font with-info -->

Hay ataques teóricos más rápidos que la fuerza bruta, pero ninguno práctico:

- Ataque *biclique* (2011): AES-128 en $2^{126,1}$ operaciones en lugar de $2^{128}$ (se pierden unos 2 bits; menos en AES-192 y AES-256). Necesita $2^{88}$ bloques conocidos
- Claves relacionadas (2009): AES-256 en $2^{99,5}$ y AES-192 en $2^{176}$. Contramedida: claves aleatorias e independientes
- El bloque de 128 bits limita los datos que se pueden cifrar con una clave (paradoja del cumpleaños: colisiones a partir de $2^{64}$ bloques, $2^{68}$ bytes). Contramedida: cambiar la clave mucho antes; por ejemplo, AES-GCM con IV aleatorio admite como máximo $2^{32}$ mensajes por clave

Los ataques que sí han funcionado son contra las **implementaciones**: canal lateral (tiempos de acceso a la caché, consumo eléctrico). Por eso se usan instrucciones de hardware (AES-NI) o implementaciones en tiempo constante

AES ha perdido algo de fortaleza, pero aún aguanta

## Rendimiento

La velocidad depende mucho del procesador:

- Con aceleración por hardware (AES-NI en Intel y AMD desde 2010, extensiones criptográficas de ARMv8), AES-GCM suele ser el más rápido
- Sin aceleración, ChaCha20-Poly1305 es varias veces más rápido que AES
- 3DES es mucho más lento que ambos

Compruébalo en tu PC:

```bash
> openssl speed -evp aes-128-gcm
> openssl speed -evp aes-256-gcm
> openssl speed -evp chacha20-poly1305
> openssl speed -evp des-ede3-cbc
```

## Computación cuántica
<!-- _class: with-success -->


- Los computadores cuánticos actuales aún no tienen aplicación práctica en criptoanálisis: no pueden romper ninguna clave real
- No se espera computación cuántica criptográficamente relevante antes de ~2030, pero la transición ya ha empezado
- El algoritmo de Grover (1996) acelera la fuerza bruta contra el cifrado simétrico, y es óptimo: reduce la fortaleza a la mitad. AES-256 tendría una fortaleza equivalente de 128 bits

La criptografía simétrica es robusta ante la computación cuántica: se recomiendan claves de 256 bits, aunque AES-128 se considera aún aceptable. Más en el [tema 10](10-postcuantica.html)

# Resumen y referencias
<!-- _class: lead
header: '' -->

## Resumen
<!-- _class: smaller-font -->

- Confidencialidad computacional: hoy en día no es práctico romperla (en 30 años, quizá sí)
- Fortaleza de un algoritmo: "esfuerzo" necesario para romper un sistema. Relacionado con la longitud de la clave.
- Cifrados simétricos: misma clave para cifrar y descifrar
	- Cifrado de flujo:
		- A partir de una clave corta, generamos un flujo "pseudoaleatorio" tan largo como el mensaje. cifrado y descifrado=`RANDOM XOR MENSAJE`.
		- Ejemplos: RC4 (antiguo), ChaCha20
	- Cifrado de bloque:
		- Se divide el mensaje en bloques, cada bloque se cifra por separado.
		- Es necesario utilizar el modo de operación adecuado: mejor un modo autenticado (AES-GCM)
		- Ejemplos: 3DES (prohibido desde 2024), AES
- Tamaños de clave recomendados: a partir de 128 bits, siendo habitual 256 bits
- Nunca hay que cifrar dos mensajes diferentes con la misma clave y el mismo *nonce* o IV


## Referencias

- [The Salsa20 family of stream ciphers](https://cr.yp.to/snuffle/salsafamily-20071225.pdf), Daniel J. Bernstein, 2007
- [ChaCha20 and Poly1305 for IETF Protocols](https://www.rfc-editor.org/rfc/rfc8439), RFC 8439, 2018
- [Advanced Encryption Standard (AES)](https://doi.org/10.6028/NIST.FIPS.197-upd1), NIST FIPS 197, 2001 (actualizado en 2023)
- [Block Cipher Techniques](https://csrc.nist.gov/projects/block-cipher-techniques), NIST
- [Recommendation for Key Establishment Using Symmetric Block Ciphers](https://csrc.nist.gov/CSRC/media/Publications/sp/800-71/draft/documents/sp800-71-draft.pdf), NIST SP 800-71 (borrador), 2018
- [Cryptographic Mechanisms: Recommendations and Key Lengths](https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/Publications/TechGuidelines/TG02102/BSI-TR-02102-1.pdf), BSI TR-02102-1 (se actualiza cada año)
- [Transitioning the Use of Cryptographic Algorithms and Key Lengths](https://doi.org/10.6028/NIST.SP.800-131Ar2), NIST SP 800-131A rev. 2, 2019
- [AES GCM (Advanced Encryption Standard in Galois Counter Mode) - Computerphile](https://www.youtube.com/watch?v=-fpVv_T4xwA&t=747)

---

Ejercicios de profesor:

- (Opcional) [Cifrando con XOR: los peligros de reutilizar claves](https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/03/1%20-%20Cifrando%20con%20XOR.ipynb)
- (Opcional) [Creación de azar: creación de números aleatorios](https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/03/4%20-%20Random%20numbers.ipynb)
- [Cifrado simétrico ChaCha20 y AES](https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/03/2%20-%20Cifrado%20simetrico.ipynb)

Alternativamente, podéis hacer los ejercicios de AES de <https://www.cryptohack.org>

# ¡Gracias!
<!-- _class: last-slide -->
