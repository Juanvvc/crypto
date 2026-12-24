---
marp: true
title: Criptografía - Historia de la criptografía
author: Juan Vera
keywords: historia,criptografía,cesar,vigenere,enigma,vernam,one-time-pad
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

# Historia de la criptografía
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

---

![bg left:40% w:100%](images/historia/the_imitation_game-824166913-large.jpg)

Años 40: Alemania controla Europa y amenaza al resto del mundo

Sus comunicaciones radio están protegidas con "la cifra indescifrable"

¿Por qué pensaban que era indescifrable?

¿Cómo se descifró?

¿Qué hemos aprendido desde entonces?

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Cosas que no son criptografía](#4)
1. [Criptografía clásica](#8)
1. [Cifrado César](#15)
1. [Atacando el cifrado César](#19)
1. [Mejoras al cifrado César: sistemas polialfabéticos](#35)
1. [Confidencialidad perfecta](#49)
1. [Resumen y referencias](#62)

# Cosas que no son criptografía
<!--
_class: lead
header: Criptografía clásica
-->

Aunque lo parezca

## El lenguaje de los petisos carambanales

![center w:30em](images/historia/petisos.png)

Los petisos en realidad hablan en español, pero usan su propio sistema de escritura

## Textos Aljamiados

![bg left:60%](images/historia/Poema_de_Yusuf.jpg)

La [aljamía o alyamía](https://es.wikipedia.org/wiki/Aljam%C3%ADa) es la escritura con caracteres árabes de una lengua no árabe

En español este nombre se aplica a los documentos romances escritos con alfabeto árabe

## Manuscrito Voynich

![bg left:50%](images/historia/voynich.jpg)

El [manuscrito Voynich](https://es.wikipedia.org/wiki/Manuscrito_Voynich) aún no ha sido descifrado

- ¿Está realmente cifrado?
- ¿Es una broma?

Decimos que un cifrado es bueno si no podemos distinguirlo de una broma

<!--

El manuscrito Voynich podría ser una broma de textos sin sentido. Los expertos parecen haber descartado que el manuscrito Voynich tenga un cifrado simple como el César. Aún así, han analizado los textos y han encontrado que siguen pautas estadísticas de un lenguaje real. El misterio sigue abierto.

Imagen: https://upload.wikimedia.org/wikipedia/commons/9/93/Voynich_Manuscript_%2832%29.jpg

-->

# Criptografía clásica
<!--
_class: lead
header: Criptografía clásica
-->


## Criptografía = cifrado

Hasta los años 70 del siglo XX, la criptografía se usaba solo en el ámbito militar y solo ofrecía confidencialidad:

**El enemigo no puede saber nuestros planes**

Existe una clave que es la que protege el mensaje. Idealmente: el mensaje no puede descifrarse sin la clave

![bg right:40% w:100%](images/conceptos/cryptosystem.jpg)


<!--

¿Recordáis la máxima de Shannon y los principios de Kerckhoffs? "El adversario conoce el sistema". Es decir: lo único que debe ser secreto (aparte del mensaje, claro) es la clave de cifrado/descifrado. Se tiene que asumir que el adversario conoce las funciones e() y d()

Aún no estaban preocupados de identificar con quién estaban hablando: "si conoce la clave, será un interlocutor legítimo".

Nota: ¿Cifrar o encriptar? En este curso llamaremos a la ciencia "criptografía" y al acto "cifrado". Encontrarás gente que utiliza "encriptar" como sinónimo de "cifrar". La RAE recoge el verbo "encriptar", pero la polémica sobre si usar o no ese verbo sigue abierta en nuestro sector.
-->

## Mecanismos clásicos de cifrado

- Cifrados por **sustitución**: cambiar una letra por otra.
    - Monoalfabéticos: mismo algoritmo para todas las letras
    - Polialfabéticos: algoritmos diferentes para cada letra
    - Características: **confusión**, S-boxes
- Cifrados por **transposición**: mover letras de sitio
    - Característica: **difusión**, P-boxes

<!--
Con "clásicos" queremos decir que se usaban desde tiempos del imperio egipcio, pasando por hebreos, griegos, romanos, edad media, edad moderna (incluidas las guerras mundiales)... es decir, desde que se inventó la escritura hasta ayer mismo.

Estos dos métodos de cifrado se han utilizado durante miles de años, y nuestros algoritmos de cifrado simétrico actual aún los tienen como parte de sus pasos
-->

> https://medium.com/@maitri.51/securing-the-digital-realm-a-closer-look-at-s-boxes-and-p-boxes-in-encryption-b14b35f7e139

---
<!-- _class: vertical_tables -->

<style scoped>
    th { background-color: #ddd; color: black; font-weight: normal; border: 0;}
    /*td:first-child { background-color: var(--main-color);}
    th:first-child { background-color: var(--main-color);}*/
</style>

[Sustitución monoalfabética:](https://www.dcode.fr/caesar-cipher)

Texto en claro:|H|O|L|A|C|L|A|S|E
--|--|--|--|--|--|--|--|--|--
Texto cifrado:|K|R|O|D|F|O|D|V|H

[Sustitución polialfabética:](https://www.dcode.fr/vigenere-cipher)

Texto en claro:|H|O|L|A|C|L|A|S|E
--|--|--|--|--|--|--|--|--|--
Texto cifrado:|Z|S|N|R|G|E|S|W|G

[Ejemplo de transposición:](https://www.dcode.fr/transposition-cipher)

Texto en claro:|H|O|L|A|C|L|A|S|E
--|--|--|--|--|--|--|--|--|--
Texto cifrado:|O|C|S|H|A|A|L|L|E

<!--
Fíjate:

- En el primer caso, las letras A y L siempre se cifran igual
- En el segundo caso, las letras A y L se cifran diferente cada vez
- En el tercer caso, son las mismas letras pero desordenadas

El cifrado XOR con una clave que se repite es un tipo de cifrado polialfabético
-->

## Transposición: escítala griega

![bg left:40% w:90%](images/historia/Skytale.png)

- Dos varas del mismo grosor
- Envío: se enrollaba una cinta de forma espiral a uno de los bastones y se escribía el mensaje longitudinalmente.
- Recepción: se enrollaba la cinta en la vara gemela para leer el mensaje original
- https://es.wikipedia.org/wiki/Esc%C3%ADtala

<!-- 
Recordad: la criptografía busca confusión y difusión. La transposición simple, como la de la escítala, aporta difusión: reparte cada letra del mensaje original por el texto cifrado.

Prácticamente todos los algoritmos actuales de cifrado simétrico utilizan sistemas de transposición como uno de los pasos del cifrado.

Imagen: https://upload.wikimedia.org/wikipedia/commons/5/51/Skytale.png
-->

## Sustitución: cifrado César

![bg left:40% w:90%](images/historia/Caesar3.svg)

- Es un cifrado **monoalfabético**: "sustituimos una letra por otra que viene $k$ posiciones detrás"
- Es más antiguo que los romanos: incluso [la Biblia](https://es.wikipedia.org/wiki/Atbash) incluye palabras con cifrado de sustitución

<!--
Desde tiempos de los romanos, el cifrado por excelencia hasta la década de los '70 ha sido algún tipo de cifrado por sustitución más o menos complejo. Los estudiaremos a continuación con más detalle en el resto de capítulos

Imagen: https://upload.wikimedia.org/wikipedia/commons/2/2b/Caesar3.svg
-->

## Criptografía moderna

Combinación de sustitución (s-boxes) y permutación (p-boxes)

![center](images/historia/modern-algorithms.png)

<!--
Gracias a la ayuda de los computadores modernos podemos hacer redes complejas pero, en esencia, seguimos haciendo permutaciones y sustituciones
-->

# Cifrado César
<!--
_class: lead
header: César y la fortaleza
-->

Fuerza bruta, análisis frecuencial y fortaleza de un algoritmo

## Historia

- Según Suetonio, Julio César lo usaba con un desplazamiento de 3 letras para comunicarse con sus generales
- Como todos los cifrados de sustitución monoalfabética, se descifra con facilidad y en la práctica no ofrece apenas seguridad en la comunicación.

El cifrado César forma parte de sistemas más complejos de cifrado y su estudio sirve para entender por qué los cifrados fallan.

![bg right:30%](images/historia/busto-cesar.jpg)

<!--
Es muy posible que César utilizase sistemas más complejos de cifrado que no conocemos:

"There is even a rather ingeniously written treatise by the grammarian Probus concerning the secret meaning of letters in the composition of Caesar's epistles."
— Aulus Gellius, Attic Nights 17.9.1–5

Imagen: https://upload.wikimedia.org/wikipedia/commons/8/8f/Gaius_Iulius_Caesar_%28Vatican_Museum%29.jpg
-->

## Cifrado

![bg w:100% right:50%](images/historia/Caesar3.svg)

$c = e(k, m) = m + k \mod {26}$

Por ejemplo, clave $k=3$:

$$
\begin{aligned}
X &\rightarrow A \\
Y &\rightarrow B \\
Z &\rightarrow	C \\
A &\rightarrow	D \\
B &\rightarrow	E
\end{aligned}
$$

> Si necesitas repasar la aritmética modular, consulta el [glosario](A1-glosario.html)

<!-- En las transparencias que siguen, asumimos que el alfabeto es el latino y solo hay 26 posibles letras-->

## Descifrado

$$
m' = d(k, c) = c - k \mod {26} = e(26 - k \mod 26, c)
$$

Giramos la tabla. Fíjate: para $k=3$, el descifrado es equivalente a cifrar con $k'=26-3=23$:

$$
\begin{aligned}
X &\leftarrow A \\
Y &\leftarrow B \\
Z &\leftarrow	C \\
A &\leftarrow	D \\
B &\leftarrow	E
\end{aligned}
$$

<!-- El descifrado césar sigue exactamente el mismo algoritmo que el cifrado, pero usando una clave diferente.

Esto pasará a menudo: la función de cifrado (o al menos algunos de los pasos de la función de cifrado) es muy parecida a la función de descifrado. Esto es una enorme ventaja porque nos permite utilizar los mismos programas, o parte de los mismos, para cifrar y descifrar:

- menos errores, al reutilizar código
- si usamos hardware especializado, podemos reaprovecharlo en el envío y la recepción
-->

# Atacando el cifrado César
<!-- _class: lead -->

Fuerza bruta y algoritmos rotos

## Descifrar un texto probando todas las claves posibles

**Ataque de fuerza bruta**: probar todas las claves hasta que encontremos la "buena":

![center](images/conceptos/bruteforce.png)

En el sistema César clásico... solo tenemos que probar 26 posibles claves

$0\leq k < 26$ , así que podemos probar las 26 claves una a una: **ataque de fuerza bruta**

> https://www.imperva.com/learn/application-security/brute-force-attack/

<!-- Observación: en el César clásico, de media, tenemos que probar solo 13 claves: ¡la mitad! -->

---

![bg right:60%](images/historia/carta-encriptada.jpg)

Descifrada una carta encriptada de las guerras carlistas escrita en Bizkaia

"*...han llegado a Leqitio 6 trincaduras con pertrechos para ellos....*"

> https://www.elcorreo.com/culturas/descifra-carta-encriptada-20211108081121-nt.html

<!--
José Ramón Cuesta, archivero, investigador y escritor, que explica que el mensaje "está codificado mediante el sistema de sustitución simple o de letras emparejadas". Para poder interpretarlo hay que sustituir cada letra por su par. Cada vez que aparece una a hay que sustituirla por una eme, la be por una ene y la ce por una o. Y así de forma sucesiva.

Es decir, es un César con k=12. Como el alfabeto reducido tiene 24 letras, desplazar 12 es su propio inverso: cifrar y descifrar es lo mismo, y por eso son "letras emparejadas". Fíjate en algunas curiosidades típicas en el ámbito militar para simplificar el proceso de cifrado manual:

"no tiene en cuenta la uve, sustituida por la be, que es representada por la ene. Tampoco consta la ka ni la eñe. La u sirve para representar tanto la i latina como la i griega."

Estas simplificaciones de letras dependen de la lengua original. Fíjate también que para interpretar el texto necesitas información de contexto, porque son telegramas y no novelas. Estas características (letras de menos, jerga) ya no las estudia la criptografía moderna aunque sí que sean necesarias para interpretar correctamente un mensaje, y fueron importantes para descifrar textos en el pasado. Por ejemplo con la máquina enigma, como veremos más tarde.

Además, la forma del papel sugiere que estaba oculto en algún sitio y tenía esa forma para que no fuese reconocible. Sí que hay una rama de la criptografía moderna que estudia cómo ocultar un mensaje: la esteganografía.
-->



## Contramedidas
<!-- _class: center -->

![w:10em](images/generic/lock-1929089_640.jpg) ![w:17.5em](images/generic/money-256319_640.jpg)

¿Cómo podemos proteger estos sistemas contra la fuerza bruta?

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

Que el descifrado sea costoso tiene el problema de que también le costará al receptor, que descifra legítimamente. En el cifrado no se recomienda esta estrategia

Estrategia actual: **obligar al atacante a que tenga que probar muchas claves**

<!--

Excepción: con las contraseñas sí hacemos que cada intento sea costoso. Las funciones como bcrypt o Argon2 son lentas a propósito: al usuario legítimo le da igual esperar un instante, pero el atacante que prueba millones de contraseñas tarda millones de veces más. Lo veremos en el [tema 11](11-autenticacion.html).

Por supuesto, el atacante puede intentar usar una llave maestra, o robar el PIN con ingeniería social. Ese tipo de ataques o bien es "romper un algoritmo" o bien "usar canales laterales". No vamos a considerarlos por ahora, vamos a considerar que los sistemas se usan como se han diseñado

-->

## Tamaños de clave
<!-- _class: with-success -->

<style scoped>
table { font-size: 60%; }
p {font-size: 75%; }
</style>

Contraseñas: podemos aumentar el tamaño de clave aumentando tanto el número como el tipo de caracteres

Tipo|Ejemplo|# de claves diferentes|Tamaño en bits
--|--|--|--
PIN de 4 números|3659|$10^4$|$\log_2(10^4)\approx 13$ bits
4 letras mayúsculas|CASA|$27^4 = 531\,441$|$\log_2(531\,441)\approx 19$ bits
4 caracteres cualesquiera|Ca*4|$76^4\approx 3{,}3\cdot 10^7$|25 bits
5 caracteres cualesquiera|Ca*4S|$76^5\approx 2{,}5\cdot 10^9$|31 bits
41 caracteres cualesquiera|o18uIo=...9f89fdA!S|$10^{77}$|256 bits
54 mayúsculas|KJASWE...SAJKSAJF|$10^{77}$|256 bits
77 números|923821321...12998|$10^{77}$|256 bits

En criptografía solemos medir la longitud de una clave con **la cantidad de bits que necesitamos para guardarla**

Medir las claves en bits nos permite comparar "su fortaleza": mismo número de bits, misma seguridad

<!--

"Caracteres cualesquiera": 76 símbolos posibles (27 mayúsculas, 27 minúsculas, 10 números y 12 caracteres especiales)

Fíjate en estos casos:

- con el mismo número de caracteres, aumentar los símbolos posibles (añadir números...) aumenta el tamaño en bits
- con los mismos símbolos posibles, aumentar el número de caracteres aumenta el tamaño en bits
- una contraseña de 54 letras mayúsculas tiene el mismo número de bits que una de 41 caracteres con minúsculas, mayúsculas, números y caracteres especiales: misma seguridad

-->

---

Igual que en la leyenda del ajedrez...

Cada vez que aumentamos un bit se dobla el número de claves posibles

Eso tiene un crecimiento exponencial: rápidamente llegamos a números enormes

Las claves simétricas actuales tienen 128 o 256 bits


![bg left](images/historia/rice.jpg)

> https://www.pragatiedible.com/the-legend-of-rice-and-chess-exponential-growth/

## Fuerza bruta

Hagamos cuentas con cifras redondas:

- Una CPU prueba unas $10^7$ claves por segundo
- Alquilar una CPU en la nube cuesta unos 0,36 €/h, es decir, $10^{-4}$ € por segundo
- Con 1 € pagamos $10^4$ segundos de CPU: **1 € ≈ $10^{11}$ claves**
- Con 1000 CPU en paralelo tardamos 1000 veces menos, pero el coste es el mismo

Si tenemos capacidad de diseñar/fabricar $d()$ en hardware ([ASIC](https://en.wikipedia.org/wiki/Application-specific_integrated_circuit)) los costes bajan después de un periodo de amortización

<!-- Son cifras redondas para hacer cuentas, no medidas reales: una CPU con instrucciones AES puede ser más rápida, una GPU mucho más, y los precios cambian cada año. En cualquier caso sirven para hacernos una idea del orden de magnitud -->

---

Con un euro podemos probar $10^{11}$ claves

Si nuestro "secreto" vale 1000 €, al atacante le sale rentable gastar hasta 1000 €: $10^{14}$ claves. Un sistema con menos claves no protege ese secreto

Nota que $10^{14}\approx 2^{47}$. Se dice que este sistema tiene una fortaleza de 47 bits: un atacante tiene que probar $2^{47}$ claves si quiere romperlo por fuerza bruta

Observa: aumentando el número de bits de la clave aumentamos exponencialmente el coste de romper el sistema. Con 128 bits, $2^{128}\approx 3{,}4\cdot 10^{38}$ claves, costaría unos $3\cdot 10^{27}$ €: más de $10^{13}$ veces el PIB mundial

## Fortaleza de un algoritmo
<!-- _class: with-success -->

¿Qué algoritmo "es más seguro", DES, AES o RSA?

Para comparar la seguridad de los algoritmos usamos el concepto de **fortaleza**

En los algoritmos bien diseñados, **su fortaleza depende solo del tamaño de la clave**: claves más largas tienen una fortaleza mayor

**La fortaleza (*security strength*) de un algoritmo es el número de operaciones, en bits, que necesita el mejor ataque conocido para romperlo.** Si el mejor ataque es la fuerza bruta, coincide con el tamaño en bits de su espacio de claves

<!--
Ejemplos: AES-128 tiene una fortaleza de 128 bits, porque no se conoce nada mejor que la fuerza bruta. DES tiene 56 bits de clave y 56 de fortaleza, pero hoy se rompe por fuerza bruta en horas. RSA con claves de 2048 bits solo tiene una fortaleza de unos 112 bits, porque hay ataques mucho mejores que probar todas las claves.
-->



---

Ejemplos:

- Si el atacante tiene que romper César por fuerza bruta, tiene que probar 26 claves diferentes: entre 4 y 5 bits de fortaleza
- Si el atacante tiene que probar $2^{48}$ claves para romper un algoritmo, este algoritmo tiene fortaleza 48 bits

Los algoritmos actuales tienen fortalezas de 128 o 256 bits, pero ya veremos esto con más detalle en sesiones posteriores

## Aumentando el espacio de claves en César: mapeo aleatorio

Hemos visto que el César original tiene como máximo 26 claves, aproximadamente $2^5$, es decir, entre 4 y 5 bits de fortaleza.

Podemos mejorarlo permitiendo cualquier mapeo aleatorio:

$$
\begin{aligned}
X &\rightarrow F \\
Y &\rightarrow B \\
Z &\rightarrow	M \\
A &\rightarrow	Y \\
B &\rightarrow	Q
\end{aligned}
$$

Ahora tenemos $26!$ posibles claves, $\approx 2^{88}$, 88 bits de fortaleza.

## ¿Cuánto tiempo necesitamos guardar un secreto?

- "Atacaremos a las 11" dejará de ser secreto a las 11: 1 día
- "Mis cartas personales": 10 años
- "La fórmula de la Coca-Cola": 100 años

Piensa: en 10 años la tecnología ha avanzado mucho: lo que ahora cuesta 100 años, ¡en 10 años podría ser automático!

Más sobre esto en el [tema 3](03-simetrica.html)

## Mejorando la fuerza bruta

¿Podemos encontrar un método más rápido que probar las claves una a una?

**Hq** fulswrjudild, ho fliudgr Fhvdu, wdpelhq frqrflgr frpr fliudgr sru
ghvsodcdplhqwr, frgljr **gh** Fhvdu **r** ghvsodcdplhqwr **gh** Fhvdu, hv xqd gh
odv whfqlfdv gh fliudgr pdv vlpsohv b pdv xvdgdv. **Hv** xq wlsr gh
fliudgr sru vxvwlwxflrq hq ho txh xqd ohwud **hq** ho whawr ruljlqdo hv
uhhpsodcdgd sru rwud ohwud 

https://www.dcode.fr/caesar-cipher

Si el mensaje es suficientemente largo, **podemos analizar la frecuencia de aparición de los caracteres**

<!-- Solución: es un César con k=3, y el texto es el inicio del artículo de Wikipedia sobre el cifrado César, sin tildes: "En criptografia, el cifrado Cesar, tambien conocido como cifrado por desplazamiento..."

- Hay letras solas, que en castellano solo pueden ser a, y, o. También e, u, pero es muy improbable. Cualquier otra letra será aún más improbable. Por eso la criptografía clásica en realidad nunca ha usado espacios: da mucha información al adversario
- Haciendo análisis de frecuencias, la h aparece muchas veces: es muy probable que sea a o e
- Los bigramas hv gh (varias veces...) podrían ser es, el, me, le o se

**La información de contexto nos ayuda a descifrar (espacios, lenguaje...)**. Eso también pasa en una web actual: ¿qué es lo que tiene un mensaje cifrado a un banco inmediatamente después de visitar una tienda?
-->


## Análisis de frecuencias

![w:18em](images/historia/el_quijote.freqs.png) ![w:18em](images/historia/el_quijote.caesar.freqs.png)

¡La estadística se mantiene igual (pero movida) después del cifrado César!

## Rotura de algoritmos criptográficos
<!-- _class: with-success -->

La sustitución monoalfabética, incluso con mapeos aleatorios, lleva rota como mínimo desde el siglo IX, cuando Al-Kindi describió por primera vez el análisis de frecuencias

Es decir: no es necesario probar todas las claves ciegamente. Por ejemplo, podemos descartar todas aquellas que darían un texto con un número imposible de Z

**Un algoritmo está roto desde el punto de vista criptográfico cuando se conoce un ataque más eficiente que la fuerza bruta**.


# Mejoras al cifrado César: sistemas polialfabéticos
<!--
_class: lead
header: Vigenère y Enigma
-->

Vigenère y Enigma


<!-- ## Transponer y sustituir

Podemos añadir una transposición a la vez de una substitución:

![center](images/historia/marshrut.png)

Podemos mapear cualquier letra a cualquier otra letra

```
ABCDEFGHIJKLMNOPQRSTUVWXYZ
XZCTEROSIULKWNGYQFHDJVMAPB
```

Todo esto aumenta el espacio de claves, pero sigue siendo vulnerable a análisis de frecuencia.

<!-- En vez de usar un movimiento en el alfabeto, podemos cambiar totalmente el alfabeto. Eso aumenta espectacularmente el espacio de claves, hasta el punto de que no es posible para un humano hacer fuerza bruta...

... pero no impide hacer análisis frecuencial. Cualquiera de estas propuestas está tan rota como el cifrado César.

Imagen: https://i1.wp.com/nozdr.ru/_media/games/quest/for/cipher/marshrut.png
-->

## Tabula recta

![bg left:50% w:90%](images/historia/tabula-rasa.svg)

Johannes Trithemius escribió en 1508 *Polygraphia* (impresa en 1518), el primer libro impreso dedicado a la criptografía, y popularizó los cifrados polialfabéticos...

...al principio sin clave.

<!-- La primera letra del mensaje se cifra con la primera columna, la segunda con la segunda... y así. ¡El texto ya no es analizable con un simple análisis de frecuencias!

Pero no cumple la máxima de Shannon: el sistema es seguro solo mientras que el método se mantenga en secreto.

El primer cifrado polialfabético conocido es anterior: Leon Battista Alberti lo describió hacia 1467, con su disco de cifrado. Unos 45 años después de Trithemius, Giovan Battista Bellaso añadió una clave al sistema -->

## Cifrado de Vigenère

[Cifrado polialfabético de Giovan Battista Bellaso en 1553](https://es.wikipedia.org/wiki/Cifrado_de_Vigen%C3%A8re), pero atribuido a Vigenère

![bg right:30%](images/historia/Vigenere.jpg)

$k$ ahora será una secuencia de números.

$k=\{23,8,3\}$

Es decir: la primera letra se desplaza 23 posiciones, la segunda 8, la tercera 3, luego 23 otra vez, luego 8, luego 3...

Habitualmente "la clave" son las letras que cifran una letra "índice", normalmente A:

$k=e(\{23,8,3\}, AAA) =XID$

<!--
Fíjate: el "tabula recta" es un Vigenère con una clave fija que no se puede cambiar $k=ABCD...WXYZ$
-->

---
<!-- _class: center -->

$c_i = e(k, m_i) = m_i + k_{(i \mod ||k||)} \mod 26$

$m'_i = d(k, c_i) = c_i - k_{(i \mod ||k||)} \mod 26$

Siendo $||k||$ la longitud de la clave


Ejemplo. $k=XID=\{23,8,3\}$

```
HOL AMU NDO
||| ||| |||
XID XID XID
||| ||| |||
EWO XUX KLR 
```

---

![h:13em](images/historia/crypto-disk-us-ww1-front.jpg) ![h:13em](images/historia/crypto-disk-us-ww1-back.jpg) 

["*Le chiffre indéchiffrable*"](https://en.wikipedia.org/wiki/Cipher_disk) se utilizó desde el siglo XVI hasta bien entrado el siglo XX.

...aunque ya había expertos en romperlo en el siglo XIX

Ejemplo de uso: https://www.youtube.com/watch?v=cAN9ll_XolQ Nota: en el vídeo usa "X" como índice, en la diapositiva anterior usábamos "A"

<!--
Images: https://people.duke.edu/~ng46/collections/crypto-disk-us-ww1-front.jpg
-->

## Ejemplo

**W**r urutlsyrmjae, **w**l omxvsda Gwwsr, feefaez ggrgcuhg ggma gajjaps hsj dqwhpszmqaifta, gghaga hw Gwsmv g hwsbpsdsmuifxg dq Gwwsr, qw mrs dq psw leoragss pi umxrmhg qss emetdee c eek ueevek. Ee yf xapa hw gafdevs hod wmwlifyumgn qr wp iuq yfe defvs if ex xwblo avakanmp **ww** jeqqhpszmhs tgr axje defvs

https://www.dcode.fr/vigenere-cipher

<!-- clave: SESAME

Ahora el análisis frecuencial es mucho más complejo... ¡pero podemos agrupar los textos en grupos de 6 y aplicar frecuencias a cada columna!

¿Por qué 6? No lo sabemos. Podemos probar, o buscar ciclos (que son comunes) y estimar la longitud de la clave. Por ejemplo, la w está muchas veces en grupos de palabras solos: ¿quizá es la E cifrada con una de esas S de la clave?

-->

## Seguridad de Vigenère

Ahora el espacio de claves es (clave de 3 caracteres):

$$
\begin{aligned}
0 &\leq k<26^3 \\
0 &\leq k<17576
\end{aligned}
$$

Se puede aumentar el espacio de claves indefinidamente con contraseñas más largas.

Para contraseñas de $n$ caracteres:

$$
0\leq k<26^n
$$

Ejemplos, con $10^{11}$ claves por euro:

- Si $n=8$, existen $26^8 \approx 2·10^{11}$ claves diferentes. Coste de fuerza bruta: 2 €
- Si $n=16$, existen $26^{16} \approx 4·10^{22}$ claves diferentes. Coste: 400 000 millones de €

---
<!-- _class: with-success -->

Vulnerabilidad: la repetición de la clave, que además es de longitud adivinable y normalmente corta.

Si segmentamos el texto cifrado de acuerdo a la longitud de la contraseña, cada fragmento de texto mostrará las mismas estadísticas del idioma (cifrado César)...

Solo hace falta adivinar la longitud de la "contraseña" ([Hamming](https://crypto.stackexchange.com/questions/8115/repeating-key-xor-and-hamming-distance/8118#8118), [Kasiski](https://en.wikipedia.org/wiki/Kasiski_examination)) o...

...como el espacio de longitudes será probablemente limitado, podemos probarlos uno por uno hasta que tenemos una estadística reconocible.

Vigenère está también roto. Su análisis es más laborioso que César, pero no es necesaria la fuerza bruta sobre todo el espacio de claves.

**Un espacio de claves grande no es suficiente**
**No se debe cifrar dos trozos del mensaje con la misma clave**

## Máquina Enigma

- [Inventada por Arthur Scherbius](https://es.wikipedia.org/wiki/Enigma_(m%C3%A1quina)#) y usada a partir de los años 20 del siglo XX
- Existía versión comercial y versión militar
    - Militar: más rotores, cableado
    - La versión comercial se usó durante la guerra civil española y los ingleses sabían descifrarla
- Muy sencilla de transportar y operar
- [Ejemplo de uso](https://www.101computing.net/enigma-machine-emulator/)

![bg right:40%](images/historia/Arthur_Scherbius_1.jpg)


<!--
Entreguerras, guerra civil española, ejército alemán. En la guerra civil española, el bando sublevado utilizaba la versión comercial (que los ingleses sabían leer)

Fíjate:

- Los rotores podían extraerse e intercambiar sus posiciones
- Los rotores podían empezar en cualquier letra
- El panel conectaba (o no) pares de letras entre sí. Al principio tenía 6 cables, y desde 1939, 10. El panel era exclusivo de la versión militar.

La clave era: posición de los rotores, letras iniciales en los rotores, posición de los cables. Todo esto cambiaba cada día.

Además, para evitar que todos los alemanes usasen cada día la misma clave en todos sus mensajes, había al inicio un pequeño paso adicional de anuncio de "clave de sesión".

-->

---
<!-- _class: center -->

![w:18em](images/historia/maquina-enigma.jpg) ![h:20em](images/historia/Enigma-action.svg)

<!-- 

https://upload.wikimedia.org/wikipedia/commons/thumb/b/bd/Enigma_%28crittografia%29_-_Museo_scienza_e_tecnologia_Milano.jpg/800px-Enigma_%28crittografia%29_-_Museo_scienza_e_tecnologia_Milano.jpg

https://res.cloudinary.com/practicaldev/image/fetch/s--2qwhwBZd--/c_limit%2Cf_auto%2Cfl_progressive%2Cq_auto%2Cw_880/https://raw.githubusercontent.com/maxime1992/my-dev.to/master/blog-posts/enigma-part-1/assets/enigma-schema.jpg

El ejemplo de la derecha solo muestra la versión comercial sin el panel frontal de cables.

Los aliados tenían copias de la versión comercial pero no la versión militar. No sabían, entre otros detalles, cómo estaban cableados los rotores por dentro. Además, la versión militar tenía 5 rotores disponibles, de los que cada día se usaban tres.

-->

## Máquina Enigma: seguridad

- Sistema polialfabético como Vigenère, con una clave muy larga que se define con la posición inicial de los rotores
- Con la tecnología de la época no era posible hacer fuerza bruta antes de que cambiase la clave (cada día)
- Usada para comunicaciones "de batalla", mensajes que solo necesitan ser secretos por un tiempo corto

> Información adicional: <https://en.wikipedia.org/wiki/Cryptanalysis_of_the_Enigma>

---

Protocolo alemán de uso:

![bg left:50%](images/historia/Kenngruppenheft.jpg)

- La posición de los rotores se cambiaba cada día
- Parte de la clave la escogían los operadores de radio y se enviaba por las ondas al inicio
- El texto era natural

---


Se rompió sobre todo "por mal uso", y por un fallo de diseño:

- Los rotores se cambiaban cada día: no hace falta probar nada de la configuración de ayer.
- Parte de la clave la escogían los operadores de radio:
    - se enviaba por ondas radio al inicio... **dos veces** (aunque esto cambió en 1940)
    - Los operadores en medio de una guerra no siempre escogían claves perfectamente aleatorias. A veces era AAA, o ABC...
- El texto era natural: *nada que reportar*, *hitler*, *meteorología*... aparecían con mucha frecuencia
- Fallo de diseño: por el reflector, una letra nunca se cifraba como sí misma. Eso permitía descartar posiciones del texto conocido

![bg left:30%](images/historia/Turing-statue-Bletchley_14.jpg)

> [Errores humanos, la razón por la cual la máquina Enigma no era impenetrable](https://www.unocero.com/ciencia/errores-humanos-la-razon-por-la-cual-la-maquina-enigma-no-era-impenetrable/)

<!--

En la película, se dice que "hitler" es la palabra que siempre se repetía. En realidad, "nada que reportar" e "informe meteorológico" eran las frases más habituales, y las que se utilizaron para romper el cifrado

-->

---
![bg left:50%](images/historia/Bombe-rebuild.jpg)

Una vez reducido el espacio de clave, identificados qué textos es probable que apareciesen y otros atajos...

...la clave del día se podía romper por fuerza bruta cada mañana con una batería de máquinas llamadas ["Bombe"](https://www.youtube.com/watch?v=6178TGqHkH0): cada una comprobaba todas las posiciones de un orden de rotores en unos 20 minutos

La Bombe fue creada por [el equipo de Alan Turing](https://en.wikipedia.org/wiki/Bombe) basándose en trabajos previos de [Marian Rejewski](https://en.wikipedia.org/wiki/Bomba_(cryptography))

La historia se cuenta muy simplificada en la película ["The Imitation Game"](https://es.wikipedia.org/wiki/The_Imitation_Game)


<!--

Fíjate:

- La máquina Enigma para cifrado y descifrado era sencilla y transportable
- Las Bombe eran máquinas enormes que ocupaban salas enteras

Esta diferencia seguimos viéndola en la criptografía actual: necesitamos poder cifrar fácilmente con pequeños dispositivos muy baratos, pero las máquinas que rompen los cifrados son mucho más grandes, caras y complejas

-->

# Confidencialidad perfecta
<!--
_class: lead
header: Confidencialidad perfecta
-->

One-time-pad (cifrado Vernam)

## Confidencialidad perfecta
<!-- _class: smaller-font -->

![bg left:40%](images/historia/Lorenz-SZ42-2.jpg)

**Seguridad perfecta o incondicional**: no se puede deducir ninguna propiedad del texto original en claro, incluso aunque el atacante tenga recursos infinitos (tiempo, dinero)

- [Gilbert Vernam](https://es.wikipedia.org/wiki/Gilbert_Vernam) inventó una máquina de cifrado en 1917 (patentada en 1919). Joseph Mauborgne propuso que la clave fuese aleatoria y de un solo uso
- Shannon demostró en 1945 (publicado en 1949) que ese sistema tenía cifrado perfecto
- En la foto, [la máquina de Lorenz](https://es.wikipedia.org/wiki/C%C3%B3digo_Lorenz), usada por los alemanes para secretos de alto nivel. Ojo: no era un cifrado perfecto

> [Communication Theory of Secrecy Systems](https://doi.org/10.1002/j.1538-7305.1949.tb00928.x), Claude E. Shannon, Bell System Technical Journal, vol.28-4, page 656--715, Oct. 1949.

<!-- 
excepto la longitud... y el momento de enviarlo, ...y el número de mensajes

La fotografía no es la máquina patentada por Vernam, sino la máquina de Lorenz, usada en la Segunda Guerra mundial por el alto mando alemán para mensajes de alto nivel. La máquina de Lorenz combinaba el mensaje con la clave mediante XOR, como la de Vernam, pero la clave la generaban unas ruedas: no era aleatoria, y los británicos la rompieron (Bill Tutte, y después la máquina Colossus).

La máquina original de Vernam usaba una cinta de clave en bucle, que se repetía. Mauborgne propuso que la clave fuese aleatoria y no se repitiese nunca: eso es el one-time pad.
-->

---

Definición exacta:

**Confidencialidad perfecta** (*perfect secrecy*): un sistema es perfectamente seguro si y solo si para cualquier distribución de probabilidad sobre el espacio de mensajes en claro $m$, y para todos los mensajes en claro y para todos los textos cifrados posibles $c$, la probabilidad condicionada de $m$ dada $c$ y la probabilidad de $m$ coinciden

$$
P[m|c] = P[m]
$$

<!-- Desde que los matemáticos entraron en la criptografía, existen definiciones de todos los términos tan exactas y formales como incomprensibles para un profano

Cosas que implica:

- Lo que dijimos antes: dado un texto cifrado, no conocemos nada de su texto en claro
- Dado un texto cifrado, el mensaje en claro podría ser cualquiera

Estas definiciones formales están puestas para que veáis que detrás de todo lo que vemos existen unas matermáticas formales y precisas. Para esta asignatura no es necesario que os aprendáis las definiciones formales, solo que sepáis que existen
-->

---
<!-- _class: with-success -->

Si tienes el texto cifrado "XHAJSJXXNFHFDOIOJUMNF" (21 caracteres):

- existe una clave de tamaño 21 que descifra "ATACADALASOCHOENPUNTO"
    - Clave: [XOAHSGXMNNTDWAEBUAZUR](https://www.dcode.fr/vigenere-cipher)
- existe otra clave de tamaño 21 que descifra "SEHAQUEDADOBUENATARDE"
    - Clave: [FDTJCPTUNCTEJKVOQUVKB](https://www.dcode.fr/vigenere-cipher)
- existe una clave de tamaño 21 que descifra cualquier otro mensaje que se te ocurra de 21 caracteres
- un atacante no sabe qué mensaje es el que realmente se cifró, así que aunque pruebe las claves una a una no sabrá nunca si ha acertado con "la buena"

**Definición informal**: un cifrado perfecto no puede descifrarse ni siquiera por fuerza bruta porque un atacante no puede distinguir el mensaje real de todos los posibles mensajes falsos

## ¿A qué hora atacamos?

![bg right:40% w:100%](images/historia/byzantine_generals.png)

Imagina que unos atacantes acuerdan el siguiente mapeo, es decir, clave:

- A = 16 horas
- B = 7 horas
- C = 13 horas
- ...

El castillo captura este mensaje: "Atacamos a las F"

¿El castillo tiene alguna forma de conocer a qué hora le atacarán?

---

- La primera vez, el castillo no tiene forma de saber a qué hora le atacarán ni aunque pruebe todas las claves. **Este cifrado es perfecto**
- Pero puede aprovechar el primer mensaje para descifrar los siguientes que usen la misma clave:
    - Si no le han atacado a la 1, sabe que F no es 1
    - Si no le han atacado a las 2, sabe que F no es 2
    - Si le atacan a las 3, sabe que F es 3
- Tras cada ataque, los atacantes tienen que cambiar qué significan las letras. **La clave solo puede usarse una vez**.
- Si el castillo intercepta un mensaje tipo HK, sabe que H es 1 o 2 porque no existe la "hora 37": el mapeo tiene que ser completo. Es decir, **la clave tiene que ser tan larga como el mensaje**

## Condiciones de la confidencialidad perfecta
<!-- _class: with-warning -->

Shannon (1949) demostró que para tener confidencialidad perfecta el sistema de cifrado tiene que cumplir obligatoriamente las siguientes características:

- La clave debe ser tan larga como el mensaje
- La clave solo se usa una vez
- Totalmente aleatoria

Problema: ¿cómo distribuimos estas claves tan largas?

El cifrado perfecto no se puede descifrar, pero la necesidad de claves largas limita su uso

> [Communication Theory of Secrecy Systems](https://doi.org/10.1002/j.1538-7305.1949.tb00928.x), Claude E. Shannon, Bell System Technical Journal, vol.28-4, page 656--715, Oct. 1949.

<!--
En realidad esto ya se sabía antes de que Vernam inventase su máquina. Pero el invento de Vernam permitió usar este tipo de cifrado, y además Shannon acabó formalizando la teoría matemática que empezó la criptografía moderna
-->

## Convirtiendo Vigenère en cifrado perfecto: cifrado Vernam (*one-time pad*)

El cifrado de Vigenère sufría un problema similar al del César (aunque camuflado): manifestaba la estadística del mensaje en claro en el mensaje cifrado

Podemos evitar que se manifieste la estadística en el texto cifrado si utilizamos cada letra de la clave una sola vez

```
Msg: ELMENSAJEQUEQUEREMOSCIFRARPUEDESERCUALQUIERA
Key: UYYAYLWCMZZCYJTHKPUKAZEHBHSMWDJZRIMFPONKBBHL

Cif: YJKELDWLQPTGODXYOBICCHJYBYHGAGNRVZOZPZDEJFYL
```

<!--
La clave tiene que ser aleatoria. Si usamos como clave un texto con sentido (por ejemplo "LACLAVEDEBESERTANLARGACOMOELMENSAJE..."), tenemos un cifrado de clave corrida (running key): tanto el mensaje como la clave tienen la estadística del idioma, y se puede romper.
-->

---

Vernam patentó el *one-time-pad* de una manera similar pero equivalente:

$c = e(k,m)=k \oplus m$
$m' = d(k,c) = e(k,c)=k \oplus c$

La longitud en bytes de $k$ es igual que la longitud en bytes de $m$.

Las claves se guardaban en hojas de papel de un solo uso. Las dos partes tenían una colección de estas hojas y se destruía en cuanto se usaba.

La NSA tenía 86.000 *one-time-pads* solo para el año 1972.

![bg left:50%](images/historia/cryptomuseum1.jpg)

> Si lo necesitas, mira la operación XOR en [el glosario](A1-glosario.html)

<!-- Esos libritos naranjas son los libros de claves, y el gran problema de estas máquinas es cómo hacer llegar los libros de claves a cada espía -->

---

El teléfono rojo entre Washington y Moscú fue un teletipo que usaba cinta de un solo uso (*one-time tape*)

La clave $k$ se intercambiaba por valija diplomática en cinta perforada que se entregaba en ambos sentidos. Mientras no hiciese falta, se guardaba protegida y se destruía después de ser usada

Además, el *one-time-pad* permitía trabajar de forma segura sin intercambiar ningún algoritmo secreto que diera ventaja técnica al enemigo

## Vulnerabilidades

Ninguna. Ni siquiera por fuerza bruta: si pruebas claves, puedes "descifrar" el texto cifrado y conseguir cualquier mensaje que se te ocurra...

...**mientras se cumplan las hipótesis de trabajo para la clave $k$**:

- tan larga como el mensaje
- un solo uso
- aleatoria (i.e. uniformemente distribuida)

Los humanos somos muy malos para distinguir qué es y qué no es aleatorio

---

El principal problema es que la longitud en bytes de $k$ es igual a la longitud en bytes de $m$

Para poder usar un *one-time-pad*, la clave se prepara por adelantado

Cuesta tanto enviar $k$ de forma segura como enviar directamente $m$ en claro por el mismo canal seguro

> Más ejemplos: https://www.cryptomuseum.com/covert/conceal/index.htm

![bg right:60%](images/historia/cryptomuseum2.jpg)

---

- Al final de la segunda guerra mundial, EEUU descifró los *one-time-pads* de los diplomáticos alemanes porque las claves no se generaban de forma totalmente aleatoria.
- [Proyecto Venona](https://en.wikipedia.org/wiki/Venona_project) (desde 1943): EEUU descifró mensajes soviéticos porque la URSS había reutilizado páginas de sus *one-time-pads*. Entre otras cosas, destaparon espionaje soviético en Australia.
- 1962 (ataque canal lateral): las máquinas usadas para cifrar eran eléctricas y emitían un campo magnético, que Japón podría haber aprovechado para captar qué cifraba la embajada de EEUU: [TEMPEST](https://www.governmentattic.org/18docs/Hist_US_COMSEC_Boak_NSA_1973u.pdf)


# Resumen y referencias
<!--
_class: lead
header: ""
-->

---

![center w:45em](images/historia/esquema-clasica.png)

## Resumen

- La información de contexto puede ayudar a descifrar un mensaje
- Definimos la fortaleza de un algoritmo como el tamaño de la clave en bits, si no se puede romper más que por fuerza bruta
- Un algoritmo se considera bueno mientras no se conozca ningún otro ataque aparte de la fuerza bruta
- La criptografía perfecta es posible, pero no práctica
- El mejor sistema de cifrado puede caer si se usa de forma incorrecta:
    - no hay que reutilizar claves
    - la fuente de aleatoriedad tiene que ser realmente aleatoria
    - el diseño de buenos protocolos no es evidente
- Hasta los '70 la criptografía o era "insegura" (cifrados César, Vigenère, Enigma) o no era "práctica" (*one-time-pad*)

## 1976, el año que empezó todo...

La NBS (hoy NIST), con participación de la NSA, selecciona un algoritmo de cifrado simétrico de IBM para comunicaciones de la administración: DES (Data Encryption Standard), publicado en 1977. Práctico y sin ataques mejores que la fuerza bruta durante años.

Whitfield Diffie y Martin Hellman publican el primer protocolo de clave pública: un intercambio de claves que permite acordar claves seguras sin haberse visto antes. RSA, el primer cifrado y firma asimétricos práctico, llega en 1977.

<!-- La criptografía actual empezó en 1976: se escogió un algoritmo de cifrado simétrico práctico y sin ataques conocidos mejores que la fuerza bruta, y se
descubrió la criptografía asimétrica que permitía publicar parte de la clave. La clave de 56 bits de DES acabó siendo demasiado corta: en 1998 se rompió por fuerza bruta. -->

## Referencias

- <https://www.youtube.com/watch?v=ncL2Fl6prH8>: resumen de criptografía clásica y máquina Enigma.
- <https://www.unocero.com/ciencia/errores-humanos-la-razon-por-la-cual-la-maquina-enigma-no-era-impenetrable/>
- La contribución polaca al descifrado de Enigma se encuentra en los boletines 18, 24, 28 del [Boletín Enigma](https://www.ugr.es/~aquiran/cripto/enigma.htm), junto con muchas otras historias de la criptografía
- https://www.cryptomuseum.com/, con fotografías de aparatos criptográficos históricos.
- Película: <https://en.wikipedia.org/wiki/The_Imitation_Game>
- [The Cryptographic Mathematics of Enigma](https://www.nsa.gov/portals/75/documents/about/cryptologic-heritage/historical-figures-publications/publications/wwii/CryptoMathEnigma_Miller.pdf) Dr. A. Ray Miller, NSA 2019

# ¡Gracias!
<!-- _class: last-slide -->
