---
marp: true
title: Criptografía - Criptografía asimétrica
author: Juan Vera
keywords: criptografía,asimétrica,rsa,dsa,diffie-hellman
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
    section.a-story ul li {
        list-style-type: none; text-align: center;
    }
</style>

# Criptografía de clave pública / asimétrica
<!-- _class: first-slide -->

**RSA y curvas elípticas**

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

# Como decíamos ayer...

![w:25em center](images/simetrica/simetrica.svg)

Los cifrados de flujo (ej. ChaCha) y de bloque (ej. AES) permiten enviar mensajes computacionalmente seguros. Con Diffie-Hellman, dos personas que no se han conocido nunca pueden tener una clave común.

¿Qué hay de los demás servicios de seguridad?

<!--
Ya sabemos cifrar con criptografía simétrica (tema 3) y acordar una clave con Diffie-Hellman (tema 4).

Pero los servicios de seguridad no son solo confidencialidad: también necesitamos autenticación, integridad y no repudio. Diffie y Hellman ya lo sabían en 1976, y propusieron una idea más ambiciosa que el intercambio de claves: la criptografía de clave pública.
-->

---

El protocolo de intercambio de claves Diffie-Hellman permitió por primera vez en la historia que dos personas cualquiera que no se conocían mantuviesen una conversación confidencial por medios digitales...

...pero su artículo no se llamó "Solución al problema de intercambio de claves". Tenía un título mucho más ambicioso: [Nuevas direcciones en la criptografía](https://doi.org/10.1109/TIT.1976.1055638)

¿Qué direcciones eran esas?

![bg right:30%](images/asimetrica/signpost-giving-directions.jpg)

> Foto: https://www.publicdomainpictures.net/en/view-image.php?image=363738&picture=signpost-giving-directions (CC0)

<!--
Atención: este tema es matemáticamente denso, pero no es necesario seguir todos los detalles. Si tienes interés en los detalles, por favor, consulta los papers y libros especializados.

Los objetivos del tema son conocer la base de la criptografía de clave pública, cómo funciona y cómo se usa.
-->

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Criptografía de clave pública / asimétrica](#5)
1. [RSA](#25)
1. [Curvas elípticas](#39)
1. [Los límites de la criptografía de clave pública](#57)
1. [Resumen y referencias](#61)

# Criptografía de clave pública / asimétrica
<!--
_class: lead
header: 'Criptografía de clave pública'
-->

## Firmado digital de contratos

[New Directions in Cryptography](https://doi.org/10.1109/TIT.1976.1055638) (Whitfield Diffie y Martin Hellman, 1976) exploraba qué se necesitaba para que dos empresas pudiesen firmar un contrato mercantil:

1. **Confidencialidad**, sin tener una clave secreta común
1. **Autenticación** de la identidad (llamada "autenticidad de usuario" en el paper original)
1. **Integridad** del contrato (llamada "autenticidad del mensaje")
1. **No repudio** del contrato por ninguna de las partes

Es la lista que conocemos como "los servicios básicos de seguridad" ([tema 1](01-conceptos.html))

---

El primer punto, "confidencialidad", se resolvía con los cifrados que estaban apareciendo ese mismo año (DES)...

...pero se necesitaba intercambiar primero una clave simétrica

Propuesta: protocolo de intercambio de claves

Y se dieron cuenta: se puede extender la misma idea para solucionar todo lo demás

![bg right](images/complejidad/Public_key_shared_secret.svg)

## Criptografía de clave pública / asimétrica

![center w:25em](images/asimetrica/asimetrica.svg)


Cada persona tiene dos claves:

- $pk$: clave pública de una persona, todos la conocen
- $sk$: clave privada. Solo el propietario la conoce, **nadie más puede conocer mi clave privada, ni siquiera las personas con las que hablo**

Hay una relación matemática entre ambas: no puedes escogerlas al azar. Pero si conoces la pública, no puedes calcular la privada en un tiempo razonable

> Nota: usaremos "criptografía de clave pública" siempre en vez de "asimétrica", para no confundirnos con la "criptografía simétrica"

<!--

Fíjate que no estoy diciendo que la pública se use para cifrar y la privada para descifrar o viceversa

En RSA, si cifras con una puedes descifrar con la otra, y eso permite cifrar o firmar documentos. Otros algoritmos (DSA, ECDSA) solo sirven para firmar, y la firma no es «cifrar con la privada»: se firma con la privada y se verifica con la pública

-->

## Usos de la criptografía de clave pública

Según qué clave usemos, podemos hacer dos cosas:

- cifrar mensajes con la clave pública del destinatario --> **servicio de confidencialidad/distribución de claves**
- firmar digitalmente mensajes con la clave privada propia --> **servicios de autenticación, integridad y no repudio**

La criptografía simétrica también nos permitía cifrar, pero no firmar

<!--
Veremos que la criptografía de clave pública usa el cifrado principalmente para distribuir claves, pero el cifrado real de un mensaje se sigue haciendo con criptografía simétrica
-->

## Esquema de cifrado

![w:17em center](images/asimetrica/IMG_0056.PNG)

- Todos conocen la clave $K_{pub}$ de Bob, solo Bob conoce la clave $K_{priv}$
- **Cualquiera puede cifrar un mensaje para Bob, solo Bob puede descifrarlo**: confidencialidad

## Esquema de firma electrónica

![w:17em center](images/asimetrica/IMG_0055.PNG)

- Solo Bob puede firmar con su clave $K_{priv}$ y cualquiera puede verificar con $K_{pub}$
- Si la firma es válida, **todos saben que el mensaje solo pudo haberlo enviado Bob y que no ha cambiado: autenticación, integridad y no repudio**

<!--
 Nota: en RSA, firmar se parece a "cifrar con la privada", pero no en otros algoritmos
-->


## Funciones de un solo sentido y funciones trampa
<!-- _class: with-success -->

Las matemáticas de la criptografía de clave pública utilizan funciones de un solo sentido:

- Si conoces $a$, entonces calcular $A=f(a)$ es fácil (problema P, tiempo polinomial)
- Si conoces $A$, entonces calcular $a=f^{-1}(A)$ es muy difícil: nadie conoce un algoritmo en tiempo polinomial

Una **función trampa** (*trapdoor function*) es una función de un solo sentido que se vuelve fácil de invertir si conoces un secreto: la trampa

D-H (1976) usa una función de un solo sentido. La primera función trampa publicada fue RSA (1977)

---

Vimos en teoría de la complejidad que los problemas NP (pero probablemente no P, no NP-Completos) son buenos candidatos para estas funciones

La mayor parte de problemas NP **solo son difíciles en el caso general**. Es decir: tenemos **algoritmos eficientes que funcionan casi siempre**. Ejemplo: sudoku

Pero necesitamos que calcular $a=f^{-1}(A)$ sea muy difícil **siempre**, o al menos para casi cualquier clave escogida al azar

La dificultad ha sido encontrar esos problemas matemáticos que fuesen difíciles **siempre**

## Problema del Logaritmo Discreto, revisitado
<!-- _class: a-story -->

Resuelve la $x$:

- $$2^x = 1024$$
* $$x = \log_2(1024) = 10$$
* Eso es fácil y se puede extender a cualquier problema similar:
* Si te dan $n$ y $N$ y te preguntan $n^x=N$...
* $x = \log_n N$

> Para más detalles de este problema, consulta [tema 4](04-complejidad.html)

---
<!-- _class: a-story -->

Resuelve la $x$:

- $2^x \mod 19 = 13$
* Ten en cuenta: $0 \le x \lt 18$. Puedes probar los números uno a uno
* Solución: $x = 5$
* Si no has podido resolverlo, no es porque no tengas suficientes conocimientos... es que no sabemos hacerlo rápidamente: [Problema del Logaritmo Discreto](https://es.wikipedia.org/wiki/Logaritmo_discreto) (DLP)
* ...pero calcular $2^5 \mod 19 = 13$ es rápido
* El DLP es una función de un solo sentido
* ...probablemente. Recuerda [tema 4](04-complejidad.html): no sabemos si P=NP

<!--
Recuerda que en realidad no sabemos si el DLP es difícil: solo lo sospechamos muy fuertemente
-->

---
<!-- _class: a-story -->

La dificultad está en la aritmética modular: partiendo del resultado, no es fácil saber cuántas vueltas ha dado a la rueda

Ejemplo: ¿cuánto vale x? Recuerda que $0 \lt x \lt 17$

$$3^{x} \mod 17 = 1$$

![center w:25em](images/asimetrica/clockmod.png)


> https://miro.medium.com/max/2400/1*YZieEVE_LsNK4i94KNnZqg.png

---
<!-- _class: smaller-font -->

Problema: resuelve $m$ dado $g$, $p$ y $c$ en la ecuación $g^m \mod p = c$

Si probamos con $p=12$, que no es primo, el problema:

$$2^m \mod 12 = 8$$

Tiene muchas soluciones (compruébalo):

$$
\begin{aligned}
m &= 3 \text{, ya que: } 2^3 \mod 12 = 8 \mod 12 = 8\\
m &= 5 \text{, ya que: }  2^5 \mod 12 = 32 \mod 12 = 8\\
m &= 7\\
m &= 9\\
m &= 11 \dots
\end{aligned}
$$

Pero: 

$$2^m \mod 12 = 5$$

no tiene solución para ningún número $m$ entero

---

Problema: resuelve $m$ dado $g$, $p$ y $c$ en la ecuación $g^m \mod p = c$

**Si el módulo $p$ es primo y $g$ es un generador, la solución de $g^m \mod p = c$ (con $c \neq 0$) siempre existe y es única para $0 \le m < p-1$**, que es lo que interesa para poder cifrar y descifrar:

$g$ también tiene restricciones, aunque normalmente $g=2$ o $g=3$

## Protocolo Diffie-Hellman, revisitado
<!-- _class: smaller-font -->

Dos usuarios $Alice$ y $Bob$ que no se han visto nunca:

1. Acuerdan un primo grande $p$ y un generador $g$ (públicos)
1. Alice escoge en secreto un número al azar $a$, y Bob, $b$ (privados)
1. Se envían entre ellos:
    - $Alice \rightarrow Bob: A=g^{a} \mod p$
    - $Bob \rightarrow Alice: B=g^{b} \mod p$
1. Calculan en secreto:
    - $Alice$: $s = B^{a} \mod p = g^{ab} \mod p$
    - $Bob$: $s = A^{b} \mod p = g^{ab} \mod p$
1. Y, tras pasarlo por una KDF, usan $s$ como clave de un algoritmo de cifrado simétrico

![bg right:40% w:80%](images/complejidad/Diffie-Hellman_Key_Exchange.svg)

**Observa**: un atacante conoce $g$, $p$, $A$ y $B$ (información pública). Para calcular $s$, el mejor método conocido es resolver $B=g^b \mod p$, que se supone difícil (hipótesis CDH, [tema 4](04-complejidad.html))

## Problemas de Diffie Hellman: Man in the middle
<!-- _class: with-warning -->

![center](images/asimetrica/dh-maninthemiddle.png)

Diffie-Hellman no protege contra MitM porque no permite autenticar mensajes. Necesitamos firmas digitales (en este tema) y certificados ([tema 7](07-pki.html))

## Usos de Diffie-Hellman

- Acuerdo inicial de una clave que luego puede usarse para cifrar las comunicaciones usando criptografía simétrica: es la etapa inicial de HTTPS (ECDHE en TLS 1.3)
- Pero no permite autenticar a la otra parte
- Tampoco permite cifrar mensajes

## Nuevas direcciones

El DLP, en la versión D-H de 1976, no es una solución completa: permite hacer acuerdo de claves, pero no cifrado ni firma

En los años siguientes aparecieron nuevas funciones basadas en las mismas ideas, que permitían cifrar y firmar: **RSA** (1977), ElGamal (1985), DSA (1991), Paillier (1999)...

Luego, las soluciones se refinaron con curvas elípticas: ECDH (*Elliptic Curves Diffie-Hellman*), ECDSA (*Elliptic Curves DSA*)...

---
<!-- _class: extra-slide -->

Lo que no era público en 1976 es que en realidad la "*non-secret encryption*" ya se había descubierto antes, en 1969, por James H. Ellis, y en 1973 Clifford Cocks ya había desarrollado una *trap door function* completa que permitía el cifrado ...

... y en 1974 Malcolm Williamson descubrió el equivalente a D-H. Todo se protegió como secreto militar británico (GCHQ) y no se desclasificó hasta 1997

![bg left:30%](images/asimetrica/Clifford-Cocks-FRS.jpg)

> Fuente: https://en.wikipedia.org/wiki/Clifford_Cocks

## Cifrado y firmado


Algoritmo|Firma|Cifrado|Acuerdo de claves
--|--|--|--
RSA|Sí|Sí|Una parte cifra la clave que va a usarse
ElGamal|Sí|Sí|Una parte cifra la clave que va a usarse
DSA|Sí|No|No
D-H|No|No|Sí, es su único uso

Técnicamente, los sistemas propuestos sirven o bien para firmar, o bien para cifrar o distribuir claves. Los algoritmos son ligeramente diferentes si se usan para firmar o para cifrar, pero no estudiaremos las diferencias


# RSA
<!--
_class: lead
header: 'RSA'
-->

## RSA

![bg left](images/asimetrica/rsa-creators.jpg)

[A method for obtaining digital signatures and public-key cryptosystems](https://doi.org/10.1145/359340.359342), Ron **R**ivest, Adi **S**hamir, Leonard **A**dleman, 1978

*trap door function*: dificultad del cálculo de la raíz $e$-ésima($\mod n$) para valores de $n$ con ciertas propiedades

> Background: https://hsto.org/getpro/habr/post_images/453/10e/602/45310e602d784a489301bf1996edef68.jpg

<!--
Fundaron la empresa RSA Data Security (1982), hoy RSA Security, que ha cambiado varias veces de dueño

- Hablamos de Ron Rivest en el tema 3, creador de RC4
- Adi Shamir hizo más aportaciones fundamentales a la criptografía
- Leonard Adleman ha seguido investigando en teoría de la complejidad
-->

## El problema RSA (RSAP)

Calcula $m$:

$$249 = m ^{323} \mod 391$$

Pista: $391$ es producto de dos primos que no conoces

<!-- Solución: m = 97 (es el ejemplo de unas diapositivas más adelante) -->

Es decir, dado $c$, $e$ y $n$, calcula $m$:

$$c=m^e \mod n$$

para recuperar (descifrar) el mensaje original a partir de $c$ hace falta invertir:

$$m=\sqrt[e]{c} \mod n$$

<!-- En las siguientes páginas veremos detalles del algoritmo RSA

No es necesario que os aprendáis el algoritmo, están aquí simplemente para que tengáis una idea de cómo funciona -->

---

Si $n$ no es primo el cálculo de

$$m=\sqrt[e]{c} \mod n$$

Es computacionalmente difícil para valores de $n$ **con factores desconocidos**

Hemos cifrado un mensaje $m$ pero no hay manera de descifrar el resultado $c$... sin conocer "la trampa" (*trapdoor*)

---
<!-- _class: smaller-font with-success -->

La "trampa" usa el teorema de Euler (si $m$ y $n$ son coprimos):


$$
\begin{aligned}
(m^{\phi(n)})^t &\equiv 1 \pmod n\\
m^{t \phi(n)} &\equiv 1 \pmod n\\
m^{t \phi(n)}m &\equiv m \pmod n\\
m^{t \phi(n)+1} &\equiv m \pmod n
\end{aligned}
$$

$\phi(n)$ es la [función indicatriz de Euler](https://es.wikipedia.org/wiki/Funci%C3%B3n_%CF%86_de_Euler), "*totient function*", y conocerla es [la trampa de RSA](https://en.wikipedia.org/wiki/Trapdoor_function#Examples)

El mensaje se puede descifrar fácil si conoces $\phi(n)$

$\phi(n)$ se puede calcular fácil si conoces los factores primos de $n$. Es decir, si puedes factorizar $n$

No conocemos ningún algoritmo eficiente para factorizar un número. Este es el problema computacionalmente difícil de RSA

---

Teniendo en cuenta eso, para calcular $m$ a partir de $c$, tomando un atajo dando la vuelta "por el otro lado", exponenciando suficientemente para llegar otra vez hasta $m$:

$$
\begin{aligned}
c & \equiv m^{e} \pmod n \\
m & \equiv c^d \pmod n \qquad \rightarrow m \equiv m^{ed} \pmod n
\end{aligned}
$$

Hace falta encontrar una $d$ tal que:

$$ed = t \phi(n) + 1$$
$$ed \equiv 1 \bmod{\phi(n)}$$
$$d \equiv e^{-1} \bmod{\phi(n)}$$

Es decir, $d$ tiene que ser el inverso de $e$ en el anillo cíclico $\mathbb{Z}_{\phi(n)}$

$d$ solo existe si $e$ y $\phi(n)$ no tienen factores en común (son coprimos)

---
<!-- _class: extra-slide smaller-font -->

¿Cuál es el inverso de un número en un anillo? El que multiplicado por el número da $1$. Ejemplo: $0.333...$ es el inverso de $3$ en los números reales: $0.333... \cdot 3 = 1$

¿Qué pasa con los enteros? Que no tienen inverso dentro de los propios enteros: no hay ningún entero que multiplicado por $3$ dé $1$.

Cuando añadimos aritmética modular a los enteros, sí que puede haber inversos:

$$3 \cdot 7 \mod 10 = 1$$
$$9 \cdot 9 \mod 10 = 1$$

3 es el inverso de 7 en el anillo cíclico $\mathbb{Z}_{10}$, 9 es inverso de sí mismo en el anillo cíclico $\mathbb{Z}_{10}$

6 no tiene inverso en el anillo cíclico $\mathbb{Z}_{10}$. Esto es porque 6 y 10 tienen factores comunes (no son coprimos)

[Existen algoritmos eficientes](https://en.wikipedia.org/wiki/Extended_Euclidean_algorithm#Modular_integers) para calcular el inverso de un número en un anillo cíclico $\mathbb{Z}_\phi$. Es decir, el cálculo de $d = e^{-1} \mod \phi$ dado $e$ y $\phi$ es posible y eficiente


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


## El protocolo: cifrado y descifrado

Cifrado: Para enviar un mensaje a Alice, obtengo su clave pública $pk_A=\{e, n\}$ y calculo:

$$c=m^e \mod n$$

Descifrado: Alice utiliza su clave privada $sk_A=\{d, n\}$

$$m'=c^d \mod n$$

Esto es RSA «de libro» (*textbook RSA*): en la práctica hay que añadir relleno (OAEP), como veremos en PKCS#1

<!--

Fíjate: necesitamos alguna manera de convertir mensajes a números. Lo verás en los ejercicios

-->

## Ejemplo (lo veremos con ejercicios)
<!-- _class: smaller-font -->


Claves:
- $p=17, q=23$
    - $n=pq=391$ (tamaño de clave: 9 bits)
    - $\phi=(p-1)(q-1)=352$
- $e=323$ (escogido al azar, pero $\lt \phi$ y coprimo con él)
- $d=e^{-1} \mod \phi=267$ (calculado con el algoritmo de Euclides extendido)

Cifrado:

- $m=97 \rightarrow c=m^e \mod n=249$

Descifrado:

- $c=249 \rightarrow m'=c^d \mod n=97$

## Velocidad de proceso

Para crear el par de claves hay que buscar:

- números muy grandes que sean primos (y otras condiciones): $p$ y $q$
- un número $e$ que sea coprimo de $\phi$ (normalmente, $e=65537$)
- inversos de un número entero: $d=e^{-1} \mod \phi$

Es decir: la elección de un par de claves **es un proceso lento** comparado con otros sistemas: de milisegundos a segundos, según el tamaño

Cifrar y verificar firmas **es rápido** porque $e$ es pequeño. Descifrar y firmar es más lento, y más que con curvas elípticas

En cualquier caso, es **muy lento comparado con cualquier proceso de cifrado simétrico**

## Tamaño de claves

Contra la factorización (RSA) y el logaritmo discreto (D-H) existen algoritmos **subexponenciales** (GNFS, cálculo de índices), mucho más rápidos que la fuerza bruta

Por eso: la criptografía basada en estos problemas necesita claves mucho más largas que la criptografía simétrica

No es porque falten primos: hay unos $2^{4084}$ primos menores que $2^{4096}$ ([teorema de los números primos](https://en.wikipedia.org/wiki/Prime_number_theorem))

---

Simétrica (bits)|RSA (bits)|D-H ($p$, $q$)
--|--|--
80|1024|1024, 160
112|2048|2048, 224
128|3072|3072, 256
192|7680|7680, 384
256|15360|15360, 512

Es decir: para intercambiar una clave AES-256 aprovechando todos sus bits, necesitamos claves RSA de 15360 bits

El tamaño más habitual de RSA es 2048 bits (112 bits de fortaleza, aceptable hasta 2030). Con RSA de 3072 o 4096 bits podremos intercambiar una clave equivalente a AES-128

<!--
Nota: podemos intercambiar claves AES-256 con un D-H de 1024 bits. Solo que, de forma efectiva, solo estaremos escogiendo 80 bits de la clave AES-256. Es decir, sería equivalente a un (no existente) AES-80
-->

---

¿Podemos encontrar funciones de un solo sentido contra las que no se conozcan ataques subexponenciales, y que por tanto necesiten claves más cortas?

# Curvas elípticas
<!--
_class: lead
header: 'Curvas Elípticas'
-->

---

Propuestas para criptografía por Victor S. Miller (1985) y Neal Koblitz (1987), de forma independiente

Necesitan claves **más cortas** que la criptografía de clave pública basadas en DLP o RSAP para ofrecer una **seguridad equivalente**

- **Ventaja**: necesitan menos proceso y memoria, se pueden implementar en máquinas pequeñas: móviles, tarjetas inteligentes...
- **Problema**: teoría matemática compleja

![bg right:40% w:100%](images/asimetrica/EllipticCurveCatalog.svg)

## Curva elíptica

Curva plana en un **cuerpo finito** que consiste en los puntos que satisfacen la ecuación:

$$y^2 = x^3 + ax + b$$

Los [cuerpos finitos](https://es.wikipedia.org/wiki/Cuerpo_finito) son estructuras matemáticas creadas con **polinomios** y **aritmética modular**

---

Ejemplo:

$$y^2 = x^3 - 3x + 5$$

(por ahora simplificamos la explicación representando la curva en los reales, sin módulos)


![center w:18em](images/asimetrica/elliptic55.png)

## Función de un solo sentido

Dados dos puntos $A$ y $B$, definimos una operación "proyección" $A+B = C$ como:

La recta que une $A$ y $B$ corta la curva en un tercer punto; su reflejo respecto al eje $x$ es $C$

![center w:18em](images/asimetrica/elliptic55-addition.png)

Usamos el símbolo "suma" por tradición, pero no es sumar las coordenadas

---

Y lo volvemos a aplicar, varias veces, desde el mismo origen

![center w:18em](images/asimetrica/elliptic55-addition2.png)

---

En vez de empezar con dos puntos, podemos empezar con uno solo, y la recta inicial es la tangente a la curva. El resto sigue igual

$$P=nA$$

![center w:20em](images/asimetrica/elliptic.gif)

> Fuente: https://medium.com/@icostan/animated-elliptic-curves-cryptography-122fff8fcae

---
<!-- _class: with-success -->

Esta es la función de un solo sentido:

$$ P = nA$$

Es la aplicación de $n$ veces la proyección sobre el punto $A$

Dado $P$ y $A$... ¿cuánto vale $n$?

**Eso es el problema difícil de las curvas elípticas:**

No sabemos calcular $n$ a partir de $P$ y $A$ de forma eficiente: los mejores ataques conocidos son exponenciales (del orden de $\sqrt{n}$ operaciones). Por eso las claves son más cortas que en RSA o D-H

## Mapeando la curva en un cuerpo finito

En realidad en criptografía no trabajamos sobre los reales, sino que mapeamos en un grupo finito de los enteros.

Es decir, **con aritmética modular de un número primo muy grande**. El número de bits de este entero es "el tamaño de la clave"

Ejemplo número primo grande de 256 bits: $p=2^{255}-19$

> Ejemplos de mapeado en campos finitos: https://graui.de/code/elliptic2/

---

Ejemplo $\mathbb{Z}_{61}$ (es solo un ejemplo, el primo tiene que ser mucho más grande):

![w:18em](images/asimetrica/elliptic-finitefield.png) ![w:20em](images/asimetrica/Elliptic_curve_on_Z61.svg)

> Fuente: https://www.youtube.com/watch?v=mFVKuFZ29Fc&list=PLN9KZDpNfsHMd7d7PX87JGesGY_Qzyb3V

<!--
Observa: la curva sobre los reales se mapea en un toroide, con la marca de "números enteros", limitados por aritmética modular. Las intersecciones son los puntos de la gráfica 2D de al lado
-->

---

Ejemplo de proyección sobre los enteros

![center w:28em](images/asimetrica/elliptic-projection.png)

## Tamaño de clave

La gran ventaja de las curvas elípticas en criptografía (ECC, *Elliptic Curve Cryptography*) es que nos permiten utilizar criptografía de clave pública con una clave **mucho más pequeña**

Simétrica|RSA|D-H ($p$, $q$)|ECC
--|--|--|--
80|1024|1024, 160|160
112|2048|2048, 224|224
128|3072|3072, 256|256
192|7680|7680, 384|384
256|15360|15360, 512|512

Es decir, pone la criptografía de clave pública al alcance de pequeños dispositivos

<!--

A cambio, son más complejas de entender y programar pero eso como usuarios no es algo que importe

-->


---

![center](images/asimetrica/keysize-compare.png)

NOTA: RSA está basado en "factorización", DSA y D-H en "logaritmo discreto"

> https://www.keylength.com/en/compare/

## Elección de la curva

No se escoge "cualquier curva elíptica", sino alguna de las ya existentes. Cada una tiene propiedades ligeramente diferentes y [algunas estuvieron patentadas](https://en.wikipedia.org/wiki/ECC_patents). De las curvas del NIST (P-256...) nunca se explicó cómo se escogieron algunos parámetros, y el generador aleatorio Dual_EC_DRBG, basado en curvas elípticas, [sí tenía una puerta trasera](https://www.nist.gov/news-events/news/2014/04/nist-removes-cryptography-algorithm-random-number-generator-recommendations) (retirado en 2014).

La [Curve25519](https://en.wikipedia.org/wiki/Curve25519), [propuesta por Daniel J. Bernstein en 2005](https://cr.yp.to/ecdh.html), se considera segura:

$$y^2 = x^3 + 486662x^2 + x$$

sobre el cuerpo de los enteros creado por el primo $p=2^{255} - 19$

Tiene un tamaño de clave de 256 bits, equivalente a 128 bits en clave simétrica

> Recuerda: Daniel J. Bernstein fue también el que propuso ChaCha

---

La curva Curve25519 de Bernstein fue aceptada por varios estándares

- [FIPS 186-5, 2023](https://csrc.nist.gov/pubs/fips/186-5/final): firmas Ed25519 (EdDSA)
- [NIST SP 800-186, 2023](https://doi.org/10.6028/NIST.SP.800-186): definición de la curva
- [RFC 7748, 2016](https://www.rfc-editor.org/rfc/rfc7748): X25519 para acuerdo de claves
- [TLS Protocol Version 1.3 (RFC 8446, 2018)](https://www.rfc-editor.org/rfc/rfc8446)
- [Usada en Elliptic Curve Diffie-Hellman: ECDH](https://en.wikipedia.org/wiki/Elliptic-curve_Diffie%E2%80%93Hellman)

<!--
Bernstein es el creador de Chacha20 del [tema 3](03-simetrica.html)
-->


## Adaptando D-H a curvas elípticas: ECDH

Elliptic Curve Diffie-Hellman: ECDH

1. Alice y Bob usan la [Curve25519](https://en.wikipedia.org/wiki/Curve25519), que fija un punto inicial $P$ (punto base)
1. Alice escoge en secreto $a$ y Bob escoge en secreto $b$
1. Se envían:
    - Alice a Bob: $A=aP$
    - Bob a Alice: $B=bP$
1. Calculan el secreto $s=aB=bA=abP$ (y lo pasan por una KDF)

Nota que un atacante no podría calcular $s$ a partir de $A$ o $B$: $A+B=(a+b)P$ Tiene que calcular o bien $a$ o bien $b$, y eso es difícil

## Firmas con curvas elípticas: ECDSA y EdDSA

[DSA](https://en.wikipedia.org/wiki/Digital_Signature_Algorithm) es un algoritmo de firmado digital clásico (1991), basado en [ElGamal (1985)](https://en.wikipedia.org/wiki/ElGamal_signature_scheme) y en el problema del logaritmo discreto. Desde FIPS 186-5 (2023) ya no se permite generar firmas DSA nuevas

ECDSA es la adaptación de DSA a curvas elípticas, estándar desde 1999-2000 (ANSI X9.62, FIPS 186-2). [FIPS 186-5 (2023)](https://doi.org/10.6028/NIST.FIPS.186-5) añade **EdDSA** (Ed25519), una firma moderna con la curva de Bernstein

Cuidado: ECDSA necesita un número aleatorio $k$ diferente en cada firma. Si se repite o es predecible, un atacante obtiene la clave privada: así se rompió la PS3 y se robaron bitcoins de carteras Android ([anexo de números aleatorios](A5-rng.html)). EdDSA calcula $k$ de forma determinista y evita el problema

> No veremos DSA en esta asignatura, es similar a RSA aunque está basado en un problema diferente

## ¿Y RSA?

El protocolo RSA no se ha adaptado a criptografía de curva elíptica

Pero RSA ha sido y aún es muy utilizado en certificados digitales: hay millones de claves RSA públicas en uso

En TLS 1.3, RSA solo se usa para firmar: el acuerdo de claves siempre es ECDH

La tendencia es pasar a ECDSA o EdDSA... y, a corto-medio plazo, a firmas post-cuánticas


# Los límites de la criptografía de clave pública
<!--
_class: lead
header: 'Límites'
-->

## Limitaciones
<!-- _class: with-success smaller-font -->

- Los esquemas descritos no cifran bytes, sino números: tenemos que ser capaces de codificar nuestro mensaje en un número entero. **No ciframos "*hola*", sino el número "*0x686f6c61*"**

- Los mensajes que se pueden cifrar con criptografía de clave pública son muy cortos, de tamaño similar al tamaño de la clave

- En RSA, el número "5" siempre se cifrará igual (¡compruébalo!). Eso es mala idea: quizá el enemigo no sepa qué estamos cifrando, pero sabe que es lo mismo que antes. Otros cifrados como ElGamal son naturalmente probabilísticos: no hace falta añadirlo como un extra

- Todos ellos son **muchísimo más lentos** que la criptografía simétrica para cifrar. Tanto, que no se usan para cifrar, solo para distribuir claves o firmar digitalmente

En realidad suele usarse un **cifrado mixto**: con criptografía de clave pública se cifra la clave simétrica que es la que realmente se usa para cifrar

<!--
Veremos el cifrado mixto en las siguientes sesiones y en los ejercicios
-->

## PKCS#1


[PKCS#1 (RFC 8017)](https://www.rfc-editor.org/rfc/rfc8017): recomendaciones para **utilizar correctamente** RSA, y es obligatorio que las librerías que uses las implementen. Por ejemplo:

- Añade relleno aleatorio (*padding*) al mensaje, de forma que dos mensajes iguales se cifren de forma diferente cada vez... pero se descifren igual. Para cifrar: **OAEP**; para firmar: **PSS**
- El relleno antiguo, PKCS#1 v1.5, permitió los ataques de Bleichenbacher (1998) y [ROBOT](https://robotattack.org/) (2017): no hay que usarlo para cifrar
- Diferencias de implementación de RSA en esquemas de cifrado y firmado
- Cómo hacer correctamente la conversión entre mensajes (cadenas de bytes) y enteros (que es lo que cifra RSA)

> https://es.wikipedia.org/wiki/PKCS

## Computación cuántica
<!-- _class: smaller-font -->

- La computación cuántica no rompe la criptografía simétrica AES, ChaCha... Se recomiendan claves de 256 bits, aunque AES-128 se considera aún aceptable
- La computación cuántica **impedirá utilizar todos los algoritmos de clave pública actuales**: RSA, DSA, D-H... y también sus versiones con curvas elípticas. NIST: los de 112 bits, obsoletos en 2030; todos, prohibidos en 2035
- Ya existen algoritmos nuevos resistentes a la computación cuántica: ML-KEM (FIPS 203), ML-DSA (FIPS 204) y SLH-DSA (FIPS 205), de 2024. Tema dedicado: [Criptografía post-cuántica](10-postcuantica.html)

> https://cso.computerworld.es/cibercrimen/la-amenaza-cuantica-la-computacion-cuantica-y-la-criptografia
> https://www.ccn.cni.es/index.php/es/docman/documentos-publicos/boletines-pytec/495-ccn-tec-009-recomendaciones-transicion-postcuantica-segura/file

![bg right:40%](images/asimetrica/IBM_Q_system.jpg)

# Resumen y referencias
<!--
_class: lead
header: ''
-->

## Resumen
<!-- _class: smaller-font -->

- Criptografía de clave pública: cada persona tiene dos claves, una pública (cualquiera puede conocerla) y otra privada (secreta)
- No se utiliza para cifrar mensajes: es muchísimo **más lenta** que el cifrado simétrico
- Se utiliza para:
    - intercambiar claves simétricas
    - firmado digital
    - identidad digital
- Ejemplos clásicos: RSA, DSA, D-H. Basados factorización y logaritmo discreto. Los ejemplos clásicos necesitan tamaños de clave grandes y eso dificulta su implementación
- Basar la seguridad en curvas elípticas (EC) permite claves mucho más pequeñas
- Ejemplos modernos: ECDH, ECDSA, que son adaptaciones de D-H y DSA sobre curvas elípticas, y EdDSA (Ed25519)
- Todos caerán ante un PC cuántico suficientemente grande: criptografía post-cuántica ([tema 10](10-postcuantica.html))

## Referencias
<!-- _class: smaller-font -->

- [Nuevas direcciones en la criptografía](https://doi.org/10.1109/TIT.1976.1055638) Whitfield Diffie y Martin Hellman, 1976
- [Asymmetric Encryption - Simply explained](https://www.youtube.com/watch?v=AQDCe585Lnc)
- [Diffie-Hellman Key Exchange explained (Python)](https://medium.com/@sadatnazrul/diffie-hellman-key-exchange-explained-python-8d67c378701c)
- [Recomendaciones para una transición postcuántica segura](https://www.ccn.cni.es/index.php/es/docman/documentos-publicos/boletines-pytec/495-ccn-tec-009-recomendaciones-transicion-postcuantica-segura/file) Centro Criptográfico Nacional, CCN-TEC 009, diciembre 2022


Las curvas elípticas son un concepto complejo. Esto son algunas propuestas explicativas:

- [¿Por qué pueden utilizarse las curvas elípticas para cifrar?](https://www.youtube.com/watch?v=vi2wvAQsy-A), píldoras CriptoRED
- [Elliptic Curve Cryptography Overview](https://www.youtube.com/watch?v=dCvB-mhkT0w), de John Wagnon. No asume conocimientos de álgebra.
- [Elliptic Curve Diffie Hellman](https://www.youtube.com/watch?v=F3zzNa42-tQ): Vídeo sobre ECDH y curvas elípticas en general de Robert Pierce. Asume conocimientos de álgebra.


---
Ejercicios:

- [Criptografía de clave pública D-H y RSA](https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/05/5%20-%20Cifrado%20asimetrico.ipynb)
- (**Opcional**) [RSA paso a paso](https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/05/RSA.ipynb)
- (**Opcional**) Curvas elípticas:
    - Parte 1: [sobre los números reales](https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/05/elliptic-curve.ipynb)
    - Parte 2: [sobre cuerpos finitos](https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/05/elliptic-curve-on-finite-field.ipynb)

# ¡Gracias!
<!-- _class: last-slide -->
