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

<!-- Nota: esta presentación se puede hacer durante la primera sesión, aunque durante los últimos años he preferido hacer directamente 02-cifrado en la primera sesión -->

# Conceptos básicos de la criptografía
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>


## ¿Qué es la criptografía?

Protección de las comunicaciones a través de **medios desprotegidos** entre un emisor y uno o varios destinatarios

![bg right:40% w:100%](../images/generic/pexels-cottonbro-7319077.jpg)

...y eso es mucho más que mantener un mensaje secreto...

> Fondo: [(c) cottonbro](https://www.pexels.com/photo/clear-glass-bowl-on-white-table-cloth-7319077/). Free to use

<!--
Tradicionalmente hemos entendido la criptografía como las técnicas para mantener un mensaje confidencial y que solo pueda leerlo la persona para la que está destinado.

Pero hay mucho más detrás: ¿cómo nos aseguramos de que realmente solo el receptor puede leer un mensaje? ¿Es posible demostrar matemáticamente que solo el receptor puede leerlo? ¿Y cómo se asegura el receptor de que el emisor es realmente quien dice ser?
-->

## El problema que queremos resolver

Firma digital de un contrato entre dos empresas

- El contrato tiene que ser secreto para cualquiera que no participe en la comunicación
- Las empresas tienen que estar seguras de con quién están hablando
- Ninguna de las dos empresas puede cambiar unilateralmente el contrato
- Ninguna de las empresas debe poder decir que no firmó el contrato

![bg right:40%](../images/generic/binding-contract-948442_1280.jpg)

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

- **Autorización**: ¿está el interlocutor autorizado a acceder a estos datos? ([autenticación](../11-autenticacion.html))
- **Acuerdo de claves**: permite que un grupo de actores genere una clave sin que nadie externo al grupo la conozca ([cifrado](02-cifrado.html))
- **Partición de secretos**: permite repartir un secreto entre un grupo de actores, exigiendo un mínimo de actores para recomponerlo ([anexo A5](../A5-rng.html))
- **Esteganografía**: queremos ocultar que dos personas están hablando ([tema 9](../09-esteganografia.html))
- **Anonimato**: el emisor quiere ocultar su identidad ([anonimato](../12-anonimato.html))
- etcétera

> https://www.grouphacking.com/ciberseguridad/todos-los-principios-de-la-seguridad-de-la-informacion/

<!--
Nos centraremos en los servicios de confidencialidad, integridad y autenticación. El no repudio exige algo más que juntar autenticidad e integridad: un MAC ofrece las dos, pero emisor y receptor comparten la clave y cualquiera de los dos pudo calcularlo. Para el no repudio necesitamos firma asimétrica, donde solo el firmante tiene la clave privada.

También veremos, aunque a más alto nivel, los servicios de acuerdo de claves, partición de secretos... y primitivas como los generadores de números aleatorios (PRNG), porque están relacionados con los primeros.

La autorización, aunque sin duda es importante para que un sistema sea seguro, la veremos solo de pasada junto a la autenticación de usuarios.
-->

## Protocolos criptográficos

La criptografía actual se basa en **composición**:

- Composición de **operaciones matemáticas** que crean **primitivas criptográficas**: AES, RSA, SHA-256...
- Composición de primitivas que crean **esquemas** o construcciones: AES-GCM, HMAC, RSA-OAEP, cifrado híbrido...
- Composición de esquemas que crean **protocolos de seguridad**: TLS, SSH, Signal...

La composición es compleja y todo debe funcionar como un reloj.


---

![w:30em center](../images/conceptos/cta2296-fig-0002-m.jpg)

<!--
- **Sin clave**: el emisor usa sólo el mensaje $m$ como argumento de la función criptográfica. Ejemplo: hash.

- **Clave simétrica**: misma clave $k$ para cifrar y descifrar un mensaje $m$. Emisor y receptor deben tener la misma clave. Ejemplo: AES, ChaCha...

- **Clave asimétrica**: claves diferentes para cifrar (pública) y descifrar (privada) un mensaje $m$. El emisor debe conocer la clave pública del receptor. Ejemplo: RSA
-->

## Gestión de claves

![bg left:33% h:100%](../images/conceptos/Lea_Kissner.jpeg)

*La criptografía es una herramienta para convertir un montón de problemas diferentes en un problema de gestión de claves*

Lea Kissner, que dirigió la tecnología de privacidad en Google y la ingeniería de privacidad en Twitter

- **Contraseña**: palabra que utilizamos para entrar en un sistema. "Sésamo"
- **Clave criptográfica**: conjunto de números que dan seguridad a un sistema: "82198329382371291821201"

<!--
Si la clave es lo único que tiene que ser secreto, tenemos que protegerla a toda costa.

Al ser la pieza central de la seguridad de un sistema, es necesario que los usuarios de criptografía dispongan de algún modo de gestión segura de claves criptográficas. Veremos algunas herramientas, como las PKI.

Una contraseña no es lo mismo que una clave criptográfica. Las contraseñas suelen ser mucho más inseguras que una clave (a veces no son aleatorias o están pensadas para que las pueda recordar un humano) A veces las contraseñas serán el primer paso para entrar en un sistema seguro, pero **no son buenas claves criptográficas**

En muchas ocasiones un sistema se romperá no porque la criptografía sea débil, sino porque incluye un paso de control con contraseña que es habitualmente la parte más débil de un protocolo.
-->

## Fuerza bruta
<!-- _class: center with-success -->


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

Que el descifrado sea costoso tiene el problema de que también le costará al receptor, que descifra legítimamente. En el cifrado no se recomienda esta estrategia

Estrategia actual: **obligar al atacante a que tenga que probar muchas claves**

<!--

Excepción: con las contraseñas sí hacemos que cada intento sea costoso. Las funciones como bcrypt o Argon2 son lentas a propósito: al usuario legítimo le da igual esperar un instante, pero el atacante que prueba millones de contraseñas tarda millones de veces más. Lo veremos en el tema de autenticación.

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


![bg left](../images/historia/rice.jpg)

> https://www.pragatiedible.com/the-legend-of-rice-and-chess-exponential-growth/

## Fortaleza de un algoritmo
<!-- _class: with-success -->

Alquilando equipos en la nube por segundos, con un euro cada segundo podemos probar $10^{11}$ claves

Si nuestro "secreto" vale 1000 €, al atacante le sale rentable pagar 1000 segundos de cálculo: $10^{14}\approx 2^{47}$ claves. Un sistema con menos claves no protege ese secreto

Con $2^{128}\approx 3{,}4\cdot 10^{38}$ claves, el atacante necesitaría unos $10^{20}$ años

**La fortaleza (*security strength*) de un algoritmo es el número de operaciones, en bits, que necesita el mejor ataque conocido para romperlo**. Si el mejor ataque es la fuerza bruta, coincide con el tamaño de la clave

<!--
Ejemplos: AES-128 tiene una fortaleza de 128 bits, porque no se conoce nada mejor que la fuerza bruta. RSA con claves de 2048 bits solo tiene una fortaleza de unos 112 bits, porque hay ataques mucho mejores que probar todas las claves.

La edad del universo es de unos 1,4·10^10 años.
-->

## Mejorando la fuerza bruta

Ejemplo de cifrado por sustitución de letras: ¿podemos encontrar un método más rápido que probar los cambios de letras una a una?

**Hz** kybtxarylñbl, hc kbñylfa Khily, xluebhz kazakbfa kaua kbñylfa tay
fhitcldlubhzxa, kafbra **fh** Khily **a** fhitcldlubhzxa fh Khily, **hi** mzl fh
cli xhkzbkli fh kbñylfa uli ibutchi n uli milfli. **Hi** mz xbta fh
kbñylfa tay imixbxmkbaz **hz** hc vmh mzl chxyl hz hc xhpxa aybrbzlc hi
yhhutcldlfl tay axyl chxyl

https://www.dcode.fr/monoalphabetic-substitution

- Mapeos posibles: $27!$ ($\approx 2^{93}$). Ese número es demasiado grande para romperlo por fuerza bruta
- Pero si el mensaje es suficientemente largo, **podemos analizar la frecuencia de aparición de los caracteres**

<!--

Este es un ejemplo de cifrado clásico por sustitución monoalfabética: cada letra del alfabeto se ha sustituido por otra letra del alfabeto. En este caso, el mapeo entre letras es la clave de cifrado, y en un alfabeto de 27 letras hay 27! posibles mapeos diferentes. Ese es un número enorme para descifrar por fuerza bruta INCLUSO para los PCs actuales. ¿Podemos descifrarlo por otros medios?

- Hay letras solas, que en castellano solo pueden ser a, y, o. También e, u, pero es muy improbable. Cualquier otra letra será aún más improbable. Por eso la criptografía clásica en realidad nunca ha usado espacios: da mucha información al adversario
- Haciendo análisis de frecuencias, la h y la l aparecen muchas veces: es muy probable que sean la e y la a
- Los bigramas hz, fh, hi (varias veces...) podrían ser en, de, es, el, se...

Solución: es el inicio del artículo de Wikipedia sobre el cifrado César, sin tildes. "En criptografia, el cifrado Cesar, tambien conocido como cifrado por desplazamiento..."

El cifrado César es el caso particular en que el mapeo es un desplazamiento del alfabeto: solo hay 27 claves y se rompe por fuerza bruta en segundos.

**La información de contexto nos ayuda a descifrar (espacios, lenguaje...)**. Eso también pasa en una web actual: ¿qué es lo que tiene un mensaje cifrado a un banco inmediatamente después de visitar una tienda?
-->

## Rotura de algoritmos criptográficos
<!-- _class: with-success -->

La sustitución monoalfabética lleva rota como mínimo desde el siglo IX, cuando Al-Kindi describió por primera vez el análisis de frecuencias

**Un algoritmo está roto desde el punto de vista criptográfico cuando se conoce un ataque más eficiente que la fuerza bruta**.

# Resumen y referencias
<!--
_class: lead
header: ''
-->

## Resumen

- Servicios básicos de seguridad: **confidencialidad**, **integridad**, **autenticación**, **no repudio**
- Fuerza bruta: probar todas las claves una a una
- Fortaleza de un algoritmo: número de operaciones (en bits) que necesita el mejor ataque conocido. Si es la fuerza bruta, coincide con el tamaño de la clave
- Algoritmo roto: se conoce un ataque mejor que la fuerza bruta
- Técnicas para ofrecer estos servicios: criptografía simétrica, criptografía asimétrica, intercambio de claves, firma digital, funciones de hash, protocolos (composición de técnicas)
- La seguridad del sistema depende de que todos los engranajes encajen totalmente: algoritmos escogidos, sus parámetros de configuración, los protocolos utilizados...

## Referencias

- Primer capítulo de "[*The Joy of Cryptography*](https://joyofcryptography.com/)" de Mike Rosulek, 2021
- [Recommendation for Key Management: Part 1 – General](https://doi.org/10.6028/NIST.SP.800-57pt1r5), NIST SP 800-57 Part 1, Revision 5, mayo 2020. Capítulos 2 (glosario) y 3 (servicios), aunque el resto serán de utilidad en el resto del curso
- Introducción del paper [Communication Theory of Secrecy Systems](https://doi.org/10.1002/j.1538-7305.1949.tb00928.x), Claude E. Shannon, Bell System Technical Journal, vol.28-4, page 656--715, Oct. 1949.

---

Es muy recomendable tener a mano el [glosario](../A1-glosario.html) para recordar los conceptos fundamentales

# ¡Gracias!
<!-- _class: last-slide -->
