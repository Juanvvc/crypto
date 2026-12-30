---
marp: true
title: Criptografía - PKI
author: Juan Vera
keywords: criptografía,protocolos,ssl,https,tls,pki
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

# TLS y Public Key Infrastructure
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>


## Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Criptografía híbrida](#5)
1. [Gestión de claves públicas](#16)
1. [Resumen y referencias](#44)

## Recordatorio: cifrado asimétrico
<!-- _class: two-columns -->

![center w:25em](images/asimetrica/asimetrica.svg)

- Todo el mundo tiene dos claves: pública y privada
- Confidencialidad: Alice cifra con la clave pública de Bob, Bob descifra con su clave privada
- Autenticación (firma): Alice firma con su clave privada, cualquiera verifica la firma con la clave pública de Alice

<!-- Recordatorio de cómo funciona el cifrado asimétrico:

- Todo el mundo tiene dos claves:
    - una privada, que solo conoce la persona
    - una pública, que se asume que cualquier persona puede conocer
- A partir de la pública no se puede sacar la privada
- Envío con confidencialidad: cifra la información con la clave pública de la otra persona
    - Solo la otra persona puede descifrarla, porque solo ella tiene la clave privada
- Firma: una persona firma un mensaje con su clave privada y lo lanza al mundo
    - Cualquier persona puede verificar la firma, ya que solo se necesita la clave pública de quien firmó. Es decir, este esquema NO OFRECE CONFIDENCIALIDAD
    - PERO: dado que la firma solo verifica con una clave pública específica, sabemos que solo la persona que tenga la clave privada podría haber enviado ese mensaje: estamos acercándonos a la **autenticidad**: probar quién ha enviado un mensaje
- En RSA, firmar se parece a "cifrar con la privada", pero no en otros algoritmos como ECDSA o EdDSA
-->

## Problemas cifrado asimétrico

![bg left:50% w:90%](images/generic/I-m-Wolf-I-solve-problems.jpg)

- Solo operan con números enteros menores que el módulo de la clave. Ej: 4096 bits
- Muy lento comparado con el cifrado simétrico
- ¿Cómo distribuimos las claves públicas?

Hoy veremos las soluciones para estos problemas: criptografía híbrido y certificados

# Criptografía híbrida
<!--
_class: lead
header: 'Criptografía híbrida'
-->

O cómo combinar los ladrillos que ya hemos visto para construir protocolos

## Definición

- La criptografía simétrica permite cifrar **muy rápidamente**
- Los hashes permiten calcular resúmenes **muy rápidamente**
- La criptografía asimétrica permite cifrar cosas sin tener que intercambiar una clave secreta... **pero es lenta**
- [Criptografía híbrida](https://es.wikipedia.org/wiki/Criptograf%C3%ADa_h%C3%ADbrida)
    - **Cifrado híbrido**: conseguimos una clave simétrica con criptografía de clave pública y ciframos con ella
        - Ejemplo 1 (acuerdo de clave): D-H y después ciframos con AES
        - Ejemplo 2 (transporte de clave): ciframos la clave AES con la clave pública RSA del receptor
    - **Firma digital**: calculamos el hash de un mensaje y lo firmamos con nuestra clave privada

## Recordatorio: firma digital
<!-- _class: with-success -->

Como vimos en el [tema 6](06-hashes.html):

1. Alice calcula el hash de su documento (de cualquier tamaño)
1. Alice firma el hash con su clave privada
1. Cualquiera (eso incluye a Bob) verifica la firma con la clave pública de Alice

Firmando **el hash de un mensaje** con nuestra clave privada, aseguramos que ese mensaje lo hemos enviado nosotros y cualquiera puede verificarlo

![bg right:35% w:90%](images/hashes/Private_key_signing.svg)

## Protocolo Diffie-Hellman, autenticado
<!-- _class: smaller-font -->

1. Alice y Bob tienen un par de claves de firma $(PK_A, SK_A)$ y $(PK_B, SK_B)$, y conocen la clave pública del otro (**¿cómo? Lo veremos en este tema**)
1. *Alice* y *Bob* acuerdan un primo $p$ y un generador $g$
1. Alice escoge $a$ y Bob escoge $b$ (en secreto)
1. Se envían entre ellos mensajes firmados digitalmente:
    - $Alice \rightarrow Bob: A=g^{a} \mod p, \sigma_A=Sign(SK_A, A)$
    - $Bob \rightarrow Alice: B=g^{b} \mod p, \sigma_B=Sign(SK_B, B)$
1. Verifican la firma de cada lado:
    - Alice comprueba $Verify(PK_B, B, \sigma_B)$
    - Bob comprueba $Verify(PK_A, A, \sigma_A)$
1. Calculan en secreto:
    - $Alice$: $s = B^{a} \mod p = g^{ab} \mod p$
    - $Bob$: $s = A^{b} \mod p = g^{ab} \mod p$
1. Y, tras pasarlo por una KDF, usan $s$ como clave de un algoritmo de cifrado simétrico

> [Authentication and Authenticated Key Exchanges](https://doi.org/10.1007/BF00124891), Whitfield Diffie, Paul C. van Oorschot y Michael J. Wiener, 1992.


<!--
En el paso 2, recuerda que, en la realidad, Alice y Bob no usarán g y p cualquiera sino números conocidos que están en los estándares actuales y que sabemos que funcionan correctamente

Es decir: Alice y Bob firman los parámetros A y B y, si la firma verifica, Bob sabe que está hablando con Alice y al revés.

Esta versión está simplificada: si cada uno firma solo su propio valor, un atacante podría reenviar mensajes firmados de una sesión anterior. Los protocolos reales (STS, SIGMA, TLS 1.3) firman todo el intercambio, incluidos los valores del otro.

Por supuesto, esto mismo se puede hacer con Diffie-Hellman sobre curvas elípticas

-->

## Cifrado híbrido: HTTPS
<!-- _class: smaller-font -->

1. Alice y Bob negocian los parámetros de seguridad
1. Alice y Bob acuerdan una clave (**clave de sesión**) utilizando D-H autenticado. Normalmente solo el servidor se autentica, con su certificado
1. Luego usan esa clave para cifrar las comunicaciones con AES-GCM o ChaCha20-Poly1305
1. Cada conexión usa un D-H nuevo, con valores que se borran al terminar (**D-H efímero**): si mañana roban la clave privada del servidor, no podrán descifrar las conexiones de hoy (*forward secrecy*)

Esto es el [protocolo TLS](A2-protocolos.html)

![bg right:50%](images/pki/ssl.gif)

## Ejemplo configuración TLS (1)

![left bg w:35em](images/pki/tls-example1.png)

- ECDHE: Elliptic Curve Diffie-Hellman, ephemeral
- RSA: autenticación (firma) usando RSA
- AES_128_GCM: AES con claves de 128 bits en modo GCM
- SHA256: hash usado para derivar las claves

## Ejemplo configuración TLS (2)

![left bg w:35em](images/pki/tls-example2.png)

- RSA: la clave la decide el cliente y la envía cifrada con la clave pública RSA del servidor, no hay D-H
- Sin *forward secrecy*: quien robe la clave privada del servidor puede descifrar todas las conexiones grabadas
- AES_128_GCM: AES con claves de 128 bits en modo GCM
- SHA256: hash usado para derivar las claves

## Y en TLS 1.3...

TLS 1.3 (2018) simplifica: elimina el transporte de clave con RSA, y el D-H efímero es obligatorio

Las *cipher suites* solo indican el cifrado autenticado y el hash:

- `TLS_AES_128_GCM_SHA256`, `TLS_AES_256_GCM_SHA384`, `TLS_CHACHA20_POLY1305_SHA256`

El acuerdo de clave y el algoritmo de firma se negocian por separado. Hoy es habitual el acuerdo híbrido poscuántico X25519MLKEM768 ([tema 10](10-postcuantica.html))

Detalles: [anexo TLS](A2-protocolos.html)

## Qué sabemos hacer

- Sabemos enviar mensajes con confidencialidad: criptografía simétrica
    - AES, ChaCha20
- Para ello, necesitamos una clave simétrica compartida, y sabemos acordarla con alguien a quien no conocíamos previamente:
    - Elliptic Curves Diffie-Hellman (ECDH)
- Para ello, necesitamos autenticar a la otra persona: obtenemos su clave pública y le pedimos que firme algo con su clave privada
    - Authenticated ECDH
- HTTPS / TLS se encarga de hacer todo esto

---

Una conexión HTTPS / TLS no quiere decir "confía en mí". Quiere decir "nadie más puede acceder". Podrías estar recibiendo la llamada de un atacante, y que fuese privada.

— Scott Hanselman

![bg right:60%](images/pki/scream.jpg)

---
<!-- _class: center -->

<style scoped>
    p { font-size: 150%}
</style>

Hemos cambiado el problema de

**cómo compartir claves secretas**

por el de

**cómo compartir claves públicas (asimétricas)**

# Gestión de claves públicas
<!--
_class: lead
header: 'Gestión de claves públicas'
-->

Certificados electrónicos

## El problema de la confianza
<!-- _class: smaller-font -->

¿Cómo conseguimos la clave pública de los demás?

- **Sistema central de distribución**: base de datos de **todas** las claves públicas necesarias.
    - Idea original de Diffie y Hellman en 1976
    - No es práctica en la actualidad
- **Gestión manual**: guardamos una lista de claves públicas. Ejemplo: SSH
- **Certificados**
    - PGP: gestión descentralizada ([*web of trust*](https://en.wikipedia.org/wiki/Web_of_trust))
    - PKI/X.509: gestión centralizada

![bg left:40%](images/auth/identities.png)

## Gestión manual: SSH
<!-- _class: smallest-font -->

- El cliente genera un par de claves pública/privada. Puede generar tantas como quiera
- El cliente guarda la clave privada (cifrada con una contraseña, si se la pone) y la lista de claves públicas de los servidores en que confía (`known_hosts`): la primera vez que se conecta, el usuario acepta la clave del servidor (*Trust On First Use*, TOFU)

![center](images/pki/sshclient.png)

- El servidor guarda en claro la clave privada (del servicio sshd) y las claves públicas de los usuarios
```
servidor$ /etc/ssh/ssh_host_rsa_key (...)
servidor$ ~/.ssh/authorized_keys (...)
```

---

Este esquema es muy utilizado por los administradores de sistemas. Para muchos servidores, OpenSSH también permite certificados firmados por una CA propia

> https://jumpcloud.com/blog/how-to-manage-ssh-keys-linux

---

```bash
juanvi@debian:~/.ssh$ ls
juanvi@debian:~/.ssh$ ssh-keygen -f clave1 -t rsa
Generating public/private rsa key pair.
Enter passphrase (empty for no passphrase):
Enter same passphrase again:
Your identification has been saved in clave1
Your public key has been saved in clave1.pub
The key fingerprint is:
SHA256:0tj5sJj1Iv6hqbgESj3DcoxONkWVxIg+3Wnyb5ucoRg juanvi@debian
The key's randomart image is:
+---[RSA 3072]----+
|  ..=o.          |
| ... o           |
|. ... .          |
| o*o + + .       |
|.B.B+ o S        |
|*.+ o. = =       |
|...E  =.+ o      |
| . .o.o*+o       |
|  oo.o=*o        |
+----[SHA256]-----+
juanvi@debian:~/.ssh$ ls -l
total 8
-rw------- 1 juanvi juanvi 2602 Apr 18 17:00 clave1
-rw-r--r-- 1 juanvi juanvi  567 Apr 18 17:00 clave1.pub
juanvi@debian:~/.ssh$ ssh-copy-id -i clave1 user@server.com
juanvi@debian:~/.ssh$ ssh -i clave1 user@server.com
```

<!--
El penúltimo paso pedirá la contraseña del usuario en server.com

También se podría añadir manualmente la clave1.pub al final del archivo ~/.ssh/authorized_keys en server.com

Se puede configurar ssh (archivo: ~/.ssh/config) para que siempre que se acceda a server.com, se utilice un usuario y una clave determinada

El ejemplo usa RSA. Desde OpenSSH 9.5 (2023), ssh-keygen genera por defecto claves Ed25519 (curvas elípticas), que son más cortas y es la opción recomendada: ssh-keygen -t ed25519
-->

---

![center w:20em](images/pki/ssh-meme.png)


## Gestión con certificados
<!-- _class: with-success -->

Alice crea un archivo con su identidad y su clave pública

$$
\{identidad_{Alice}, PK_{Alice}\}
$$

Identidad de Alice: nombre, dirección de correo, URL del servidor HTTP...

**Una tercera parte de confianza (TTP)** firma esta tupla:

$$
Certificado_{Alice} = \{identidad_{Alice}, PK_{Alice}, Sign(SK_{TTP}, \{identidad_{Alice}, PK_{Alice}\})\}
$$

Alice puede ahora distribuir su certificado, que incluye su identidad y clave pública $PK_{Alice}$ a todos los que confíen en esa TTP

![bg right:40%](images/auth/DNI-3.jpg)

<!--
La identidad de Alice pueden ser muchas cosas:

- Su nombre, DNI, dirección de correo electrónico...
- La URL de una página web, en el caso de servidores
-->

## TTP: Tercera parte de confianza

Ya no tenemos que conseguir la clave pública de cualquier persona, solo la de la TTP (*Trusted Third Party*) y verificar que las claves públicas de los certificados que nos presenten estén firmadas por la TTP

La TTP puede ser:

- un "igual": en el modelo "*web of trust*" (PGP)
- una autoridad central: en una Infraestructura de Clave Pública (PKI)

![bg right:40% w:100%](images/pki/ttp.png)

<!--

- PGP: Pretty Good Privacy
- PKI: Public Key Infrastructure

-->

## PGP: Pretty Good Privacy

En PGP podemos firmar las claves de conocidos nosotros mismos si nos las han pasado de forma segura

...y ellos también pueden hacer lo mismo, permitiendo alcanzar un paso más

Nota: PGP se estandarizó como OpenPGP ([RFC 9580](https://www.rfc-editor.org/rfc/rfc9580), 2024). GnuPG (GPG) es su implementación libre más usada

---

![center](images/pki/mailvelope.png)

Esto es un ejemplo de la interfaz de Mailvelope (extensión libre del navegador para Gmail y otros correos web)

---

![w:25em center](images/pki/kgpg.png)

Esto es un ejemplo de la interfaz de KGPG (Linux)

## PGP: grados de seguridad
<!-- _class: with-warning -->

Los amigos pueden avalar otros certificados

"*Confío totalmente en mis amigos, pero solo un poco en los amigos de mis amigos y aún menos en los amigos de los amigos de mis amigos*"

Cada eslabón (certificado) tiene una garantía de autenticidad <1

A partir de unos cuantos certificados el nivel de seguridad deja de ser aceptable

## Dónde conseguir claves públicas

- https://keys.openpgp.org/ (recomendado)
- https://pgp.mit.edu/ (histórico, funciona de forma irregular)
- https://keyserver.pgp.com/vkd/GetWelcomeScreen.event

<!--
La antigua red de servidores SKS se cerró en 2021, tras un ataque de 2019 que inundaba las claves de miles de firmas falsas. keys.openpgp.org solo publica la identidad de una clave si su dueño verifica el correo
-->

![bg right w:100%](images/pki/pkjuanvi.png)

## Problema de PGP
<!-- _class: with-warning -->

- PGP / GPG aún se usa en entornos corporativos que pueden gestionar todas las claves públicas de sus empleados
- No escala bien a Internet


## PKI: Public Key Infrastructure
<!-- _class: with-warning -->

Idea: confiar en unas pocas TTPs que gestionen todos los certificados de Internet

En PKI, las TTPs se llaman **Autoridades de Certificación / *Certification Authorities* (CAs)**

Las claves públicas de estas CAs vienen integradas (compruébalo):

- En el sistema operativo Windows, Linux, macOS...
- En los navegadores de internet: Mozilla (NSS) y Chrome (desde 2022-2023) mantienen su propio almacén de CAs raíz

Instalar una nueva CA en un PC es un proceso excepcional

<!--
Las empresas sí que instalan CAs personalizadas en los PCs de los usuarios

Por ejemplo, la CA del proxy/firewall de la empresa, para poder descifrar las comunicaciones de los empleados
-->

## Certificados X.509

[Estándar internacional](https://www.itu.int/rec/T-REC-X.509) (y su perfil para Internet, [RFC 5280](https://www.rfc-editor.org/rfc/rfc5280)) que siguen los certificados de la PKI. Elementos:

- Certificado:
    - Versión, número de serie, ID de algoritmos...
    - Nombre de la persona que lo emite (*issuer*): autoridad de confianza
    - Periodo de validez: desde una fecha hasta una fecha
    - Nombre de la identidad (*subject*)
    - Clave pública de la identidad
    - Extensiones. Ejemplos: usos válidos de la clave, nombres alternativos de la identidad (*Subject Alternative Name*, obligatorio para dominios de internet)
- Firma digital del certificado por la autoridad de confianza

---

```
Certificate:
   Data:
       Version: 3 (0x2)
       Serial Number:
           10:e6:fc:62:b7:41:8a:d5:00:5e:45:b6
       Signature Algorithm: sha256WithRSAEncryption
       Issuer: C=BE, O=GlobalSign nv-sa, CN=GlobalSign Organization Validation CA - SHA256 - G2
       Validity
           Not Before: Nov 21 08:00:00 2016 GMT
           Not After : Nov 22 07:59:59 2017 GMT
       Subject: C=US, ST=California, L=San Francisco, O=Wikimedia Foundation, Inc., CN=*.wikipedia.org
       Subject Public Key Info:
           Public Key Algorithm: id-ecPublicKey
               Public-Key: (256 bit)
           pub:
                   00:c9:22:69:31:8a:d6:6c:ea:da:c3:7f:2c:ac:a5:
                   af:c0:02:ea:81:cb:65:b9:fd:0c:6d:46:5b:c9:1e:
                   9d:3b:ef
               ASN1 OID: prime256v1
               NIST CURVE: P-256
(sigue en la página siguiente)
```

---

```
Certificate: (continúa de la página anterior)
       X509v3 extensions:
           X509v3 Key Usage: critical
               Digital Signature, Key Agreement
           Authority Information Access:
               CA Issuers - URI:http://secure.globalsign.com/cacert/gsorganizationvalsha2g2r1.crt
               OCSP - URI:http://ocsp2.globalsign.com/gsorganizationvalsha2g2
           X509v3 Certificate Policies:
               Policy: 1.3.6.1.4.1.4146.1.20
                 CPS: https://www.globalsign.com/repository/
               Policy: 2.23.140.1.2.2
           X509v3 Basic Constraints:
               CA:FALSE
           X509v3 CRL Distribution Points:
               Full Name:
                 URI:http://crl.globalsign.com/gs/gsorganizationvalsha2g2.crl
           X509v3 Subject Alternative Name:
               DNS:*.wikipedia.org, DNS:*.m.mediawiki.org ...
           X509v3 Extended Key Usage:
               TLS Web Server Authentication, TLS Web Client Authentication
           X509v3 Subject Key Identifier:
               28:2A:26:2A:57:8B:3B:CE:B4:D6:AB:54:EF:D7:38:21:2C:49:5C:36
           X509v3 Authority Key Identifier:
               keyid:96:DE:61:F1:BD:1C:16:29:53:1C:C0:CC:7D:3B:83:00:40:E6:1A:7C

   Signature Algorithm: sha256WithRSAEncryption
        8b:c3:ed:d1:9d:39:6f:af:40:72:bd:1e:18:5e:30:54:23:35:
        ...

```

<!--
Certificado de 2016: entonces duraban un año o más. Hoy la duración máxima es mucho menor (lo veremos en unas transparencias)
-->

## Cadena de confianza, intermediarios y raíces

Normalmente hay una "cadena de confianza" con varios eslabones

![center](images/pki/Chain_of_trust.svg)

> https://es.wikipedia.org/wiki/Cadena_de_confianza

<!--
La clave privada de una TTP es muy delicada: se protege en grandes edificios con una enorme seguridad física, en PCs desconectados de Internet y dentro de cajas fuertes.

Por eso los certificados de usuarios no suelen estar firmados por una TTP final (llamada "Root CA") sino por otras terceras partes intermedias con capacidad para firmar certificados de usuarios. El certificado de estos intermediarios sí que está firmado por la Autoridad raíz
-->

---

```
openssl s_client -showcerts -connect campus.viu.es:443 2> /dev/null | openssl x509 -noout -text
```

![w:25em center](images/pki/certificate-chain-example.png)

<!--
Esto es el ejemplo de una cadena de certificados de campus.viu.es, que aparece al pinchar "en el candado" de la barra de direcciones.

Fíjate:

- Identidades del certificado de la web
- Certificados intermedios
- Certificado raíz
- Lista de revocación

Prueba también con otras páginas web
-->

## Jerarquía de Autoridades de Certificación

- CA raíz: solo emite certificados para CA subordinadas y "revocaciones"
    - está activa en momentos puntuales (*off-line*)
    - en caso de compromiso, los navegadores y sistemas operativos la eliminan de su almacén de CAs raíz
- CA subordinada: emite certificados finalistas (usuarios, servidores)
    - está en línea constantemente, ya sea por red pública o privada
    - en caso de compromiso se sigue el procedimiento de revocación de CA

## Autoridades de certificación raíz

Instaladas con el sistema operativo o el navegador

En la imagen, Root CAs instaladas en mi Firefox

![bg right w:100%](images/pki/CAs-firefox.png)

## Duración de los certificados

Los certificados duran cada vez menos. Duración máxima de un certificado TLS público (CA/Browser Forum):

Desde|Duración máxima
--|--
2020|398 días
marzo de 2026|200 días
marzo de 2027|100 días
marzo de 2029|47 días

Con estas duraciones, renovar a mano no es viable: se automatiza con el protocolo ACME, como hace Let's Encrypt (gratuito, desde 2015-2016). Ver [anexo TLS](A2-protocolos.html)

<!--
Motivo: si una clave se compromete y la revocación falla, el daño dura como mucho lo que dure el certificado
-->

## Revocación

Los certificados tienen una validez limitada en el tiempo, pero es posible que su contenido deje de ser válido antes:

- Compromiso, o incluso sospecha de compromiso de la clave privada
- Baja de la persona

Si esto pasa, hace falta comunicarlo a la CA siguiendo sus procedimientos específicos

## ¿Cómo sabemos si un certificado ha sido revocado?

La CA se encarga de:

- Publicar en su web una CRL: *Certificate Revocation List* (obligatorio)
- Opcionalmente, habilitar un servicio llamado OCSP (*Online Certificate Status Protocol*) al que se le puede preguntar si un certificado aún es válido

El software que recibe un certificado (navegador, cliente de correo...) debe comprobar que no está revocado

## Revocación en la práctica

Comprobar la revocación en cada conexión es lento y filtra privacidad: la CA sabe qué webs visitas. Y si la CA no responde, ¿qué hace el navegador?

- OCSP *stapling*: el servidor adjunta una respuesta OCSP reciente firmada por la CA
- Los navegadores descargan listas compactas de revocaciones: CRLSets (Chrome), CRLite (Firefox)
- El CA/Browser Forum hizo OCSP opcional y Let's Encrypt cerró su servicio OCSP en 2025
- Certificados de corta duración: si duran pocos días, revocarlos importa menos

## Certificate Transparency

¿Y si una CA emite un certificado falso para `google.com`, por error o porque la han atacado?

**Certificate Transparency** ([RFC 9162](https://www.rfc-editor.org/rfc/rfc9162)): las CAs publican todos los certificados que emiten en registros públicos de "solo añadir" (*logs*), construidos con árboles de Merkle ([tema 6](06-hashes.html))

- El log devuelve un justificante firmado (*Signed Certificate Timestamp*, SCT) que va dentro del certificado
- Chrome y Safari rechazan los certificados sin SCT
- Cualquiera puede vigilar los logs y detectar certificados emitidos para sus dominios

> Compruébalo: https://crt.sh/

<!--
Certificate Transparency nació en Google en 2013, como respuesta al caso DigiNotar (2011)
-->

## Revocación de autoridades de certificación

Ocasionalmente, incluso las autoridades de certificación tienen que revocarse

Ejemplo: en junio de 2024, Google anunció que Chrome dejaría de confiar en Entrust, una de las CAs más antiguas, por una larga serie de incidentes mal gestionados

- Desde noviembre de 2024, Chrome rechaza los certificados de Entrust cuyo SCT (Certificate Transparency) sea posterior al 31 de octubre de 2024
- Mozilla y Apple tomaron medidas similares
- Entrust acabó vendiendo su negocio de certificados públicos a Sectigo

> https://security.googleblog.com/2024/06/sustaining-digital-certificate-security.html

<!--
En ocasiones es necesario dejar de confiar en las terceras partes de confianza. Los certificados ya emitidos siguieron funcionando hasta caducar: por eso Chrome usa la fecha del SCT

Otros casos famosos:

- DigiNotar (2011): atacada, emitió certificados falsos para google.com que se usaron para espiar a usuarios en Irán. Todos los navegadores la eliminaron y la empresa quebró
- Symantec (2017-2018): Chrome y Mozilla dejaron de confiar en sus certificados por emitir certificados sin el control adecuado

Los motivos de Google en el caso de Entrust:

Over the past several years, publicly disclosed incident reports highlighted a pattern of concerning behaviors by Entrust that fall short of the above expectations, and has eroded confidence in their competence, reliability, and integrity as a publicly-trusted CA Owner.

> incidentes relacionados con entrust: https://bugzilla.mozilla.org/buglist.cgi?o2=greaterthaneq&short_desc_type=casesubstring&o1=notequals&v1=Graveyard&classification=Client%20Software&classification=Developer%20Infrastructure&classification=Components&classification=Server%20Software&classification=Other&classification=Graveyard&v2=2015-11-01&f1=classification&bug_status=UNCONFIRMED&bug_status=NEW&bug_status=ASSIGNED&bug_status=REOPENED&bug_status=RESOLVED&bug_status=VERIFIED&bug_status=CLOSED&short_desc=Entrust&f2=creation_ts&component=CA%20Certificate%20Compliance&query_format=advanced&list_id=17064895

-->

# Resumen y referencias
<!--
_class: lead
header: 'Resumen y referencias'
-->

## Resumen

- Hemos reducido el problema de la seguridad en un problema de gestión de claves públicas
- Tres soluciones:
  - SSH: claves públicas gestionadas manualmente
  - PGP: claves públicas proporcionadas por amigos
  - PKI (certificados): claves públicas proporcionadas por terceras partes de confianza y firmadas digitalmente
- PKI: cadenas de certificados hasta una CA raíz, certificados cada vez más cortos, revocación y Certificate Transparency
- TLS / HTTPS:
  - Primera parte: autentica al servidor con su certificado (PKI)
  - Clave simétrica acordada con D-H efímero (obligatorio en TLS 1.3)
  - Tras la negociación, cifrado simétrico autenticado

## Referencias

- Ejemplos de bases de datos de certificados:
    - [keys.openpgp.org](https://keys.openpgp.org/)
    - [debian.org Developers LDAP Search](https://db.debian.org/)
    - [crt.sh](https://crt.sh/): búsqueda en los logs de Certificate Transparency
- [RFC 5280: Internet X.509 PKI Certificate and CRL Profile](https://www.rfc-editor.org/rfc/rfc5280), 2008
- [RFC 9162: Certificate Transparency Version 2.0](https://www.rfc-editor.org/rfc/rfc9162), 2021
- [RFC 9580: OpenPGP](https://www.rfc-editor.org/rfc/rfc9580), 2024
- [Baseline Requirements](https://cabforum.org/working-groups/server/baseline-requirements/), CA/Browser Forum
- [Diferencias entre firma digital, electronica, digitalizada y certificado digital. Autónomos y Pymes](https://www.youtube.com/watch?v=-_SARWc3ots)
- [Create your own Certificate Authority (CA) using OpenSSL](https://arminreiter.com/2022/01/create-your-own-certificate-authority-ca-using-openssl/)

---
<!-- _class: center -->

Anexo recomendado: [Protocolo TLS](A2-protocolos.html)

# ¡Gracias!
<!-- _class: last-slide -->
