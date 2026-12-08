---
marp: true
title: Criptografía - Firma digital
author: Juan Vera
keywords: criptografía,hash,sha256,integridad,firma digital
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



# Hash y firma Digital
<!-- _class: first-slide -->

Juan Vera del Campo - <juan.vera@professor.universidadviu.com>

# Como decíamos ayer...
<!-- _class: with-info -->

- **Confidencialidad**: AES/ChaCha20 + D-H
- **Autenticidad**: firma digital
- **No repudio**: firma digital
- **Integridad**: firma digital

Firma digital = cifrado asimétrico de un valor de hash (simplificando: veremos que solo es exacto para RSA)

<!--
Hasta ahora hemos visto cómo ofrecer confidencialidad.
La firma digital nos permite ofrecer el resto de servicios,
pero para poder hacer firma digital tenemos que conocer qué son
las funciones de hash
-->

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Funciones de hash](#4)
1. [Firma digital: ¿qué es?](#10)
1. [Firma digital: en la realidad](#21)
1. [Firma digital: punto de vista legal](#32)
1. [Resumen](#42)

# Funciones de hash
<!-- _class: lead -->

## Funciones de hash criptográficas
<!-- _class: with-info -->

Funciones hash criptográficas son aquellas que:

- Son funciones resumen: comprimen la entrada a una salida de menor longitud
- **Propiedades adicionales**:
    - Son fáciles y rápidas de calcular
    - Dado un resumen, no es posible calcular el mensaje original
    - No es factible encontrar dos mensajes con el mismo resumen

Fíjate: a partir de un hash no se puede recuperar el documento de entrada (no puede deshacerse), y no depende de una clave criptográfica

> https://en.wikipedia.org/wiki/Cryptographic_hash_function


## Ejemplos de valores de hash

![center w:25em](https://upload.wikimedia.org/wikipedia/commons/2/2b/Cryptographic_Hash_Function.svg)

<!--
Ejemplos de valores de hash:

- el primero "resume" un texto "Fox" en otro más largo: la función de hash siempre tiene la misma longitud, incluso si el texto es corto: SHA-256 siempre dará un resumen de 256 bits sea como sea el texto de entrada.
- Los demás son variaciones del mismo texto de entrada. Fíjate: pequeñas variaciones dan un hash diferente a simple vista

¿Qué tenemos que cambiar en "The red fox jumps over the blue dog" para que tenga el mismo hash? Es decir, para que el hash no detecte el cambio. Ya que el texto es mayor de 256 bits, sabemos seguro que habrá otro texto que tendrá el mismo resumen. Pero lo único que podemos hacer es ¡probar cambios uno tras otro hasta tener suerte!
-->

## Requisitos formales de una función de hash criptográfica

- Que sea **rápida** de calcular (excepto en el hash de contraseñas, que debe ser lento a propósito)

- **Resistencia a la preimagen**: dado un hash, encontrar el mensaje exacto que tiene ese hash tiene que ser difícil. Son funciones en un solo sentido
- **Resistencia a la segunda preimagen**: dado un mensaje, encontrar otro mensaje diferente con el mismo hash tiene que ser difícil. Es la propiedad que protege las firmas digitales
- **Resistencia a la colisión**: encontrar dos mensajes diferentes cualesquiera con el mismo hash tiene que ser difícil
- **Sensibilidad** / efecto avalancha: un cambio mínimo en el mensaje produce un valor hash completamente diferente

La única forma de encontrar preimágenes o colisiones tiene que ser la fuerza bruta

> https://en.wikipedia.org/wiki/Cryptographic_hash_function#Properties

## Ejemplos de funciones de hash


- MD5: utilizado mucho tiempo. No es resistente a colisión desde 2004, y en 2008 [se usó para crear una CA falsa](https://www.win.tue.nl/hashclash/rogue-ca/). Es decir, está roto y **no hay que usarlo**
- SHA-1: 160 bits. [En la actualidad se considera roto](https://empresas.blogthinkbig.com/nuevo-ataque-sha-1-explicacion/): primera colisión en 2017 ([SHAttered](https://shattered.io/)), colisión de prefijo elegido en 2020. El NIST lo retira en 2030
- SHA-2: longitudes de 224, 256, 384 y 512 bits. Los más conocidos son **SHA-256 y SHA-512**.
- SHA-3: longitudes entre 224 y 512 bits.

Los hashes recomendados en la actualidad son el SHA-2 (cualquiera de sus variantes) y el SHA-3

---
<!-- _class: with-warning -->

Ejemplos de valores de hash MD5, SHA256 y SHA512 de una versión antigua de esta presentación:

```
> md5sum firmadigital.md
c99fe5e1ec0f637d77dddb32b1679c21  firmadigital.md

> sha256sum firmadigital.md
06efc998ac8ad6867b4f1a9ee94d903503c0c52e6f1184a9561000eb303844ec  firmadigital.md

> sha512sum firmadigital.md
64b378a66da3714e723ac8469525ac7b460d7ad7ff348b9453d177907a14fd4a
445a11c07206b7df599bcf3ec70475a6e89b4bbfe605c928c36494ff1a31311d  firmadigital.md
```

Si calculas los valores de hash del archivo, verás que no coinciden. Eso es porque no se puede calcular el hash de un archivo, meter el hash en el propio archivo, volver a calcular el hash ¡y que dé lo mismo! Recuerda: cualquier cambio (como por ejemplo meter el hash) cambia totalmente el hash

# Firma digital: ¿qué es?
<!-- _class: lead -->

## Firma digital

Podemos proteger la **integridad, no-repudio y autenticidad de un mensaje** mediante una combinación de hash y cifrado asimétrico

- Bob tiene un documento que quiere firmar
- Bob tiene también una clave pública y otra privada
- Alice conoce la clave pública de Bob

## Esquema de firma electrónica

![w:20em center](images/asimetrica/IMG_0055.PNG)

- Solo Bob puede cifrar con su clave $K_{priv}$ y cualquiera puede descifrar con $K_{pub}$
- Pero si pueden descifrar el mensaje, **todos saben que el mensaje solo puede haberlo enviado Bob: autenticación**

---

Problema: los documentos a firmar pueden ser muy grandes

* Los algoritmos como RSA solo cifran **números enteros** de una longitud igual a la clave. Por ejemplo, 4096 bits.
* Bob podría dividir el documento en bloques de 4096 bits, pero eso no es eficiente
* Solución: **hash cifrado con la clave privada**
    - Bob calcula el hash SHA-512 de su documento de 10MB. El hash tiene 512 bits (64 bytes)
    - Bob cifra el hash con su clave privada
    - Cualquier persona (eso incluye a Alice) puede conocer la clave pública de Bob y descifrar el hash
    - Si se encuentra un documento con un hash firmado por una clave pública, cualquier persona puede verificar que el autor del documento es el poseedor de la clave privada.

> https://cryptobook.nakov.com/digital-signatures/rsa-signatures

## Firma digital
<!-- _class: with-success -->

Cifrando **el hash de un mensaje** con nuestra clave privada, aseguramos que ese mensaje lo hemos enviado nosotros y cualquiera puede verificarlo

![center w:10em](https://upload.wikimedia.org/wikipedia/commons/7/78/Private_key_signing.svg)

Firma digital de un mensaje = cifrado del hash de un mensaje con mi clave privada


## Firma digital

Solución: cifrar solo el hash del mensaje

En firma digital se cifra el hash del mensaje con nuestra clave privada

$$
Firma_{Bob}(document) = E_{RSA}(K_{priv}^{Bob}, hash(document))
$$

$$
Verificación(document, Firma_{Bob}) = (D_{RSA}(K_{pub}^{Bob}, Firma_{Bob}) =^? hash(document))
$$

## Cuidado: "cifrar el hash" es una simplificación
<!-- _class: with-warning -->

"Firma = cifrar el hash con la clave privada" es una buena intuición, pero solo describe (simplificando) a RSA:

- **RSA real** no cifra el hash tal cual: le añade un relleno (*padding*) estándar, PKCS#1 v1.5 o PSS. Sin relleno, la firma es insegura
- **ECDSA y EdDSA** (curvas elípticas) no cifran nada: calculan la firma con una operación matemática diferente que combina el hash, la clave privada y un número aleatorio
- **ML-DSA y SLH-DSA** (post-cuánticas, ver [Criptografía post-cuántica](10-postcuantica.html)) tampoco cifran: se basan en retículos y en funciones de hash

Lo que sí comparten todas: **firmar** necesita la clave privada, **verificar** solo la clave pública, y se firma el hash del documento, no el documento entero

<!--
En este tema seguimos usando la intuición de "cifrar el hash" porque es la más fácil de entender, pero recuerda que en la mayoría de los algoritmos de firma modernos no hay ningún cifrado
-->

## Proceso de firma
<!-- _class: two-columns -->

<!--
Fíjate: en las diapositivas anteriores firmaba Bob, y a partir de aquí firma Alice. El proceso es el mismo
-->

- Para firmar (Alice)
    - Alice calcula el hash de un documento
    - Alice cifra con su clave privada el hash del documento: la firma de Alice del documento
<!-- -->
- Para verificar la firma (Bob)
    - Bob obtiene la clave pública de Alice
    - Bob calcula el hash del documento
    - Bob descifra la firma de Alice usando la clave pública de Alice
    - Compara que los dos hashes coinciden

---

- Alice (firma con su clave privada)
    - Tiene un documento `doc` que quiere firmar
    - Tiene un par de claves `(alice_pub, alice_priv)`
    - `firma = cifrado_RSA(hash_SHA256(doc), alice_priv)`
    - Envía a Bob el documento y la firma `(doc, firma)`
- Bob (verifica con la clave pública de Alice):
    - Obtiene de Alice el documento y la firma `(doc_recibido, firma)`
    - Sabe la clave pública de Alice `alice_pub`
    - Calcula `hash_doc_recibido = hash_SHA256(doc_recibido)`
    - `firma_descifrada = descifrado_RSA(firma, alice_pub)`
    - Verifica `hash_doc_recibido === firma_descifrada`
    
---

![center](images/firma/signature-sign-verify.png)

> https://cryptobook.nakov.com/digital-signatures

## Más cosas que Bob tiene que comprobar

- **La fecha de firma**: no basta con que la escriba Alice, debe certificarla un tercero de confianza (sello de tiempo, lo veremos más adelante)
- Que la clave pública de Alice **es realmente de Alice**
- Que la clave pública de Alice **era válida en el momento de la firma**
- Opcional: que la clave pública de Alice sigue siendo válida ahora

Todo este proceso se estandariza con [PKCS#7](https://en.wikipedia.org/wiki/PKCS_7) / CMS (RFC 5652)

# Firma digital: en la realidad
<!-- _class: lead -->

## ¿Dónde están las firmas?

![w:25em center](images/firma/formatos-firma.drawio.png)

Las firmas pueden ir (1) en archivos separados; (2) firmas dentro de documento; (3) documento dentro de firma

## Archivos separados: OpenSSL

```bash
#######################
# Alice genera un par de claves
# el archivo alice_priv.pem incluye las dos, pública y privada
openssl genrsa -out alice_priv.pem 2048
# Alice puede extraer la clave pública para distribuirla al mundo
openssl rsa -in alice_priv.pem -outform PEM -pubout -out alice_pub.pem

#######################
# Alice firma archivo.txt
openssl dgst -sha256 -sign alice_priv.pem -out archivo.sig archivo.txt
# Alice envía a Bob: archivo.sig y archivo.txt

########################
# Bob verifica. Necesita alice_pub.pem, archivo.sig y archivo.txt
# (Veremos en otras sesiones cómo obtiene alice_pub.pem)
openssl dgst -sha256 -verify alice_pub.pem -signature archivo.sig archivo.txt
```

## Archivos separados: Debian firma sus imágenes

![](images/hashes/hash-debian.png)

Debian no firma cada imagen: publica un archivo con los hashes de todas (`SHA512SUMS`) y firma solo ese archivo. Firmando un archivo pequeño protege todos los demás

- Ejemplo: <https://danilodellaquila.com/en/blog/how-to-verify-authenticity-of-downloaded-debian-iso-images>
- Archivos: <https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/>

---

(firma del archivo `SHA512SUMS`, *hasheado* y firmado con la clave privada de Debian)

```
-----BEGIN PGP SIGNATURE-----

iQIzBAABCAAdFiEE35ucSeqpKYQyWJ122ofoDWKUvpsFAmBfrDUACgkQ2ofoDWKU
vpsNrRAAh+bSjSbiIXcugkI9faItOdKnwM+JaqGFRrDVK68Qbc/Y5Nv4Z8KmhL/a
7nlzOrwA7dyEWFuwRiyLpoZOnlNLTXLWr8/7UJhJGt//2vJFpoHmBcXKnRFeZHfE
4XXhAq7XA/naPoTHfbuEAFVqZlnWhewBtsvwL3cn/FwyvsujCxEK9LtXl6L7ziK5
Am6LcIB6TJe3shMeUSRmvhF+d/dZ1LTYKwmm4SkCLsp0Z52dg8eRUpbq2uyQpkHM
TdtC0kE4a2u7GmDZD+VIggslfHS2tm3vE9RLfWcobjoF51bvowrPGFGm9tg+ANFt
We+sUDNv+cAUrTq9dfwoDBJueR4IRxAZoEKyl4V4mxtRsawG6w0Uzz66qrq7ROUn
isBz3sGBcNerI6uOUfP/U1mMmDMsjbaVSQCUsM9Pzpt8Y39vHgzMVwTGOkfzgUZJ
Qcf+cqyGDSpin2DjcPlUAKKtGdnnWDPVPskrgSTxzQmV8n+VgEiGRW1y46i5sh4t
dc4ETsKoz2H1JFVJY/t3kAthHCAkW/hhDX4mBM8ZPSdfNZiXNNOZGu673VwLI/bN
pN8+FgezKfD8iZHWZxHk++91Kj8sZVToVI3m8rL5nKvhEKLFNS7XDq2bmKKbtF0t
kKw8HI5Tzv55YG0P4oToeLpE6ajxxZVrCAGJvD6lMiyfftOYU2A=
=KWqY
-----END PGP SIGNATURE-----
```

## Advanced Electronic Signatures: *AdES


- CAdES (CMS Avanzado):
    - Firma implícita: el documento está incluido dentro del archivo de firma. No se puede ver el documento sin aplicaciones especializadas
    - Firma explícita: el documento no está incluido en el archivo de firma
- XAdES (XML Avanzado): firma en formato XML. El documento puede o no incluirse dentro de la firma
- PAdES (PDF Avanzado): firma de archivos PDF. La firma está incluida dentro del documento. Muchos lectores de PDF incluyen un verificador de firmas.
- ASiC: contenedor (un ZIP) que agrupa uno o varios documentos con sus firmas CAdES o XAdES


> [CMS Advanced Electronic Signatures](https://en.wikipedia.org/wiki/CAdES_(computing))
> [The *AdES collection](https://www.codeproject.com/Articles/1256991/The-AdES-Collection-CAdES-XAdES-PAdES-and-ASiC-Imp), información técnica de implementación
> [Formatos de Firma](https://firmaelectronica.gob.es/Home/Ciudadanos/Formatos-Firma.html), portal de administración electrónica del Gobierno de España

## Perfiles

- **CAdES-B**: firma básica: los datos firmados, la firma y el certificado del firmante. Fíjate que NO CONTIENE fechas fiables: como mucho, la hora que dice el propio firmante
- **CAdES-T**: B-Level con token de servidor de tiempo de un Proveedor de Timestamp: la firma existía en un momento del tiempo
- **CAdES-LT**: CAdES-T, más información del estado de los certificados: ¿eran válidos en el momento de firma?
- **CAdES-LTA**: CAdES-LT, con sellos de tiempo de archivo que se renuevan periódicamente, ya que los certificados caducan a los pocos años y los algoritmos se debilitan

Los mismos niveles existen en XAdES y PAdES

## CAdES: AutoFirma
<!-- _class: two-columns -->

![center](images/firma/autofirma.png)

- AutoFirma es un aplicativo del Gobierno de España para firma electrónica
- Permite firmas CAdES (archivos generales), PAdES (PDF) y XAdES (facturas electrónicas)
- Necesitas tener previamente instalado un certificado válido
- Alternativa sin certificado instalado: Cl@ve Firma, que firma con un certificado guardado en la nube de la administración

## PAdES: Firma PDFs en Acrobat

![w:30em center](images/firma/ejemplo-firmado.png)

En Acrobat: All Tools -> Use a certificate -> marca donde quieres que "se vea" la firma

---

Fíjate en el ejemplo:

- La firma puede ser manuscrita y también digital
- La firma digital puede ser visible físicamente en un documento como si fuese una imagen, pero esto es solo "para ayudar a verla"
- La firma manuscrita se suele añadir a todas las páginas de un documento, mientras que la firma digital protege todo el documento, no solo la página donde está
- Modificar el PDF, o imprimirlo, deja sin efecto la firma digital
- ¡Cuidado! Que exista una imagen no quiere decir que el archivo esté correctamente firmado: hay que verificar la firma
- ¡Cuidado! Las firmas digitales están asociadas a certificados (claves públicas) que caducan después de unos años. Que un documento ya no verifique la firma no significa necesariamente que se haya modificado: puede que la firma haya caducado

## ¿Cuándo se realizó una firma? Sello de tiempo

- En el perfil CAdES-T y superiores necesitamos una Autoridad de Sellado de Tiempo (TSA) segura
- Los gobiernos ofrecen estos proveedores y las herramientas los usan automáticamente
- Token de tiempo: "ahora son las 22:15 del día 17 de noviembre de 2024", firmado digitalmente por el proveedor de tiempo
- Se incluye en la firma electrónica de un documento como prueba de que la firma se hizo en ese momento
- El sello de tiempo es una firma realizada con el certificado electrónico de la Autoridad de Sellado. Cuando ese certificado caduca, el sello y, por tanto, la firma dejan de ser válidas: antes de que el certificado de la TSA caduque es necesario **resellar**

> https://administracionelectronica.gob.es/ctt/verPestanaGeneral.htm?idIniciativa=tsa
> https://freetsa.org/index_es.php


# Firma digital: punto de vista legal
<!-- _class: lead -->

## Desde un punto de vista legal...

- Firma: artículos 3.10 (firma electrónica), 3.11 (avanzada) y 3.12 (cualificada)
    - Persona física
    - Autenticación, no repudio, integridad
    - La firma **cualificada** tiene el mismo efecto jurídico que la firma manuscrita (art. 25.2)
- Sello: artículos 3.25 (sello electrónico), 3.26 (avanzado) y 3.27 (cualificado)
    - Persona jurídica
    - Autenticación e integridad


> [Reglamento (UE) 910/2014 del Parlamento Europeo y del Consejo, de 23 de julio de 2014 relativo a la identificación electrónica y los servicios de confianza para las transacciones electrónicas en el mercado interior](https://www.boe.es/doue/2014/257/L00073-00114.pdf) (eIDAS)
> [Reglamento (UE) 2024/1183](https://eur-lex.europa.eu/eli/reg/2024/1183/oj) (eIDAS 2), que lo modifica e introduce la cartera europea de identidad digital

## Propiedades de firmas y sellos avanzados

Requisitos de la firma avanzada (art. 26) y del sello avanzado (art. 36):

- Vinculados de forma única al creador
- Permiten la identificación del creador: **autenticación**
- Creados con datos que el creador puede usar, con un alto nivel de confianza, bajo su control exclusivo
- Vinculados con los datos firmados de modo que cualquier modificación posterior es detectable: **integridad**

![bg right:30% w:100%](https://upload.wikimedia.org/wikipedia/commons/d/dc/RubberStamp_blank.jpg)

## Firma cualificada

Firma electrónica que la ley considera equivalente a la firma manuscrita

¡No tiene por qué ser la mejor!

Caso DNI-e en España: mínima implantación por problemas de usabilidad

Para obtener el certificado cualificado hay que identificarse presencialmente en una oficina de registro o, desde 2021, por videoidentificación

![bg left:40% w:80%](images/firma/DNI-3.jpg)

## Fecha de firma

Además del contenido del documento, es necesario asegurar cuándo se ha realizado la firma digital, y las condiciones en las que se ha hecho:

- La fecha y hora actual, que estará firmada digitalmente por alguien confiable
- Que la firma era válida en el momento del firmado

Veremos más detalles técnicos en el tema de certificados

## ¿Firma en varias páginas?

Observa: una firma digital valida el documento completo, no las páginas separadas

Aún así, es posible mostrar una "prueba de firma digital" en todas las páginas

![bg left](images/firma/varias-paginas.png)

## Usos

La administración admite firmas/sellos electrónicos cualificados, y también firmas avanzadas basadas en certificados cualificados u otros sistemas aceptados, como Cl@ve (Ley 39/2015)

En Europa, asimilables a firma manuscrita o sello de entidad

ojo: firmas no cualificadas **podrían tener también efectos jurídicos**

## Un poco de historia: ROCA

El ataque de factorización ROCA (2017) permite calcular la clave privada RSA a partir de la clave pública, si las claves se generaron con una biblioteca defectuosa de los chips de Infineon

Algunas tarjetas, como el DNIe 3.0 español o el DNI de Estonia, utilizaban esa implementación

En España se suspendieron los certificados de los DNIe afectados, que había que renovar en una comisaría, y [no se aceptó la firma con DNIe durante ese periodo](https://elpais.com/politica/2017/11/09/actualidad/1510217634_470836.html)

![bg right:50% w:100%](images/firma/roca-impact.png)

> https://crocs.fi.muni.cz/public/papers/rsa_ccs17

---

Del anuncio de la vulnerabilidad (https://crocs.fi.muni.cz/public/papers/rsa_ccs17): 

The time complexity and cost for the selected key lengths (Intel E5-2650 v3@3GHz Q2/2014):

- 512 bit RSA keys - 2 CPU hours (the cost of $0.06);
- 1024 bit RSA keys – 97 CPU days (the cost of $40-$80);
- 2048 bit RSA keys – 140.8 CPU years, (the cost of $20,000 - $40,000).

## Certificados electrónicos

- Certificado de firma (art. 3.14): declaración electrónica que vincula los datos de validación de una firma con una persona física y confirma, al menos, su nombre o seudónimo
- Certificado de sello (art. 3.29): declaración electrónica que vincula los datos de validación de un sello con una persona jurídica y confirma el nombre de esa persona
- Certificado de autenticación de sitio web (art. 3.38): declaración que permite autenticar un sitio web y vincula el sitio web con la persona física o jurídica a quien se ha expedido el certificado
- La norma exige que se gestione el ciclo de vida de un certificado. Revocaciones, cambios de estado...

# Resumen
<!-- _class: lead -->

---

- Las funciones de hash reducen un mensaje de cualquier tamaño (pocos bits o gigas de información) en un conjunto de pocos bytes
- SHA-2 (SHA-256 o SHA-512) es el más usado. Debe evitarse MD5 o SHA-1
- Firma digital: operación con la clave privada sobre el hash de un mensaje (en RSA, simplificando, un cifrado), para probar autoría e integridad. Cualquiera puede verificarla con la clave pública
- Firma cualificada: la administración la considera equivalente a la firma manuscrita
- Problema por resolver: ¿cómo publicamos nuestras claves públicas?

# ¡Gracias!
<!-- _class: last-slide -->
