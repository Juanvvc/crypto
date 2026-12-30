---
marp: true
title: Criptografía - Números aleatorios y HSM
author: Juan Vera
keywords: criptografía,cryptography,RNG,TRNG,CSPRNG,DRBG,aleatoriedad,HSM,FIPS 140-3,PKCS11,Shamir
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
</style>

# Generación de números aleatorios y HSM
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

## Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [¿Por qué necesitamos aleatoriedad?](#3)
1. [Fuentes físicas de aleatoriedad (TRNG)](#8)
1. [Generadores pseudoaleatorios criptográficos](#15)
1. [HSM: Hardware Security Module](#23)
1. [Resumen y referencias](#35)

# ¿Por qué necesitamos aleatoriedad?
<!-- _class: lead -->

## Utilidad

Casi todos los algoritmos criptográficos necesitan números aleatorios **impredecibles**:

- Claves simétricas y pares de claves asimétricas (primos de RSA, escalar privado de ECC)
- *Nonces* y vectores de inicialización
- *Salts* de las contraseñas
- Desafíos en protocolos de autenticación
- El valor $k$ de cada firma ECDSA
- Rellenos aleatorios: RSA-OAEP, RSA-PSS
- Tokens de sesión, contraseñas generadas...

La seguridad de todo el sistema depende de que el atacante no pueda adivinar estos valores

## Un algoritmo no puede generar azar

Un algoritmo es determinista: con la misma entrada, siempre da la misma salida

Necesitamos una **fuente física** de aleatoriedad... y aun así es difícil saber si lo que sale es realmente aleatorio

![center w:20em](images/simetrica/dilbert.png)

[![center w:20em](images/random/xkcd-random-number.png)](https://xkcd.com/221/)

## Cuando la aleatoriedad falla
<!-- _class: smaller-font -->

- **Debian, 2006-2008** ([CVE-2008-0166](https://www.schneier.com/blog/archives/2008/05/random_number_b.html)): un parche eliminó por error casi toda la entropía de OpenSSL. La única fuente era el PID del proceso: solo 32768 claves posibles de cada tipo y tamaño
- **PlayStation 3, 2010** ([Engadget](https://www.engadget.com/2010-12-29-hackers-obtain-ps3-private-cryptography-key-due-to-epic-programm.html)): Sony firmaba con ECDSA usando siempre el mismo $k$. Con dos firmas se calcula la clave privada
- **Mining your Ps and Qs, 2012** ([factorable.net](https://factorable.net/)): routers y dispositivos embebidos generaban sus claves RSA al arrancar, sin entropía suficiente. Muchas claves compartían un primo y se podían factorizar con un simple máximo común divisor
- **Carteras Bitcoin en Android, 2013**: un fallo en `SecureRandom` repetía valores $k$ de ECDSA y permitió robar bitcoins

<!--
Fíjate en el patrón: no se rompe el algoritmo (AES, RSA, ECDSA siguen siendo seguros), sino la aleatoriedad que lo alimenta

PS3: en ECDSA, si dos firmas usan el mismo k, restándolas se despeja k y después la clave privada. Es el mismo problema que reutilizar un nonce en un cifrado de flujo

Mining your Ps and Qs (Heninger et al., USENIX Security 2012): encontraron que alrededor del 0,5 % de los hosts TLS de Internet tenían claves RSA que se podían factorizar. Si dos claves comparten un primo p, mcd(n1, n2) = p, y calcular un mcd es instantáneo
-->

---
<!-- _class: smaller-font -->

- **Dual_EC_DRBG, 2013**: generador estandarizado por el NIST con una probable puerta trasera de la NSA (lo vemos más adelante)
- **AMD, 2019**: algunos procesadores Ryzen devolvían siempre el mismo valor en la instrucción `RDRAND` tras volver de suspensión
- **Kaspersky Password Manager, hasta 2021** ([CVE-2020-27020](https://donjon.ledger.com/kaspersky-password-manager/)): generaba las contraseñas con un generador no criptográfico inicializado con la hora. Las contraseñas creadas en un mismo segundo eran iguales para todos los usuarios y se podían adivinar en segundos
- **Profanity, 2022**: un generador de direcciones "bonitas" de Ethereum usaba semillas de solo 32 bits. A la empresa Wintermute le robaron unos 160 millones de dólares

La criptografía es segura siempre que se cumplan sus hipótesis, y una de ellas es que **los números aleatorios vienen de una fuente criptográficamente segura**

> https://en.wikipedia.org/wiki/Random_number_generator_attack

# Fuentes físicas de aleatoriedad (TRNG)
<!-- _class: lead -->

*True Random Number Generator*

## Fuentes de entropía en un ordenador

Necesitamos **ruido**:

- Tiempos entre eventos de E/S: teclado, ratón, disco, red, interrupciones
- *Jitter* de la CPU: pequeñas variaciones en el tiempo de ejecución
- Generador hardware de la CPU: `RDSEED` / `RDRAND` (Intel, AMD), `RNDR` (ARM)
- Chips dedicados: TPM, HSM, tarjetas inteligentes
- En máquinas virtuales: `virtio-rng`, que recibe entropía del anfitrión

Problema: **al arrancar** hay muy poca entropía, especialmente en servidores sin teclado, dispositivos embebidos y máquinas virtuales

![bg left:20% w:90%](images/random/noise.png)

<!--
Entropía: medida de cuánta incertidumbre real tiene una fuente. Una clave de 128 bits generada con solo 20 bits de entropía se puede romper probando 2^20 valores.

Las fuentes de E/S son lentas: pocos bits de entropía por segundo. Por eso no se usan directamente, sino para alimentar un generador pseudoaleatorio criptográfico (siguiente sección).

Máquinas virtuales: si se clona una VM ya arrancada, todas las copias tienen el mismo estado del generador. Los hipervisores modernos avisan al sistema invitado para que lo regenere.
-->

## Ruido térmico

![center w:15em](images/random/sorolltermic.png)

Una resistencia a temperatura ambiente tiene electrones libres que se mueven aleatoriamente (ruido de Johnson-Nyquist), y podemos medir el desequilibrio momentáneo con un conversor analógico/digital

El conversor dará una secuencia indefinida de bits aleatorios

## Generador cuántico
<!-- _class: center -->

![w:15em](images/random/randomquantic.png) ![](images/random/idquantiquerng.png)

Con una fuente de luz apuntamos a un espejo semirreflectante; dos fotodetectores detectan uno u otro el fotón de forma totalmente aleatoria

<!--
La aleatoriedad cuántica es, según la física actual, impredecible por principio y no solo por desconocimiento.

Hay generadores cuánticos comerciales (ID Quantique, en la imagen) e incluso en chips pequeños que se han integrado en algunos teléfonos móviles.
-->

## Lavarand

[![center w:20em](images/random/lavarand.png)](https://www.youtube.com/watch?v=1cUUfMeOijg)

Idea de SGI (1996): fotografiar lámparas de lava y usar las imágenes como fuente de entropía. Cloudflare usa hoy un muro de unas 100 lámparas en su oficina de San Francisco como fuente adicional

> https://en.wikipedia.org/wiki/Lavarand
> https://blog.cloudflare.com/lavarand-in-production-the-nitty-gritty-technical-details/

## Sesgo y acondicionamiento

Las fuentes físicas generan valores aleatorios **pero no uniformes**:

- **Sesgo**: más 1 que 0 (por ejemplo, un espejo que no refleja exactamente el 50 %)
- **Correlación**: un bit depende del anterior (por ejemplo, por el ancho de banda limitado del circuito)
- La fuente se puede estropear o ser manipulada (temperatura, voltaje...)

Soluciones (NIST SP 800-90B):

- **Acondicionamiento**: comprimir muchos bits de entrada en menos bits de salida con entropía completa. Extractor de von Neumann, funciones hash, AES-CBC-MAC...
- **Tests de salud** continuos: detectar si la fuente deja de funcionar (por ejemplo, si da siempre el mismo valor)

<!--
Ejemplo: Intel. La fuente física (un circuito que oscila entre dos estados) pasa por un acondicionador AES-CBC-MAC. Su salida es la que devuelve la instrucción RDSEED. Además, alimenta un generador CTR_DRBG (AES) cuya salida devuelve RDRAND, mucho más rápida.
-->

## Extractor de von Neumann

Tomamos los bits por parejas:

- `01` → 0
- `10` → 1
- `00` y `11` → se descartan

Ejemplo: `11 01 00 10 10 11 01` → `0 1 1 0`

Funciona porque, si los bits son independientes y cada uno vale 1 con probabilidad $p$, entonces $P(01) = P(10) = p(1-p)$: los dos resultados son igual de probables aunque $p \neq 0.5$

Precio: se pierden como mínimo 3 de cada 4 bits de entrada

<!--
Con p = 0.5, una pareja produce un bit con probabilidad 2p(1-p) = 0.5: de media, 1 bit de salida por cada 4 de entrada. Si hay sesgo, se pierden aún más.

Limitación: von Neumann elimina el sesgo pero no la correlación entre bits. Por eso en la práctica se usan acondicionadores criptográficos (hash, CBC-MAC).
-->

# Generadores pseudoaleatorios criptográficos
<!-- _class: lead -->

*CSPRNG*, o *DRBG* (*Deterministic Random Bit Generator*) en terminología del NIST

## PRNG: definición

Un generador pseudoaleatorio (PRNG) es un algoritmo determinista que extiende una semilla realmente aleatoria en una secuencia mucho más larga que parece uniformemente aleatoria

**Definición formal**: sea $G$ un algoritmo determinista en tiempo polinomial que toma una semilla $s \in \{0,1\}^n$ y da como salida una cadena $G(s) \in \{0,1\}^{l(n)}$, con $l(n) > n$. $G$ es un PRNG si ningún algoritmo en tiempo polinomial puede distinguir $G(s)$ de una cadena $r$ uniforme de longitud $l(n)$ con ventaja no despreciable:

$$
\left| P[D(G(s)) = 1] - P[D(r) = 1] \right| \leq negl(n)
$$

<!--
En lenguaje comprensible: simplemente por inspección de la salida no podríamos saber si es una salida realmente al azar o fruto de un algoritmo determinista

Fíjate que "en tiempo polinomial" siempre lo entendemos como "en un tiempo razonable", y "ventaja no despreciable" como "acertar apreciablemente más de la mitad de las veces"

La confidencialidad perfecta decía que el algoritmo era seguro aunque el adversario tuviese recursos infinitos. La seguridad computacional es segura ante adversarios con recursos limitados (de tiempo o de computación o de ambas). Ese requisito "recursos limitados" en matemática formal se expresa como "en tiempo polinomial"

Es la misma definición que vimos con los cifrados de flujo en el tema 3: ChaCha20 es un PRNG cuya semilla es la clave y el nonce
-->

## Uniformidad no es seguridad
<!-- _class: with-warning -->

Una secuencia aleatoria debe tener **distribución uniforme a todos los niveles**: el 0 y el 1 con probabilidad 0.5; 00, 01, 10 y 11 con probabilidad 0.25... Hay baterías de tests estadísticos para comprobarlo: NIST SP 800-22, Dieharder, TestU01

**Pero no es suficiente**: el generador Mersenne Twister (el `random` de Python) pasa casi todos los tests, y con 624 salidas se puede predecir todo lo que generará después

Requisitos de un generador criptográfico:

- **Impredecibilidad**: tras ver $n$ bits, nadie puede predecir el bit $n+1$
- **Resistencia hacia atrás**: si roban el estado interno hoy, no pueden reconstruir las salidas anteriores
- **Recuperación**: tras un robo del estado, volver a ser seguro al recibir nueva entropía

<!--
Los tests estadísticos detectan generadores malos, pero no demuestran que un generador sea bueno. AES-CTR con una clave que todo el mundo conoce pasa todos los tests y es totalmente predecible.

Con la semilla, la secuencia queda determinada en su totalidad. En un cifrado de flujo eso es justo lo que queremos (el receptor regenera la misma secuencia con la clave). Al generar claves es un riesgo: quien conozca la semilla conoce todas las claves.
-->

## Arquitectura de un generador moderno

```
fuente física ─► acondicionamiento ─► semilla ─► DRBG ─► salida
 (ruido)          (hash, CBC-MAC)                  ▲
                                                   │
                                  nueva entropía (reseed periódico)
```

Estandarizado por el NIST en la serie SP 800-90:

- **SP 800-90B**: fuentes de entropía, acondicionamiento y tests de salud
- **SP 800-90A**: generadores deterministas: Hash_DRBG, HMAC_DRBG, CTR_DRBG (AES)
- **SP 800-90C**: cómo combinar los anteriores

Ejemplos: Linux mezcla la entropía con BLAKE2s y genera la salida con ChaCha20; Windows usa CTR_DRBG con AES

> [Cryptographic Algorithm Validation Program](https://csrc.nist.gov/projects/cryptographic-algorithm-validation-program/random-number-generators)

## Dual_EC_DRBG
<!-- _class: with-warning -->

Generador basado en curvas elípticas, incluido en el estándar NIST SP 800-90A en 2006

- 2007: Shumow y Ferguson muestran que quien conozca la relación secreta entre sus dos constantes $P$ y $Q$ puede predecir toda la salida a partir de unos pocos bytes
- 2013: los documentos de Snowden indican que la NSA impulsó su estandarización. Era el generador por defecto de la librería BSAFE de RSA
- 2014: el NIST lo retira del estándar
- 2015: se descubre que los cortafuegos Juniper lo usaban con una constante $Q$ cambiada por un atacante desconocido

Lección: desconfía de las constantes sin justificación ("*nothing-up-my-sleeve numbers*")

> https://projectbullrun.org/dual-ec/

## Generar números aleatorios en la práctica

Usa siempre el generador criptográfico del sistema operativo o de una librería criptográfica:

| Entorno | Usar | No usar |
|--|--|--|
| Linux | `getrandom()`, `/dev/urandom` | `rand()`, `random()` |
| Windows | `BCryptGenRandom` | `rand()` |
| Python | `secrets`, `os.urandom` | `random` |
| Java | `SecureRandom` | `java.util.Random` |
| JavaScript | `crypto.getRandomValues` | `Math.random` |
| OpenSSL | `RAND_bytes` | |

<!--
Linux: desde el kernel 5.18 (2022), /dev/random y /dev/urandom son el mismo generador. Antes, /dev/random se bloqueaba cuando "estimaba" que no había entropía suficiente, lo que causaba problemas sin aportar seguridad real. Hoy solo se bloquea al arrancar, hasta que el generador se ha inicializado con entropía suficiente. La llamada getrandom() hace lo mismo y es la recomendada.

El error de Kaspersky Password Manager fue exactamente este: usar un generador de la columna "No usar" para generar contraseñas.
-->

## Ejemplo: Python

```python
import random, secrets

# Mersenne Twister: rápido y estadísticamente bueno,
# pero predecible. Para simulaciones y juegos, NO para criptografía
random.seed(1234)
random.getrandbits(128)

# CSPRNG del sistema operativo: para claves, tokens y contraseñas
key = secrets.token_bytes(32)        # 256 bits
token = secrets.token_urlsafe(16)    # token para un enlace de "recuperar contraseña"
```

<!--
Fíjate: con la misma semilla, random devuelve siempre la misma secuencia. Prueba a ejecutarlo dos veces.

secrets no admite semilla: siempre lee del generador del sistema operativo.
-->

## Generación de claves

- Usa el generador criptográfico del sistema operativo o de una librería criptográfica. Nunca la salida directa de una fuente física ni un generador de propósito general
- La semilla tiene que tener al menos tanta entropía como el nivel de seguridad buscado: 128 o 256 bits
- Cuidado con los dispositivos que generan claves nada más arrancar y con las máquinas virtuales clonadas
- No reutilices nunca un valor aleatorio que tenga que ser único: *nonces*, el $k$ de ECDSA...
- Las claves más valiosas se generan dentro de un HSM, del que no salen nunca

> [NIST SP 800-133 Rev. 2: Recommendation for Cryptographic Key Generation](https://csrc.nist.gov/pubs/sp/800/133/r2/final) (2020)

<!--
Por qué la entropía de la semilla limita la clave: si la semilla tiene 32 bits de entropía (como en Profanity), da igual que la clave tenga 256 bits: el atacante solo tiene que probar 2^32 semillas.

EdDSA (Ed25519) y la variante determinista de ECDSA (RFC 6979) calculan el k de cada firma a partir de la clave privada y del mensaje, en lugar de generarlo al azar. Así se evita el desastre de la PS3 aunque el generador falle.
-->

# HSM: Hardware Security Module
<!-- _class: lead -->

## Funciones de un HSM

Un HSM es un dispositivo dedicado a:

- Generar claves "de calidad" (incluye un TRNG)
- Custodiarlas de forma segura
- Protegerlas contra uso ilegítimo
- Asegurar su correcto uso
- Secundarias: velocidad, volumen, portabilidad, clave compartida...

Idea clave: **las claves privadas nunca salen del HSM**. Las aplicaciones le piden "firma esto" o "descifra esto", y el HSM hace la operación dentro

## Formatos de HSM

- **Tarjetas inteligentes y tokens USB**: DNIe, tarjetas de firma, llaves FIDO2. Son "elementos seguros": pequeños HSM personales
- **Chips integrados**: TPM, Apple Secure Enclave, Android StrongBox
- **Tarjetas PCIe y equipos en red** (Thales Luna, Entrust nShield): autoridades de certificación, bancos (PIN de las tarjetas), DNSSEC
- **HSM en la nube**: AWS CloudHSM, Azure Managed HSM, Google Cloud HSM, y los servicios de gestión de claves (KMS) construidos sobre ellos

<!--
En sentido estricto, "HSM" se refiere a los equipos dedicados de las dos últimas categorías. Las tarjetas inteligentes y los TPM siguen la misma idea a pequeña escala.

El TPM y el Secure Enclave ya aparecieron en el tema de cifrado de discos.
-->

## HSM portátil y embebido
<!-- _class: center -->

![h:12em](images/random/dnie.png) ![h:12em](images/random/apple-t2.jpg)

DNI electrónico y chip Apple T2, que contenía el Secure Enclave de los Mac con procesador Intel

## HSM en red

![center](images/random/ncipher-xarxa.png)

<!--
nCipher, de la imagen, es ahora Entrust nShield
-->

## Requisitos

Para implementar las funciones anteriores hace falta:

- Generador de claves aleatorias (TRNG)
- Uso controlado verificable
    - protección física (no se puede leer el sistema de ficheros, o modificar el software sin "estropear" el HSM)
    - protección software (API con control de acceso)
- Área de ataque mínima (API "minimalista", hace más improbables los bugs o los fallos de seguridad)

## Certificación: FIPS 140-3

[FIPS 140-3](https://csrc.nist.gov/pubs/fips/140-3/final) (2019) es el estándar del NIST para módulos criptográficos, basado en ISO/IEC 19790. Los certifica el programa CMVP de EE. UU. y Canadá

Cubre: especificación del módulo, puertos e interfaces, roles y autenticación, seguridad física, entorno operativo, gestión de claves, autotests, ataques no invasivos...

En Europa: **Common Criteria** (ISO/IEC 15408). Para la firma cualificada de eIDAS, los HSM tienen que ser dispositivos cualificados (QSCD), certificados según EN 419 221-5

<!--
Un ejemplo de requisito: los requisitos del CA/B Forum exigen que las autoridades de certificación guarden sus claves en módulos FIPS 140 de nivel 3 o Common Criteria EAL 4+.
-->

## Niveles de seguridad FIPS 140-3

1. **Nivel 1**: requisitos básicos, sin protección física. Puede ser una librería software
1. **Nivel 2**: evidencia de manipulación (sellos, recubrimientos) y autenticación por roles
1. **Nivel 3**: resistencia y respuesta a la intrusión física (borrado de las claves, *zeroization*) y autenticación por identidad. Las claves solo salen cifradas
1. **Nivel 4**: envoltura física completa: detecta cualquier intrusión y los ataques ambientales (voltaje, temperatura) y responde borrando las claves

## PKCS #11
<!-- _class: smaller-font -->

[PKCS #11](https://docs.oasis-open.org/pkcs11/pkcs11-spec/v3.1/pkcs11-spec-v3.1.html) (*Cryptoki*) es la API estándar en C para hablar con HSM, tarjetas inteligentes y tokens. El mismo código funciona con dispositivos de cualquier fabricante

Operaciones:

- Inicio de sesión (PIN), gestión de sesiones y de objetos
- Generación de claves simétricas y asimétricas
- Cifrado y descifrado, simétrico y asimétrico
- Firma y verificación; MAC
- Acuerdo de claves (por ejemplo, para TLS)
- Generación de números aleatorios
- Ensobrado y desensobrado de claves (*key wrap/unwrap*)

Una clave marcada como `CKA_SENSITIVE` y no `CKA_EXTRACTABLE` no puede salir nunca del dispositivo en claro

<!--
PKCS: Public Key Cryptography Standards. Estándares de facto publicados por RSA Laboratories desde los años 90. Hoy PKCS #11 lo mantiene OASIS (versión 3.1).

Ejemplos de uso: Firefox ("dispositivos de seguridad"), OpenSSL, la lectura del DNIe con OpenSC, los HSM de las autoridades de certificación.
-->

## Partición de secretos

En claves muy importantes (por ejemplo, la de una CA raíz) un HSM puede no ser suficiente: ¿y si lo roban, se estropea o el único administrador desaparece?

Podemos dividir la clave en trozos y repartirlos entre varias personas:

- Dividir la cadena de bits en trozos **disminuye la seguridad**: si el atacante consigue una parte, tiene que adivinar menos bits
- $K = K_1 \oplus K_2 \oplus \dots \oplus K_n$, con $K_1 \dots K_{n-1}$ aleatorios: incondicionalmente seguro, pero frágil (la clave se pierde si se pierde una parte)
- [Algoritmo de Shamir](https://en.wikipedia.org/wiki/Shamir's_Secret_Sharing) (1979): incondicionalmente seguro y robusto. Permite recuperar la clave si se dispone de al menos $M$ de los $N$ trozos

<!--
Con XOR, n-1 trozos no dan ninguna información sobre la clave: es la misma idea que el one-time pad.
-->

## Algoritmo de Shamir

Para un umbral de $M$ trozos:

1. Escogemos un polinomio aleatorio de grado $M-1$ cuyo término independiente es el secreto: $f(0) = K$
1. Cada participante $i$ recibe un punto $(i, f(i))$
1. Con $M$ puntos se reconstruye el polinomio (interpolación de Lagrange) y se calcula $f(0)$
1. Con $M-1$ puntos o menos, cualquier secreto es igual de probable

Ejemplo con $M=2$ (una recta), módulo 97, secreto $K=42$: $f(x) = 42 + 7x \bmod 97$

Trozos: $(1, 49)$, $(2, 56)$, $(3, 63)$. Con dos cualesquiera se recupera la recta y $f(0) = 42$

<!--
Por dos puntos pasa una sola recta, pero por un único punto pasan infinitas: con un solo trozo no se sabe nada del secreto. Lo mismo para grado M-1: M puntos determinan el polinomio, M-1 no.

Las operaciones se hacen en un cuerpo finito (módulo un primo) para que no se filtre información por el tamaño de los números.

> Adi Shamir, "How to share a secret", Communications of the ACM, 1979. https://doi.org/10.1145/359168.359176
-->

## Ceremonias de claves

Las claves raíz se generan en una **ceremonia**: con testigos y auditores, grabada en vídeo y siguiendo un guion

- La clave se genera dentro del HSM y no sale nunca de él
- Para activar el HSM hacen falta $M$ de $N$ tarjetas inteligentes, en manos de personas distintas
- Ejemplo: la clave raíz de DNSSEC (la firma de toda la zona raíz de Internet). IANA hace varias ceremonias al año y en cada una hacen falta 3 de los 7 responsables (*Crypto Officers*) de cada instalación

> https://www.iana.org/dnssec/ceremonies

<!--
¿Lo podemos hacer "por software"? Sí, pero el secreto ha estado "en claro" en la RAM del ordenador al reconstruirse, y por tanto su exposición ha aumentado notablemente. En los HSM la partición de secretos es una funcionalidad habitual y la reconstrucción se hace dentro del dispositivo.
-->

# Resumen y referencias
<!-- _class: lead -->

## Resumen

- La criptografía necesita números aleatorios impredecibles: claves, *nonces*, *salts*, el $k$ de ECDSA...
- Muchos ataques famosos no rompen el algoritmo, sino el generador de números aleatorios
- Las fuentes físicas (TRNG) tienen sesgo: hay que acondicionarlas y vigilarlas
- En la práctica se usa un generador criptográfico (DRBG) alimentado por una fuente física: usa siempre el del sistema operativo
- Que una secuencia pase los tests estadísticos no la hace segura
- Los HSM generan y custodian claves que nunca salen del dispositivo. Certificación: FIPS 140-3, Common Criteria. API: PKCS #11
- Las claves más críticas se reparten con partición de secretos (Shamir)

## Referencias

- [NIST SP 800-90A Rev. 1](https://csrc.nist.gov/pubs/sp/800/90/a/r1/final), [SP 800-90B](https://csrc.nist.gov/pubs/sp/800/90/b/final) y [SP 800-90C](https://csrc.nist.gov/pubs/sp/800/90/c/final): generadores y fuentes de entropía
- [Random number generator enhancements for Linux 5.17 and 5.18](https://www.zx2c4.com/projects/linux-rng-5.17-5.18/). Jason A. Donenfeld, 2022
- [Mining Your Ps and Qs: Detection of Widespread Weak Keys in Network Devices](https://factorable.net/). Heninger et al., USENIX Security 2012
- [Project Bullrun: Dual EC](https://projectbullrun.org/dual-ec/)
- [How to share a secret](https://doi.org/10.1145/359168.359176). Adi Shamir, 1979
- [Verifying randomness](https://www.incibe-cert.es/en/blog/verifying-randomness). INCIBE-CERT

---
<!-- _class: last-slide -->
