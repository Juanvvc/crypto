---
marp: true
title: Criptografía - Funciones de Hash
author: Juan Vera
keywords: criptografía,hash,sha256,integridad,firma digital,cadena de custodia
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

# Funciones de Hash
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>


# Como decíamos ayer...

- **Confidencialidad**: AES/ChaCha20 + D-H
- **Autenticidad**: firma digital
- **No repudio**: firma digital
- **Integridad**: firma digital, MAC

Firma digital = firmar con la clave privada el valor de hash de un mensaje

<!--
Hasta ahora hemos visto cómo ofrecer confidencialidad.
La firma digital nos permite ofrecer el resto de servicios,
pero para poder hacer firma digital tenemos que conocer qué son
las funciones de hash
-->

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Funciones de hash](#4)
1. [Ejemplos de aplicaciones](#23)
1. [Aplicación: cadena de custodia](#37)
1. [Resumen y referencias](#45)

# Funciones de hash
<!--
_class: lead
header: 'Funciones de hash'
-->

## Función de hash, digest o resumen
<!-- _class: with-success -->

Resume un mensaje $m$ de longitud arbitraria en un valor $r$ **de tamaño fijo $l$**, sea cual sea la longitud del mensaje

$$
\begin{aligned}
r &= h(m)\\
\end{aligned}
$$

Ejemplos:

- "Resumir" un mensaje de 12 Bytes en 256 bits (32 Bytes)
- Resumir una imagen de 532KB en 256 bits (32 Bytes)
- Resumir una película de 4GB en 256 bits (32 Bytes)

Da igual como sea la entrada, la salida siempre tiene el mismo número de bits

## Ejemplos no criptográficos

- [Bit de paridad de un mensaje](https://en.wikipedia.org/wiki/Parity_bit): si el número de "1" en el mensaje es par o impar
- [*Cyclic redundancy check* (CRC)](https://es.wikipedia.org/wiki/Verificaci%C3%B3n_de_redundancia_c%C3%ADclica)
- [RAID 4](https://en.wikipedia.org/wiki/Standard_RAID_levels#RAID_4) y [RAID 5](https://en.wikipedia.org/wiki/Standard_RAID_levels#RAID_5)

Todos estos son resúmenes, pero no son de utilidad en criptografía

![bg right:40% w:120%](images/hashes/parity-check.png)


> https://es.wikipedia.org/wiki/Verificaci%C3%B3n_de_redundancia_c%C3%ADclica

<!--
Los bits de paridad o los CRC se utilizan mucho con protocolos que esperan errores: RS232, lectura de CDs, la parte de paridad de un RAID... Un código de detección/corrección de errores se puede entender también como un "resumen" del mensaje: si el resumen no coincide con lo recibido, entonces sabemos que ha habido un error.

Pero estas funciones, en general, no sirven en criptografía: por ejemplo, la función del bloque de paridad de un RAID 4 es poder reconstruir el documento original, que es algo que no queremos que sea posible en criptografía
-->

## Funciones de hash criptográficas
<!-- _class: with-info -->

Funciones hash criptográficas son aquellas que:

- Son funciones resumen: la salida tiene siempre la misma longitud, sea cual sea la entrada
- **Propiedades adicionales**:
    - Son fáciles y rápidas de calcular
    - Dado un resumen, no es factible encontrar ningún mensaje con ese resumen
    - No es factible encontrar dos mensajes con el mismo resumen

Dado un mensaje $m$ con un resumen $r=h(m)$, para encontrar otro mensaje $m'$ con el mismo resumen, $r=h(m)=h(m')$, la manera más eficiente tiene que ser probar mensajes uno a uno: fuerza bruta

> https://en.wikipedia.org/wiki/Cryptographic_hash_function


## Ejemplos de valores de hash

![center w:25em](images/hashes/Cryptographic_Hash_Function.svg)

<!--
Ejemplos de valores de hash:

- el primero "resume" un texto "Fox" en otro más largo: la función de hash siempre tiene la misma longitud, incluso si el texto es corto: SHA-256 siempre dará un resumen de 256 bits sea como sea el texto de entrada.
- Los demás son variaciones del mismo texto de entrada. Fíjate: pequeñas variaciones dan un hash diferente a simple vista

¿Qué tenemos que cambiar en "The red fox jumps over the blue dog" para que tenga el mismo hash? Es decir, para que el hash no detecte el cambio. Ya que el texto es mayor de 256 bits, sabemos seguro que habrá otro texto que tendrá el mismo resumen. Pero lo único que podemos hacer es probar cambios uno tras otro hasta tener suerte!
-->

## Requisitos formales de una función de hash criptográfica

- Que sea **rápida** de calcular

- **Resistencia a la preimagen**: dado un hash $r$, encontrar un mensaje $m$ con $h(m)=r$ tiene que ser difícil
- **Resistencia a la segunda preimagen**: dado un mensaje $m$, encontrar otro $m' \neq m$ con $h(m')=h(m)$ tiene que ser difícil
- **Resistencia a la colisión**: encontrar dos mensajes diferentes cualesquiera con el mismo hash tiene que ser difícil
- **Sensibilidad** / efecto avalancha: un cambio mínimo en el mensaje produce un valor hash completamente diferente

No debe haber ataques mejores que los genéricos: fuerza bruta para las preimágenes y la paradoja del cumpleaños para las colisiones (lo veremos enseguida)

> https://en.wikipedia.org/wiki/Cryptographic_hash_function#Properties

## Rápida de calcular

Un PC normal calcula SHA-256 o SHA3-256 a cientos de MB/s. Compruébalo en tu PC:

```bash
> openssl speed -evp sha256
> openssl speed -evp sha3-256
```

Bitcoin usa SHA-256 y hay hardware especializado (ASIC) solo para calcularlo: cientos de TH/s ($10^{14}$ hashes por segundo) por máquina

![bg right:40%](images/hashes/avalon6.jpg)

Cuidado: para guardar contraseñas queremos lo contrario, funciones **lentas** a propósito (lo veremos más adelante)

> Más ejemplos: https://miningchamp.com/
> En la imagen, un Avalon 6 (2016), hardware especializado en calcular hashes

<!--
En un portátil de 2023, openssl speed da unos 490 MB/s para SHA-256 y 430 MB/s para SHA3-256 (bloques de 16 KB)

Algunas criptomonedas (Litecoin con scrypt, Ethereum con Ethash antes de 2022) usaban funciones de hash difíciles en memoria precisamente para que no fuese tan fácil construir hardware especializado
-->

## Colisión de valores de hash
<!-- _class: with-success -->

Obvio: no puede existir una aplicación inyectiva entre un conjunto de $m$ elementos y otro de $n$ elementos si $m>n$

Existen infinitos mensajes diferentes con el mismo resumen: esto se llama "**colisión**"

![bg right:50% w:100%](images/hashes/TooManyPigeons.jpg)


> [Principio del palomar](https://es.wikipedia.org/wiki/Principio_del_palomar)

<!--
El principio del palomar dice que si tienes 9 agujeros y 10 palomas, es necesario que dos palomas compartan agujero. Puede parecer una obviedad, pero a veces se nos pasan las obviedades:

Si los mensajes de 1.000.000 de caracteres se resumen en 256 bits... ¡por fuerza varios mensajes tendrán el mismo resumen!
-->

---
<!-- _class: with-success -->

Por ejemplo:

Si queremos resumir fotografías de 1MB en hashes de 256 bits (tamaño típico)

$$
\left.
\begin{aligned}
    r & : 256\text{ bits} \Rightarrow 2^{256}\text{ resúmenes} \\
    m & : 1\text{ MB} \approx 2^{23}\text{ bits} \Rightarrow 2^{2^{23}}\text{ fotografías}
\end{aligned}
\right\} \frac{2^{2^{23}}}{2^{256}} = 2^{2^{23}-256} \approx 2^{8·10^6} \approx 10^{2{,}4·10^6}
$$

Es decir, hay un número $10^{2{,}4·10^6}$, que en la práctica es "casi infinito", de fotografías de 1MB que se resumen en el mismo hash de 256 bits

Queremos que no sea nada fácil (computacionalmente hablando) encontrar cualquiera de esas "casi infinitas" colisiones: la única forma debe ser probar las fotografías una a una

## Paradoja del cumpleaños

En realidad hay un ataque a la resistencia a la colisión que deriva de la paradoja del cumpleaños:

*si tenemos un grupo de 23 personas, la probabilidad de tener un par con la misma fecha de cumpleaños es del 50%*

Solo hace falta que el grupo llegue a 57 personas para que la probabilidad sea del 99%

![bg right:40%](images/generic/pexels-nappy-3063910.jpg)

> Foto: [nappy](https://www.pexels.com/photo/group-of-people-standing-on-metal-stairs-3063910/), free to use

---
<!-- _class: with-success -->

Si tenemos un hash de $n$ bits, hay $2^n$ resúmenes posibles. La probabilidad de encontrar una colisión será muy alta a medida que nos acercamos a $\sqrt{2^n} = 2^{n/2}$ intentos

Para $n=256$ bits esto son unas $\sqrt{2^{256}} = 2^\frac{256}{2} = 2^{128}$ operaciones

Esto implica que, para resistir colisiones, un hash necesita resúmenes el doble de largos que una clave simétrica para obtener el mismo nivel de seguridad

- Frente a colisiones, SHA-256 tiene una seguridad equivalente a AES-128 (frente a preimágenes, 256 bits), pero se usan para cosas diferentes, SHA para hashes y AES para cifrado.
- SHA-512 tiene una seguridad equivalente a AES-256

La *fortaleza* frente a colisiones de una función de hash de longitud $b$ bits es $b/2$

## Ejemplos de funciones de hash


- MD5: utilizado mucho tiempo. Se encuentran colisiones desde 2004, en 2008 se usaron para [crear una CA falsa](https://www.win.tue.nl/hashclash/rogue-ca/) y en 2012 el malware Flame falsificó así una firma de Microsoft. Está roto y **no hay que usarlo**
- SHA-1: 160 bits. Primera colisión práctica en 2017 ([SHAttered](https://shattered.io/)) y de prefijo escogido en 2020 ([Shambles](https://sha-mbles.github.io/)). Roto: el NIST lo retira en 2030
- SHA-2: longitudes de 224, 256, 384 y 512 bits. Los más usados son **SHA-256 y SHA-512**.
- SHA-3: longitudes entre 224 y 512 bits, y las variantes SHAKE128 y SHAKE256 de salida de longitud variable.

Los hashes recomendados en la actualidad son el SHA-2 (cualquiera de sus variantes) y el SHA-3

---
<!-- _class: with-warning -->

Ejemplos de valores de hash MD5, SHA256 y SHA512 de esta presentación:

```
> md5sum 06-hashes.md
c99fe5e1ec0f637d77dddb32b1679c21  06-hashes.md

> sha256sum 06-hashes.md
06efc998ac8ad6867b4f1a9ee94d903503c0c52e6f1184a9561000eb303844ec  06-hashes.md

> sha512sum 06-hashes.md
64b378a66da3714e723ac8469525ac7b460d7ad7ff348b9453d177907a14fd4a
445a11c07206b7df599bcf3ec70475a6e89b4bbfe605c928c36494ff1a31311d  06-hashes.md
```

Si calculas los valores de hash del archivo, verás que no coinciden. Eso es porque no se puede calcular el hash de un archivo, meter el hash en el propio archivo, volver a calcular el hash ¡y que dé lo mismo! Recuerda: cualquier cambio (como por ejemplo meter el hash) cambia totalmente el hash

## Visual SHA-256

[![center w:30em](images/hashes/visual-sha256.png)](https://sha256algorithm.com/)

> https://sha256algorithm.com/

<!-- Visita la referencia para ver el funcionamiento de SHA256 en cada paso. Observa que aunque sean muchas operaciones, todas ellas son sumas módulo $2^{32}$, XOR, AND, NOT, rotaciones y desplazamientos, que son muy rápidas -->

## ¿SHA-2 o SHA-3?

La familia SHA-2 fue **diseñada por la NSA**, sin concurso público (FIPS 180-2, 2001). La familia SHA-3 fue **escogida** por el NIST después de organizar una competición abierta (2007-2012, ganó Keccak; FIPS 202, 2015)

El SHA-3 se escogió como respaldo en caso de encontrar vulnerabilidades en el SHA-2, tras los ataques a MD5 y SHA-1 de 2004-2005: su diseño es totalmente diferente. En software suele ser algo más lento que SHA-2

El SHA-2 hasta ahora ha sido sometido a un trabajo de análisis muy superior al SHA-3 y no se ha encontrado ningún ataque práctico. Pero tiene una propiedad incómoda que SHA-3 no tiene: la [**extensión de longitud**](https://en.wikipedia.org/wiki/Length_extension_attack) (conociendo $h(m)$ se puede calcular $h(m\|x)$ sin conocer $m$)

> [ The SHA-3 song (EUROCRYPT 2009 rump session) ](https://www.youtube.com/watch?v=4WtF_O7XLMQ)

<!-- Para evitar dudas, en criptografía preferimos utilizar sistemas que han sido escogidos en vez de impuestos -->

## Construcción

Formas de construir una función de hash:

- [Merkle–Damgård](https://en.wikipedia.org/wiki/Merkle%E2%80%93Damg%C3%A5rd_construction): es el ejemplo mostrado en la figura. Una función de compresión $f$ procesa el mensaje bloque a bloque. MD5, SHA-1, SHA-2... usan este método. La función de compresión puede construirse a partir de un cifrado de bloque (Davies-Meyer, como en SHA-2)
- [SHA-3](https://en.wikipedia.org/wiki/SHA-3): construcción de **esponja** con la permutación Keccak-f

![center w:20em](images/hashes/Merkle-Damgard_hash.svg)

## Ataque: rainbow table

Atacante: tiene un hash y quiere la contraseña. Puede precalcular:

- **Tablas de búsqueda**: bases de datos $hash \rightarrow mensaje$ con todas las contraseñas probables. Rápidas, pero ocupan muchísimo
- [**Tablas arcoíris**](https://es.wikipedia.org/wiki/Tabla_arco%C3%ADris): compromiso entre tiempo y memoria. Guardan cadenas hash → reducción → hash → ... y solo almacenan el principio y el final de cada cadena

Ambas se vuelven inútiles si se añade una *sal* (lo veremos)

![bg right:40% w:100%](images/hashes/Rainbow_Table_Illustration.png)

> https://project-rainbowcrack.com/table.htm

---

Ejemplo:

```sh
$ echo -n sesame | sha256sum
d0c04f4b1951e4aeaaec8223ed2039e542f3aae805a6fa7f6d794e5afff5d272  -
$ echo -n hello | sha256sum
2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824  -
$ echo -n hola | sha256sum
b221d9dbb083a7f33428d7c2a3c3198ae925614d70210e28716ccaa7cd4ddb79  -
$ echo -n jñkjhafdiu232332 | sha256sum
b12ee96400fa19e7909a48f1727d3c81f6af71178209b58b612b5d2e75bf2d13  -
```

https://crackstation.net/ (tabla de búsqueda)

![center w:40em](images/hashes/crackstation.png)

---
<!-- _class: extra-slide -->

En este curso no hacemos criptoanálisis, es decir, no rompemos cosas. Si estáis interesados, se puede intentar romper hashes:

- Simplemente buscándolos en google
- Usando alguna *rainbow table*
- Usando diccionarios de "contraseñas probables"
- Herramientas como [Hashcat](https://hashcat.net/hashcat/), [John the Ripper](https://www.openwall.com/john/) o [CrackHash](https://pypi.org/project/crackhash/) aprovechan estas técnicas

# Ejemplos de aplicaciones
<!--
_class: lead
header: 'Aplicaciones'
-->

Integridad, Bitcoin, Cadena de custodia...

## Esquema de firma electrónica

![w:17em center](images/asimetrica/IMG_0055.PNG)

- Solo Bob puede firmar con su clave $K_{priv}$ y cualquiera puede verificar la firma con $K_{pub}$
- Si la firma es válida, **todos saben que el mensaje solo pudo haberlo enviado Bob y que no ha cambiado: autenticación, integridad y no repudio**

---

Problema: los documentos a firmar pueden ser muy grandes

* Los algoritmos como RSA solo operan con **números enteros** menores que el módulo de la clave. Por ejemplo, 4096 bits.
* Bob podría dividir el documento en bloques de 4096 bits, pero eso no es eficiente
* Solución: **firmar el hash con la clave privada**
    - Bob calcula el hash de su documento de 10MB. El hash tiene 512 bits
    - Bob firma el hash con su clave privada (RSA-PSS, ECDSA, EdDSA...)
    - Cualquier persona (eso incluye a Alice) puede conocer la clave pública de Bob y verificar la firma
    - Si se encuentra un documento con un hash firmado por una clave pública, cualquier persona puede verificar que el autor del documento es el poseedor de la clave privada.

> https://cryptobook.nakov.com/digital-signatures/rsa-signatures

## Firma digital
<!-- _class: with-success -->

Firmando **el hash de un mensaje** con nuestra clave privada, aseguramos que ese mensaje lo hemos enviado nosotros y cualquiera puede verificarlo

![center w:10em](images/hashes/Private_key_signing.svg)

Firma digital de un mensaje = firma del hash del mensaje con mi clave privada

<!--
En RSA, firmar se parece a "cifrar con la clave privada", pero no en otros algoritmos como ECDSA o EdDSA. Por eso es mejor hablar de firmar y verificar
-->

## Almacenamiento de contraseñas

El sistema operativo no debe guardar las contraseñas de los usuarios: si alguien consigue entrar, ¡obtiene la contraseña del usuario!

Podemos guardar simplemente su hash: $hash(contraseña)$

Pero esto tiene un problema: muchos usuarios usan palabras, nombres, etc. limitados. Las palabras, nombres conocidos son del orden de ≈100.000

Un atacante puede realizar un "diccionario" con el hash de todas las palabras, nombres, etc. (ataque de diccionario y rainbow table)

> https://nordpass.com/es/most-common-passwords-list/

<!-- Visita la referencia para tener un listado de las contraseñas más usadas y tiempo que se tarda en romperlas -->

## Almacenamiento de contraseñas: *salt* y funciones lentas

1. Añadir un valor aleatorio o *sal* ($salt$), diferente para cada usuario, y también lo guardamos: $hash(salt\|contraseña)$
1. Usar una función **lenta a propósito**: hashear miles de veces o usar funciones diseñadas para ser costosas en tiempo y memoria

$$hash(hash(hash(...hash(salt\|contraseña))))$$

Recomendadas hoy: **Argon2id**, scrypt, bcrypt o PBKDF2 ([OWASP](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html))

![](images/hashes/bcrypt.png)

<!--
En la imagen se puede ver un ejemplo de cómo guarda una base de datos una contraseña protegida con bcrypt

Nota: bcrypt no es exactamente un hash con salt: usa la contraseña y la sal como clave de Blowfish, con una expansión de clave muy costosa, y cifra un texto conocido. Tiene la misma función que un hash. Se usa bcrypt porque es más lento que un hash, y eso añade seguridad adicional

La cadena es lo que guardará la base de datos. Incluye los campos, separados con $:

- Identificador del algoritmo: 2y
- Coste: número de rondas de la expansión de clave, en base 2: 2^10
- Sal (22 caracteres) y resultado (31 caracteres), seguidos sin separador

-->

## Integridad de mensajes

Un hash detecta errores accidentales. Pero **un hash solo no protege frente a un atacante**: puede cambiar el mensaje y recalcular el hash. Solo sirve si el hash llega por un canal fiable (publicado, en un acta, firmado...)

Para detectar cambios de un atacante necesitamos una clave: un **MAC** (*Message Authentication Code*), como [HMAC](https://www.rfc-editor.org/rfc/rfc2104) (RFC 2104):

$$
HMAC(k, m) = h\big((k \oplus opad) \,\|\, h((k \oplus ipad) \,\|\, m)\big)
$$

¿Por qué no simplemente $h(k\|m)$? Porque con SHA-2 la extensión de longitud permite calcular $h(k\|m\|x)$ sin conocer $k$

<!--

Integridad: Capacidad de **detectar** si un mensaje ha sido modificado desde su transmisión hasta su recepción.

La modificación se refiere tanto a una modificación **explícita por un atacante** como a una modificación debido a un error (por ejemplo de transmisión). 

> https://es.wikipedia.org/wiki/Integridad_del_mensaje

-->

---

Cómo combinar cifrado y MAC:

- **Encrypt-then-MAC** (EtM): primero cifra, luego calcula el MAC del texto cifrado
- **Encrypt-and-MAC** (E&M): cifra y calcula el MAC del texto en claro a la vez
- **MAC-then-Encrypt** (MtE): primero calcula el MAC, luego cifra mensaje y MAC

Hoy se prefiere un modo de **cifrado autenticado (AEAD)** que lo hace todo a la vez: [AES-GCM](https://en.wikipedia.org/wiki/Galois/Counter_Mode) (en la imagen) o ChaCha20-Poly1305

![bg right w:100%](images/simetrica/GCM.svg)

> MAC: Message Authentication Code
> https://en.wikipedia.org/wiki/Authenticated_encryption

## Encrypt-then-MAC (EtM)
<!-- _class: two-columns -->

![center](images/hashes/Authenticated_Encryption_EtM.png)

- Usado en IPSec, y como extensión en TLS 1.2 y SSH
- Se usan dos claves independientes: una para cifrar y otra para el MAC
- Es la combinación recomendada: se comprueba el MAC antes de descifrar

## Encrypt-and-MAC (E&M)
<!-- _class: two-columns -->

![center](images/hashes/Authenticated_Encryption_EaM.png)

- Usado en el SSH clásico (hoy SSH prefiere AEAD o modos EtM)
- El MAC del texto en claro puede filtrar información sobre el mensaje: es la combinación más débil

## MAC-then-Encrypt (MtE)
<!-- _class: two-columns -->

![MAC-then-Encrypt](images/hashes/Authenticated_Encryption_MtE.png)

- Usado en TLS hasta la versión 1.2 con CBC. TLS 1.3 solo permite AEAD
- Vulnerable a ataques de *padding oracle* (Lucky13, POODLE): [Padding oracle attack](https://en.wikipedia.org/wiki/Padding_oracle_attack)

## Árbol de Merkle

![bg right:45% w:95%](images/hashes/Hash_Tree.svg)

Si un archivo grande cambia a menudo y hay que calcular su hash cada vez, llevará mucho tiempo

Solución: dividirlo en bloques, calcular el hash de cada bloque y agruparlos por parejas en un árbol hasta llegar a un único hash, la **raíz**

- Si cambia un bloque, solo hay que recalcular los hashes de su rama
- Para demostrar que un bloque forma parte del conjunto basta con $\log_2(n)$ hashes

Permite firmar bases de datos, discos... de forma eficiente

<!--
Ralph Merkle, 1979. Los árboles de Merkle se usan en Git, en sistemas de ficheros (ZFS, Btrfs), en las descargas P2P (BitTorrent), en Certificate Transparency (tema 7), en las firmas post-cuánticas basadas en hash como SLH-DSA (tema 10) y en Bitcoin para resumir las transacciones de cada bloque (anexo A3)
-->

## Blockchain

![w:27em center](images/blockchain/bc-transactions.png)

Tenemos todo un [tema para hablar de blockchain](A3-blockchain.html)

## Cálculo de similitud: hashes perceptuales y *fuzzy hashing*
<!-- _class: with-warning -->

**Hashes perceptuales** de imágenes (dHash o *difference hash*, pHash, wHash...): crean "huellas digitales" de las imágenes que pueden usarse para comprobar su similitud

**Fuzzy hashing** de archivos (ssdeep, TLSH): en análisis forense, encuentran archivos parecidos (versiones de un documento, variantes de un malware)

![right:40% h:100% bg](images/hashes/dhash.png)

Esto no es un hash criptográfico: buscamos justo lo contrario del efecto avalancha


> https://www.hackerfactor.com/blog/index.php?/archives/529-Kind-of-Like-That.html
> https://www.researchgate.net/figure/Similar-images-have-similar-robust-block-based-hashes-The-mid-column-shows-a_fig1_338824771
> https://fullstackml.com/wavelet-image-hash-in-python-3504fdd282b5
> https://ssdeep-project.github.io/ssdeep/

# Aplicación: cadena de custodia
<!--
_class: lead
header: 'Cadena de custodia'
-->

## Evidencia digital

Conjunto de datos en formato digital que pueden utilizarse en un tribunal para esclarecer los hechos de un delito: archivos, metadatos, logs de actividad, conexiones de tráfico en la red, discos duros, memorias USB....

Características:

- **Contextuales**: tienen que ser interpretados en su contexto. Ejemplo ¿Qué significa "fecha de creación de un archivo"? ¿Creación inicial o día de copia en el PC en el que se encuentra?
- **Manipulables**: pueden ser alteradas, dañadas o eliminadas con facilidad y a distancia
- **Volátiles**: pueden eliminarse tanto automáticamente (cachés) como manualmente con el paso del tiempo

> https://universidadeuropea.com/blog/evidencia-digital/

---

Cuando se investiga un crimen... ¿cómo se protegen las evidencias digitales contra modificaciones?

![center w:25em](images/hashes/analisis-forense-digital-ealde.jpg)

## Adquisición de evidencias digitales

![bg left h:100%](images/hashes/dossier.png)

Objetivo:


- **Licitud**: obtenida de forma que no vulneren ningún derecho fundamental
- **Autenticidad**: disolver cualquier duda respecto a su veracidad.
- **Integridad**: la prueba no ha sido manipulada, modificada o alterada desde el momento de la obtención hasta su aportación en un juicio: **cadena de custodia**

> https://ciberpatrulla.com/evidencia-digital/

## Metodología

- Comprobación de la legitimación para obtener la evidencia
- Planificación del proceso, incluidas alternativas
- Captura y explicación de todas las acciones, acompañándose de fotografías, imágenes, capturas de pantalla, declaración de testigos...
- Cálculo del valor de hash (SHA-256; algunas herramientas calculan además MD5 o SHA-1 por compatibilidad)
- Validación por tercero del valor de hash: notario, firma digital, tercera parte de confianza...

> [ISO/IEC 27037:2012: Guidelines for identification, collection, acquisition and preservation of digital evidence](https://www.iso.org/standard/44381.html)
> UNE 71506:2013: Metodología para el análisis forense de las evidencias electrónicas

## Inicio de una cadena de custodia

- Valor de hash en un acta notarial
- Valor de hash en un informe que se presenta en juzgado
- Valor de hash en una tercera parte de confianza. Ejemplo: eGarante
- Firma digital con fecha

Cuando llegue el juicio (o una investigación paralela) las evidencias digitales tienen que tener el mismo valor de hash que el inicial, lo que demuestra que la prueba no ha sido modificada

![bg right w:90%](images/hashes/chainofcustody-form.png)

## Cadena de custodia en blockchain

![center w:17em](images/blockchain/Blockchain-enabled-Digital-Chain-of-Custody.png)

> https://www.researchgate.net/publication/338443914_A_Survey_on_the_Internet_of_Things_IoT_Forensics_Challenges_Approaches_and_Open_Issues


## Preguntas...

- ¿Es válida la cadena de custodia si no se publica el hash?
- Si el valor de hash no es el mismo... ¿se ha invalidado la prueba?
- MD5... ¿es válido como valor de hash para el inicio de una cadena de custodia?

# Resumen y referencias
<!--
_class: lead
header: ''
-->

## Resumen

- Las funciones de hash reducen un mensaje de cualquier tamaño (pocos bits o gigas de información) en un conjunto de pocos bytes
- Resistencia a preimagen, segunda preimagen y colisión (esta última, solo $b/2$ bits por la paradoja del cumpleaños)
- SHA-2 (SHA-256 o SHA-512) es el más usado; SHA-3 es la alternativa. Debe evitarse MD5 o SHA-1
- Usos:
    - Firma digital: se firma con la clave privada el hash de un mensaje, para probar autoría e integridad
    - Contraseñas: con sal y funciones lentas (Argon2id, bcrypt...)
    - HMAC (integridad frente a atacantes, con clave)
    - Bitcoin
    - Cadena de custodia

## Referencias

- [Secure Hash Standard (SHS)](https://doi.org/10.6028/NIST.FIPS.180-4), NIST FIPS 180-4, 2015
- [SHA-3 Standard](https://doi.org/10.6028/NIST.FIPS.202), NIST FIPS 202, 2015
- [HMAC: Keyed-Hashing for Message Authentication](https://www.rfc-editor.org/rfc/rfc2104), RFC 2104, 1997
- [Password Storage Cheat Sheet](https://cheatsheetseries.owasp.org/cheatsheets/Password_Storage_Cheat_Sheet.html), OWASP
- [SHAttered](https://shattered.io/): primera colisión de SHA-1, 2017
- [Hashing Algorithms and Security - Computerphile](https://www.youtube.com/watch?v=b4b8ktEV4Bg)
- [The State of Hashing Algorithms — The Why, The How, and The Future](https://medium.com/@rauljordan/the-state-of-hashing-algorithms-the-why-the-how-and-the-future-b21d5c0440de)

---

Ejercicios:

- [Hashes](https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/06/Hashes.ipynb)

# ¡Gracias!
<!-- _class: last-slide -->
