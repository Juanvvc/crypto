---
marp: true
title: Criptografía - Protocolo TLS
author: Juan Vera
keywords: criptografía,protocolos,tls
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

# Protocolo TLS
<!-- _class: first-slide -->

Juan Vera del Campo - <juan.vera@professor.universidadviu.com>

# Transport Layer Security
<!-- _class: lead -->

## Transport Layer Security

Seguridad de la capa de transporte (en inglés: *Transport Layer Security* o TLS) y su antecesor *Secure Sockets Layer* (SSL) son protocolos criptográficos que proporcionan:
- **Autenticación** mediante certificados. Es decir: criptografía asimétrica.
- Gestión de claves. Es decir: protocolo Diffie-Hellman o encapsulación de clave
- **Confidencialidad** de las comunicaciones. Es decir: criptografía simétrica
- **Integridad** de las comunicaciones

![bg right:30% w:80%](images/pki/tls-versiones.png)


>  [The Transport Layer Security (TLS) Protocol Version 1.3, RFC8446 2018](https://tools.ietf.org/html/rfc8446)

<!--
El antecesor de TLS es SSL, que era igual en la práctica pero con colecciones de cifrado y gestión ligeramente diferente. Aunque el protocolo que usamos es TLS, aún es común referirnos a este protocolo como SSL.
-->

---
<!-- _class: with-warning -->

**TLS es el protocolo utilizado en casi cualquier conexión segura a Internet**

![w:35em](images/pki/tls-candado.png)

- La "s" de "https" es para pedir que se use TLS
- El "candado" de los navegadores indica que se está usando TLS (Chrome lo cambió en 2023 por un icono de ajustes, pero el significado es el mismo)
- Si pulsas en el candado verás las propiedades de esta conexión TLS

En la web actual, deberemos desconfiar de cualquier página o servicio que no tenga candado. Es decir, que no use TLS

---

![](images/pki/tls-layers.svg)

> https://hpbn.co/transport-layer-security-tls/

<!--
TLS se pone entre TCP y HTTP, como una capa adicional: ni TCP ni HTTP "saben" que está ahí.

Es decir, las peticiones son peticiones HTTP estándar, que viajan sobre TCP estándar. Pero entre medias estas peticiones crean una sesión inicial y se cifran.

Excepción: HTTP/3 no usa TCP sino QUIC, sobre UDP. QUIC integra TLS 1.3 dentro del propio protocolo de transporte
-->

## Propiedades de seguridad

Funcionalmente equivalente a un socket TCP aportándole:

- Autenticidad: Clave pública
    - autenticación mutua: cliente y servidor tienen certificado
    - autenticación de servidor: solo el servidor tiene un certificado
- integridad: HMAC (TLS 1.2) o cifrado autenticado AEAD como AES-GCM o ChaCha20-Poly1305 (TLS 1.3)
- confidencialidad:
    - acuerdo de claves
    - cifrado simétrico

<!--
A veces no da tiempo a ver qué es MAC/HMAC en este curso: es un hash calculado con una clave simétrica que asegura que un mensaje no ha cambiado durante la transmisión, y que lo ha generado alguien que conoce la clave. La idea es similar a una firma digital, pero las implicaciones tanto legales como operativas son diferentes: como emisor y receptor comparten la clave, no garantiza el no repudio, pero es mucho más rápido.

Los modos AEAD (Authenticated Encryption with Associated Data) cifran y calculan el código de autenticación a la vez
-->

## Fases de establecimiento de una sesión TLS

1. **Autenticación** mutua (raro) o solo de servidor (habitual) mediante intercambio de certificados
1. **Acuerdo** de los parámetros de seguridad y protocolos que se usarán en la comunicación
1. **Establecimiento de clave compartida** con criptografía asimétrica. Opciones:
    - Diffie-Hellman
    - Encapsulación de clave (RSA en TLS 1.2, ML-KEM en el modo híbrido post-cuántico)
1. **Cifrado simétrico** de la comunicación AES/ChaCha con la clave establecida

Veremos estos pasos uno a uno

<!--
Nota: este es un orden conceptual para explicar las piezas, no el orden real de los mensajes. En la práctica, primero se negocian los parámetros (ClientHello / ServerHello). En TLS 1.3, el acuerdo de claves va en el propio ClientHello, y la autenticación del servidor (certificado y firma) llega después, ya cifrada
-->

## Fases en TLS 1.2 y TLS 1.3

![center](images/pki/tlsv2v3.png)

> https://www.a10networks.com/glossary/key-differences-between-tls-1-2-and-tls-1-3/
> https://www.cloudflare.com/learning/ssl/why-use-tls-1.3/

## (1) Autenticación

TLS tiene dos modos para garantizar la autenticación de las partes:

- **Autenticación mutua**: cliente y servidor tienen certificado. El cliente sabe que está hablando con su banco, y el banco que está hablando con su cliente.
- **Autenticación de servidor**: solo el servidor tiene un certificado. El cliente sabe que está hablando con el banco, pero **el banco no sabe nada del cliente**

Utilizar TLS solo con autenticación de servidor es lo más habitual en Internet

## Autenticación: gestión de la identidad

- **Servidor**: certificado y clave privada
- **Cliente**:
    - sin autenticación de cliente: anónimo, usuario y contraseña, etc.
    - con autenticación de cliente: fichero PKCS #12, o accediendo a un HSM en forma de SmartCard o de token USB vía librería PKCS #11

![bg left:50%](images/auth/identities.png)

---

Lo más habitual en Internet es utilizar TLS con solo autenticación de servidor

**Las páginas web tienen que autenticar al visitante**

- Usuario y contraseñas
- Sistemas Cl@ve, firma electrónica en momentos puntuales, 2FA...

Más información en [la sesión de autenticación](11-autenticacion.html)



## (2) Acuerdos de los parámetros de la conexión

Los clientes cuando se conectan acuerdan utilizar la versión más moderna que soporten ambos extremos:

- SSL 2.0/3.0: obsoletos
- TLS 1.0/1.1: retirados de los navegadores en 2020 y declarados obsoletos en 2021 ([RFC 8996](https://www.rfc-editor.org/rfc/rfc8996))
- TLS 1.2: aceptable si se configura bien
- TLS 1.3: publicada en 2018, **versión recomendada**; fuerza a utilizar DHE/ECDHE (o claves precompartidas) para acuerdo de claves

<!--
Poder escoger los parámetros de conexión es un arma de doble filo: en el pasado, algunos atacantes forzaban a los clientes a utilizar versiones antiguas y débiles de los protocolos (POODLE, FREAK, Logjam...)

Los servidores pueden exigir a sus clientes utilizar solo versiones actualizadas de todos los protocolos
-->

---

![center w:20em](https://upload.wikimedia.org/wikipedia/commons/d/d3/Full_TLS_1.2_Handshake.svg)

> Fuente: wikipedia
> Detalles de los datos intercambiados, byte a byte: https://tls12.xargs.org/

## Cipher Suites

Combinaciones de algoritmos que describen la conexión.

En TLS 1.2 se identifican con la cadena `TLS_KEA_SIGN_WITH_CIPHER_HASH`. Ejemplo: `TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256`

Componente|Contenido
--|--
KEA|Algoritmo de acuerdo de claves
SIGN|Algoritmo de firma
CIPHER|Algoritmo de cifrado simétrico (y modo)
HASH|Algoritmo de hash

En TLS 1.3 la cadena solo indica cifrado y hash: `TLS_CIPHER_HASH`. Ejemplo: `TLS_AES_128_GCM_SHA256`. El acuerdo de claves y la firma se negocian por separado


## Algoritmos en TLS v1.3

Según el [RFC 8446](https://www.rfc-editor.org/rfc/rfc8446#section-9.1):

- Cipher suites de obligada implementación (*MUST*): `TLS_AES_128_GCM_SHA256`
- Recomendados (*SHOULD*): `TLS_AES_256_GCM_SHA384`, `TLS_CHACHA20_POLY1305_SHA256`
- Acuerdo de claves: secp256r1 (*MUST*), X25519 (*SHOULD*)
- Firmas: ECDSA con P-256 y RSA-PSS (*MUST*)

Ya se usa también el acuerdo híbrido post-cuántico `X25519MLKEM768`, por defecto en Chrome, Firefox y Cloudflare. Ver [Criptografía post-cuántica](10-postcuantica.html)

---

- claves de sesión establecidas por acuerdo de claves efímero (PFS)
- DH-2048, ECDH-256, X25519: longitudes mínimas para acuerdo de claves
- RSA-2048, ECDSA-256, Ed25519: longitudes mínimas para firma
- desaparecen DSA, SHA-1, SHA-224, 3DES, RC4, el modo CBC, la compresión, la renegociación y el intercambio de claves con RSA estático


---

![center w:30em](images/pki/tls-example1.png)


## (3) Cifrado: establecimiento de la clave de cifrado

Una vez que hemos establecido la identidad de la otra parte, acordamos qué clave AES vamos a utilizar. Opciones:

1. [Elliptic Curve Diffie-Hellman](https://en.wikipedia.org/wiki/Elliptic-curve_Diffie%E2%80%93Hellman), como hemos visto en temas anteriores
1. [Protocolo de encapsulación de clave](https://en.wikipedia.org/wiki/Key_encapsulation_mechanism):
    - "Escojo la clave de cifrado y la envío a la otra parte cifrada con su clave pública"

![bg right:50% w:90%](images/asimetrica/keyencapsulation.png)

<!--
Imagen: https://blog.cloudflare.com/content/images/2022/10/image3.png
-->

## Inicialización (caso general, PFS)

En TLS 1.2, Diffie-Hellman sobre Curvas Elípticas (ECDH) genera el *MasterSecret*, del que se derivan 4 claves y 2 vectores de inicialización (IV):

- clave de cifrado de cliente a servidor (y viceversa)
- IV, para el cifrado de cliente a servidor (y viceversa)
- clave HMAC de cliente a servidor (y viceversa)

En TLS 1.3 las claves se derivan con HKDF y no hay claves HMAC, porque el cifrado AEAD ya protege la integridad

Notas:

- PFS: Perfect Forward Secrecy
- Ephemeral ECDH (ECDHE): se genera un par de claves ECDH nuevo en cada sesión y se borra al terminarla

<!--

Seguridad "a futuro": Perfect Forward Secrecy

Un ataque que revele una clave privada implica que se debe cambiar la clave privada

pero si no se usa _DHE_ o _ECDHE_ el revelado de la clave privada permite el descifrado de tráfico pasado

-->


## Inicialización (caso sin PFS)

Si no se usa ECDH (solo en TLS 1.2 y anteriores), el cliente escoge un *PreMasterSecret* y lo envía al servidor cifrado con la clave pública RSA del servidor:

$E_{PK_{servidor}}(PreMasterSecret)$

En este caso (no-PFS) una revelación de la clave privada del servidor en cualquier momento permite descifrar el tráfico futuro y también el tráfico pasado que alguien haya grabado

TLS 1.3 eliminó este modo

## Ejemplo

```
$ curl -v https://www.google.com -o salida

* Connected to www.google.com (142.250.200.100) port 443 (#0)
* ALPN, offering h2
* ALPN, offering http/1.1
* successfully set certificate verify locations:
*  CAfile: /etc/ssl/certs/ca-certificates.crt
*  CApath: /etc/ssl/certs
} [5 bytes data]
* TLSv1.3 (OUT), TLS handshake, Client hello (1):
} [512 bytes data]
* TLSv1.3 (IN), TLS handshake, Server hello (2):
{ [122 bytes data]
* TLSv1.3 (IN), TLS handshake, Encrypted Extensions (8):
{ [15 bytes data]
* TLSv1.3 (IN), TLS handshake, Certificate (11):
{ [3813 bytes data]
* TLSv1.3 (IN), TLS handshake, CERT verify (15):
{ [80 bytes data]
* TLSv1.3 (IN), TLS handshake, Finished (20):
{ [52 bytes data]
* TLSv1.3 (OUT), TLS change cipher, Change cipher spec (1):
} [1 bytes data]
* TLSv1.3 (OUT), TLS handshake, Finished (20):
} [52 bytes data]
* SSL connection using TLSv1.3 / TLS_AES_256_GCM_SHA384
* ALPN, server accepted to use h2
* Server certificate:
*  subject: CN=www.google.com
*  start date: May 19 08:43:37 2025 GMT
*  expire date: Aug 11 08:43:36 2025 GMT
*  subjectAltName: host "www.google.com" matched cert's "www.google.com"
*  issuer: C=US; O=Google Trust Services; CN=WR2
*  SSL certificate verify ok.
* Using HTTP2, server supports multi-use
```

## Transporte

los datos se fragmentan en bloques de hasta 16 kB

cada bloque está protegido por algoritmos simétricos acordados durante la inicialización y las claves e IVs derivados del MasterSecret...

y por un número de secuencia


# Seguridad

- Algoritmos: TLS hasta la versión v1.2 permite configurar algoritmos (cipher suites) que actualmente son obsoletos
- Protocolo: versiones antiguas, ataques de degradación a versiones antiguas, fallos en la renegociación…
- Implementaciones: limitación de parámetros, uso de PRNG de baja calidad, errores de programación (Heartbleed)
- Condiciones de uso: gestión del servidor (o el cliente)


## Seguridad: Algoritmos

TLS hasta la versión v1.2 permite configurar algoritmos obsoletos (v1.3 lo impide, pero aún quedan sistemas que no lo soportan)

Cliente y servidor negocian la mejor versión y cipher suite que soporten ambos. Un atacante en medio puede manipular la negociación para forzar una versión o un cipher suite obsoleto: ataques de degradación (*downgrade*) como POODLE, FREAK o Logjam. TLS 1.3 incluye protección contra la degradación

## Seguridad: Algoritmos (TLS v1.3)

En la versión v1.3 se ha eliminado cualquier algoritmo que resulte en un cipher-suite inseguro, facilitando la configuración segura de los servidores

Eliminados NULL, ANON, sin acuerdo de claves, con acuerdo de claves no efímero, SHA-1, 3DES, RC4, CBC, DSS (DSA)

Se debe vigilar que RSA y DHE sean de 2048 bit o más, y que ECDSA y ECDH usen P-256, P-384, P-521, Curve25519 ó Curve448


## Seguridad: condiciones de uso

- Las claves privadas están protegidas directamente por el S.O. (permisos de archivo) o por un HSM
- Los certificados deben recrearse frecuentemente: el CA/B Forum reduce su duración máxima a 200 días en 2026, 100 días en 2027 y 47 días en 2029
    - Automatización del proceso
- Let's Encrypt para proteger nuestras webs

## Let's encrypt

[![center](images/pki/letsencrypt.png)](https://letsencrypt.org/)

Hasta 2015, los certificados de las webs tenían que comprarse a VeriSign o similares.

En 2014, el ISRG (con apoyo de la EFF, Mozilla y otros) anunció Let's Encrypt, que empezó a funcionar en 2015-2016 y democratizó la seguridad en Internet: todos los servidores públicos deben poder usar HTTPS sin tener que pagar a nadie

"Desventajas":

- Solo válido para dominios públicos, no es válido para certificados de personas. Para sistemas de la intranet, solo si usan un dominio público y el reto DNS
- hay que renovarlos cada 3 meses (y cada vez será más a menudo), aunque el proceso puede automatizarse: <https://certbot.eff.org/instructions>

---

Paso 1 y 2:

- Tu agente (por ejemplo, certbot) crea una cuenta en Let's Encrypt con un par de claves propio: la clave de cuenta ACME
- Let's Encrypt te pide que pongas un *nonce* en un lugar determinado por ellos de tu web (reto HTTP-01) o en tu DNS (reto DNS-01), y que lo firmes con la clave privada de la cuenta

![center](images/pki/letsencrypt-nonce.png)

> https://letsencrypt.org/how-it-works/


---

Paso 3:

- Let's Encrypt visita la página que espera encontrar. Si el *nonce* y la firma son correctos, autoriza a la cuenta para ese dominio. Después, la cuenta envía la petición de certificado (CSR) con la clave pública del servidor web, y Let's Encrypt emite el certificado

![center](images/pki/letsencrypt-challenge.png)

> https://letsencrypt.org/how-it-works/

# Prácticas
<!-- _class: lead -->

## Creación de una CA

![center](https://upload.wikimedia.org/wikipedia/commons/d/d1/Chain_of_trust.svg)

> https://es.wikipedia.org/wiki/Cadena_de_confianza

<!--
La clave privada de una TTP es muy delicada: se protege en grandes edificios con una enorme seguridad física, en PCs desconectados de Internet y dentro de cajas fuertes.

Por eso los certificados de usuarios no suelen estar firmados por una TTP final (llamada "Root CA") sino por otras terceras partes intermedias con capacidad para firmar certificados de usuarios. El certificado de estos intermediarios sí que está firmado por la Autoridad raíz
-->


## Creación de CA

Simplificado de https://jamielinux.com/docs/openssl-certificate-authority/create-the-root-pair.html

```bash
mkdir -p private certs csr
# Genera clave privada para la CA
openssl genrsa -aes256 -out private/ca.key.pem 4096
# Genera certificado público para la CA
openssl req -key private/ca.key.pem -new -x509 -days 7300 -sha256 -out certs/ca.cert.pem
# Muestra el certificado por pantalla
openssl x509 -noout -text -in certs/ca.cert.pem
```

## Creación de nuevo certificado de usuario

Esto lo ejecuta cualquiera en su casa:

```bash
# Genera par de claves para www.example.com
openssl genrsa -out private/www.example.com.key.pem 2048
# Genera par de claves para www.example.com, protegido por contraseña
# openssl genrsa -aes256 -out private/www.example.com.key.pem 2048

# Genera petición de firmado. Esta es la petición que le enviamos a la CA
# Los navegadores exigen que el nombre del servidor esté en subjectAltName
openssl req -key private/www.example.com.key.pem -new -sha256 \
    -subj "/CN=www.example.com" -addext "subjectAltName=DNS:www.example.com" \
    -out csr/www.example.com.csr.pem
```

- Guardamos: `private/www.example.com.key.pem` Este archivo incluye nuestras claves pública y privada
- Enviamos a CA: `csr/www.example.com.csr.pem` Este archivo incluye nuestra clave pública

---

Una CA obtiene el archivo `csr`, comprueba nuestra identidad de alguna manera (presencial, DNI, DNS...) y ejecuta:

```bash
# La CA firma la petición y devuelve el certificado
openssl x509 -req -in csr/www.example.com.csr.pem \
    -CA certs/ca.cert.pem -CAkey private/ca.key.pem -CAcreateserial \
    -copy_extensions copy -days 365 -sha256 -out certs/www.example.com.cert.pem
openssl x509 -noout -text -in certs/www.example.com.cert.pem
```

- Guardamos: `certs/www.example.com.cert.pem` Este archivo incluye nuestra clave pública y es lo que podemos darle a cualquier persona

# Conclusiones
<!-- _class: lead -->

## Resumen

- TLS es el protocolo "que lo combina todo": confidencialidad, autenticación, acuerdo de claves, integridad...
- Se basa en que existe un sistema de PKI funcional en Internet
- La seguridad de Internet está basada en la confianza que tenemos en la distribución de certificados, es decir, en la distribución de claves públicas de los servidores

## Referencias

- [Transport Layer Security, TLS 1.2 and 1.3 (Explained by Example)](https://www.youtube.com/watch?v=AlE5X1NlHgg)
- [SSL/TLS handshake Protocol](https://www.youtube.com/watch?v=sEkw8ZcxtFk)
- [What is TLS (Transport Layer Security)?](https://www.cloudflare.com/learning/ssl/transport-layer-security-tls/)
- [Seguridad en el protocolo SSL-TLS. Ataques criptoanaliticos modernos](https://github.com/mindcrypt/libros/blob/master/Book_Seguridad_en_el_protocolo_SSL_TLS_Ataques_criptoanaliticos_modernos.%20Dr%20Alfonso%20Munoz%20mindcrypt%20-%2019102023.pdf)  Dr. Alfonso Muñoz, 2023
- [A modern overview of SSL/TLS - TLS 1.2](https://www.paolotagliaferri.com/an-overview-of-ssl-tls-secure-sockets-layer-transport-layer-security-tls-1-2/). Hay una segunda parte en la que se habla de TLS 1.3

# ¡Gracias!
<!-- _class: last-slide -->