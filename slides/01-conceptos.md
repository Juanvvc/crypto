---
marp: true
title: Criptografía - Conceptos básicos
author: Juan Vera
keywords: criptografía,principios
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

# Conceptos básicos de la criptografía
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Servicios criptográficos](#3)
1. [Estrategias de los sistemas seguros](#11)
1. [Resumen y referencias](#26)

# Servicios criptográficos
<!--
_class: lead
header: 'Servicios criptográficos'
-->

¿Qué queremos proteger?


## ¿Qué es la criptografía?

Protección de las comunicaciones a través de **medios desprotegidos** entre un emisor y uno o varios destinatarios

![bg right:40% w:100%](images/generic/pexels-cottonbro-7319077.jpg)

...y eso es mucho más que mantener un mensaje secreto...

> Fondo: [(c) cottonbro](https://www.pexels.com/photo/clear-glass-bowl-on-white-table-cloth-7319077/). Free to use

<!--
Tradicionalmente hemos entendido la criptografía como las técnicas para mantener un mensaje confidencial y que solo pueda leerlo la persona para la que está destinado.

Pero hay mucho más detrás: ¿cómo nos aseguramos de que realmente solo el receptor puede leer un mensaje? ¿Es posible demostrar matemáticamente que solo el receptor puede leerlo? ¿Y cómo se asegura el receptor de que el emisor es realmente quien dice ser?
-->

## ¿Qué queremos proteger?

Recurso|Ejemplo
--|--
**El contenido de un mensaje**|¿Cuánto dinero se está transfiriendo?
**Las veces que se envía un mensaje**|¿Ha sido una transferencia o dos? Un atacante no puede repetir una transferencia, aunque no sepa de cuánto es
**Los participantes**|¿Seguro que el ordenante es Paco Pérez? ¿Seguro que está hablando con su banco?
**El no repudio**|Paco Pérez no podrá decir que no ordenó la transferencia

<!--
Solo el primer punto trata de mantener un mensaje secreto. Además vamos a querer saber con quién estamos hablando, entre otros servicios.

¡Si estamos hablando con un malo, da igual que el mensaje esté perfectamente cifrado!
 -->

## ¿Contra quién nos queremos proteger?

Atacante|Ejemplo
--|--
**Ladrón**|Persona con pocos recursos, ataques oportunistas
**Competidor**|Profesionalización, interés
**APT - estado**|Recursos enormes, dedicación

La seguridad tiene costes:

- Coste de las tecnologías
- Complejidad en los procesos

Decidir, evaluar y asumir el riesgo de ataques contra los que no nos podemos proteger

<!--
¿Contra quién queremos proteger la información?

- Una persona que quiere consumir un servicio sin pagar
- Una persona que quiere invadir nuestra privacidad
- Un competidor que quiere acceso a nuestros documentos secretos
- Un grupo financiado por un estado nación (APT: Advanced Persistent Threat)
-->



## El problema que queremos resolver

Firma digital de un contrato entre dos empresas

- El contrato tiene que ser secreto para cualquiera que no participe en la comunicación
- Las empresas tienen que estar seguras de con quién están hablando
- Ninguna de las dos empresas puede cambiar unilateralmente el contrato
- Ninguna de las empresas debe poder decir que no firmó el contrato

![bg right:40%](images/generic/binding-contract-948442_1280.jpg)

<!--
Fondo: https://pixabay.com/photos/binding-contract-contract-secure-948442/ Uso comercial libre
-->

## Principales servicios de seguridad

[New Directions in Cryptography](https://doi.org/10.1109/TIT.1976.1055638) (Whitfield Diffie y Martin Hellman, 1976) exploraba qué se necesitaba para que dos empresas pudiesen firmar un contrato mercantil:


- **Confidencialidad**: solo el legítimo destinatario debe poder leer el contenido del contrato o cualquier información asociada.
- **Integridad**: el destinatario debe ser capaz de verificar que el contenido del contrato no ha sido modificado por el camino... ni en el futuro
- **Autenticidad**: el destinatario debe ser capaz de verificar que el emisor es realmente el autor del contrato
- **No repudio**: nadie puede decir que ese no es el contrato que ha firmado
- **Otros**: autorización, acuerdo de claves, partición de secretos...

> https://www.universidadviu.com/es/actualidad/nuestros-expertos/las-4-claves-de-la-seguridad-de-la-informacion
> Estándar: [NIST Special Publication 800-57 Part 1, Section 3](https://doi.org/10.6028/NIST.SP.800-57pt1r5)


<!--

El objetivo más evidente de un sistema criptográfico es alcanzar confidencialidad: no queremos que nadie pueda leer nuestras comunicaciones aparte de la persona a la que están destinadas

Pero un sistema que solo ofrezca confidencialidad no es seguro casi nunca. Por ejemplo, si estamos hablando con un adversario en vez de nuestro banco, da igual que nadie más pueda leer nuestras comunicaciones. Tenemos que estar seguros de que al otro lado está realmente el banco: autenticidad

En ocasiones, un adversario puede modificar un mensaje a pesar de que no sepa qué es lo que hay en él. O puede que lo realmente importante para un banco es asegurar que uno de sus clientes ordenó una trasferencia desde sus cuentas y no hacia sus cuentas.

Los objetivos de un sistema criptográfico son los servicios de seguridad que ofrece

El NIST es la agencia de estandarización de EEUU, y entre las cosas que estandariza también está la seguridad del gobierno de EEUU. Sus estándares son sencillos de leer e incluyen un glosario que viene muy bien para introducirse en la criptografía.

-->


## Otros servicios de seguridad

- **Autorización**: ¿está el interlocutor autorizado a acceder a estos datos? ([tema 11](11-autenticacion.html))
- **Acuerdo de claves**: permite que un grupo de actores genere una clave sin que nadie externo al grupo la conozca ([tema 5](05-asimetrica.html))
- **Partición de secretos**: permite repartir un secreto entre un grupo de actores, exigiendo un mínimo de actores para recomponerlo ([anexo A2](A2-rng.html))
- **Esteganografía**: queremos ocultar que dos personas están hablando ([tema 9](09-esteganografia.html))
- **Anonimato**: el emisor quiere ocultar su identidad ([tema 12](12-anonimato.html))
- etcétera

<!--
Nos centraremos en los servicios de confidencialidad, integridad y autenticación. El no repudio exige algo más que juntar autenticidad e integridad: un MAC ofrece las dos, pero emisor y receptor comparten la clave y cualquiera de los dos pudo calcularlo. Para el no repudio necesitamos firma asimétrica, donde solo el firmante tiene la clave privada.

También veremos, aunque a más alto nivel, los servicios de acuerdo de claves, partición de secretos... y primitivas como los generadores de números aleatorios (PRNG), porque están relacionados con los primeros.

La autorización, aunque sin duda es importante para que un sistema sea seguro, la veremos solo de pasada junto a la autenticación de usuarios.
-->

---

[![w:33em center](images/conceptos/rely-attack.png)](https://www.youtube.com/watch?v=uxzm_6SYBFo)

> https://www.youtube.com/watch?v=uxzm_6SYBFo

<!--
Aquí tenemos un ejemplo de un protocolo de comunicaciones donde el objetivo no es la confidencialidad.

Estos son unos ladrones robando un coche, que se abre cuando la llave está cerca. La persona de la derecha está utilizando una antena enorme para "hacer relay" de las comunicaciones entre la llave (que se supone dentro de la casa, cerca de la pared) y el coche.

Las llaves sin contacto sí usan criptografía: el coche envía un desafío y la llave responde con un cálculo que solo puede hacer quien tiene la clave. Pero el atacante no necesita romper nada: solo reenvía los mensajes de un lado a otro. El ataque funciona aunque la criptografía sea perfecta.

Lo que se necesita en este caso es detectar que el atacante está ampliando el radio de acción para el que se diseñó el protocolo.

¿Se te ocurre alguna manera de proteger contra esta situación?

Algunas respuestas: medir el tiempo de ida y vuelta de los mensajes para acotar la distancia (distance bounding; los coches recientes usan UWB para esto), o llaves que se desactivan cuando no se mueven.
-->


# Estrategias de los sistemas seguros
<!--
_class: lead
header: Estrategias de seguridad
-->

*The thing is secure if its outputs look like random junk*

## Modelo de sistema criptográfico
<!-- _class: two-columns with-header -->

![center w:25em](images/conceptos/cryptosystem.jpg)

- **Mensaje o texto en claro**: $m$
- **Texto cifrado**: $c = e(k_1, m)$
- **Texto descifrado**: $m' = d(k_2, c)$
- $k_1$ y $k_2$: **clave criptográfica de cifrado o descifrado**: parte secreta de los algoritmos de cifrado y descifrado
- Objetivo: $m=m'$


<!--
Este es el modelo sobre el que trabajaremos: dos personas "Alice y Bob" comunicándose por un canal inseguro porque puede haber un adversario "Mallory" en medio.

Alice y Bob no tienen otra forma de comunicación: no pueden confirmar una operación bancaria enviada por correo electrónico usando una clave enviada al teléfono, por ejemplo. En criptografía asumiremos que no existen estas vías alternativas de comunicación, aunque en la realidad sí existen y las utilizamos en la vida real para mejorar aún más la seguridad del sistema.

Imagen: https://www.tutorialspoint.com/cryptography/images/cryptosystem.jpg
-->

## Principios de Kerckhoffs (1883)
<!-- _class: smaller-font -->

<https://en.wikipedia.org/wiki/Kerckhoffs%27s_principle>

![bg left:33%](images/conceptos/Auguste_Kerckhoffs.jpg)

1. **Si el sistema no es teóricamente irrompible, al menos debe serlo en la práctica.**
1. **La efectividad del sistema no debe depender de que su diseño permanezca en secreto.**
1. ~~*La clave debe ser fácilmente memorizable de manera que no haya que recurrir a notas escritas*~~
1. *Los criptogramas deberán dar resultados alfanuméricos*
1. ~~*El sistema debe ser operable por una única persona*~~
1. **El sistema debe ser fácil de utilizar.**

<!-- Kerckhoffs enunció sus principios en 1883.

Los principios 1, 2 y 6 guiarán todo el desarrollo de la criptografía actual:

- Principio 1: seguridad computacional. No hace falta que el sistema sea irrompible, basta con que romperlo cueste demasiado (temas 3 y 4)
- Principio 2: no basarse en la seguridad por oscuridad
- Principio 6: facilidad de uso. Un sistema difícil de usar acaba usándose mal

Pero atención: la criptografía actual

- Las claves tienen que ser específicamente aleatorias y por tanto no
  fácilmente memorizables.
- Los resultados son binarios, y por tanto no son alfanuméricos en general. Aún
  así y aunque no sea estrictamente necesario, la criptografía tiene como
  "costumbre" guardar claves codificadas en Base64, es decir, usando solo
  caracteres imprimibles. El principio 4 se sigue cumpliendo parcialmente, aunque
  no sea estrictamente necesario.
- El sistema completo suele necesitar de varias personas para operar, y en
  particular una "tercera parte de confianza"

Kerckhoffs definió sus principios para un contexto en que una persona solitaria
pudiese utilizar el criptosistema fácilmente y escribir el resultado. Ahora
tenemos la ayuda de ordenadores y esos principios no son ni necesarios, ni
recomendables.

Eso nos lleva a que: la seguridad a veces es cuestión de opinión. "Buenas
prácticas". "Recomendaciones". Por ejemplo, el NIST solo emite recomendaciones.
Pero son recomendaciones muy informadas.

-->

## Máxima de Shannon
<!-- _class: with-success -->

![bg left:33%](images/conceptos/220px-ClaudeShannon_MFO3807.jpg)

*El atacante conoce el sistema*

**Claude Elwood Shannon (1916-2001)**

Diseña el sistema asumiendo que el atacante sabe qué hacer para cifrar o descifrar, pero no conoce la clave

> [Communication Theory of Secrecy Systems](https://doi.org/10.1002/j.1538-7305.1949.tb00928.x), Claude E. Shannon, Bell System Technical Journal, vol.28-4, page 656--715, Oct. 1949.
> Hablaremos más de Shannon en el [tema 3](03-simetrica.html)

<!-- Shannon es un gran matemático del siglo XX, que creó la teoría de la información. Le debemos la teoría detrás de la criptografía, los archivos comprimidos, la codificación digital...

Su máxima se contrapone a la "seguridad por oscuridad". Es decir, un sistema secreto solo será seguro mientras siga siendo secreto. ¿Y si deja de serlo? ¿Y si pensamos que es seguro, pero no lo es?

El paper enlazado es una estupenda introducción a los conceptos fundamentales de la criptografía y se recomienda mucho su lectura

La seguridad por oscuridad es pensar que un sistema secreto es más seguro que un sistema conocido. En realidad, es muy difícil mantener un sistema en secreto. Además, la criptografía está llena de "trampas" y razonamientos no evidentes. Es muy difícil que unas pocas personas puedan diseñar un sistema realmente seguro y además mantenerlo en secreto. Eso es lo que se llama "seguridad por oscuridad", y fiar la seguridad a la oscuridad no es buena idea, como nos ha enseñado la experiencia.

Un sistema no es inseguro por ser oscuro. Es simplemente oscuro. Basar tu seguridad en la oscuridad lo consideramos una mala idea porque los hackers pueden saber más que tú. No hay ningún error lógico en querer basar tu seguridad en la oscuridad. Simplemente, la experiencia nos dice que no es buena idea, y que los sistemas cuya seguridad se basa en la oscuridad caen antes.

PERO que un sistema sea seguro de por sí, utilizando protocolos realmente seguros y buenas prácticas criptográficas, Y ADEMÁS lo ocultamos al mundo, es sin duda una buena idea que no perjudica. Tendrás a los adversarios entretenidos para intentar entender tu sistema, y cuando lo consigan verán que es un AES-256 bien configurado.

No bases tu seguridad en la oscuridad, pero añadir un poco de oscuridad siempre ayuda.

-->

## Gestión de claves

![bg left:33% h:100%](images/conceptos/Lea_Kissner.jpeg)

*La criptografía es una herramienta para convertir un montón de problemas diferentes en un problema de gestión de claves*

Lea Kissner, que dirigió la tecnología de privacidad en Google y la ingeniería de privacidad en Twitter

- **Contraseña**: palabra que utilizamos para entrar en un sistema. "Sésamo"
- **Clave criptográfica**: conjunto de números que dan seguridad a un sistema: "82198329382371291821201"

<!--
Si la clave es lo único que tiene que ser secreto, tenemos que protegerla a toda costa.

Al ser la pieza central de la seguridad de un sistema, es necesario que los usuarios de criptografía dispongan de algún modo de gestión segura de claves criptográficas. Veremos algunas herramientas: las PKI (tema 7) y los HSM y la partición de secretos (anexo A2, números aleatorios y HSM).

Una contraseña no es lo mismo que una clave criptográfica. Las contraseñas suelen ser mucho más inseguras que una clave (a veces no son aleatorias o están pensadas para que las pueda recordar un humano) A veces las contraseñas serán el primer paso para entrar en un sistema seguro, pero **no son buenas claves criptográficas**

En muchas ocasiones un sistema se romperá no porque la criptografía sea débil, sino porque incluye un paso de control con contraseña que es habitualmente la parte más débil de un protocolo.
-->

---

![center w:30em](images/conceptos/cta2296-fig-0002-m.jpg)

<!--
- **Sin clave**: el emisor usa sólo el mensaje $m$ como argumento de la función criptográfica. Ejemplo: hash.

- **Clave simétrica**: misma clave $k$ para cifrar y descifrar un mensaje $m$. Emisor y receptor deben tener la misma clave. Ejemplo: AES, ChaCha...

- **Clave asimétrica**: claves diferentes para cifrar (pública) y descifrar (privada) un mensaje $m$. El emisor debe conocer la clave pública del receptor. Ejemplo: RSA
-->

## Primitivas: hash

Calcula un resumen sobre un mensaje. Para validar el resumen, se vuelve a calcular y se compara

```sh
> cat test.mp3| sha256sum 
71a3644f14bdd5d2ebf56aaca440ad3c2b76b13f6a0708a9918e6b8bfabaeff3  -
```

> Hablaremos del hash en el [tema 6](06-hashes.html)

## Primitivas: clave simétrica
<!-- _class: with-warning -->


- El algoritmo de cifrado y el de descifrado pueden ser el mismo
- **Una sola clave** para cifrar y descifrar

```
> openssl enc -aes-256-cbc -pbkdf2 -a -in test.mp3 -out test.aes -pass pass:1234

> openssl enc -d -aes-256-cbc -pbkdf2 -a -in test.aes -out test2.mp3 -pass pass:1234
```

> Hablaremos del cifrado simétrico en el [tema 3](03-simetrica.html)


**AVISO**: pasar el password como argumento no es buena práctica. Solo se presenta aquí como ejemplo

<!--
La opción -pbkdf2 indica a OpenSSL cómo derivar la clave a partir de la contraseña. Sin ella, OpenSSL 3 avisa de que usa una derivación de clave obsoleta. Lo veremos en el tema 11.
-->

## Primitivas: clave asimétrica

- Un algoritmo para cifrar y otro para descifrar
- **Una clave para cifrar y otra para descifrar**
- La clave de cifrado suele ser conocida por todos, por eso se llama también "pareja de clave pública y privada".

```sh
# Generar par de claves
> openssl genrsa -aes256 -out private.key 2048
> openssl rsa -in private.key -pubout -out public.key
> cat public.key

> openssl pkeyutl -encrypt -pubin -inkey public.key -in test.mp3 -out test.rsa
Public Key operation error
...:error:...:rsa routines:...:data too large for key size:...
```

> Hablaremos del cifrado asimétrico en el [tema 5](05-asimetrica.html)


<!--
Aquí vemos un error provocado porque estamos usando la primitiva equivocada. Las primitivas deben utilizarse en los contextos en que fueron diseñadas, y apoyarse entre ellas. Más adelante veremos cómo se resuelve: cifrado híbrido.

Las claves RSA de 2048 bits sirven para el ejemplo, pero NIST recomienda 3072 bits a partir de 2030.

En versiones antiguas de OpenSSL el comando era `openssl rsautl`, obsoleto desde OpenSSL 3.0.
-->

## Servicios de seguridad a primitivas

Objetivo|Primitiva|Algoritmos
--|--|--
**Confidencialidad**|cifrado simétrico|AES, ChaCha20
**Integridad**|hash, MAC, cifrado autenticado (AEAD)|SHA-256, HMAC, AES-GCM
**Autenticidad**|MAC, firma asimétrica|HMAC, RSA, ECDSA
**No repudio**|firma asimétrica|RSA, ECDSA
**Acordar clave**|acuerdos de clave/encapsulación|ECDH, ML-KEM

<!--
Ya hemos visto unas pocas primitivas. ¿Qué servicios de seguridad ofrece cada una?

Fíjate en la diferencia entre autenticidad y no repudio: un MAC prueba al receptor que el mensaje viene de alguien que conoce la clave compartida, pero no puede probarlo ante un tercero, porque el receptor también conoce la clave. Solo la firma asimétrica ofrece no repudio.

Lo normal será que no queramos que el sistema ofrezca un solo servicio sino varios de ellos. Es decir, juntar primitivas criptográficas.

La unión de primitivas criptográficas crea un protocolo criptográfico
-->

## Protocolos criptográficos

*If A is a secure thingamajig, then B is a secure doohickey*


La criptografía actual se basa en **composición**:

- Composición de **operaciones matemáticas** que crean **primitivas criptográficas**: AES, RSA, SHA-256...
- Composición de primitivas que crean **esquemas** o construcciones: AES-GCM, HMAC, RSA-OAEP, cifrado híbrido...
- Composición de esquemas que crean **protocolos de seguridad**: TLS, SSH, Signal...

La composición es compleja y todo debe funcionar como un reloj.

## Seguridad del protocolo de seguridad

La fortaleza (o debilidad) de la criptografía depende de todos los eslabones de la cadena:

- **primitivas** (diseño, criptoanálisis)
- **esquemas** (dimensionado, longitud de claves, fortaleza de seguridad o *security strength*)
- **protocolos** (estructura, secuenciación)
- **implementación** (condiciones de uso, abuso de buffers, abuso de la máquina de estados)
- **gestión** (PKI, gestión de certificados...)

## Composición de algoritmos

Habitualmente no usamos una única primitiva/función criptográfica:

- **objetivos múltiples**: me interesa confidencialidad, integridad y autenticidad simultáneamente para la transmisión del mensaje $m$
- **eficiencia**: los algoritmos simétricos son varios órdenes de magnitud más rápidos que los asimétricos
- **robustez**: muchas primitivas (individuales) no devuelven error en caso de que algo vaya mal (descifrar con una clave incorrecta simplemente devuelve un mensaje distinto, sin avisar)
- **secuencias de mensajes**: nos interesa proteger secuencias de mensajes $\{m_1,m_2, ..., m_n\}$ o diálogos $\{m_{a_1},m_{b_1},m_{a_2},m_{b_2}, ...\}$ para que no lleguen mensajes repetidos o desordenados.

## Ejemplo de composición: cifrado híbrido
<!-- _class: smaller-font -->

```sh
# Generar una contraseña aleatoria de 256 bits y cifrar el archivo con ella
> openssl rand -base64 32 > key.txt
> openssl enc -aes-256-cbc -pbkdf2 -in test.mp3 -out test.enc -pass file:./key.txt

# Cifrar la contraseña con la clave pública del receptor
> openssl pkeyutl -encrypt -pubin -inkey public.key -pkeyopt rsa_padding_mode:oaep \
    -in key.txt -out key.txt.enc

# El receptor descifra la contraseña con su clave privada...
> openssl pkeyutl -decrypt -inkey private.key -pkeyopt rsa_padding_mode:oaep \
    -in key.txt.enc -out key.txt

# ...y con ella descifra el archivo
> openssl enc -d -aes-256-cbc -pbkdf2 -in test.enc -out test2.mp3 -pass file:./key.txt
```

> Hablaremos del cifrado híbrido en el [tema 5](05-asimetrica.html)

<!--
Aquí vemos la manera correcta de usar la primitiva que dio error en el caso anterior:

- Ciframos la información de gran tamaño con una clave simétrica
- Usamos la primitiva de cifrado asimétrico para cifrar la clave simétrica, y solo ella
- Enviamos a la otra parte el archivo cifrado y el cifrado de la clave simétrica
- La otra parte primero descifra la clave simétrica y después con ella descifra el mensaje.

Para simplificar, usamos una contraseña aleatoria de 256 bits y dejamos que OpenSSL derive de ella la clave AES. Como la contraseña es aleatoria y larga, es tan buena como una clave.

Es lo mismo que hacen PGP, S/MIME o TLS hasta la versión 1.2 con RSA.
-->

## Ejemplo de composición: secuencias

Una sesión segura (integridad de sesión) garantiza que los mensajes:

- no se pierdan
- no se dupliquen
- no se desordenen

Las primitivas anteriores no lo garantizan: si un atacante borra un mensaje, ninguna lo detecta. Puede considerarse la sesión como una primitiva criptográfica adicional

Se puede solucionar:

- añadiendo un identificador de secuencia: $\{1 \parallel m_1,\ 2 \parallel m_2,\ \dots\}$
- añadiendo el hash del mensaje anterior: $\{1 \parallel m_1,\ 2 \parallel h(m_1) \parallel m_2,\ 3 \parallel h(m_2) \parallel m_3,\ \dots\}$

<!--
Es decir, los mensajes son eslabones de una cadena, cada mensaje tiene el hash del eslabón anterior.

Casi, casi, hemos definido una blockchain como bitcoin (anexo A3).

TLS usa la primera solución: cada registro lleva un número de secuencia implícito que entra en el cálculo del cifrado autenticado.
-->

# Resumen y referencias
<!--
_class: lead
header: ''
-->

## Resumen

- Diseña el sistema pensando que el atacante lo conoce.
- Servicios básicos de seguridad: **confidencialidad**, **integridad**, **autenticación**, **no repudio**.
- Técnicas para ofrecer estos servicios: criptografía simétrica, criptografía asimétrica, intercambio de claves, firma digital, funciones de hash, protocolos (composición de técnicas)
- La seguridad del sistema depende de que todos los engranajes encajen totalmente: algoritmos escogidos, sus parámetros de configuración, los protocolos utilizados...

## Referencias

- Primer capítulo de "[*The Joy of Cryptography*](https://joyofcryptography.com/)" de Mike Rosulek, 2021
- [Recommendation for Key Management: Part 1 – General](https://doi.org/10.6028/NIST.SP.800-57pt1r5), NIST SP 800-57 Part 1, Revision 5, mayo 2020. Capítulos 2 (glosario) y 3 (servicios), aunque el resto serán de utilidad en el resto del curso
- Introducción del paper [Communication Theory of Secrecy Systems](https://doi.org/10.1002/j.1538-7305.1949.tb00928.x), Claude E. Shannon, Bell System Technical Journal, vol.28-4, page 656--715, Oct. 1949.

---
<!-- _class: center -->

Es muy recomendable tener a mano el [glosario](A1-glosario.html) para recordar los conceptos fundamentales

Ejemplo de ejercicio. Lo resolvemos en clase, no es necesario presentarlo: <https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/01/Seguridad%20por%20oscuridad.ipynb>

# ¡Gracias!
<!-- _class: last-slide -->

