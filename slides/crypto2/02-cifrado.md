---
marp: true
title: Criptografía - Sistemas de cifrado
author: Juan Vera
keywords: cifrado,confidencialidad,criptografía,simétrica,aes,chacha,asimétrica,rsa,dsa,curvas,elípticas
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
	section.a-story ul li {
 		list-style-type: none; text-align: center;
 	}
</style>

<!-- Nota: esta presentación es un resumen de los temas 02, 03, 04 y 05 y funciona como resumen de la asignatura "Criptografía y Teoría de Códigos" -->


# Sistemas de cifrado
<!-- _class: first-slide -->

**Cifrado simétrico y cifrado de clave pública**

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Confidencialidad](#4)
1. [Cifrado simétrico: AES](#12)
1. [Criptografía de clave pública / asimétrica](#24)
1. [Resumen y referencias](#39)

---
<!-- _class: with-info -->

Esta sesión es un resumen de la asignatura "Criptografía y teoría de códigos", donde desarrollamos los mismos conceptos en 4 o 5 sesiones. Encontrarás aquí más detalles técnicos de cada tema:

- <https://juanvvc.github.io/crypto/02-historia.html>
- <https://juanvvc.github.io/crypto/03-simetrica.html>
- <https://juanvvc.github.io/crypto/04-complejidad.html>
- <https://juanvvc.github.io/crypto/05-asimetrica.html>

Este tema es denso pero no se pretende aprender los detalles. Objetivo de la sesión: saber qué son los sistemas de cifrado simétrico y de clave pública, por qué son necesarios los tipos y cuándo se usa cada uno. **Fíjate en estos cuadros azules**

# Confidencialidad
<!--
_class: lead
header: Confidencialidad
-->

## Seguridad computacional (*computational secrecy*)
<!-- _class: with-info -->


Un sistema es seguro computacionalmente si cualquier algoritmo probabilístico en tiempo polinomial solo puede romper el algoritmo con probabilidad negligible en $|n|$, el tamaño de la clave

...con la tecnología actual: quizá en el futuro sea más fácil

Con la seguridad computacional hay que definir el objetivo: "quiero un sistema criptográfico que mantenga este mensaje secreto durante los próximos 100 años"

**Seguridad computacional**: un atacante puede romper el cifrado, pero necesitará gastar una cantidad desproporcionada de recursos para el valor del mensaje

> Introducción más detallada y matemática: https://intensecrypto.org/public/lec_02_computational-security.html

<!-- Desde que los matemáticos entraron en la criptografía, existen definiciones de todos los términos tan exactas y formales como incomprensibles para un profano. Esta definición matemática está puesta para mostraros que hay una teoría matemática detrás de todo lo que decimos, pero en este curso no entraremos en las matemáticas de la criptografía

Lo importante es que relajamos el sistema lo suficiente como para que, por un tiempo determinado, ningún atacante con unos recursos razonables pueda descifrar el mensaje -->

## Fuerza bruta
<!-- _class: center with-info -->


![w:10em](../images/generic/lock-1929089_640.jpg) ![w:17.5em](../images/generic/money-256319_640.jpg)

**Fuerza bruta**: probar todas las claves posibles una a una

<!--
Estos no son exactamente sistemas de cifrado, pero nos sirven para explicar lo que es la fuerza bruta.

¿Cómo abrirías la cerradura de la puerta? ¿Cómo puede un ladrón utilizar una tarjeta de crédito robada? ¿Qué estrategias se usan en cada caso para proteger el sistema?

Images: free for commercial use:

- https://pixabay.com/photos/money-cards-business-credit-card-256319/
- https://pixabay.com/photos/lock-combination-security-safety-1929089/
-->

---
<!-- _class: with-success -->

Posibles defensas contra la fuerza bruta:

- **Cerradura**: aumentando el tamaño de la clave, el atacante pasará más tiempo intentando abrir la cerradura
- **Tarjeta**: limitamos el número de intentos antes de bloquear la tarjeta, o hacemos que cada intento cueste dinero

Que el descifrado sea costoso tiene el problema de que también le costará al receptor, que descifra legítimamente. En los algoritmos de cifrado no se usa esta estrategia (sí con contraseñas: funciones lentas a propósito como Argon2 o PBKDF2)

Estrategia actual: **obligar al atacante a que tenga que probar muchas claves**

<!--

Por supuesto, el atacante puede intentar usar una llave maestra, o robar el PIN con ingeniería social. Ese tipo de ataques o bien es "romper un algoritmo" o bien "usar canales laterales". No vamos a considerarlos por ahora, vamos a considerar que los sistemas se usan cómo se han diseñado

-->

## Tamaños de clave
<!-- _class: with-info -->

<style scoped>
table { font-size: 60%; }
p {font-size: 75%; }
</style>

Contraseñas: podemos aumentar el tamaño de clave aumentando tanto el número como el tipo de caracteres

Tipo|Ejemplo|# de claves diferentes|Tamaño en bits
--|--|--|--
PIN de 4 números|3659|10000|$\log_2(10000)\approx13$ bits
4 letras mayúsculas|CASA|614656|$\log_2(614656)\approx 19$ bits
4 letras + especiales|Ca*4|33362176|25 bits
5 letras + especiales|Ca*4S|2535525376|31 bits
41 letras + especiales|o18uIo=...9f89fdA!S|$10^{77}$|256 bits
54 mayúsculas|KJASWE...SAJKSAJF|$10^{77}$|256 bits
77 números|923821321...12998|$10^{77}$|256 bits

En criptografía solemos medir la longitud de una clave con **la cantidad de bits que necesitamos para guardarla**

Medir las claves en bits nos permite comparar "su fortaleza": mismo número de bits, misma seguridad (si la clave se escoge al azar: las contraseñas que escogen las personas son mucho más predecibles)

<!--

Fíjate en estos casos:

- a mismo número de caracteres, mayores posibilidades (números...) aumenta el tamaño en bits
- a mismo número de posibilidades, aumentar el número de caracteres aumenta el tamaño en bits
- una contraseña de 54 letras mayúsculas tiene el mismo número de bits que una contraseña de 41 caracteres entre letras minúsculas, mayúsculas, números y caracteres especiales: misma seguridad

-->

---

Igual que en la leyenda del ajedrez...

Cada vez que aumentamos un bit se dobla el número de claves posibles

Eso tiene un crecimiento exponencial: rápidamente llegamos a números enormes

Hoy el mínimo para una clave simétrica es 128 bits, y se recomiendan 256 bits para proteger a largo plazo


![bg left](../images/historia/rice.jpg)

> https://web.archive.org/web/20241206182200/https://www.pragatiedible.com/the-legend-of-rice-and-chess-exponential-growth/

---

![w:30em center](../images/conceptos/cta2296-fig-0002-m.jpg)

<!--
- **Sin clave**: el emisor usa sólo el mensaje $m$ como argumento de la función criptográfica. Ejemplo: hash.

- **Clave simétrica**: misma clave $k$ para cifrar y descifrar un mensaje $m$. Emisor y receptor deben tener la misma clave. Ejemplo: AES, ChaCha...

- **Clave asimétrica**: claves diferentes para cifrar (pública) y descifrar (privada) un mensaje $m$. El emisor debe conoce la clave pública del receptor. Ejemplo: RSA
-->

---

Característica|Cifrado de clave secreta|Cifrado de clave pública
--|--|--
Eficiencia|Muy rápido|Lento
Claves|1 (secreta, compartida)|2 (una pública y otra privada)
Tamaño de clave típico|128-256 bits|2048-4096 bits (RSA), 256 bits (curvas elípticas)
Servicios|Confidencialidad e integridad (AEAD)|Intercambio de claves simétricas (Diffie-Hellman), firma digital (RSA, ECDSA, EdDSA)
Ejemplos|**AES**, ChaCha20|**RSA**, ECDSA, EdDSA, ECDH

<!--
ECDSA: Elliptic Curve DSA
EdDSA: Edwards-curve DSA (Ed25519)
ECDH: Elliptic Curve Diffie-Hellman

Ninguno de los algoritmos de clave pública de la tabla resiste un ordenador cuántico: se están sustituyendo por ML-KEM y ML-DSA (criptografía poscuántica)
-->


# Cifrado simétrico: AES
<!--
_class: lead
header: Cifrado simétrico AES
-->

Y sus "modos" de cifrado

## Criptografía simétrica o de clave secreta (SKC)
<!-- _class: with-info -->

![center w:20em](../images/simetrica/simetrica.svg)

- Ventajas: muy rápido
- Desventajas: ¿cómo compartimos la clave?
- Ejemplos actuales: **AES** (es el que veremos en detalle), ChaCha
- Ejemplos rotos u obsoletos: RC4, DES, 3DES

Una sola clave cifra y descifra. **Ambas partes tienen que conocer la clave**


<!-- Se llama cifrado simétrico o de clave secreta porque cifrar y descifrar es lo mismo, y con la misma clave, que tiene que permanecer secreta para todas las personas que no estén en la conversación -->

## Advanced Encryption Standard (AES)
<!-- _class: with-info -->

Es un **cifrado simétrico**: misma clave para cifrar y descifrar

[AES (FIPS 197, 2001)](https://doi.org/10.6028/NIST.FIPS.197-upd1) desarrollado por Vincent Rijmen y Joan Daemen (aka: Rijndael), que ganaron en 2000 el concurso celebrado por el NIST para sustituir a DES

![bg left:40%](../images/simetrica/leuven.jpg)

AES: sistema de cifrado simétrico por bloques con tres variantes: claves de 128, 192 o 256 bits

<!--
AES fue desarrollado por Vincent Rijmen y Joan Daemen en el COSIC de la KU Leuven, Bélgica.

Es totalmente ubicuo en la seguridad actual: se usa para todo, en todos lados. ChaCha20 es el único algoritmo que puede hacerle sombra.

Hay hardware especializado en cifrar y descifrar AES, entre ellas las CPUs de computadora de sobremesa.
-->


## AES: Cifrado de bloque

Divide el mensaje a cifrar en bloques de 128 bits (16 bytes) y cifra cada bloque

![center w:30em](../images/simetrica/ECB_encryption.svg)

<!--
Nota importante: la figura muestra un cifrado de bloque totalmente inseguro, como veremos en un momento

Fíjate: los bloques no tienen memoria, al contrario de lo que pasaba en el cifrado de flujo. Veremos que esto es una de sus debilidades.
-->

---

Práctica:

<https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/03/Demo_AES.ipynb>

## Modos de operación

![bg right w:90%](../images/simetrica/GCM.svg)

Receta que indica cómo aplicar un cifrado de bloque (que solo sabe cifrar un trozo fijo a la vez, por ejemplo de 128 bits) a un mensaje largo, y cómo conectar unos trozos con otros.

Objetivo: evitar repeticiones, añadir autenticación, eficiencia en el cifrado o descifrado...

<!--

Hoy se usan **modos autenticados (AEAD)**, que dan confidencialidad e integridad a la vez: AES-GCM (en la imagen) o ChaCha20-Poly1305

-->

## Ejemplo: modo ECB (Electronic Code-Book)

![center Wikipedia w:35em](../images/simetrica/ECB_encryption.svg)

No se debe usar un cifrado de bloque en modo ECB

## Vector de inicialización

Problema del modo ECB: si siempre ciframos igual el mismo mensaje, ¡un atacante sabrá que estamos repitiendo lo mismo que antes!

**Vector de inicialización (IV) o *nonce***: valor **no secreto** que se usa como entrada del modo de operación para que el cifrado sea diferente cada vez. Según el modo, tiene que ser impredecible (CBC) o basta con que **no se repita nunca con la misma clave** (CTR, GCM)

![bg right](../images/simetrica/loro.png)

## Ejemplo: modo CBC (Cipher Block Chaining)

![center Wikipedia w:35em](../images/simetrica/CBC_encryption.svg)

Fíjate: los bloques siguientes dependen de los anteriores, lo que evita que patrones en el mensaje de entrada se muestren en el cifrado

Rápido para descifrar, no tanto para cifrar

## Ejemplo: modo CTR (Counter)

![center Wikipedia w:35em](../images/simetrica/CTR_encryption.svg)

Fíjate: los bloques siguientes dependen de los anteriores, lo que evita que patrones en el mensaje de entrada se muestren en el cifrado

Rápido para cifrar y para descifrar (paralelizable). Es la base del modo GCM

## Modos autenticados (AEAD)
<!-- _class: smaller-font -->

AES puede usarse también con modos autenticados (AEAD, *Authenticated Encryption with Associated Data*): además de cifrar, detectan si el atacante ha cambiado algún byte durante la comunicación

- [GCM](https://en.wikipedia.org/wiki/Galois/Counter_Mode): el más usado (TLS, IPsec...)
- [CCM](https://en.wikipedia.org/wiki/CCM_mode)
- [OCB](https://en.wikipedia.org/wiki/OCB_mode)

El equivalente con ChaCha20 es ChaCha20-Poly1305 (RFC 8439)

TLS 1.3 solo admite cifrados AEAD: AES-GCM, AES-CCM y ChaCha20-Poly1305

![bg right w:80%](../images/simetrica/GCM.svg)

## Problema del cifrado simétrico
<!-- _class: with-info -->

![w:20em center](../images/simetrica/simetrica.svg)

El cifrado simétrico permite enviar mensajes computacionalmente seguros

Solo necesitamos que las dos partes tengan una clave secreta en común

¿Cómo conseguimos que las dos personas que no se han visto nunca tengan una clave secreta común?

<!--
Parecería que con lo que conocemos ya hemos resuelto el problema de comunicar dos personas de forma secreta

Pero en realidad tenemos un "elefante en la habitación": ¿cómo se intercambian una clave de forma segura dos personas que no han hablado nunca antes, ni tienen otra forma de comunicación que Internet?

Este es el problema de intercambio de clave. No fue resuelto hasta 1976 con una serie de conceptos completamente nuevos: cada persona tiene dos claves, una pública conocida por todo el mundo y otra privada y secreta. El algoritmo inventado en 1976 se llama Diffie-Hellman, y aún lo estamos utilizando.
-->

# Criptografía de clave pública / asimétrica
<!--
_class: lead
header: 'Clave pública y RSA'
-->

Diffie-Hellman, RSA y curvas elípticas

## Criptografía de clave pública / asimétrica
<!-- _class: with-info -->

![center w:25em](../images/asimetrica/asimetrica.svg)


Cada persona tiene dos claves:

- $pk$: clave pública de una persona, todos la conocen
- $sk$: clave privada. Solo el propietario la conoce, **nadie más puede conocer mi clave privada, ni siquiera las personas con las que hablo**

Una clave para cifrar y otra diferente para descifrar (relacionadas entre sí)

> Compara con criptografía simétrica: misma clave para cifrar y descifrar, Bob y Alice tienen que mantenerla en secreto
> Nota: para no confundirnos al hablar, usaremos siempre "de clave pública" y no "asimétrica", pero son sinónimos

## Esquema de cifrado

![w:17em center](../images/asimetrica/IMG_0056.PNG)

- Todos conocen la clave $K_{pub}$ de Bob, solo Bob conoce la clave $K_{priv}$
- **Cualquiera puede cifrar un mensaje para Bob, solo Bob puede descifrarlo**: confidencialidad
- Cuidado: con este tipo de cifrado solo podemos cifrar mensajes pequeños

## Esquema de firma electrónica

![w:17em center](../images/asimetrica/IMG_0055.PNG)

- Solo Bob puede firmar con su clave $K_{priv}$ y cualquiera puede verificar con $K_{pub}$
- Si la firma es válida, **todos saben que el mensaje solo pudo haberlo enviado Bob y que no ha cambiado: autenticación, integridad y no repudio**

<!--
 Nota: en RSA, firmar se parece a "cifrar con la privada", pero no en otros algoritmos
-->

## Protocolo Diffie-Hellman: intercambio de claves simétricas
<!-- _class: smaller-font -->

Utilizado para **acordar una clave simétrica entre dos personas antes de las comunicaciones**

1. Acuerdan un primo grande $p$ y un generador $g$ (públicos)
1. Alice escoge en secreto un número al azar $a$, y Bob, $b$
1. Se envían $A=g^{a} \mod p$ y $B=g^{b} \mod p$
1. Ambos calculan la misma clave: $s = B^{a} = A^{b} = g^{ab} \mod p$

Nadie cifra nada: un atacante ve $g$, $p$, $A$ y $B$, pero no sabe calcular $s$ (problema del logaritmo discreto)

Cuidado: D-H no autentica a la otra parte, así que necesita firmas digitales para evitar ataques *man in the middle*

![bg right:40% w:80%](../images/complejidad/Diffie-Hellman_Key_Exchange.svg)

## RSA: claves públicas y privadas

![bg left](../images/asimetrica/rsa-creators.jpg)

Fue el primer sistema de clave pública publicado que permitía cifrar y firmar (Diffie-Hellman, de 1976, solo acuerda claves)

Sigue usándose en la actualidad

[A method for obtaining digital signatures and public-key cryptosystems](https://doi.org/10.1145/359340.359342), Ron **R**ivest, Adi **S**hamir, Leonard **A**dleman, 1978

Está basado en la dificultad en factorizar números grandes

> Background: https://hsto.org/getpro/habr/post_images/453/10e/602/45310e602d784a489301bf1996edef68.jpg

<!--
Fundaron la empresa RSA Data Security (1982), hoy RSA Security, que ha cambiado varias veces de dueño

En 1973 Clifford Cocks había ideado un sistema equivalente en el GCHQ británico, pero se mantuvo en secreto hasta 1997

- Ron Rivest es también el creador de RC4 y MD5
- Adi Shamir hizo más aportaciones fundamentales a la criptografía
- Leonard Adleman ha seguido investigando en teoría de la complejidad
-->

## El protocolo RSA: generación de par de claves
<!-- _class: smaller-font -->

1. Escoge dos números primos $p$, $q$ grandes, aleatorios, distintos y de tamaño parecido
1. Calcula: $n = pq$. Su número de bits es el **tamaño de clave**
1. Calcula:
    - Protocolo original: $\phi = (p-1)(q-1)$
    - Versión moderna (función de Carmichael): $\lambda = \text{mcm}(p-1, q-1)$
1. Escoge $e \lt \phi$ que sea coprimo de $\phi$ (sin factores en común). En la práctica, casi siempre $e = 65537$
1. Calcula: $d = e^{-1} \mod \phi$
1. Claves:
    - $sk=\{d, n\}$
    - $pk=\{e, n\}$
1. $p$, $q$ y $\phi$ se mantienen en secreto. Las implementaciones guardan $p$ y $q$ en la clave privada para descifrar y firmar más rápido (teorema chino del resto, CRT)

---

```
Pública
(n=2630603903462120558125809399396223450806040372680184917638400134004105630494370342493606659294555239865975926870363332336960041351773437802844996
2255029778102289989887357059605220044360970230381740652986600375646373696626242320610515650620076120340628081660475500146892077996033767236927270182
8537602215507414332799741425399475043531193746968563077377733376432359188825062279559903677141193673153091026840234999533292241421899721978869014020
8976283873838133577327435068449969167496626845188284509563364587386450894233747711870685037802983577824461259620598113905244407969412571310155268827
7552820737028751605315371203,
e=65537,
)

Privada = (
 d=65966797154963181580662243579012213409634054816077176295723464611273744 5784209368657570206786645224675792016267924778145044323047983895563893008
 3840888153077224847625063240552390082229128053637009883905401282841148183 7313880619813772290479521644222050476532200834210308353422618818019634896
 5958329069626433396024443191332697619398764123276960421002286251863686698 7965253240001168546075012919946518601626499930973209433719541266102718357
 0159396494300709365681041634009027640598440177603208560540166080774664796 4863173392223008002189330713551460482658358006754041112981200147901797910
 7023936819256886594902951886215961,
 p=15822697433369222355195074603863028629561696669534834883621867737110843 4794283515182294734634893277974643854046993128130398000368136353140552823
 7493745905709679206798571773440040727909231340545918102174124482089157401 5605088840535382614556806210730724645276338593685838358134428454905802529
 9034018350606553019,
 q=16625508479447490830085422502172652004940406193549490218563143957880705 6440258428473283984392352130053211679280853003187348953863348572315206383
 2212176953714405103622793546369616228204678810506794297563950807636241311 2894942897951312307129681995544553786274227219646959297229170241434933080
 0995119347515600537,
 u=30088390481144180897480895140640860431430673453228981590701663357531214 5271086939508602764777052098733559342685009059287845166869379637330760407
 3641229883757561839424495924348864139753204431984483442776861335698636851 0894818412987303676062484214645876169072495669175070328712630890572849776
 0624230899012969)
```

Observa:

- Las claves RSA son números muy largos (aquí, $n$ tiene 2048 bits)
- La clave privada incluye $p$, $q$ y $u = p^{-1} \mod q$ para acelerar los cálculos (CRT)
- Hay una relación entre la clave pública y la privada: quien factorice $n$ obtiene la privada. Para claves de este tamaño, nadie sabe hacerlo en un tiempo razonable


## El protocolo: cifrado y descifrado

Cifrado: Para enviar un mensaje a Alice, obtengo su clave pública $pk_A=\{e, n\}$ y calculo:

$$c=m^e \mod n$$

Descifrado: Alice utiliza su clave privada $sk_A=\{d, n\}$

$$m'=c^d \mod n$$

Esto es RSA «de libro» (*textbook RSA*): en la práctica hay que añadir relleno aleatorio (OAEP) antes de cifrar

---

```
Mensaje: m = 15
Cifrado: c = 15^65537 mod n =
146518923157898550750845797756422582909965602133594148224713533429035690662
877089333191800989343731091434582118189737900924685043246863970602601647559
476127564452063155885039234588270884075383919139375857154336797575700945967
376036475891126660459477055805861556844336380594971351437050245957586788417
399923071984670082914246421728396789901716718119053925358392316683914149748
869173787765511034380346234832727693755962918267253273844383197389866327012
828067084424126211072829965940147602780156583877527164084623124983942769843
889085641478571094937228508319226313397767348269710012509779606951151711442
05893410465206694
```

Observa:

- En RSA solo podemos cifrar números. Si queremos cifrar un mensaje de texto, primero lo convertimos a un número
- El resultado también es un número
- RSA puede cifrar como máximo números menores que $n$ (con relleno OAEP, aún menos: 190 bytes con una clave de 2048 bits)
- Con OAEP, cifrar dos veces el mismo mensaje da resultados diferentes

<!--
Este es el cifrado «de libro», sin relleno, con la clave de la transparencia anterior: c = 15^e mod n. Se puede comprobar en Python con pow(15, 65537, n), y descifrar con pow(c, d, n)
-->

## Velocidad de proceso
<!-- _class: with-info -->

Para crear el par de claves hay que buscar:

- números muy grandes que sean primos (y otras condiciones): $p$ y $q$
- un número $e$ que sea coprimo de $\phi$ (normalmente, $e=65537$)
- inversos de un número entero: $d=e^{-1} \mod \phi$

Es decir: la elección de un par de claves **es un proceso lento** comparado con otros sistemas: de milisegundos a segundos, según el tamaño

Cifrar y verificar firmas **es rápido** porque $e$ es pequeño. Descifrar y firmar es más lento, y más que con curvas elípticas

En cualquier caso, el cifrado de clave pública es **muy lento comparado con cualquier proceso de cifrado simétrico**

## Tamaño de claves
<!-- _class: with-info -->

Contra la factorización (RSA) y el logaritmo discreto (D-H) existen algoritmos **subexponenciales** (GNFS, cálculo de índices), mucho más rápidos que la fuerza bruta

Por eso: la criptografía de clave pública basada en estos problemas necesita claves mucho más largas que la criptografía simétrica

No es porque falten primos: hay unos $2^{4084}$ primos menores que $2^{4096}$ ([teorema de los números primos](https://en.wikipedia.org/wiki/Prime_number_theorem))

## Tamaño de clave
<!-- _class: smaller-font -->

Simétrica (bits)|RSA (bits)|D-H ($p$, $q$)
--|--|--
80|1024|1024, 160
112|2048|2048, 224
128|3072|3072, 256
192|7680|7680, 384
256|15360|15360, 512

Es decir: para intercambiar una clave AES-256 aprovechando todos sus bits, necesitamos claves RSA de 15360 bits

El tamaño más habitual de RSA es 2048 bits (112 bits de fortaleza, aceptable hasta 2030). Con RSA de 3072 o 4096 bits podremos intercambiar una clave equivalente a AES-128

La gran ventaja de las curvas elípticas en criptografía (ECC) es que nos permiten utilizar criptografía de clave pública con una clave **mucho más pequeña** y pone la criptografía de clave pública al alcance de pequeños dispositivos

> https://www.keylength.com/en/compare/


<!--
Nota: podemos intercambiar claves AES-256 con un D-H de 1024 bits. Solo que, de forma efectiva, solo estaremos escogiendo 80 bits de la clave AES-256. Es decir, sería equivalente a un (no existente) AES-80

A cambio, las curvas elípticas son más complejas de entender y programar pero eso como usuarios no es algo que importe

Ni RSA, ni D-H, ni las curvas elípticas resisten un ordenador cuántico suficientemente grande. Por eso se están adoptando algoritmos poscuánticos: ML-KEM para acordar claves y ML-DSA para firmar (NIST, 2024)

-->

## Usos de la criptografía de clave pública
<!-- _class: with-info -->

¿Por qué no la usamos para todo?

- Es mucho más lenta que la criptografía simétrica (de clave secreta) como AES/ChaCha20
- Solo permite cifrar textos muy cortos

Pero tiene otras ventajas:

- La otra parte solo tiene que conocer nuestra clave pública para poder comunicarse, y la clave pública no es secreta
- Es la única que nos permite firmas digitales
- A través de las firmas podemos autenticar a la otra parte

Problema de la criptografía de clave pública: ¿cómo hacemos llegar nuestra clave pública a nuestros interlocutores sin que un atacante pueda cambiarla y hacerse pasar por nosotros?

## Criptografía híbrida: lo mejor de los dos mundos

1. Usamos **criptografía de clave pública** para:
    - Identificar con quién estamos hablando: firmas RSA, ECDSA o EdDSA
    - Intercambiar una clave secreta: Diffie-Hellman (y su versión moderna ECDH, combinada ya con ML-KEM poscuántico en TLS)
1. Una vez que tenemos la clave, seguimos con **cifrado simétrico** autenticado: AES-GCM o ChaCha20-Poly1305

![bg right:50%](../images/conceptos/https.png)

> https://blog.bytebytego.com/p/how-https-works-youtube-diagram-as

# Resumen y referencias
<!--
_class: lead
header: ''
-->

## Criptografía simétrica o de clave secreta (SKC)

![center w:20em](../images/simetrica/simetrica.svg)

- Una sola clave cifra y descifra. **Ambas partes tienen que conocer la clave**
- Ventajas: muy rápido
- Desventajas: ¿cómo compartimos la clave?
- Cifrado simétrico de bloque (AES):
    - Se divide el mensaje en bloques de 128 bits
    - El modo de operación encadena los bloques para que bloques iguales no den cifrados iguales. Hoy se usan modos autenticados (AEAD) como GCM

<!-- Se llama cifrado simétrico o de clave secreta porque cifrar y descifrar es lo mismo, y con la misma clave, que tiene que permanecer secreta para todas las personas que no estén en la conversación -->

## Criptografía de clave pública / asimétrica

![center w:25em](../images/asimetrica/asimetrica.svg)


Cada persona tiene dos claves:

- $pk$: clave pública de una persona, todos la conocen
- $sk$: clave privada. Solo el propietario la conoce, **nadie más puede conocer mi clave privada, ni siquiera las personas con las que hablo**
- Desventaja: mucho más lento que la criptografía simétrica
- Ejemplos: RSA, ECDSA, EdDSA, Diffie-Hellman (DH) y sus versiones sobre curvas elípticas. Poscuánticos: ML-KEM, ML-DSA

---

Característica|Cifrado de clave secreta|Cifrado de clave pública
--|--|--
Eficiencia|Muy rápido|Lento
Claves|1 (secreta, compartida)|2 (una pública y otra privada)
Tamaño de clave típico|128-256 bits|2048-4096 bits (RSA), 256 bits (curvas elípticas)
Servicios|Confidencialidad e integridad (AEAD)|Intercambio de claves simétricas (Diffie-Hellman), firma digital (RSA, ECDSA, EdDSA)
Ejemplos|**AES**, ChaCha20|**RSA**, ECDSA, EdDSA, ECDH


<!--
ECDSA: Elliptic Curve DSA
EdDSA: Edwards-curve DSA (Ed25519)
ECDH: Elliptic Curve Diffie-Hellman

Ninguno de los algoritmos de clave pública de la tabla resiste un ordenador cuántico: se están sustituyendo por ML-KEM y ML-DSA (criptografía poscuántica)
-->

## De servicios de seguridad a primitivas

Objetivo|Primitiva|Algoritmos
--|--|--
**Confidencialidad**|cifrado simétrico|AES, ChaCha20
**Integridad**|código de autenticación de mensajes (MAC), cifrado autenticado|HMAC-SHA256, AES-GCM, ChaCha20-Poly1305
**Autenticidad**|firma digital|RSA, ECDSA, EdDSA, ML-DSA
**No repudio**|firma digital|RSA, ECDSA, EdDSA, ML-DSA
**Acordar clave**|acuerdos de clave/encapsulación|ECDH (Diffie-Hellman), ML-KEM

## Referencias

- [Block Cipher Techniques](https://csrc.nist.gov/projects/block-cipher-techniques), NIST
- [Recommendation for Key Management: Part 1 – General](https://doi.org/10.6028/NIST.SP.800-57pt1r5), NIST SP 800-57 Pt. 1 Rev. 5, 2020
- [BSI TR-02102-1: Cryptographic Mechanisms: Recommendations and Key Lengths](https://www.bsi.bund.de/SharedDocs/Downloads/EN/BSI/Publications/TechGuidelines/TG02102/BSI-TR-02102-1.pdf), BSI (actualización anual)
- [New directions in cryptography](https://doi.org/10.1109/TIT.1976.1055638), Whitfield Diffie y Martin Hellman, 1976
- [Asymmetric Encryption - Simply explained](https://www.youtube.com/watch?v=AQDCe585Lnc)
- [Diffie-Hellman Key Exchange explained (Python)](https://medium.com/@sadatnazrul/diffie-hellman-key-exchange-explained-python-8d67c378701c)


# ¡Gracias!
<!-- _class: last-slide -->
