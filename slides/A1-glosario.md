---
marp: true
title: Criptografía - Glosario
author: Juan Vera
keywords: criptografía,glosario,conceptos básicos,acrónimos,aritmética modular,xor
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

# Glosario
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

---
<!-- _class: cool-list toc -->

1. [Definiciones generales](#3)
1. [Matemáticas](#17)

Resumen de los [conceptos básicos](01-conceptos.html) del curso

# Definiciones generales
<!--
_class: lead
header: Definiciones
-->

## Definiciones básicas

- $m$ **texto en claro**: mensaje que queremos proteger
- $c$ **mensaje cifrado**: mensaje protegido
- $e()$ y $d()$ **algoritmos de cifrado y descifrado**: convierten un texto en claro en un mensaje cifrado o al revés
- $k_1$ y $k_2$: **clave criptográfica de cifrado o descifrado**: parámetro de los algoritmos de cifrado y descifrado. La clave de descifrado siempre es secreta; la de cifrado, solo en criptografía simétrica

<!--
No confundas clave criptográfica y contraseña.

Contraseña: texto que un humano recuerda para entrar en algún sitio, abrir una clave criptográfica... Las contraseñas no suelen tener la suficiente seguridad para un protocolo criptográfico.

En ocasiones podremos crear (también se dice "derivar") una clave criptográfica a partir de una contraseña, aunque no siempre es buena idea porque los humanos son muy malos para escoger contraseñas.
-->

## Modelo de sistema criptográfico
<!-- _class: two-columns with-header -->

![center w:25em](images/conceptos/cryptosystem.jpg)

- Mensaje o texto en claro: $m$
- Cifrado: $c = e(k_1, m)$
- Descifrado: $m' = d(k_2, c)$
- Objetivo: $m=m'$

## Los amigos de Alice

![bg right w:35em](images/conceptos/alice_and_bob.png)

Por tradición, cuando se describen protocolos criptográficos:

- Alice y Bob son dos personas que quieren intercambiar información
- Charlie será otro participante legítimo, cuando lo necesitemos
- Eve es un atacante pasivo, solo escucha
- Mallory es atacante activo, modifica mensajes

Fíjate: A, B, C, E y M

> Alice y Bob: https://www.explainxkcd.com/wiki/index.php/177:_Alice_and_Bob

## Servicios de seguridad principales

- **Confidencialidad**: solo el legítimo destinatario debe poder ser capaz de leer el contenido del mensaje original o de sacar cualquier información estadística.
- **Integridad**: el destinatario debe ser capaz de verificar que el contenido del mensaje original no ha sido modificado
- **Autenticidad**: el destinatario debe ser capaz de verificar que el emisor es realmente el autor del mensaje
- **No repudio**: el emisor no debe ser capaz de negar que es el autor del mensaje

## Servicios de seguridad secundarios

- **Autorización**: ¿está el interlocutor autorizado a acceder a estos datos?
- **Acuerdo de claves**: permite que un grupo de actores genere una clave compartida sin que nadie externo al grupo pueda conocerla
- **Partición de secretos**: permite repartir un secreto entre un grupo de actores, exigiendo un mínimo de actores para recomponerlo

Y una primitiva que necesitan casi todos los demás: el **generador de números pseudoaleatorios** (PRNG), que genera una secuencia aparentemente aleatoria para cualquiera que no conozca la semilla. En criptografía tiene que ser un CSPRNG: impredecible aunque se conozcan las salidas anteriores ([anexo A5](A5-rng.html))

## Primitivas criptográficas
<!-- _class: smaller-font -->

Tipo|Descripción|Características|Uso|Ejemplos
--|--|--|--|--
**Sin clave**|El emisor usa solo el mensaje $m$ como argumento de la función criptográfica|Algoritmos eficientes y muy rápidos|Resumen de mensajes; integridad solo si el hash llega por un canal fiable|SHA-256, SHA-3
**Clave simétrica/secreta**|Misma clave $k=k_1=k_2$ para cifrar y descifrar|Algoritmos eficientes y rápidos|Cifrado de las comunicaciones; integridad y autenticidad con un MAC|AES, ChaCha20, HMAC
**Clave asimétrica/pública**|Claves diferentes para cifrar $k_1$ y descifrar $k_2$ un mensaje $m$|Algoritmos complejos y lentos|Firma digital, autenticación de las partes, acuerdo de claves|RSA, ECDSA (solo firma), ECDH

---

![center w:30em](images/conceptos/cta2296-fig-0002-m.jpg)

## Servicios de seguridad a primitivas

Objetivo|Primitiva|Algoritmos
--|--|--
**Confidencialidad**|cifrado simétrico|AES, ChaCha20
**Integridad**|hash, MAC, cifrado autenticado (AEAD)|SHA-256, HMAC, AES-GCM
**Autenticidad**|MAC, firma asimétrica|HMAC, RSA, ECDSA
**No repudio**|firma asimétrica|RSA, ECDSA
**Acordar clave**|acuerdos de clave/encapsulación|ECDH, ML-KEM

<!--
Fíjate en la diferencia entre autenticidad y no repudio: un MAC prueba al receptor que el mensaje viene de alguien que conoce la clave compartida, pero no puede probarlo ante un tercero, porque el receptor también conoce la clave. Solo la firma asimétrica ofrece no repudio.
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

## Criptografía de clave pública / asimétrica
<!-- _class: with-info -->

![center w:25em](images/asimetrica/asimetrica.svg)


Cada persona tiene dos claves:

- $pk$: clave pública de una persona, todos la conocen
- $sk$: clave privada. Solo el propietario la conoce, **nadie más puede conocer mi clave privada, ni siquiera las personas con las que hablo**

Una clave para cifrar y otra diferente para descifrar (relacionadas entre sí)

> Compara con criptografía simétrica: misma clave para cifrar y descifrar, Bob y Alice tienen que mantenerla en secreto
> Nota: para no confundirnos al hablar, usaremos siempre "de clave pública" y no "asimétrica", pero son sinónimos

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

## Acrónimos

<!-- _class: smaller-font -->

- [AES](03-simetrica.html): Advanced Encryption Standard, algoritmo estándar de cifrado simétrico
- [AEAD](03-simetrica.html): Authenticated Encryption with Associated Data, cifrado autenticado (AES-GCM, ChaCha20-Poly1305)
- [IV / *nonce*](03-simetrica.html): valor público que hace que cada cifrado sea diferente. No debe repetirse nunca con la misma clave
- [D-H](04-complejidad.html): Protocolo de acuerdo de claves Diffie-Hellman
- [KDF](04-complejidad.html): Key Derivation Function, deriva claves a partir de un secreto compartido o una contraseña (HKDF, Argon2)
- [RSA](05-asimetrica.html): Sistema de firma digital y cifrado asimétrico
- [ECC](05-asimetrica.html): Elliptic Curve Cryptography, criptografía sobre curvas elípticas
- [ECDH](05-asimetrica.html): Diffie-Hellman sobre curvas elípticas
- [ECDSA / EdDSA](05-asimetrica.html): Sistemas de firma digital sobre curvas elípticas

---
<!-- _class: smaller-font -->

- [SHA](06-hashes.html): Secure Hash Algorithm, familia de funciones de hash (SHA-2, SHA-3)
- [MAC / HMAC](06-hashes.html): Message Authentication Code, resumen con clave que da integridad y autenticidad. HMAC es el MAC basado en una función de hash
- [PKI / CA](07-pki.html): Public Key Infrastructure / Certification Authority, sistema de certificados para distribuir claves públicas
- [TLS](A2-protocolos.html): Transport Layer Security, protocolo de comunicación que combina en varias etapas cifrado simétrico y asimétrico
- [ML-KEM / ML-DSA](10-postcuantica.html): algoritmos post-cuánticos de encapsulación de claves y de firma (FIPS 203 y 204)
- [OAuth / OIDC](11-autenticacion.html): OAuth delega autorizaciones a una aplicación; OpenID Connect, construido sobre OAuth, autentica al usuario
- [CSPRNG](A5-rng.html): Cryptographically Secure Pseudo-Random Number Generator, generador de números aleatorios apto para criptografía
- [HSM](A5-rng.html): Hardware Security Module, dispositivo que guarda claves y opera con ellas sin que salgan nunca

# Matemáticas
<!--
_class: lead
header: Matemáticas
-->


## Logaritmos y exponenciaciones

Algunas fórmulas útiles para el curso:

$$
\begin{aligned}
(x^a)(x^b) &= x^{a+b} \\
(x^a)^b &= x^{ab} \\
\log_x (ab) &= \log_x a + \log_x b \\
a \log_x b &= \log_x (b^a) \\
\end{aligned}
$$

## Aritmética modular

$$a \mod b = m$$

Significa: $a$ dividido entre $b$ da lo que sea y de resto $m$. **Lo único que interesa en la aritmética modular es el resto de la división**.

Ejemplos:

$$
\begin{aligned}
9 \mod 3 &= 0 \\
10 \mod 3 &= 1 \\
11 \mod 3 &= 2 \\
12 \mod 3 &= 0 \\
13 \mod 3 &= 1
\end{aligned}
$$

<!-- La aritmética modular produce ciclos: módulo 3, los restos son 012012012...

Si hacemos lo que sea módulo N, el resultado estará entre 0 y N-1. Es decir, hay N posibles resultados

Usaremos constantemente la aritmética modular en sistemas de cifrado asimétrico (tema 4 y siguientes)

-->


## XOR

Operación XOR de dos cadenas binarias: $a \oplus b=c$

El bit de la posición $x$ de $c$, $c_x$ tiene: (1) $a_x$ si el bit $b_x$ es 0; (2) el bit cambiado de $a_x$ si $b_x$ es 1.

También se puede entender como que $c$ es la suma binaria de $a$ y $b$, sin acarreo.

$$
\begin{aligned}
...1010...\oplus...1100...&=...0110... \\
...1010...\oplus...0101...&=...1111... \\
...1010...\oplus...0000...&=...1010... \\
...1010...\oplus...1111...&=...0101...
\end{aligned}
$$

---

Propiedades de XOR. Fíjate:

- $a \oplus 0000...0000 = a$. XOR con todos 0, es el mismo mensaje
- $a \oplus 1111...1111 = NOT\ a$. XOR con todos 1, cambia todos los bits
- $a \oplus b = b \oplus a$. XOR es conmutativo.
- $a \oplus (b \oplus c) = (a \oplus b) \oplus c$. XOR es asociativo.
- $a \oplus a = 0000...0000$. XOR consigo mismo da todo 0
- $(a \oplus b) \oplus b = a$. Aplicar dos veces el XOR con el mismo valor devuelve el original: **descifrar es repetir el XOR con la misma clave**

XOR es una operación muy común en criptografía que usaremos en el tema 3, y la base de muchos algoritmos criptográficos: el mensaje cifrado es muchas veces el mensaje en claro $\oplus$ algo, como por ejemplo una clave.

<!--
Pero solo XOR no es suficiente para un algoritmo: si la clave es 0000, ¡el texto cifrado será el texto en claro! Y si se reutiliza la clave, el XOR de dos textos cifrados es el XOR de los dos textos en claro
-->

# ¡Gracias!
<!-- _class: last-slide -->
