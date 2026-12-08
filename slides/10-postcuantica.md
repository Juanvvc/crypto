---
marp: true
title: Criptografía - Postcuántica
author: Juan Vera
keywords: criptografía,cuántica,postcuántica,PQC
paginate: true
footer: 
headingDivider: 2
theme: marp-viu
math: mathjax
---

<style>
    /* You can add custom style here. VSCode supports this.
    Other editor might need these custom code in
    the YAML header: section: | */
</style>

# Criptografía Post-cuántica PQC
<!-- _class: first-slide -->

Juan Vera del Campo - <juan.vera@professor.universidadviu.com>

# Como decíamos ayer...
<!-- _class: with-success -->

Fases de establecimiento de una sesión TLS (https). [Cifrado híbrido](A2-protocolos.html):

1. **Autenticación** de servidor mediante intercambio de certificados y firma digital (criptografía de clave pública, RSA/ECDSA)
1. **Acuerdo** de los parámetros de seguridad
1. **Establecimiento de clave compartida** mediante criptografía asimétrica. Opciones: [Diffie-Hellman](05-asimetrica.html) o [Encapsulación de clave](https://www.williamhaks.com/es/glosario/palabra/kem-key-encapsulation-mechanism) (RSA, ML-KEM)
1. **Cifrado simétrico** de la comunicación AES/ChaCha con la clave anterior

La criptografía asimétrica es fundamental para establecer una conexión segura

---

La seguridad de la [Criptografía asimétrica](05-asimetrica.html) se basa en que no conocemos algoritmos rápidos para resolver problemas matemáticos como la factorización de un número entero en sus factores primos:

$15 = 5 \cdot 3$

$3248 = 29 \cdot 7 \cdot 2^4$

$8012012832918391238193192198219981928192889382938998982 = ?$

El algoritmo conocido para los computadores actuales es [GNFS](https://en.wikipedia.org/wiki/General_number_field_sieve):

$$
O(2^{2,774·(b_n^{1/3})(ln(b_n)^{2/3})})
$$


---

Factorizar este número con un computador actual lleva miles de años

```
149802948092842184098210482184208402814092814092814902882314802
840182098201895139476316917369371469130591039583109734876139819
538591385031850135124214213434125103691373140750917604137601347
603176031760317603176136913701364316013860319760193760931707097
017436013760317460316703176031786136498314691376931763176931876
981376938176931876931769137693187613768713867136873187513769316
013463160316039187683714681397689713489671390486791837609138769
013876089317693187690137691374603918768931769137631769137691301
346871306871384761937693814708173468713689317693176814758134761
376134786139671396731467318967348769831476837639176913476931763
196731769317691384768931476831746083174687138671397613476317613
769347476138976831769831746983176731976913876091376891376981376
913476983174691347683476193769134769314769137693147691347691347
691387683147693147683148761364706946013746013681141213083928139
```

Pero... ¿y si alguien encuentra un algoritmo más rápido? ¿cuál es el algoritmo más rápido posible con las computadoras actuales? ¿y si existiesen otro tipo de computadoras?

<!--
Este número tiene 882 dígitos (unos 2900 bits). Como referencia, el módulo de una clave RSA-2048 tiene 617 dígitos y el de RSA-4096, 1234 dígitos
-->

---

Amenazas contra la criptografía de clave pública actual:

- Asume que no existen algoritmos eficientes para factorizar o calcular logaritmos discretos (P≠NP es necesario pero no suficiente), y que puede protegerse de la mejora de la técnica aumentando el número de bits
- ¿Y si alguien encuentra un algoritmo para factorizar lo suficientemente rápido aunque no sea general?
- Nuevas computadoras que no se ven afectadas por los límites actuales: computación cuántica

## noviembre-diciembre de 2026: ha pasado algo... que aún es secreto
<!-- _class: with-warning smaller-font -->

- El 16 de noviembre, Anthropic presentó un algoritmo cuántico que resuelve problemas de lattices, en los que se basa parte de la PQC. De todas formas el coste estimado es "galáctico": <https://cirg.org/statements/1/>
- Algunos rumores apuntan a la solución del problema P=NP
    - https://www.newscientist.com/article/2600542-two-ai-companies-reveal-earth-shattering-solutions-to-major-maths-problem/
    - https://x.com/DanHollick/status/2126247678971437136
- Algunos rumores apuntan a mejoras en la solución (es decir, obtener la clave privada a partir de la pública) del problema RSA-2048 o del problema P-256 (curvas elípticas): https://www.reddit.com/r/PromptEngineering/comments/1ycrhc0/i_asked_gemini_4_neon_to_reverseengineer_the/

No sabemos qué ha pasado ¿rotura de RSA o de curvas elípticas? ¿Mejora en la computación cuántica?, aún (diciembre 2026) es un secreto dentro de EEUU

---
<!-- _class: with-warning smaller-font -->

CISA: "The latest generation of AI models—so-called “frontier” models—developed by U.S. companies has demonstrated the capability to solve some of the most complex and previously unsolved problems in the field of mathematics. These problem-solving capabilities have real implications for the digital security systems—often referred to as “cryptographic” systems—that secure our communications systems and other digital infrastructure." [REF](https://www.cisa.gov/news-events/news/joint-statement-recent-advances-cryptographic-and-cybersecurity-capabilities)

NIST: "First, **organizations should aggressively accelerate their planned transition to post quantum cryptography (PQC)**, emphasizing and prioritizing high-risk and critical applications and systems." [REF](https://www.nist.gov/pqc/nist-statement-implications-recent-research-cryptographic-security)

Empresas IA: "We strongly support the guidance issued by the U.S. government urging organizations to move to the algorithms in the National Institute of Standards and Technology (NIST) Post-Quantum Cryptography (PQC) standards and to accelerate the migration as soon as possible" [REF](https://openai.com/index/joint-statement-post-quantum-cryptography/)

El consejo es migrar inmediatamente a Criptografía Post-cuántica

## Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Computación Cuántica](#9)
1. [Criptografía Post-cuántica](#30)
1. [Ejemplo: ML-KEM](#40)
1. [Migración a criptografía post-cuántica](#46)
1. [Resumen y referencias](#57)

# Computación Cuántica
<!-- _class: lead -->

Una introducción a vista de pájaro

<!-- Nota: no pretenderé explicar cómo funciona la computación cuántica, sino cómo afectará a la criptografía del futuro próximo -->

## Computación cuántica

![bg left:40%](images/quantum/computer.png)

- La computación cuántica utiliza principios de la mecánica cuántica para realizar cálculos
- [Richard Feynman](https://es.wikipedia.org/wiki/Richard_Feynman) sugirió (~1980) que se podrían aprovechar comportamientos cuánticos para realizar cálculos de manera más eficiente que las computadoras clásicas
- Ha sido un estudio solo teórico durante 50 años, pero ahora empezamos a poder construirlas

> [¿Qué es y cómo funciona la COMPUTACIÓN CUÁNTICA?](https://www.youtube.com/watch?v=YpYuBEzfRlM)

## Premio Nobel de Física 2025

John Clarke, Michel H. Devoret y John M. Martinis ganaron [el premio Nobel de física de 2025](https://francis.naukas.com/2025/10/07/premio-nobel-de-fisica-2025-john-clarke-michel-h-devoret-y-john-m-martinis-por-el-efecto-tunel-cuantico-macroscopico-y-la-cuantizacion-de-la-energia-en-circuitos-electricos/) por sus trabajos en los años 80 que definieron cómo construir un computador cuántico



[![center w:25em](images/quantum/efectotunel.png)](https://www.youtube.com/watch?v=9jE4eaP9K7Q) Puntos relevantes: [11:05](https://youtu.be/9jE4eaP9K7Q?t=665) y [12:05](https://youtu.be/9jE4eaP9K7Q?t=725)

> [El Gato de Schrödinger pero DE VERDAD: El Nobel 2025 EXPLICADO](https://www.youtube.com/watch?v=9jE4eaP9K7Q)

## Qubit

![bg left:40% w:80%](https://upload.wikimedia.org/wikipedia/commons/6/6b/Bloch_sphere.svg)

La unidad de la computación cuántica es el Qubit, que puede existir en múltiples estados simultáneamente. 0 y 1 a la vez: *superposición*, hasta que el sistema colapsa

Intuitivamente: podemos aprovechar la superposición "para probar muchas soluciones a la vez con un solo Qubit"

<!--
Cuidado: esta intuición es solo una aproximación. Al medir solo obtenemos un resultado al azar. La ventaja real de los algoritmos cuánticos viene de la interferencia: se diseñan para que las amplitudes de las respuestas incorrectas se cancelen y las de la respuesta correcta se refuercen
-->

> [Computación Cuántica: la Guía completa WIRED](https://es.wired.com/articulos/computacion-cuantica-la-guia-completa-wired-computadoras-qubits)
> [Quantum Computing explained](https://www.nist.gov/quantum-information-science/quantum-computing-explained) NIST, 2025

---

![bg right:50%](https://upload.wikimedia.org/wikipedia/commons/1/1c/6sided_dice_%28cropped%29.jpg)

La probabilidad de sacar un 3 en un dado de 6 es 1/6

Pero una vez está en la mesa, el dado no cambia: el sistema ha colapsado

A los computadores cuánticos les pasa lo mismo: una vez colapsados, ya no hay incertidumbre

---

<!-- _class: center -->

[![center](images/quantum/qbit2.png)](https://www.youtube.com/watch?v=RQWpF2Gb-gU
)

> [But what is quantum computing?](https://www.youtube.com/watch?v=RQWpF2Gb-gU)

## Programar un computador cuántico

No se parece en nada a la programación tradicional... Ejemplo: circuito cuántico que representa el algoritmo de estimación de fase.

![center w:25em](https://upload.wikimedia.org/wikipedia/commons/5/57/Phase_estimation.png)

> https://es.wikipedia.org/wiki/Algoritmo_cu%C3%A1ntico_de_estimaci%C3%B3n_de_fase

## Comparación con la computación tradicional

- La computación cuántica permite resolver [problemas complejos](04-complejidad.html) con una rapidez que no sabemos alcanzar con computación tradicional: **supremacía cuántica**
- Cuidado: ¡no todos los problemas son complejos!
- La computación cuántica da un **resultado probabilístico**. Es decir, "esto es una solución, probablemente"

![bg right:40%](https://upload.wikimedia.org/wikipedia/commons/6/6e/Complexity_subsets_pspace.svg)

<!--
Recordatorio: "problema complejo" no significa necesariamente problema difícil. Hay una rama de las matemáticas que estudia los problemas complejos, y tienen que ver con cuánto aumentan los recursos necesarios para resolver un problema (tiempo, memoria = dinero) cuando aumenta el tamaño del problema.

Por ejemplo, factorizar un número entero es un problema complejo. No porque sea difícil (no lo es), sino porque el tiempo necesario para factorizar un número aumenta muy rápidamente (de forma superpolinomial) con su tamaño

Si un problema no es complejo, utilizar computación cuántica para solucionarlo es "matar moscas a cañonazos"

Por eso es poco probable que veamos computadoras cuánticas en nuestros hogares: en nuestra vida diaria no necesitamos resolver problemas matemáticamente complejos
-->

## ¿Qué es lo que NO MEJORAN las computadoras cuánticas?
<!-- _class: with-success -->

- No traerán juegos con mejores gráficas
- No nos traerán mejores aplicaciones informáticas
- No traerán una Internet más rápida
- Tardarán lo mismo en realizar la mayor parte de las tareas, pero son astronómicamente más caras

![bg right:40%](images/quantum/gamer.png)

Es poco probable que tengamos una computadora cuántica en nuestros escritorios

## La computación cuántica NO ES criptografía cuántica
<!-- _class: smaller-font, with-warning -->

- La **criptografía cuántica** usa la física cuántica para crear un canal seguro
- ¡No es necesario tener un computador cuántico para usar criptografía cuántica!
- Ejemplo: [distribución de claves cuántica](https://www.cse.wustl.edu/~jain/cse571-07/ftp/quantum/) (QKD)

![center w:20em](images/quantum/q-key-distribution.png)

En esta clase no hablaremos de criptografía cuántica sino de la post-cuántica, que definiremos más adelante

> https://en.wikipedia.org/wiki/Quantum_cryptography

<!--
La criptografía cuántica utiliza los principios cuánticos para crear un canal de comunicaciones seguro. ¡No se necesita una computadora cuántica para usar la criptografía cuántica

En el ejemplo, se usa un canal cuántico para distribuir una clave criptográfica tradicional que se puede usar, por ejemplo, para AES. En un canal cuántico, "el acto de medir cambia lo que se mide" (principio de incertidumbre), así que Alice y Bob se darán cuenta si hay alguien escuchando el canal, y no usarán esa clave para cifrar

En esta clase no hablaremos de criptografía cuántica
-->

## Entonces... ¿qué hacen las computadoras cuánticas?

La computación cuántica permite ejecutar algoritmos de búsquedas más rápidamente que la computación tradicional

- Entrenamientos de inteligencia artificial
- Sistemas de optimización industrial
- Sistemas de recomendación de compras y finanzas
- **Resuelve los problemas matemáticos en los que se basa la criptografía actual mucho más rápido de lo esperado**

![bg left:40%](images/quantum/ibm-q.jpg)

> [Top 20 Quantum Computing Use Cases & Applications in 2024](https://research.aimultiple.com/quantum-computing-applications/)


<!-- En la imagen, IBM-Q quantum computer en la conferencia Supercomputing 18 de Dallas, Texas

Para pensar: ¿realmente necesitamos resolver algoritmos de optimización tan rápido? ¿No nos valen los algoritmos tradicionales?
-->

## Recordatorio: la seguridad actual está basada en la fuerza bruta
<!-- _class: smaller-font -->

- AES-128: fortaleza 128: hay que probar $2^{128}$ claves para encontrar la clave válida
- Crecimiento exponencial de la fortaleza:
    - Aumentar 1 bit el tamaño de clave dobla el número de claves a probar
    - Aumentar 2 bits, número de claves x4
    - Aumentar n bits, número de claves x$2^n$
- En RSA, se usan claves de al menos 2048 bits
- "¿Aumenta la potencia de los PCs tradicionales? No pasa nada, aumentamos el tamaño de la clave"
- ...pero la computación cuántica cambia las reglas:
    - Cifrado simétrico y hashes (Grover): la dificultad sigue creciendo exponencialmente, pero más despacio ($2^{n/2}$ en vez de $2^n$)
    - Criptografía asimétrica (Shor): la dificultad pasa a crecer de forma polinomial, y aumentar el tamaño de clave ya no sirve

## Algoritmos ejecutados por computadoras cuánticas
<!-- _class: with-info -->

Algoritmos de interés para criptografía:

- [Algoritmo de Grover](https://es.wikipedia.org/wiki/Algoritmo_de_Grover) (1996)
- [Algoritmo de Shor](https://es.wikipedia.org/wiki/Algoritmo_de_Shor) (1994)

Estos algoritmos tienen el potencial de romper la criptografía que estamos utilizando actualmente

Cuando tengamos un computador cuántico... ¡ya sabremos usarlo!

<!-- Observa: ya teníamos algoritmos antes de tener el primer computador cuántico! -->

## Algoritmo de Grover
<!-- _class: with-info -->

 Búsqueda exhaustiva en una secuencia no ordenada con mejora cuadrática. 
 
 Efecto: "raíz cuadrada de tiempo" de los algoritmos clásicos. AES-128 en $O(2^{64})$

 ![center w:17em](images/quantum/grover.png)

 El algoritmo de Grover debilita la criptografía de clave privada y hashes (AES, SHA256...) dividiendo entre 2 su fortaleza en bits

> https://www.researchgate.net/figure/A-comparison-of-Grover-Long-algorithm-with-different-success-rates-1-d-2-The-query_fig3_356928043

## Algoritmo de Shor
<!-- _class: with-warning -->

Permite factorizar números enteros y calcular logaritmos discretos de manera eficiente. RSA, ECC y D-H en tiempo polinomial

![center w:19em](images/quantum/shor.png)

El algoritmo de Shor **rompe** la criptografía de clave pública (D-H, RSA, curvas elípticas...)

> https://www.researchgate.net/figure/Shors-algorithm-has-exponential-acceleration-effect-compared-with-classical-algorithm_fig1_359643607


<!--
Fíjate: con el algoritmo clásico el tiempo crece de forma subexponencial con el tamaño de la clave, mientras que con Shor crece de forma polinomial (aproximadamente cúbica). Aumentar el tamaño de la clave ya no es una defensa útil
-->

---

[![center w:30em](images/quantum/shor2.png)](https://www.youtube.com/watch?v=lvTqbM5Dq4Q)

> [How Quantum Computers Break Encryption | Shor's Algorithm Explained ](https://www.youtube.com/watch?v=lvTqbM5Dq4Q)

<!--

El vídeo contiene detalles físicos y matemáticos de cómo funciona en algoritmo de Shor en sistemas cuánticos y es razonablemente sencillo de seguir

-->

## Inconvenientes de la computación cuántica

- Solo mejora algunos problemas, otros los calculará tan rápido como la tradicional
- Es muy cara
- Hacer un qubit no es difícil, lo difícil es tener **muchos** sin errores:
  - Ruido: un qubit es muy sensible al entorno y puede perder sus propiedades cuánticas (decoherencia)
  - El ruido aumenta con el número de qubits: muchos qubits hacen el sistema inestable
  - Soluciones: [usar tecnologías que permita qubits robustos](https://azure.microsoft.com/en-us/blog/quantum/2025/02/19/microsoft-unveils-majorana-1-the-worlds-first-quantum-processor-powered-by-topological-qubits/), o [usar más qubits sencillos pero redundantes que se corrijan entre sí](https://1qbit.com/blog/quantum-computing/building-better-qubits/).
- Necesitan temperaturas cercanas al cero absoluto
- Lo más importante: no se ha demostrado una supremacía / ventaja cuántica en problemas útiles, como romper la criptografía

> [What Are The Remaining Challenges of Quantum Computing?](https://thequantuminsider.com/2023/03/24/quantum-computing-challenges/) Matt Swayne.  March 24, 2023	

<!--
¿Cuántos qubits necsitamos? Se estima (2025) que se necesitan un millón de qubits para romper RSA en una semana: https://thequantuminsider.com/2025/05/24/google-researcher-lowers-quantum-bar-to-crack-rsa-encryption/
-->

## Supremacía/ventaja cuántica

Demostrar de forma práctica que un computador cuántico puede resolver un problema más rápidamente que un computador tradicional

Cada poco tiempo alguien anuncia que ha demostrado la [**supremacía cuántica**](https://es.wikipedia.org/wiki/Supremac%C3%ADa_cu%C3%A1ntica)... con condiciones [1](https://www.nature.com/articles/s41586-019-1666-5), [2](https://arxiv.org/abs/2109.03494), [3](https://www.nature.com/articles/d41586-022-01402-x)

Pero aún no se ha alcanzado para los algoritmos de Shor o Grover

![bg right w:100%](images/quantum/supremacia.webp)

> [It’s been 20 years since “15” was factored on quantum hardware](https://www.ibm.com/quantum/blog/factor-15-shors-algorithm), Robert Davis. Enero 2022

<!--
Sabemos que la computación cuántica es posible. Ahora, ¿es realmente más rápida que la tradicional?

El consenso en la comunidad científica es que sí, que acabará teniendo ventaja/supremacía frente a la computación tradicional antes o después. Y tenemos que estar preparados para ello.
-->

## ¿Número más grande factorizado con computación cuántica?
<!-- _class: with-warning -->

- En 2001, el número 15
- En 2012, el número 143 (computación adiabática, no Shor)
- En 2016, el número 200.099 (*quantum annealing*, no Shor)
- En 2019, el número 1.099.551.473.989... pero usando computación tradicional para simplificar el problema a un tamaño manejable por los computadores cuánticos (3 qubits), y un número "con truco"
- En 2024, el número 8.219.999 (*quantum annealing*, no Shor)

Hay interés y dinero en demostrar la supremacía cuántica, toma cualquier noticia con precaución

> [Records for efforts by quantum computers](https://en.wikipedia.org/wiki/Integer_factorization_records#Records_for_efforts_by_quantum_computers) Wikipedia
> [Chinese Scientists Report Using Quantum Computer to Hack Military-grade Encryption](https://thequantuminsider.com/2024/10/11/chinese-scientists-report-using-quantum-computer-to-hack-military-grade-encryption/) The Quantum Insider, Octubre 2024
> [How to Detect Quantum Bullshit ](https://www.youtube.com/watch?v=uKVJEuVkPvw) Sabine Hossenfelder, Junio 2024

## Estado actual

[Google](https://cloud.google.com/blog/products/compute/ionq-quantum-computer-available-through-google-cloud), [IBM](https://quantum.ibm.com/), [Microsoft](https://azure.microsoft.com/es-es/products/quantum/) y [Amazon](https://aws.amazon.com/braket/) anuncian computación cuántica como servicio disponible en la nube

![center w:20em](images/quantum/2026.png)


> https://www.spinquanta.com/news-detail/quantum-computers-the-revolutionary-technology-transforming-computing-in-2026

<!--
Fíjate:

- son anuncios y estimaciones, no demostraciones
- seguramente estos números estarán obsoletos cuando leas esto
- Durante 2025, todos los fabricantes redujeron las expectativas. Por ejemplo, en 2022, IBM planeaba alcanzar 4000 qubits para 2025. Ahora (2025), IBM planea alcanzar 1000 qubits en 2027.

-->

---
<!-- _class: with-success -->


Se estima (2025) que se necesitan [un millón de qubits para romper RSA en una semana](https://thequantuminsider.com/2025/05/24/google-researcher-lowers-quantum-bar-to-crack-rsa-encryption/)


Dos referencias recientes, "una de cal y otra de arena":

- Propuesta de algoritmo con menos circuitos de los estimados (<1450 logical qubits) [Securing Elliptic Curve Cryptocurrencies against Quantum Vulnerabilities: Resource Estimates and Mitigations](https://scholar.google.com//citations?view_op=view_citation&hl=en&user=7M3eap4AAAAJ&pagesize=100&sortby=pubdate&citation_for_view=7M3eap4AAAAJ:gVv57TyPmFsC) R Babbush, A Zalcman, C Gidney, M Broughton… - arXiv preprint arXiv:2603.28846, 2026. **La rotura de las curvas elípticas puede estar más cerca de lo estimado.**
- A lo mejor 128 bits son suficientes: [Quantum Computers Are Not a Threat to 128-bit Symmetric Keys](https://words.filippo.io/128-bits/) **La computación cuántica podría no afectar en la práctica al cifrado simétrico**

Nota: "podría", "se estima"... en realidad no hay consenso

Es probable que se alcance la supremacía cuántica en un futuro cercano


# Criptografía Post-cuántica (PQC)
<!-- _class: lead -->

## Efectos de la computación cuántica en criptografía clásica
<!-- _class: with-warning -->

Algoritmo|Tipo|Algoritmo|Defensa
--|--|--|--
AES|Simétrico|Grover|⚠ Tamaño de claves x2 (en la práctica, AES-128 podría bastar)
SHA2|Función de hash|Grover|⚠ Tamaño de salida x1.5
RSA|Asimétrico, firmas|Shor|☠ Rota, reemplazar
D-H|Asimétrico, intercambio de claves|Shor|☠ Rota, reemplazar
Elípticas|ECDH, ECDSA...|Shor|☠ Rota, reemplazar

Aunque no sepamos cuándo llegará el computador cuántico, ya tenemos que estar preparados para cambiar los algoritmos actuales

<!--
Recuerda:

- El cifrado simétrico (AES, ChaCha) y el hash se puede romper simplemente buscando qué texto original daría un cifrado/hash. Eso es una búsqueda exhaustiva, y la computación cuántica puede hacer más rápidamente que la tradicional
- La seguridad de RSA se basa en que no sabemos factorizar números enteros rápidamente con computadoras clásicas, pero sí que sabremos resolverlo muy rápidamente con computadoras cuánticas
- D-H se basa en el problema del logaritmo discreto y tiene el mismo problema
- Los sistemas de curvas elípticas también tendrán el mismo problema

Aunque la criptografía simétrica resistirá, necesitamos sustituir la criptografía asimétrica
-->

## Criptografía post-cuántica (PQC)

<style scoped>
p:first-of-type {
    border-radius: 0.15em;
    border: 2px solid #73AD21aa;
    background-color: #73AD2133;
    padding: 0.5em 1em;
    width: 90%;
    margin: auto;
    text-align: center;
}
</style>

Algoritmos criptográficos que tendrán que usar **las computadoras actuales/clásicas** cuando existan las computadoras cuánticas

Observa:

- Estos algoritmos criptográficos ya existen y **sustituirán** a RSA, ECDH o ECDSA
- Los ejecutarán los computadores tradicionales, no las cuánticas
- Los puedes usar ya en tus protocolos
- Los tienes que empezar a usar antes de que llegue la computación cuántica

<!--
Fíjate bien: llamamos criptografía post-cuántica a la criptografía que ejecutarán las computadoras clásicas, no las cuánticas
-->

## ¿Cuánto tiempo nos queda?

[![center w:22em](images/quantum/predicciones.png)](https://globalriskinstitute.org/publication/2023-quantum-threat-timeline-report/)

En realidad, no nos queda tiempo: "Store now, decrypt later" [1](https://www2.deloitte.com/us/en/pages/about-deloitte/articles/press-releases/harvest-now-decrypt-later-attacks-pose-security-concern-quantum-computing.html), [2](https://www.siliconrepublic.com/enterprise/quantum-apocalypse-store-now-decrypt-later-encryption)

> [2023 Quantum Threat Timeline Report](https://globalriskinstitute.org/publication/2023-quantum-threat-timeline-report/), Global Risk Institute, diciembre 2023
> [2024 Quantum Threat Timeline Report](https://globalriskinstitute.org/publication/2024-quantum-threat-timeline-report/), Global Risk Institute, diciembre 2024 (edición actualizada)

## Problemas matemáticos en los que se basa la criptografía post-cuántica

- Códigos correctores de errores
- Retículos
- Funciones de hash con y sin estado
- Polinomios multivariantes cuadráticos
- Isogenias definidas sobre curvas elípticas

![bg right:40%](images/quantum/curves.png)

---

Familia|Ventajas|Inconvenientes
--|--|--
Retículos|Rápido y claves pequeñas|Menos estudiadas que códigos y hashes
Isogenias|Claves pequeñas, texto cifrado pequeño|Muy lentas. SIKE roto en 2022
Códigos|Rápidas y texto cifrado pequeño, muy estudiadas|Claves muy grandes
Basadas en hash|Clave pequeña, muy estudiadas|Firmas muy grandes, lentas
Multivariante|Rápidas y claves privadas pequeñas|Clave pública muy grande. Rainbow roto en 2022

## Concurso del NIST

En 2016, el NIST (instituto de estandarización de EEUU), [convocó un concurso](https://csrc.nist.gov/projects/post-quantum-cryptography) para evaluar los mejores algoritmos post-cuánticos que le presentasen. Se centró en:

- Mecanismos de encapsulación de claves o KEM (*Key Encapsulation
Mechanism*), para sustituir a Diffie-Hellman/ECDH y al transporte de claves con RSA
- Firmas digitales, para sustituir a RSA y ECDSA

<!--
EL intercambio de claves clásico podría hacerse acordando una clave (Diffie-Hellman) o simplemente enviando una clave simétrica cifrada con RSA. Esto último es lo que se llama "encapsulamiento de clave"
-->

---

El NIST ya ha publicado (agosto de 2024) los estándares post-cuánticos: 

- **ML-KEM**: *Module-Lattice-Based Key-Encapsulation Mechanism*. [FIPS 203](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.203.pdf). Estándar de intercambio de clave basado en CRYSTALS-Kyber. Reemplaza ECDH.
- **ML-DSA**: *Module-Lattice-Based Digital Signature Algorithm*. [FIPS 204](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.204.pdf). Estándar principal para firmas digitales post-cuánticas. Usa el algoritmo CRYSTALS-Dilithium. Reemplaza RSA, ECDSA
- **SLH-DSA**: *Stateless Hash-Based Digital Signature Algorithm*. [FIPS 205](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.205.pdf). Basado en Sphincs+. Es un "backup" para ML-DSA

![bg right:40% w:100%](images/quantum/nist-final.png)

> https://www.linkedin.com/pulse/nist-releases-first-3-finalized-post-quantum-cryptography-fhpbe/

## Algoritmos
<!-- _class: smallest-font -->

Tipo|Nombre|Problema matemático|Notas
--|--|--|--
KEM|CRYSTALS-Kyber|Retículo estructurado|**Seleccionado por el NIST: FIPS 203**. Ahora llamado **ML-KEM**
KEM|FrodoKEM|Retículo no estructurado|⚠ No seleccionado por el NIST (lento), pero recomendado por BSI y ANSSI
KEM|HQC|Códigos cuasi-cíclicos|**Seleccionado por el NIST (2025)** como KEM de respaldo de ML-KEM
KEM|BIKE|Códigos cuasi-cíclicos|⚠ Llegó a la 4ª ronda, no seleccionado
KEM|Classic McEliece|Códigos de Goppa|⚠ Clave demasiado grande. No seleccionado por el NIST, en estandarización ISO
KEM|SIKE|Isogenias|☠ [Roto con computación tradicional](https://eprint.iacr.org/2022/975) en 2022
Firma|CRYSTALS-Dilithium|Retículo estructurado|**Seleccionado por el NIST: FIPS 204**. Ahora llamado **ML-DSA**
Firma|Falcon|Retículo estructurado|**Seleccionado por el NIST: FIPS 206**. Ahora llamado **FN-DSA**
Firma|SPHINCS+|Funciones de hash|**Seleccionado por el NIST: FIPS 205**. Ahora llamado **SLH-DSA**
Firma|XMSS, LMS|Funciones de hash|Fuera del concurso. Estandarizados en NIST SP 800-208 (firmas con estado), para aplicaciones específicas como firmware

El NIST mantiene abierta una ronda adicional para nuevos algoritmos de firma

<!-- Todos estos algoritmos están bajo un estudio constante y se están descubriendo ataques exitosos a algunos de ellos. Cada uno tiene ventajas y desventajas: manejo de estados, tiempos muy largos, claves largas...  -->

## Comparativas
<!-- _class: smaller-font -->

Comparativa con RSA-2048: intercambio de claves

Algoritmo|Tamaño clave|Tamaño cifrado|Tiempo cifrado|Tiempo KeyGen
--|--|--|--|--
Kyber512|x4|x4|x1|x1/4000 (mucho más rápido)

Comparativa con [Ed25519 (EdDSA)](https://en.wikipedia.org/wiki/EdDSA): firmas

Algoritmo|Tamaño clave|Tamaño firma|Tiempo firmado|Tiempo verificar
--|--|--|--|--
Dilithium2|x40|x40|x5|x0.5
Falcon512|x30|x10|x8|x0.5
SPHINCS+128|x1|x100|x500|x7

Observa: buscábamos las curvas elípticas para conseguir una criptografía asimétrica eficiente, y los nuevos protocolos son menos eficientes, sobre todo en tamaño

> Fuente: charla "Criptografía postcuántica: presente y futuro" de Adrián Ranea en Jornadas CCN-CERT 2023


# Ejemplo: ML-KEM
<!-- _class: lead -->

*Module-Lattice-Based Key-Encapsulation Mechanism*. [FIPS 203](https://nvlpubs.nist.gov/nistpubs/FIPS/NIST.FIPS.203.pdf)

## ML-KEM (CRYSTALS Kyber) - FIPS 203

- Nombre oficial: *Module-Lattice-Based Key-Encapsulation Mechanism*
- Nombre común: CRYSTALS Kyber
- Mecanismo de encapsulación de clave: dos personas que no se han visto nunca puedan tener una clave común que luego usarán en AES (o similar)
- "Sustituto" postcuántico de Diffie-Hellman / ECDH
- Basado en el problema ["Aprendizaje con errores"](https://en.wikipedia.org/wiki/Learning_with_errors) (en concreto, su variante sobre módulos: *Module-LWE*)

> [CRYSTALS-Kyber](https://pq-crystals.org/kyber/data/kyber-specification-round3-20210804.pdf). Roberto Avanzi, Joppe Bos, Léo Ducas, Eike Kiltz, Tancrède Lepoint, Vadim Lyubashevsky, John M. Schanck, Peter Schwabe, Gregor Seiler, Damien Stehlé. Agosto 4, 2021
> [Learning with errors: Encrypting with unsolvable equations](https://www.youtube.com/watch?v=K026C5YaB3A) Chalk Talk, 2023. Explicación sencilla
> [CRYSTALS Kyber : The Key to Post-Quantum Encryption](https://medium.com/@hwupathum/crystals-kyber-the-key-to-post-quantum-encryption-3154b305e7bd), Udara Pathum, 2024. Explicación completa

<!--
A continuación vamos a explicar muy por encima en qué consiste el problema del aprendizaje con errores, dejando detalles fuera.

El primer enlace es la propuesta que se envió al NIST, el segundo enlace es una explicación sencilla en la que hemos basado esta sección, el tercer enlace incluye una versión más completa

La intención de esta sección es introducir y entender aproximadamente en qué se basa este sistema, no entender todos los detalles
-->

## Aprendizaje SIN errores
<!-- _class: two-columns -->

$$
\begin{align}
K_{priv} & = \lbrace x=10, y=82, z=50, w=5\rbrace \\
K_{pub} & =
\begin{cases}
    77x+7y+28z+23w = 2859 \mod 89 = 11\\
    21x+19y+30z+48w = 3508 \mod 89 = 37\\
    4x+24y+33z+38w = 3848 \mod 89 = 21\\
    8x+20y+84z+61w = 6225 \mod 89 = 84\\
    6x+53y+1z+86w = 4886\mod 89 = 80\\
    42x+86y+31z+8w = 9062 \mod 89 = 73\\
    ...
\end{cases}
\end{align}
$$

- Observa que se usa también la aritmética del módulo
- Clave privada: la solución a un conjunto de ecuaciones lineales
- Observa: el problema sin errores es un sistema lineal y dada la clave pública cualquiera puede calcular la privada

## Aprendizaje CON errores
<!-- _class: two-columns -->

$$
\begin{align}
K_{priv} & = \lbrace x=10, y=82, z=50, w=5\rbrace \\
K_{pub} & =
\begin{cases}
    77x+7y+28z+23w = 2856 \mod 89 = 8\\
    21x+19y+30z+48w = 3510 \mod 89 = 39\\
    4x+24y+33z+38w = 3847 \mod 89 = 20\\
    8x+20y+84z+61w = 6225 \mod 89 = 84\\
    6x+53y+1z+86w = 4890\mod 89 = 84\\
    42x+86y+31z+8w = 9061 \mod 89 = 72\\
    ...
\end{cases}
\end{align}
$$

- Hemos introducido ligeros errores en la igualdad. Por ejemplo, la primera ecuación resulta en 8 en vez de 11
- Ya no podemos resolverlo como un sistema lineal: los métodos como la eliminación de Gauss amplifican los errores. Obtener la clave privada a partir de la pública no es fácil, y no se conoce ningún algoritmo cuántico práctico que lo haga

## Cifrado y descifrado
<!-- _class: two-columns-list smaller-font -->

<style scoped>
    ol { list-style-type: none; margin-left: -2em; font-size: 90%;}
    ol > li { border: 1px solid black; padding: 0.5em;}
    li ul { margin-top: 1em;}
    li li { margin-left: -1em; ; width: 100%; font-size: 90%;}
</style>

1. Cifrar un 0: el emisor escoge varias ecuaciones de la clave pública al azar y las suma (recuerda: mod 89)
    - $E(0) = \{ 30x + 67y + 53z + 24w = 19 \}$
1. Cifrar un 1: el emisor escoge varias ecuaciones de la clave pública al azar, las suma y añade 44 (recuerda: mod 89, 44 es la mitad de 89)
    - $E(1) = \{ 30x + 67y + 53z + 24w + 44 = 63 \}$

1. Descifrar un 0: el receptor sustituye los valores de su clave privada y comprueba si la diferencia está "cerca" de 0
    - $30 \cdot 10 + 67 \cdot 82 + 53 \cdot 50 + 24 \cdot 5 \mod 89 = 20$; $19 - 20 = -1$, cerca de 0
1. Descifrar un 1: el receptor sustituye los valores de su clave privada y comprueba si la diferencia está "cerca" de 44
    - $63 - 20 = 43$, cerca de 44

El receptor descifra "0" si la diferencia está cerca de 0 y "1" si está cerca de la mitad del módulo. Hay una pequeña probabilidad de que la suma de errores sea mayor que la mitad del módulo y el descifrado sea incorrecto

## Uso y comparación con D-H
<!-- _class: smaller-font -->

- De esta manera, bit a bit, un emisor puede enviar qué clave AES se utiliza el resto de la comunicación: encapsulación de clave
- Valores reales: polinomios de 256 coeficientes, módulo 3329. ML-KEM cifra los 256 bits de la clave a la vez, no bit a bit
- Comparado con ECDH (X25519)...
    - Hay una pequeña probabilidad de descifrar incorrectamente (despreciable en la práctica)
    - Velocidad de cálculo similar o incluso superior
    - Unas 35 veces más datos intercambiados (ML-KEM-768)
    - **Resistente a la computación cuántica**

> https://en.wikipedia.org/wiki/Kyber

![bg right:40%](images/asimetrica/keyencapsulation.png)

<!--
Imagen: https://blog.cloudflare.com/content/images/2022/10/image3.png
-->

# Migración a criptografía post-cuántica
<!-- _class: lead -->

## ¿Qué tenemos que migrar?

- Los mecanismos que firman firmware en los dispositivos físicos
- Los mecanismos de intercambio de claves simétricas
- Los mecanismos de firma digital
- Cifrado simétrico: preferir claves de 256 bits (AES-128 se considera aún aceptable)

> [The state of the post-quantum Internet](https://blog.cloudflare.com/pq-2024/), Bas Westerbaan. Marzo 2024

<!--
El firmware de los dispositivos físicos como hardware de red (routers, por ejemplo) tiene que poder actualizarse de forma segura por décadas... y se solaparán con la (probable) llegada de la computación cuántica

El principal ataque es "guarda ahora, descifra después": quizá los atacantes están guardando ahora las comunicaciones, esperando a que llegue la computación cuántica
-->

## Tiempo de transición


- Aún no existe una computadora cuántica con la potencia suficiente como para romper RSA, ni se sabe cuándo la tendremos: [Quantum threat timeline report](https://globalriskinstitute.org/publication/2024-quantum-threat-timeline-report/)
- Existe una ["carrera cuántica"](https://www.wired.com/story/quantum-supremacy-google-china-us/) que están llevando China, USA, Europa por ser los primeros en tener una tecnología útil
- Problema: *store now, decrypt later*
- Históricamente, las transiciones son lentas: 3DES, MD5, TLSv1 aún están entre nosotros más de una década después de que no se recomiende su uso
- **Ya sabemos qué algoritmos post-cuánticos vamos a utilizar**

---
<!-- _class: with-success -->


![center w:25em](images/quantum/calendario-ccncert.png)

La recomendación es empezar ya con la transición

> [Recomendaciones para una transición postcuántica segura](https://www.ccn.cni.es/index.php/es/docman/documentos-publicos/boletines-pytec/495-ccn-tec-009-recomendaciones-transicion-postcuantica-segura/file). CCN-TEC 009. Diciembre 2022

## Calendarios oficiales de transición
<!-- _class: with-warning -->

Las agencias ya han puesto fechas a la retirada de RSA y las curvas elípticas:

Fecha|NIST (EEUU)|Unión Europea
--|--|--
Finales de 2026|-|Empezar la transición: inventario y planes nacionales
2030|RSA/ECC de 112 bits obsoletos|Migrar los sistemas de alto riesgo y las infraestructuras críticas
2035|RSA/ECC prohibidos|Migrar todos los sistemas que sea posible

Las declaraciones de noviembre-diciembre de 2026 piden **acelerar** estos calendarios

> [NIST IR 8547: Transition to Post-Quantum Cryptography Standards](https://csrc.nist.gov/pubs/ir/8547/ipd), NIST, noviembre 2024
> [Coordinated Implementation Roadmap for the transition to Post-Quantum Cryptography](https://digital-strategy.ec.europa.eu/en/library/coordinated-implementation-roadmap-transition-post-quantum-cryptography), Comisión Europea y Estados miembros, junio 2025

<!--
NIST IR 8547: los algoritmos con 112 bits de seguridad (RSA-2048, P-224...) quedan obsoletos (deprecated) en 2030, y todos los algoritmos RSA, ECDSA, ECDH... quedan prohibidos (disallowed) en 2035

La hoja de ruta europea pide que todos los estados miembros empiecen la transición antes de finales de 2026, que los casos de alto riesgo estén migrados en 2030 y el resto, tanto como sea posible, en 2035
-->

## Retos de implementación

- Los nuevos algoritmos no están soportados por sistemas antiguos: servidores, clientes, hardware...
- No son tan eficientes como los algoritmos clásicos
- Los nuevos algoritmos son más complejos, y eso también significa que son más difíciles de implementar y proteger
    - Retículos: pequeña probabilidad de fallos en el descifrado
    - FALCON: necesita muestreo gaussiano y aritmética en coma flotante
    - BIKE: descifra en tiempo variable
    - XMSS: necesita guardar estado entre firmas

## Esquemas híbridos

Mientras implementamos la criptografía post-cuántica completa podemos usar esquemas híbridos

- Hash: incluir dos valores, hash tradicional y post-cuántico
- Firmas: incluir dos firmas, firma tradicional y post-cuántica
- KEM: cascada de funciones de derivación de clave clásicas, post-cuánticas

![bg right w:100%](images/quantum/hybrid-kem.png)

> https://xiphera.com/hybrid-models-connect-the-post-quantum-with-the-classical-security/

<!--
En la figura, esquema híbrido de generación de clave: la clave es una combinación de generación tradicional y post-cuántica
-->

## Plan de migración

1. Determinar la información que debo proteger y hasta cuándo.
    - Cifrado: largos periodos
    - Firma: hasta caducidad de certificado (200 días desde marzo de 2026, 100 en 2027 y 47 en 2029), pero décadas en firmware y documentos firmados
1. Realizar un inventario exhaustivo de productos y cifradores que empleo para proteger mi información y mis activos.
1. Analizar si tales productos y cifradores son o no resistentes a la computación cuántica.
1. Establecer un plan de migración a las soluciones híbridas
1. Decidir qué nuevos productos necesito y cuánto tiempo requiero para su adquisición y despliegue.
1. Determinar cuánto tiempo tengo disponible

> [Recomendaciones para una transición postcuántica segura](https://www.ccn-cert.cni.es/es/seguridad-al-dia/novedades-ccn-cert/12234-recomendaciones-para-una-transicion-postcuantica-segura-de-ccn-pytec.html). CCN-TEC 009. Diciembre 2022

--- 
<!-- _class: with-success -->

![center w:40em](images/quantum/migracion.png)

No sabemos cuándo llegará la computación cuántica, pero **ya podemos usar** criptografía post-cuántica. También podemos usarla para defendernos de la nueva amenaza: los criptoanálisis apoyados por la inteligencia artificial


<!--

Para firmar las actualizaciones de firmware se recomienda utilizar ya firmas post-cuánticas. El hardware puede estar funcionando durante décadas, muy posiblemente hasta después de que existan las computadoras cuánticas

Los sistemas híbridos utilizan tanto criptografía clásica como post-cuántica, adaptando primero los algoritmos que puedan ser más sencillos (como D-H)

-->

## Ejemplos de migración
<!-- _class: smaller-font -->

AWS, Signal y otros ya permiten conectarse a sus servidores usando criptografía post-cuántica

- Cloudflare: [100% post-cuántico para 2029](https://blog.cloudflare.com/post-quantum-roadmap/)
- Amazon AWS: https://aws.amazon.com/security/post-quantum-cryptography/
- Google: https://security.googleblog.com/2024/08/post-quantum-cryptography-standards.html
- Microsoft: https://www.microsoft.com/en-us/research/project/post-quantum-tls/
- OpenSSH: `mlkem768x25519-sha256` por defecto desde la versión 10.0 (abril 2025)
- OpenSSL 3.5 (abril 2025): soporta ML-KEM, ML-DSA y SLH-DSA
- Bibliotecas de código abierto: [Open Quantum Safe](https://openquantumsafe.org/)
- [Chrome soporta ML-KEM desde la versión 131](https://security.googleblog.com/2024/09/a-new-path-for-kyber-on-web.html) (noviembre 2024)
- [Se estima que el 70% del tráfico mundial de Internet](https://radar.cloudflare.com/post-quantum) (Cloudflare, 2026) ya usa criptografía post-cuántica

## Cualquiera puede migrar a PQC
<!-- _class: with-info -->

Ejemplo de mi NAS privado

![center w:20em](images/quantum/nas.png)

Recuerda: la PQC es la criptografía que usarán las computadoras actuales para defenderse de las cuánticas, ya existe, y puedes migrar a ella ya mismo

# Resumen y referencias
<!-- _class: lead -->

## Resumen
<!-- _class: smallest-font -->

- La computación cuántica resuelve unos problemas muy concretos más rápidamente que la computación clásica
- Cuando llegue la computación cuántica:
    - AES, ChaCha, criptografía simétrica: se recomiendan **claves de 256 bits**, aunque 128 bits podría bastar en la práctica
    - SHA, funciones de hash: deberán **casi doblar los bits de salida**
    - RSA, D-H, curvas elípticas, criptografía asimétrica, intercambio de claves y firmado: **obsoleta**, hay que buscar alternativas
- **Criptografía post-cuántica**: sistemas criptográficos que usarán **las computadoras clásicas** para protegerse de las hipotéticas computadoras cuánticas
- Agosto de 2024: el NIST estandarizó ML-KEM, ML-DSA y SLH-DSA, y después ha seleccionado FN-DSA (Falcon) y HQC. El resto de agencias tienen opiniones similares
- NIST y UE: RSA y curvas elípticas deben estar retirados en 2035, y los sistemas críticos ya en 2030
- No sabemos cuándo llegará la computación cuántica, pero **ya podemos usar** criptografía post-cuántica. El periodo de transición puede ser muy largo y se recomienda empezar ya la migración a criptografía post-cuántica

## Referencias
<!-- _class: smallest-font -->

Criptografía post-cuántica:

- "Computación Cuántica: Cómo afectará a la Criptografía actual y cómo podemos adaptarnos", TFM de Alicia Marybel Díaz Zea en la VIU, 2022-2023
- [Recomendaciones para una transición postcuántica segura](https://www.ccn.cni.es/index.php/es/docman/documentos-publicos/boletines-pytec/495-ccn-tec-009-recomendaciones-transicion-postcuantica-segura/file). CCN-TEC 009. Diciembre 2022
- [NIST IR 8547: Transition to Post-Quantum Cryptography Standards](https://csrc.nist.gov/pubs/ir/8547/ipd), NIST, noviembre 2024
- [Coordinated Implementation Roadmap for the transition to Post-Quantum Cryptography](https://digital-strategy.ec.europa.eu/en/library/coordinated-implementation-roadmap-transition-post-quantum-cryptography), UE, junio 2025
- [How Quantum Computers Break Encryption | Shor's Algorithm Explained ](https://www.youtube.com/watch?v=lvTqbM5Dq4Q)
- [Deep dive into a post-quantum key encapsulation algorithm](https://blog.cloudflare.com/post-quantum-key-encapsulation/), Goutam Tamvada, Sofía Celi, 2022
- [A look at the latest post-quantum signature standardization candidates](https://blog.cloudflare.com/another-look-at-pq-signatures/), Bas Westerbaan, Luke Valenta. Noviembre 2024
- [Conventional cryptography is under threat. Upgrade to post-quantum cryptography with Cloudflare Zero Trust](https://blog.cloudflare.com/post-quantum-zero-trust/). Cloudflare, Marzo 2025
- [Cloudflare targets 2029 for full post-quantum security](https://blog.cloudflare.com/post-quantum-roadmap/)


---

Generales sobre computación cuántica:

- [Curso de computación cuántica en la UNAM](https://www.youtube.com/watch?v=KKwjeJzKezw) y [parte 2](https://www.youtube.com/watch?v=Ik4NnZ6NLOk)
- [Quantum Computing explained](https://www.nist.gov/quantum-information-science/quantum-computing-explained) NIST, 2025
- [What is a Qubit? - A Beginner's Guide to Quantum Computing](https://www.youtube.com/watch?v=90za6mazNps)
- [Quantum computing for the determined](https://www.youtube.com/playlist?list=PL1826E60FD05B44E4)
- [How to Detect Quantum Bullshit](https://www.youtube.com/watch?v=uKVJEuVkPvw), Sabine Hossenfelder 2024
- [Quantum Computers: The Revolutionary Technology Transforming Computing in 2026](https://www.spinquanta.com/news-detail/quantum-computers-the-revolutionary-technology-transforming-computing-in-2026)



# ¡Gracias!
<!-- _class: last-slide -->
