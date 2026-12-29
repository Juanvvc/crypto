---
marp: true
title: Criptografía - Teoría de la complejidad y acuerdo Diffie-Hellman
author: Juan Vera
keywords: criptografía,complejidad,diffie-hellman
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

# Teoría de la complejidad y acuerdo Diffie-Hellman
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

# Como decíamos ayer...
<!-- _class: with-info -->

![w:15em center](images/simetrica/symmetric-example.png)

Los cifrados de flujo y de bloque permiten enviar mensajes computacionalmente seguros

Solo necesitamos que las dos partes tengan una clave secreta en común

¿Cómo conseguimos que las dos personas que no se han visto nunca tengan una clave secreta común?

<!--
Parecería que con lo que conocemos ya hemos resuelto el problema de comunicar dos personas de forma secreta

Pero en realidad tenemos un "elefante en la habitación": las dos personas necesitan tener una clave en común. Fíjate que no se conocen de antes: no pueden tener un "libro de claves" como los espías del siglo XX, y solo tienen Internet para comunicarse. No pueden llamarse por teléfono para enviarse la clave.

¿Cómo se intercambian una clave de forma segura dos personas que no han hablado nunca antes, ni tienen otra forma de comunicación que Internet?

Este es el problema de intercambio de clave. No fue resuelto hasta 1976 con una serie de conceptos completamente nuevos: cada persona tiene dos claves, una pública conocida por todo el mundo y otra privada y secreta. El algoritmo inventado en 1976 se llama Diffie-Hellman, y aún lo estamos utilizando.

Antes de empezar necesitaremos un poco de teoría de complejidad. Vamos allá.
-->

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Teoría de la complejidad](#4)
1. [Acuerdo de clave Diffie-Hellman](#28)
1. [Resumen y referencias](#44)

# Teoría de la complejidad
<!--
_class: lead
header: 'Teoría de la complejidad'
-->

<!--
Hablaremos de la teoría de la complejidad desde un punto de vista abstracto y sin entrar en detalles

Todo lo que vamos a decir tiene una enorme literatura detrás y basada en la lógica y el álgebra

Por si fuera poco, es un campo del que aún no conocemos casi nada: hay aún muchas preguntas abiertas

El nombre "teoría de la complejidad" está muy bien escogido para describir el campo. Vamos a intentar saber de qué va
-->

## Algoritmos de ordenamiento

![w:10em center](images/complejidad/Quicksort.gif)

Algoritmos|Complejidad temporal|Complejidad espacial
--|--|--
Selection|$O(n^2)$|$O(1)$
Bubble|$O(n^2)$ de media, $O(n)$ en el mejor caso|$O(1)$
Quick Sort|$O(n \log n)$ de media, $O(n^2)$ en el peor caso|$O(\log n)$

- ¿Cuál es la velocidad máxima teórica a la que podemos ordenar?
- ¿Cuál es la velocidad media máxima a la que podemos ordenar?
- ¿Cuál necesita menos memoria?

> https://www.geeksforgeeks.org/time-complexities-of-all-sorting-algorithms/

<!--
Dado un conjunto de datos, existen varios algoritmos que permiten ordenarlos: quick sort, bubble, merge...

¿Por qué hay varios algoritmos? Algunos son muy rápidos pero consumen más memoria, otros son muy rápidos si los datos ya están casi ordenados...

¿Existe un algoritmo que sea "el mejor de todos"?

Igual que existe una velocidad máxima de la luz... ¿existe una velocidad máxima para ordenar un array?
-->

## Teoría de la complejidad

![bg left:40%](images/complejidad/teoria.png)

Ciencia que estudia cuánto tiempo lleva resolver un problema **al algoritmo más rápido posible**

**Criptografía**: dado un mensaje cifrado con cierto algoritmo ¿existe un algoritmo más rápido que la fuerza bruta... aunque aún no sepamos cuál?

> Nota: tiempo... o memoria. En el resto de esta sesión solo hablaré de tiempo para simplificar, pero se podría decir lo mismo de la memoria

<!--

No dice **cuál** es el algoritmo más rápido posible, solo calcula **cuánto tiempo** le llevará resolver el problema al mejor algoritmo posible. Si nuestro algoritmo tarda más... sabemos que aún podemos mejorar

"el tiempo mínimo en resolver un problema" es para el problema general, puede haber algunos problemas que teóricamente son complejos pero que "con suerte o por las características concretas de este problema" se puede resolver fácilmente

A veces no interesa resolver un problema "en el menor tiempo posible", sino que utilizando "la menor cantidad de memoria posible". Aquí solo he hablado del tiempo como criterio de "mejor", pero en ocasiones se buscará optimizar el uso de "memoria"

-->

## ¿Cuánto tiempo tardarías en resolver este sudoku?
<!-- _class: smaller-font -->

![bg left:40% w:95%](images/complejidad/miracle-sudoku.png)

- Normas normales de Sudoku, y además...
- Las casillas separadas por movimientos de rey o caballo de ajedrez no pueden tener el mismo número
- Las casillas directamente adyacentes no tienen números consecutivos. Ejemplo: no hay un 6 encima, debajo, a la izquierda o la derecha de un 5 (en diagonal sí se puede)
- ¿Cuánto tiempo estimas que te llevará resolverlo?
- Pruébalo: [The Miracle, de Mitchell Lee](https://cracking-the-cryptic.web.app/sudoku/tjN9LtrrTL)


Simon Anthony: "*It might have a unique solution but it's not gonna be findable by a human being*"

<!--
Ejemplo: ninguna de las casillas de la primera fila del cuadro de la esquina inferior derecha puede tener un 2, ya sea por reglas de sudoku normal o porque están "a tiro" de caballo o rey del 2 que ya está puesto

Además, el 2 no puede ir encima, debajo, la izquierda o a la derecha del 1 que ya está puesto
-->

---

Hacer un algoritmo de fuerza bruta para un Sudoku es "sencillo": vamos comprobando números y, si funcionan, los dejamos

Eso se parece mucho a resolver por fuerza bruta un cifrado clásico

Pero estamos interesados en conocer el tiempo teórico que le llevará **al algoritmo más rápido posible**

<!--
Una manera de resolver el sudoku es simplemente probar números uno a uno hasta que se verifique el resultado. Esto es fuerza bruta. ¿Hay algoritmos mejores?

Claro que sí, podemos ser inteligentes: "si esto es un 2, entonces todas estas casillas no pueden contener un 2". **Esto es mucho más eficiente que la fuerza bruta**

¿Cuánto tiempo mínimo le lleva al algoritmo más eficiente posible? De esto va la teoría de la complejidad.

Nota: el objetivo de la teoría de la complejidad no es descubrir el algoritmo más eficiente. **Queremos saber cuánto tiempo le llevará al algoritmo más eficiente para resolver un problema incluso aunque no sepamos cuál es ese algoritmo perfectamente eficiente**. Si diseñamos un sistema de cifrado y podemos demostrar que el mejor atacante, el que use los mejores algoritmos posibles, incluso aquellos que no están aún inventados, va a tardar un tiempo descomunal para romper el sistema... entonces el cifrado es seguro.
-->

---
<!-- _class: with-info -->


![w:20em center](images/complejidad/sudoku-complex.png)

10 veces más casillas... ¿necesita 10 veces más tiempo? ¿o 100 veces más tiempo? ¿o 1000 veces más tiempo? ¿podremos acaso solucionarlo?

Si al aumentar el tamaño de un problema el tiempo necesario para resolverlo sigue siendo "razonable", decimos que es un "problema P"

<!--
Nota: casi siempre será posible resolver las cosas por fuerza bruta, pero a veces habrá algoritmos mejores

En AES no, en AES y en otros algoritmos simétricos sospechamos que la fuerza bruta es el mejor algoritmo posible. Eso es estupendo. Pero AES no resuelve el problema de intercambiar claves.

Para intercambiar una clave de forma segura, a los criptógrafos se les ocurrió probar unos sistemas basados en problemas que podrían tener soluciones mejores que la fuerza bruta. Y decidieron que usar esos problemas era aceptable, siempre que el mejor algoritmo necesitase un tiempo no razonable para resolverlos.

Definiremos qué significa tiempo creciente con el tamaño del problema exactamente: creciente de forma .... ¿lineal? ¿polinomial? ¿exponencial?

Adelanto: razonable significa polinomial: el tiempo necesario para resolverlo crece de forma polinomial con respecto a su tamaño
 -->


## ¿Cuánto tiempo tardarías en comprobar si esta es la solución?

[![w:30em center](images/complejidad/sudoku-solve.png)](https://www.youtube.com/watch?v=yKf9aUIxdb4)

> https://www.youtube.com/watch?v=yKf9aUIxdb4

<!--
No es una pregunta trampa: tardamos pocos segundos. Mucho menos tiempo que en resolver el Sudoku

En el vídeo, Simon resuelve el Sudoku que parecía imposible en 20 gloriosos y emocionantes minutos
-->

## Mucho tiempo para resolver, poco para comprobar
<!-- _class: with-info -->

Existen algunos problemas que si aumenta el tamaño ya no podremos solucionarlos en un tiempo razonable

Pero si nos dan una solución, es muy rápido **decidir** si la solución es correcta

Si lleva poco tiempo decidir si una solución es válida para un problema, decimos que es "un problema NP"

<!--
La teoría de la complejidad se centra en "problemas de decisión", aquellos cuya respuesta es Sí/No

- ¿Es esta solución válida para un problema?
- ¿Es esta solución óptima?

Casi todos los problemas se pueden replantear como una pregunta SI/NO.
-->

## ¿Cuánto tiempo tardas en colorear este mapa con 9 colores diferentes?

![w:20em center](images/complejidad/fourcolors.svg)

<!--
El problema tradicional es "con 4 colores": el teorema de los cuatro colores (1976) demuestra que siempre bastan. Pero vamos a exigir 9 colores para poder hacer una observación interesante a continuación.

Obviamente, si siempre bastan 4 colores, también se puede hacer con 9, y será más fácil.
-->

## Transformación de problemas
<!-- _class: two-columns with-info -->

[![](images/complejidad/sudoku-colors.png)](https://www.youtube.com/watch?v=Tnu_Ws7Llo4)

- Si el Sudoku y colorear mapas parecen problemas similares, es porque lo son: se puede expresar un Sudoku como un problema de colorear mapas y viceversa
- Si podemos encontramos un algoritmo rápido para resolver el Sudoku, [podemos usarlo para resolver rápidamente el problema de colorear](https://medium.com/code-science/sudoku-solver-graph-coloring-8f1b4df47072)

Un problema NP es "NP-completo" si **cualquier** problema NP se puede transformar en él rápidamente. Colorear mapas y el Sudoku (generalizado a cualquier tamaño) son NP-completos

<!--
Los problemas NP-completos son muy interesantes: si podemos resolver uno de ellos rápidamente, de rebote podremos resolver una clase enorme de problemas a la vez.

En el enlace, solucionan un Sudoku transformándolo primero a un problema de coloreado de mapas, resolviendo el problema de coloreado de mapas y deshaciendo la transformación a un Sudoku
-->

## Clases de problemas

Los matemáticos se han dado cuenta de que existen...

- **Problemas P**: se pueden resolver en un tiempo razonable
- **Problemas NP**: si te dan una solución, se puede verificar en un tiempo razonable.
    - Todos los problemas P son también NP
    - Pero no sabemos si todos los NP se pueden resolver en un tiempo razonable
- **Problemas NP-completos**: los más difíciles de NP. Cualquier problema NP se puede convertir en uno de ellos en un tiempo razonable. Si encontrásemos un algoritmo rápido para resolver un problema NP-completo, tendríamos un algoritmo rápido para todos los NP

## Seguridad basada en problemas difíciles
<!-- _class: smaller-font -->

A partir de ahora vamos a basar la seguridad en problemas en los que:

- Usar el sistema conociendo la clave es fácil: cifrar, descifrar o comprobar una solución lleva un tiempo *razonable* (polinómico)
- Romperlo sin la clave es, que sepamos, difícil: nadie conoce un algoritmo en tiempo polinómico

Ojo: no basta con que el problema sea difícil en el peor caso, que es lo que dice NP-completo. Tiene que ser difícil **en casi todos los casos**, para cualquier clave escogida al azar.

Si demostramos que romper un sistema permitiría resolver un problema que se considera difícil, el sistema es tan seguro como ese problema. Esto se llama **reducción** y es la base de las demostraciones de seguridad

> Diffie y Hellman ya propusieron en 1976 basar la criptografía en la teoría de la complejidad: [New Directions in Cryptography](https://doi.org/10.1109/TIT.1976.1055638). Hablaremos más de este paper en unos minutos

## P = NP?
<!-- _class: with-success -->

- Un problema P es también un problema NP, pero...
- ¿Todos los problemas NP son también P? Nadie lo sabe: es uno de los grandes problemas abiertos de las matemáticas
- Si P ≠ NP, existen problemas NP que no son ni P ni NP-completos (teorema de Ladner, 1975)

La seguridad actual se basa en la fuerte sospecha de que algunos problemas NP, como la factorización o el logaritmo discreto, no tienen solución en tiempo polinómico

![bg right:30% w:100%](images/complejidad/Complexity_classes.svg)

> Definición formal: https://en.wikipedia.org/wiki/P_versus_NP_problem
> ¿Afecta a la criptografía?: https://security.stackexchange.com/questions/12802/how-will-security-need-to-be-changed-if-p-np


<!--
Esta es una discusión muy interesante para las matemáticas y que podría tener alguna implicación en criptografía, pero a niveles prácticos nos afecta poco. Solo si alguien demostrase que P = NP con un algoritmo práctico caería casi toda la criptografía (salvo el *one-time pad*)
-->

## Ejemplos de problemas NP

- NP-completos: Sudoku (generalizado a $n^2 \times n^2$), colorear mapas, el problema del viajante en su versión de decisión (¿hay una ruta más corta que $L$?)...

![center](images/complejidad/travelling_salesman_problem.png)



- NP, pero probablemente ni P ni NP-completos: logaritmo discreto, factorizar números...

> https://www.explainxkcd.com/wiki/index.php/399:_Travelling_Salesman_Problem

## "Mucho tiempo": una definición

Hemos hablado de "tiempos razonables", "rápidamente" y "mucho tiempo"

... ¿podemos formalizarlo?

## Cota superior asintótica: notación "big-O"

Escribimos que un algoritmo es de complejidad $O(g(n))$ si el tiempo que lleva ejecutarlo cuando $n \rightarrow \infty$ es como máximo proporcional a $g(n)$: $c \cdot g(n)$ para alguna constante $c$

Fíjate que $g(n)$ también puede tender a infinito...

Lo importante es comparar las velocidades: ¿cómo crece el tiempo de ejecución cuando crece $n$?

¿Linealmente? ¿Exponencialmente?

![bg right:40% w:100%](images/complejidad/big-o.png)


> Fuente: https://en.wikipedia.org/wiki/Big_O_notation
> Fuente: https://laptrinhx.com/time-complexity-and-big-o-529699432/

## big-O en criptografía
<!-- _class: with-success -->

En criptografía, $n$ es el tamaño de la clave en bits

Queremos algoritmos que el atacante necesite realizar $O(2^n)$ operaciones de fuerza bruta: **crecimiento exponencial con el tamaño de la clave**

Pero también queremos que, conociendo la clave, el descifrado solo necesite un número polinómico de operaciones, $O(n)$: **crecimiento polinomial con el tamaño de la clave**

En cifrado simétrico, un algoritmo está roto si el atacante necesita muchas menos de $2^n$ operaciones para descifrar un mensaje

<!--
- en AES, cifrar en $O(n)$
- en D-H, cifrar en $O(n^3)$
-->

---

Ejemplo: si queremos aumentar la seguridad de un algoritmo, pasamos de una clave de 128 a 256 bits

- Cifrado $O(n)$: ahora costará el doble descifrar con la nueva clave
- Mejor ataque posible $O(2^n)$: al atacante le costará $2^{256} / 2^{128} = 2^{128} \approx 3{,}4 \cdot 10^{38}$ veces más encontrar la nueva clave

Nota que no necesitaríamos conocer el ataque: si se demostrase que el mejor ataque posible es de orden $O(2^n)$, **el sistema sería seguro aunque no conozcamos cómo es el ataque**. Nadie ha podido demostrarlo para ningún algoritmo práctico (implicaría P ≠ NP): lo **suponemos** porque, tras décadas de intentos, nadie ha encontrado nada mejor

## "Tiempo razonable", la definición

Nota: las clases de problemas P, NP, NP-completo... en realidad se definen con notación big-O:

- P: problemas resolubles en tiempo polinomial $O(n^k)$
- NP: problemas comprobables en tiempo polinomial $O(n^k)$ para algún valor de $k$.

Recuerda: un sistema es **seguro computacionalmente** si cualquier algoritmo probabilístico en tiempo polinomial solo puede romper el algoritmo con probabilidad despreciable (*negligible*) en $n$

(falta definir eso de "probabilidad despreciable", pero no lo haremos en este curso)

## Problemas útiles en criptografía

- Factorización en números primos
- Logaritmo discreto
- Curvas elípticas: las veremos en el [tema 5](05-asimetrica.html)

## Ejemplo: factorización en números primos

$15 = 5 \cdot 3$

$38 = 19 \cdot 2$

$3248 = 29 \cdot 7 \cdot 2^4$

$960936123300501491232852227556800606479729915791795607638611 = ?$

Es un problema NP y probablemente ni P ni NP-completo. Como referencia, RSA-250 (829 bits) se factorizó en 2020 tras miles de años-núcleo de cálculo

El algoritmo conocido más rápido es [GNFS](https://en.wikipedia.org/wiki/General_number_field_sieve), **subexponencial**:

$$
O\left(e^{(64/9)^{1/3} (\ln N)^{1/3} (\ln \ln N)^{2/3}}\right)
$$

<!--
El número de la diapositiva es el producto de dos primos de 100 bits:
761715739368795811546659574243 · 1261541640319513232732759943377

Más lento que un polinomio, pero mucho más rápido que la fuerza bruta: por eso las claves RSA son tan largas
-->


## Logaritmo discreto

Problema NP y probablemente no es NP-completo

$$
c = g ^ m \mod p
$$

Si conoces $c$, $g$ y $p$...

Problema: encuentra $m$

<!--
Vamos a ver con más detalles el problema del logaritmo discreto, porque es el que se usa en casi todos los sistemas que veremos a partir de ahora
-->

# $4=5^m \mod 17$
<!-- _class: two-columns center smallest-font center -->

$m$|$c = 5 ^ m \mod 17$
--|--
1|5
2|8
3|6
4|13
5|14
6|2
7|10
8|16

$m$|$c = 5 ^ m \mod 17$
--|--
9|12
10|9
11|11
**12**|**4**
13|3
14|15
15|7
16|1

¿Cuánto vale $m$? Con números tan pequeños, probando valores de $m$. Con números grandes, los mejores algoritmos conocidos son subexponenciales, pero siguen siendo inviables

<!--
Fijaos: se están mapeando todos los números de 1 a 16 en otros números de 1 a 16 de forma "aleatoria". Esto es un "grupo cíclico"

Eso se parece mucho a una permutación pseudoaleatoria, de las que usábamos en el cifrado de bloque
-->

## Grupo cíclico
<!-- _class: with-success smaller-font -->

La transparencia anterior muestra un ejemplo de grupo cíclico:

$$
\mathbb{Z}_{p}^{*} = \{g^m \mod p\}
$$

- $p$ es primo y $g$ es un **generador**: sus potencias recorren todo el grupo
- El grupo tiene $p-1$ elementos: es su **orden**
- $\mathbb{Z}_{p}^{*}$ contiene todos los números entre 1 y $p-1$ una sola vez

El "aspecto" es el de una permutación pseudoaleatoria, pero sin clave: cualquiera puede calcular $c=g^m \mod p$ a partir de $m$. Lo difícil es el camino inverso: es una **función de un solo sentido**

Dados $c$, $g$ y $p$, comprobar si $m'$ es la solución es inmediato (basta calcular $g^{m'} \mod p$), pero encontrar $m$ es el problema del logaritmo discreto: un problema NP

> https://en.wikipedia.org/wiki/Cyclic_group

# Acuerdo de clave Diffie-Hellman
<!--
_class: lead
header: D-H
-->

<!--
Ya tenemos los conocimientos suficientes para presentar el problema de la primera transparencia:
-->

---
<!-- _class: extra-slide with-info -->

![w:18em center](images/simetrica/symmetric-example.png)

Los cifrados de flujo y de bloque permiten enviar mensajes computacionalmente seguros

Solo necesitamos que las dos partes tengan una clave secreta en común

¿Cómo conseguimos que las dos personas que no se han visto nunca tengan una clave secreta común?

<!--
Simplemente recordemos cuál es el problema que queremos resolver hoy: ¿cómo conseguimos que las dos personas que no se han visto nunca tengan una clave secreta común?

-->

## Diffie-Hellman

Método de acuerdo de clave simétrica [(RFC 2631, 1999)](https://www.rfc-editor.org/rfc/rfc2631)

[New Directions in Cryptography](https://doi.org/10.1109/TIT.1976.1055638), Whitfield Diffie y Martin Hellman en 1976

Primer algoritmo de criptografía asimétrica publicado y base de muchos de ellos. En el GCHQ británico, Malcolm Williamson lo había descubierto en 1974, pero se mantuvo en secreto hasta 1997

Lo estamos utilizando constantemente

![bg right:50%](images/complejidad/Whitfield_Diffie.jpg)

![bg right:50%](images/complejidad/Martin-Hellman.jpg)

<!--
Su paper de 1976 es, junto con el de Shannon (tema 2), uno de los más importantes en criptografía
-->


## Hipótesis CDH (*Computational D-H*)
<!-- _class: with-info -->

$\mathbb{Z}_{p}^{*}$ es un grupo cíclico con el elemento generador $g$ y $p$ primo

**Problema:** dado $g^a, g^b \in \mathbb{Z}_{p}^{*}$, ¿cuál es el valor de $g^{ab} \in \mathbb{Z}_{p}^{*}$?

Calcular $g^{ab}$ solamente a partir de $g^a, g^b$ es computacionalmente difícil: el mejor método conocido es calcular primero $b$ a partir de $g^b$, **y eso es el problema del logaritmo discreto**

(Recuerda que $g^a \cdot g^b = g^{a+b}$)

Pero si también nos diesen $a$ o $b$, entonces $g^{ab} = (g^a)^b = (g^b)^a$ y es muy fácil de calcular

Sin conocer $a$ ni $b$, el problema se considera muy difícil computacionalmente

Una hipótesis más fuerte, la DDH (*Decisional D-H*), dice que ni siquiera se puede *distinguir* $g^{ab}$ de un número al azar

---
<!-- _class: with-warning -->

Vamos a diseñar un protocolo entre Alice y Bob para que usen la clave $k=g^{ab}$:

- El atacante solo conoce $g^a$ y $g^b$: problema difícil
- Pero Alice y Bob conocen también $a$ o $b$: problema fácil

Se asume que $g^{ab}$ es computacionalmente difícil de calcular para el atacante: no se conoce ninguna forma de hacerlo más rápida que resolver el logaritmo discreto. En 50 años no hemos encontrado una forma rápida (es decir, polinomial $O(n^k)$) de hacer este cálculo sin conocer previamente $a$ o $b$


> Si lo necesitas, consulta la definición de Alice y Bob en el [glosario](A1-glosario.html)

<!--
Recuerda: sabemos que el problema del logaritmo discreto es NP, pero no sabemos si también es P y por tanto fácil de resolver. Sospechamos muchísimo que no es P: los mejores algoritmos conocidos son subexponenciales (y exponenciales en curvas elípticas). Pero no estamos *matemáticamente* seguros. ¿es P=NP o no? No lo sabemos.
-->

## Protocolo D-H
<!-- _class: smaller-font -->

Dos usuarios $Alice$ y $Bob$ que no se han visto nunca:

1. Acuerdan un primo grande $p$ y un generador $g$
1. Alice escoge en secreto un número al azar $a$, y Bob, $b$
1. Se envían entre ellos:
    - $Alice \rightarrow Bob: A=g^{a} \mod p$
    - $Bob \rightarrow Alice: B=g^{b} \mod p$
1. Calculan en secreto:
    - $Alice$: $k = B^{a} \mod p = g^{ab} \mod p$
    - $Bob$: $k = A^{b} \mod p = g^{ab} \mod p$
1. Y, tras pasarla por una KDF, usan $k$ como clave de un algoritmo de cifrado simétrico

![bg right:40% w:80%](images/complejidad/Diffie-Hellman_Key_Exchange.svg)

---

Ejemplo sencillo:

![center](images/asimetrica/dh-example.png)

En la imagen, $x=a$ e $y=b$. Un atacante conoce $g=7$, $p=23$, $A=21$ y $B=4$: con números tan pequeños, encontraría $a$ o $b$ probando al instante; con un $p$ de 3072 bits, no. En cambio, Alice y Bob calculan $K$ muy fácilmente


## Claves secretas y claves públicas

- Alice y Bob acuerdan $p$ y $g$ por canales que no son seguros. **El atacante conoce $g$ y $p$**
- Cuando Alice y Bob se intercambian $g^{a}$ y $g^{b}$, el canal aún no es seguro. **El atacante conoce $g^a$ y $g^b$**
- $a$ y $b$ nunca salen de los ordenadores de Alice ni Bob, nunca se intercambian. **El atacante no los conoce, Bob no conoce $a$ y Alice no conoce $b$**

Dado que el atacante (o cualquiera) conoce $g$, $p$, $g^a$ y $g^b$, esta información es pública

$a$ y $b$ es información privada y solo conocida por Alice y Bob, respectivamente

---
<!-- _class: with-success -->

Paso 1 |Qué sabe Alice|Qué sabe Bob|Qué es público
--|--|--|--
1|$g$, $p$|$g$, $p$|$g$, $p$
2|$a$, $g^a$|$b$, $g^b$|
3|$g^b$|$g^a$|$g^a$, $g^b$
4|$g^{ab}$|$g^{ab}$|

Recuerda la hipótesis CDH: $g^{ab}$ solo se puede calcular fácilmente si conoces o bien $a$ o bien $b$, pero no se puede calcular fácilmente si conoces solo $g^a$ y $g^b$

Alice y Bob, que no se habían visto nunca antes, pueden utilizar $k=g^{ab}$ (tras pasarla por una KDF) como clave de un cifrado simétrico de flujo o bloque como ChaCha20 o AES


---

- Claves de Alice:
    - Clave pública: $\{g, p, g^a\}$
    - Clave privada: $a$
- Claves de Bob:
    - Clave pública: $\{g, p, g^b\}$
    - Clave privada: $b$

Después del D-H ya no necesitan más estas claves y pueden borrarlas

... pero quedaos con el concepto, que lo usaremos dentro de poco

![bg right](images/complejidad/Public_key_shared_secret.svg)

## Selección de parámetros

D-H tiene cuatro parámetros: los secretos $a$, $b$ y los públicos $g$, $p$

"Paso 1: Alice y Bob acuerdan un primo $p$ y un generador $g$"

**La seguridad del algoritmo depende de que estos números estén bien escogidos**

- Si $p$ no es primo, es más fácil calcular $g^{ab}$
- Si $p-1$ solo tiene factores pequeños, el algoritmo de Pohlig-Hellman calcula el logaritmo discreto rápidamente. Por eso se usan **primos seguros**: $p=2q+1$, con $q$ también primo
- Si $p$ no es lo suficientemente grande, se puede romper
- $g$ tiene que generar un grupo (o subgrupo) de orden grande dentro de $\mathbb{Z}^*_p$

¡Estas son muchas condiciones! ¿Cómo podemos escoger $g$ y $p$ bien?

---
<!-- _class: smallest-font -->

Afortunadamente no tenemos que escogerlos:

- $g$ puede ser un número bajo. Normalmente, $g=2$
- $p$ se puede reutilizar, así que se suele sacar de tablas públicas: [RFC 3526](https://www.rfc-editor.org/rfc/rfc3526) (2003) o [RFC 7919](https://www.rfc-editor.org/rfc/rfc7919) (2016)

Ejemplo real (grupo 15 de la RFC 3526, 3072 bits):

```
p = 0xFFFFFFFFFFFFFFFFC90FDAA22168C234C4C6628B80DC1CD129024E088A6
7CC74020BBEA63B139B22514A08798E3404DDEF9519B3CD3A431B302B0A6DF25F
14374FE1356D6D51C245E485B576625E7EC6F44C42E9A637ED6B0BFF5CB6F406B
7EDEE386BFB5A899FA5AE9F24117C4B1FE649286651ECE45B3DC2007CB8A163BF
0598DA48361C55D39A69163FA8FD24CF5F83655D23DCA3AD961C62F356208552B
B9ED529077096966D670C354E4ABC9804F1746C08CA18217C32905E462E36CE3B
E39E772C180E86039B2783A2EC07A28FB5C55DF06F4C52C9DE2BCBF6955817183
995497CEA956AE515D2261898FA051015728E5A8AAAC42DAD33170D04507A33A8
5521ABDF1CBA64ECFB850458DBEF0A8AEA71575D060C7DB3970F85A6E1E4C7ABF
5AE8CDB0933D71E8C94E04A25619DCEE3D2261AD2EE6BF12FFA06D98A0864D876
02733EC86A64521F2B18177B200CBBE117577A615D6C770988C0BAD946E208E24
FA074E5AB3143DB5BFCE0FD108E4B82D120A93AD2CAFFFFFFFFFFFFFFFF
g = 2
```

> Fuente: [RFC 3526](https://www.rfc-editor.org/rfc/rfc3526), sección 4

<!--
- Pero solo si $p$ es grande: con primos compartidos de 512 o 1024 bits, el ataque [Logjam](https://weakdh.org/) (2015) precalculaba la parte más costosa
-->

## Debilidades
<!-- _class: with-warning -->

¿Qué sucede si Mallory se pone en medio de un D-H?

![center w:15em](images/asimetrica/dh-maninthemiddle.png)

Alice y Bob están hablando en secreto... con el atacante

Solución: **autenticar** el D-H con firmas digitales y certificados ([tema 7](07-pki.html), [protocolos](A2-protocolos.html))

---

<!-- _class: smaller-font -->

D-H necesita claves mucho más largas que AES: contra el logaritmo discreto existen algoritmos **subexponenciales** (cálculo de índices, NFS), mucho mejores que la fuerza bruta

Para conseguir la misma fortaleza que una clave AES necesitamos un $p$ de...

AES (bits)|D-H (bits)
--|--
128|3072
256|15360

NIST: $\|p\| \geq 2048$ hasta 2030 y $\|p\| \geq 3072$ después. En 2035, D-H y ECDH quedarán prohibidos por la computación cuántica ([tema 10](10-postcuantica.html))

En la práctica se usa ECDH (D-H sobre curvas elípticas, como X25519; [tema 5](05-asimetrica.html)): claves de 256 bits para 128 de fortaleza

> https://blog.cloudflare.com/why-are-some-keys-small/
> https://www.keylength.com/en/3/

## Uso de la clave D-H con AES o ChaCha20: función de derivación de clave KDF
<!-- _class: smaller-font -->

El número secreto generado por el intercambio Diffie-Hellman no debe utilizarse como clave en protocolos de cifrado simétrico AES o ChaCha20: no es perfectamente uniforme

Se utiliza una transformación **KDF** (*Key Derivation Function*). Las KDF se pueden utilizar para extender claves en otras más largas o para obtener claves en un cierto formato. Las KDF se construyen con funciones de hash y suelen incluir también entradas adicionales. La más usada es HKDF ([RFC 5869](https://www.rfc-editor.org/rfc/rfc5869)), la de TLS 1.3

Más información aquí:

- https://es.wikipedia.org/wiki/Funci%C3%B3n_de_derivaci%C3%B3n_de_clave
- https://crypto.stackexchange.com/questions/101439/how-is-diffe-hellman-linked-to-aes
- https://crypto.stackexchange.com/questions/66893/what-should-i-use-for-consequent-aes-key-derivation

## Composición de elementos criptográficos

Acabamos de ver una composición de elementos criptográficos: D-H, KDF y AES

- Alice y Bob acuerdan un secreto con DH-3072 (o con ECDH)
- Derivan de él una clave AES-128 con una KDF
- Utilizan esa clave para comunicaciones seguras con AES

Falta autenticar el D-H para evitar el MitM. Esto es, simplificado, lo que hace TLS. En la última parte de la asignatura veremos este protocolo con mucho más detalle.

# Resumen y referencias
<!--
_class: lead
header: ''
-->

## Resumen

- Hay problemas fáciles de comprobar (NP) que, que sepamos, son difíciles de resolver: en ellos basaremos los sistemas que veremos
- Que estos problemas sean realmente difíciles de resolver es una suposición de la criptografía actual. Amenaza: la computación cuántica (el algoritmo de Shor resuelve el logaritmo discreto y la factorización)
- El problema del logaritmo discreto es uno de estos problemas y la base de muchos algoritmos
- D-H (en realidad, su actualización para curvas elípticas "ECDH" que veremos en el [tema 5](05-asimetrica.html)) se utiliza para acordar una clave simétrica al inicio de una comunicación entre dos personas que no se conocen previamente
- D-H sin autenticar es vulnerable a un ataque MitM
- Ahora tenemos claves divididas en dos partes: una parte es pública, la otra es privada

## Referencias

- [New Directions in Cryptography](https://doi.org/10.1109/TIT.1976.1055638), Whitfield Diffie y Martin E. Hellman, 1976. El paper describe parte de la teoría de la complejidad que hemos estudiado aquí y describe el intercambio de claves Diffie-Hellman
- [NP-Hardness](https://jeffe.cs.illinois.edu/teaching/algorithms/book/12-nphard.pdf), capítulo 12 del libro [Algorithms](https://jeffe.cs.illinois.edu/teaching/algorithms/) de Jeff Erickson. Aunque no está enfocado a la criptografía, es una buena explicación de los problemas P y NP.

# ¡Gracias!
<!-- _class: last-slide -->
