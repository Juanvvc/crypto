---
marp: true
title: Criptografía - Autenticación
author: Juan Vera
keywords: autenticación,authentication,criptografía,cryptography,tokens,contraseña,password,kerberos,oauth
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

# Autenticación de usuarios
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

# Como decíamos ayer...

[New Directions in Cryptography](https://doi.org/10.1109/TIT.1976.1055638) (Whitfield Diffie y Martin Hellman, 1976) exploraba qué se necesitaba para que dos empresas pudiesen firmar un contrato mercantil:

1. **Confidencialidad**, sin tener una clave secreta común
1. **Autenticación** de la identidad (llamada "autenticidad de usuario" en el paper original)
1. **Integridad** del contrato (llamada "autenticidad del mensaje")
1. **No repudio** del contrato por ninguna de las partes

Es la lista que conocemos como "los servicios básicos de seguridad" del [Tema 1](01-conceptos.html)

<!--
Hoy nos centraremos en la autenticación.

Fíjate: el no repudio de un documento se puede asegurar si estamos seguros de con quién estamos hablando y tenemos un medio de probar qué es lo que dice.

Es decir, no repudio = autenticidad + integridad... con una condición: que solo una de las partes haya podido generar la prueba. Un HMAC da autenticidad e integridad, pero no no repudio: las dos partes conocen la clave y cualquiera de ellas pudo calcularlo. Por eso el no repudio necesita criptografía asimétrica (firma digital).
-->

## Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Autenticación](#4)
1. [Desafío - Respuesta](#32)
1. [Autenticación por contraseña](#42)
1. [Sesiones por tokens](#52)
1. [Ataques contra el doble factor de autenticación](#75)
1. [Resumen y referencias](#80)

# Autenticación
<!-- _class: lead -->

## ¿Qué es la autenticación?

**En Internet, es fácil hacerse pasar por otra persona**

- *Man in the middle*
- *Impersonation*

Autenticación: proceso de confirmar que alguien es quien dice ser

![bg left:60%](images/auth/monster.png)

<!--

Man in the middle y impersonation son muy similares, y la defensa contra ambos es la misma:

- man in the middle: Malloy se pone en medio de una comunicación entre Alice y Bob, que piensan que están hablando entre sí cuando en realidad los dos hablan con Malloy
- impersonation: Alice habla con Malloy pensando que está hablando con Bob. Puede que Bob ni sepa que hay una conversación en marcha.

La diferencia es que en el caso de man in the middle malloy tiene algo más de ventaja: si Alice pregunta algo que solo puede responder Bob, Malloy podría preguntárselo a Bob y entonces le responde a Alice.
-->

## ¿Quién tiene que autenticar?

- Personas autenticando a personas
- Personas autenticando a sistemas
- Sistemas autenticando a personas
- Sistemas autenticando a sistemas

Cada uno de estos tipos requiere soluciones diferentes. En criptografía nos centramos en los dos últimos escenarios

![bg right:40%](images/auth/doorman.png)

<!--
Aunque nos centraremos en "sistemas autenticando personas/sistemas", a veces también necesitaremos que una persona nos autentique en algunos procesos criptográficos

Por ejemplo, en Europa, para poder hacer una firma cualificada, es necesario tener un certificado digital que haya sido validado mediante un paso "persona autenticando persona": para que un certificado sea válido tenemos que ir personalmente a algún sitio
-->

## Diffie-Hellman y el ataque Man in the Middle

El algoritmo Diffie-Hellman ([Tema 4](04-complejidad.html)) permite que dos personas que no se conocen acuerden una clave secreta común

Un atacante **no puede conocer la clave secreta**

Pero un atacante **puede convencer a cada parte de que es la otra**: así se pone en medio (*man in the middle*): D-H es vulnerable a ataques MitM.

![bg right w:100%](images/asimetrica/dh-maninthemiddle.png)

> https://www.trendmicro.com/en_us/research/15/i/how-exploit-kit-operators-are-misusing-diffie-hellman-key-exchange.html

<!--
Diffie Hellman no ofrece autenticación: vamos a acabar hablando de forma segura, sí, pero con Malloy: Alice habla con Malloy y Bob también habla con Malloy, sin saber que Malloy existe. Malloy puede limitarse a descifrar los mensajes que le envía Alice con la clave que comparte con Alice, leerlos y cifrarlos con la clave que comparte con Bob para enviarlos modificados o sin modificar.
-->

## Identidades

Para poder tener autenticación es necesaria la existencia de **identidades**

- Personas: su identidad física, o su rol dentro de una organización
- Webs: que el servidor de una URL sea el que tiene que ser

![bg left:50%](images/auth/identities.png)

<!--
Hay muchas formas de guardar nuestra identidad en internet:

- Más informal: mi nombre de usuario, mi dirección de correo electrónico...
- Más formal: certificados, DNI electrónico...

En el caso de webs o empresas, la identidad puede ser simplemente que cuando el usuario se conecta a bancosantander.com, que el servidor que le responda sea propiedad del Banco Santander

Image ![label](https://technofaq.org/wp-content/uploads/2015/06/idtheft830-1024x659.jpg.webp)
-->

## Certificados
<!-- _class: with-info -->

[Certificado](07-pki.html). Incluye: (1) Identidad, (2) Clave pública de la identidad, (3) posibles roles, (4) firmado por una autoridad de certificación

Esto funciona bien en servidores: [HTTPS](A2-protocolos.html) siempre autentica servidores con certificados

Fuera de la administración pública (DNIe, FNMT, cartera europea de identidad EUDI), el uso de certificados no se ha extendido a usuarios físicos: son demasiado complejos de gestionar

![bg left:40% w:100%](images/auth/DNI-3.jpg)

Necesitamos otras soluciones para usuarios

## Factores de la autenticación

- **Algo que sabemos** (*knowledge*): contraseña, PIN...
- **Algo que tenemos** (*ownership*): clave privada, smartcards, Google Authenticator...
- **Algo que somos** (*biometrics*): huellas digitales, voz, cara...
- **Dónde estamos** (*location*): el servidor podría también comprobar que nos estamos conectando desde el lugar y a las horas habituales
- **Cómo nos comunicamos** (*Channel*): comunicación solo por canales habituales y no WhatsApp / llamadas
- **A quién conocemos** (*Referees*): venir avalados por alguien conocido (PKI/PGP)

> https://searchsecurity.techtarget.com/feature/5-common-authentication-factors-to-know

![bg right:30% w:100%](images/auth/multifactor.png)

<!--
Estos son los factores clásicos de la autenticación

![bg right:50% w:100%](https://cdn.ttgtmedia.com/rms/onlineimages/security-multifactor_authentication.png)
-->

## Autenticación tradicional: algo que sabemos

Tradicionalmente solo se ha utilizado el *algo que sabemos*: la contraseña

Este sistema es poco seguro pero muy fácil de usar

![bg right w:80%](images/auth/mediawiki-signin.png)

---
<!-- _class: smaller-font -->

Vulnerabilidades de *algo que sabemos*:

- Ataques de diccionario "offline"
- Muchos usuarios utilizan contraseñas del "top 100": https://en.wikipedia.org/wiki/List_of_the_most_common_passwords
- Muchos usuarios **reutilizan** contraseñas en varios lugares
- A veces es posible "adivinar contraseñas", si tienen una estructura
- A veces, el administrador de sistemas no cambia la contraseña por defecto
- Los usuarios se confunden fácilmente: ataques de phishing
- ¿Hay que forzar cambios periódicos de contraseñas?
    - "No": [NIST SP 800-63B-4](https://pages.nist.gov/800-63-4/sp800-63b.html) (2025) lo prohíbe salvo que haya indicios de compromiso
    - "Sí": El ENS ([Real Decreto 311/2022](https://www.boe.es/buscar/doc.php?id=BOE-A-2022-7191), anexo II, 2022): Las credenciales se cambiarán con una periodicidad marcada por la política de seguridad de la organización 

> https://expertinsights.com/insights/50-identity-and-access-security-stats-you-should-know/
> https://angelortegacastro.com/contrasenas-ens/
> https://www.eset.com/blog/en/home-topics/cybersecurity-protection/how-often-should-change-passwords/

---

[![center w:25em](images/auth/xkcd.png)](https://xkcd.com/936/)

## Números PIN más usados

![bg left](images/auth/pin-number.png)

- Línea diagonal con los números repetidos 1111, 2222, 3333
- Esquina inferior izquierda con fechas
- Línea horizontal con años 19xx y 20xx

> http://datagenetics.com/blog/september32012/index.html

## The password Game

[The password game](https://neal.fun/password-game/)

Imponer demasiadas reglas a las contraseñas puede ser perjudicial para la seguridad

Usa siempre gestores de contraseñas: KeePass, 1Password, LogMeOnce, Bitwarden...

![bg right](images/auth/password-game.png)

## Recuperar contraseñas usando preguntas
<!-- _class: with-warning -->

- ¿cuántos nombres de mascota son comunes?
- "Últimos movimientos en tu cuenta bancaria" los conoces tú, el operador de la tarjeta, el banco, las tiendas, los analistas de marketing...
- "El nombre de tu escuela" lo conocen todos tus contactos de Facebook

![bg left:40%](images/auth/quizshow.png)

Las preguntas personales no son un buen mecanismo de autenticación: baja fortaleza

<!-- Las preguntas no son un buen método de autenticación:

- Las mascotas suelen tener nombres parecidos en todo el mundo
- Hay demasiada gente que conoce datos personales tuyos, como el nombre de tu familia o dónde estudiaste la secundaria

-->

## Algo que *tenemos*

![w:10em](images/auth/usb-keys.jpg) ![ w:10em](images/auth/google-authenticator.jpg)

- Llaves de seguridad USB/NFC (FIDO2: YubiKey, Titan...)
- Google Authenticator instalado en un teléfono
- SMS de validación (el más débil: *SIM swapping*)

---
<!-- _class: smaller-font -->
Vulnerabilidades de *algo que tenemos*:

- Que nos roben el dispositivo
- *SIM swapping*: el atacante convence al operador para que le dé un duplicado de nuestra SIM y recibe nuestros SMS
- Que esté intervenido por un atacante
    - Troyanos bancarios
    - Malware en Android
    - *Clickjacking*
    - Stealers: [Redline](https://www.genbeta.com/genbeta/redline-stealer-malware-que-te-dara-razon-para-dejar-utilizar-gestor-contrasenas-tu-navegador), [estadísticas](https://www.statista.com/statistics/1385123/info-stealers-used-for-credential-theft/)
- Ingeniería social
    - [Robo de cuentas de WhatsApp](https://bandaancha.eu/articulos/asi-han-robando-cuentas-whatsapp-10754)
    - [Caso Activision](https://www.bleepingcomputer.com/news/security/activision-confirms-data-breach-exposing-employee-and-game-info/)
    - [Vishing](https://www.verificat.cat/es/te-llama-tu-banco-pero-no-es-tu-banco-el-vishing-o-la-estafa-de-la-suplantacion-de-la-identidad-telefonica/)
    - Fatiga de MFA (*MFA fatigue*, *push bombing*)

![right:40% bg w:100%](images/auth/activision-hacked.png)

<!--

El hackeo de diciembre de 2022 a Activision se produjo así:

- Activision usaba un sistema 2FA que enviaba un código de confirmación por SMS
- Los atacantes enviaron SMS de phishing a los trabajadores
- Una empleada de recursos humanos cayó en el engaño y entregó su código de 2FA. Con su cuenta, los atacantes accedieron a datos de empleados y de juegos en desarrollo

Fatiga de MFA: en el ataque a Uber de septiembre de 2022, el atacante tenía la contraseña de un empleado y le inundó durante una hora con notificaciones push de confirmación de acceso. Después le escribió por WhatsApp haciéndose pasar por el servicio técnico: "acepta la notificación y pararán". El empleado aceptó.

-->

## Man in the middle, con 2FA

![center w:30em](images/auth/mitm.png)

> https://askleo.com/beware-the-middleman-how-your-2fa-could-be-compromised/
> https://www.csoonline.com/article/570795/how-to-hack-2fa.html

## Algo que *somos*

![center w:25em](images/auth/faceid.jpg)

---

Vulnerabilidades de *algo que somos*:

- Durante el proceso de registro de datos biométricos, puede estar registrándose un atacante
- [La biometría no es una ciencia exacta](https://www.ncsc.gov.uk/collection/biometrics/how-biometrics-are-attacked)
- Si algo va mal... **no podemos cambiar nuestros datos biométricos**
- [Deepfakes](https://noticias.bidcom.com.ar/deepfakes-con-ia-que-es-y-como-distinguir-lo-real-de-lo-falso-en-internet/) y simulación de voces

> https://www.idrnd.ai/can-biometric-data-be-stolen/
> https://insights2techinfo.com/deepfake-a-deep-learning-approach-in-artificial-content-generation/

## Localización y otras anomalías

- Detectar y registrar los patrones de los usuarios: localización, navegadores comunes, horarios...
- Alarmas cuando haya actividad que se salga del patrón

![w:15em center](images/auth/Impossible-Travel-Featured-Image.webp)

> https://sra.io/blog/impossible-travel/

---

Vulnerabilidades:

- Los atacantes pueden usar *proxies* para simular que se están conectando desde el país de la víctima
- No válido para nuevos usuarios aún sin perfilar
- La tecnología para falsear localización es bien conocida: "caza de pokemons", "compra de juegos desde Argentina", "acceso a películas no autorizadas en mi país"



## 2FA: Doble Factor de Autenticación

Usa al menos dos factores **de tipos diferentes**: dos contraseñas no son 2FA

![center](images/auth/two-factor-authentication.jpg)

Fíjate: si usamos contraseña y confirmamos en un móvil que desbloqueamos con biometría, ya estamos usando los tres factores: sabemos, tenemos y somos

<!--
Pregunta: ¿el orden en que se prueba cada factor importa? Es decir: ¿es lo mismo?:

- preguntar por una clave y después por algo que tenemos
- preguntar por algo que tenemos y después por una clave

Depende del sistema, y especialmente de lo difícil que sea atacar cada paso. Interesa preguntar primero lo que sea más difícil atacar.

En el 2FA de Gmail preguntan primero por contraseña y después confirmación en el móvil. Si fuese al revés, cualquiera que conociese nuestra dirección de correo podría lanzar notificaciones a nuestro móvil, y bastaría con que las aceptásemos por error o por cansancio (fatiga de MFA, como en el ataque a Uber de 2022). Pidiendo primero la contraseña, solo quien ya la conoce llega a molestar al móvil, y los intentos fallidos de contraseña se detectan y bloquean.
-->

## *Passwordless / No password authentication*

![center w:25em](images/auth/passwordless.png)

> https://doubleoctopus.com/security-wiki/authentication/passwordless-authentication/
> https://www.youtube.com/watch?v=8Na793pxKpk

## *Passkeys*: FIDO2 y WebAuthn
<!-- _class: smaller-font with-success -->

Estándar de la FIDO Alliance y el W3C: WebAuthn (navegador ↔ web) + CTAP (navegador ↔ autenticador)

1. **Registro**: el dispositivo (móvil, portátil, llave USB) genera un par de claves **solo para esa web**. La web guarda la clave pública
1. **Inicio de sesión**: la web envía un desafío aleatorio y el dispositivo lo firma con la clave privada, tras desbloquearse con PIN o biometría
1. La web verifica la firma con la clave pública

Ventajas:

- Si roban la BBDD de la web, solo obtienen claves públicas
- La biometría nunca sale del dispositivo
- **Resistente al phishing**: la clave está ligada al dominio, y una web falsa no puede obtener una firma válida

Google las ofrece por defecto desde 2023 y Microsoft las usa por defecto en las cuentas nuevas desde 2025

> https://fidoalliance.org/passkeys/
> https://www.w3.org/TR/webauthn-3/

<!--
Fíjate: es exactamente el desafío-respuesta con firma digital que veremos en la siguiente sección, y el dispositivo es "algo que tenemos" desbloqueado con "algo que sabemos" (PIN) o "algo que somos" (huella, cara)

Tipos de passkeys:

- Sincronizadas: la clave privada se sincroniza entre dispositivos del usuario (llavero de iCloud, gestor de contraseñas de Google, Bitwarden, 1Password...). Cómodas, pero confiamos en el proveedor de sincronización
- Ligadas a un dispositivo: la clave privada no sale nunca de una llave de seguridad (YubiKey, Titan...). Más seguras, pero si perdemos la llave necesitamos un método de recuperación

¿Por qué es resistente al phishing? El navegador incluye el origen (el dominio) en lo que firma el autenticador, y el autenticador solo usa la clave registrada para ese dominio. Si el usuario está en g00gle.com, no existe ninguna clave para ese dominio, y la firma que se obtuviese no serviría en google.com. Con un código de Google Authenticator o un SMS, en cambio, el usuario puede teclear el código en la web falsa.
-->

## Single Sign On

En muchas webs nos podemos autenticar con nuestro usuario de **Google**, **Facebook**, **Microsoft** u **Okta**

[Microsoft](https://www.microsoft.com/en-us/security/business/identity-access-management/passwordless-authentication) y [Google](https://safety.google/authentication/passkey/) ya permiten autenticarse sin contraseña, con *passkeys* en el móvil o el ordenador

---

![bg right w:100%](images/auth/sso.png)

Idea: separar el proveedor de identidades del proveedor de servicios

Ejemplos de proveedores de identidades: Google, Facebook, Microsoft, Okta...

Los usuarios se autentican contra el proveedor de identidades, que les devuelve un **token** que puede usarse en el proveedor de servicios

> https://www.miniorange.com/blog/what-is-single-sign-on-sso/

## Vulnerabilidades generales

- Si hay un equipo secuestrado y le enviamos credenciales, las hemos perdido en ese equipo y en todos los que usen la misma contraseña: redes windows, pass the hash...
- Un atacante puede repetir exactamente lo que hemos hecho: replay attack
- Un atacante puede obligarnos a hacer algo (sin que nos demos cuenta) aprovechando nuestras credenciales

## Windows: Security Support Provider Interface (SSPI)

![center w:30em](images/auth/sspi.png)

> https://learn.microsoft.com/en-us/windows-server/security/windows-authentication/security-support-provider-interface-architecture

<!--
¿Las aplicaciones tienen que soportar todos estos sistemas de autenticación?

El sistema operativo puede ayudarnos. Por ejemplo, en Windows, la autenticación se maneja a través de la SSPI, que escoge el servicio más adecuado

- NTLM: hashes y desafío respuesta, para usuarios locales y cuando Kerberos no es posible
- Kerberos: tickets, cuando hay un AD
- Digest (WDigest): autenticación HTTP Digest. Para funcionar guardaba las contraseñas de forma reversible (en la práctica, en claro) en la memoria de LSASS, y mimikatz las leía directamente. Desactivado por defecto desde Windows 8.1 / Server 2012 R2
- Schannel: SSL, certificados
- ...
-->

## Vamos a ver tres soluciones
<!-- _class: cool-list -->

1. [Desafío-respuesta / firma digital](#32)
1. [Contraseñas](#42)
1. [Tokens](#53)

# Desafío - Respuesta
<!-- _class: lead -->

Basado en firma digital

## Desafío-Respuesta (*Challenge-Response*)

Los sistemas de CAPTCHA son un sistema básico de autenticación por desafío - respuesta: demuestra que eres una persona

Pueden ser un **primer filtro** de entrada a tus sistemas para evitar ataques automáticos

> https://en.wikipedia.org/wiki/CAPTCHA

![bg right:50% w:60%](images/auth/recaptcha.png)

## TLS: autenticación de servidores
<!-- _class: with-warning -->

TLS (https) permite autenticar servidores y (opcionalmente) usuarios:

- **Autenticación de servidor**: el servidor envía su certificado (con su clave pública) al cliente al inicio de la conexión HTTPS, que lo acepta usando PKI, como se ve en el [Tema 7](07-pki.html). En este modo, el usuario se autentica con algún sistema de este tema.
- **Autenticación mutua** (mTLS): servidor y cliente intercambian certificados, que se aceptan por PKI.

Con tener la clave pública de la otra persona no es suficiente: tenemos que **probar** que la otra persona tiene también la privada.

## ¿Es suficiente con que nos presenten una clave pública?

Una CA puede enlazar una clave pública a una identidad: "*esta es sin duda la clave pública de Juan Vera*". Eso es el certificado ([Tema 7](07-pki.html))

Pero que alguien te enseñe el certificado de Juan Vera no es suficiente para que sepas que estas hablando conmigo: mi clave pública (es decir, mi certificado) es público, cualquiera puede obtenerlo y presentarlo.

Se necesita algo más: la persona con la que hablas tiene que tener la clave privada de Juan Vera. Solo así sabrás que sin duda estás hablando con Juan Vera:

1. Tiene la clave pública de Juan Vera, avalada por alguien en quien confiamos (una CA)
1. Además, demuestra que tiene la clave privada de Juan Vera

## Desafío-Respuesta (*Challenge-Response*) usando criptografía asimétrica

Aprovechamos criptografía asimétrica: si tenemos la clave pública de una persona, podemos desafiarle:

- **Alice**: Bob, ¿eres capaz de firmar *8u2348j48749082904* con tu clave privada?
- **Bob**: $RSA_{sk_{Bob}}(8u2348j48749082904) = yuh137321h1238$
- **Alice**: si $RSA_{pk_{Bob}}(yuh137321h1238) = 8u2348j48749082904$, sabe que está hablando con Bob

> https://es.wikipedia.org/wiki/Protocolos_desaf%C3%ADo-respuesta

<!--
Aunque los CAPTCHA son ejemplos sencillos de desafío-respuesta, vamos a centrarnos en protocolos criptográficos

Como parte de otros protocolos, se suele implementar un sistema challenge-response para probar que alguien tiene la clave privada que se corresponde con una clave pública

Fíjate:

- Cuando hablamos con alguien, nos envía su certificado con su clave pública. Con los mecanismos del tema de PKI sabemos que esa es, sin ninguna duda, la clave pública de Bob
- ¿Pero realmente estamos hablando con Bob? En realidad solo estamos hablando con alguien que TIENE la clave pública de Bob, igual que nosotros la tenemos ahora.
- Aunque sepamos que esa es sin duda la clave pública de Bob, aún es necesario asegurarse de que estamos hablando realmente con Bob. Le desafiamos a que firme algo con la clave privada que dice tener.

La notación $RSA_{sk}$ / $RSA_{pk}$ es la de RSA "de libro". En la práctica se firma con un esquema de firma completo (RSA-PSS, ECDSA, EdDSA...), y los protocolos reales no firman un desafío arbitrario a secas: incluyen en lo firmado el contexto (quién, para qué, todo el diálogo anterior) para que la firma no se pueda reutilizar en otro protocolo. Por ejemplo, en TLS 1.3 el servidor firma el hash de todos los mensajes del handshake (mensaje CertificateVerify).
-->

## Proceso del desafío
<!-- _class: two-columns -->

![w:15em](images/auth/desafio-proceso.png)

- Alice tiene que enviar una challenge diferente cada vez, que no sea predecible por un atacante
- Alice necesita algún mecanismo adicional para comprobar que esa clave pública está asociada a Bob ([tema 7](07-pki.html))

<!--

Diagrama editable: https://mermaid-js.github.io/mermaid-live-editor/edit/#pako:eNqNUctqwzAQ_JVFp5Y6l6bQYmjATQyBhgbqqy9raR0L9HBlKRBCvqq3XvNjlWOnNBBKddJqZ3ZmtHvGrSCWso4-AhlOC4kbh7o0EE-mJKfJbHb3YqsUlvlqtR4asY7Pk1M_hbnCLUF7_KpijX3zkn6GWd26QBVClAKFwC951MH69ZrwvEGlyGzouWRP0_vH5qGZ7kp2zcp7kd38QG7_YYMUCOq4rB0K-9vCm_UEdktu4CcnJwtZ15ImS1JKo4EWHQJy6wS6MU2WF3_wo3YwMSuXx08Dg2r8B2t6HkuYJqdRiriPfT-lZL4hTSVL41VQjUH5PvchQkMr0FMupLeOpTWqjhKGwdtiZzhLfYx4Bo07HVGHb7IApH4

-->

## Firma digital como challenge-response
<!-- _class: with-info -->

Fíjate: la firma electrónica sigue este esquema

*Challenge* para Bob: ¿puedes cifrar el hash de tus documentos?

$$
\begin{aligned}
challenge &= hash(documento)\\
firma &= E_{sk_{Bob}}(challenge)
\end{aligned}
$$

En firma electrónica normalmente no hará falta que Alice haga un desafío, **Bob toma la iniciativa y envía su firma junto con el documento original antes de que le desafíen**

Documento: cualquier mensaje que Bob quiera intercambiar. No es solo un .docx, es cualquier mensaje, cadena de texto, parámetro de seguridad...

Cuidado: sin desafío de Alice no hay **frescura**. La firma prueba que Bob firmó el documento, no que Bob esté al otro lado *ahora*: un atacante podría reenviarla (*replay*)

<!--
"Cifrar el hash" es una simplificación que solo describe (aproximadamente) a RSA: mira la diapositiva "Cuidado: cifrar el hash es una simplificación" del [anexo de firma digital](A4-firmadigital.html#16)

Sobre la frescura: por eso, cuando queremos autenticar a alguien en una conexión, el desafío lo escoge quien verifica (Alice), o se firma algo que solo existe en esa conexión, como los valores de Diffie-Hellman de la diapositiva siguiente.
-->

## Protocolo Diffie-Hellman, autenticado
<!-- _class: smaller-font -->

1. Alice y Bob tienen un par de claves RSA $(PK_A, SK_A)$ y $(PK_B, SK_B)$, y se intercambian $PK_A$ y $PK_B$ **en certificados** (si no, un atacante podría sustituirlas por las suyas)
1. *Alice* y *Bob* acuerdan $p$ primo y $g$ generador y además Alice escoge $a$ y Bob escoge $b$ (en secreto)
1. Se envían entre ellos mensajes firmados digitalmente:
    - $Alice \rightarrow Bob: A=g^{a} \mod p, sign_A=E(A, SK_A)$
    - $Bob \rightarrow Alice: B=g^{b} \mod p, sign_B=E(B, SK_B)$
1. Verifican la firma de cada lado:
    - Alice verifica que $B \equiv D(sign_B, PK_B)$
    - Bob verifica que $A \equiv D(sign_A, PK_A)$
    
1. Calculan en secreto:
    - $Alice$: $s = B^{a} \mod p = g^{ab} \mod p$
    - $Bob$: $s = A^{b} \mod p = g^{ab} \mod p$
1. Y usan $s$ como clave de cifrado un algoritmo simétrico

> [Authentication and Authenticated Key Exchanges](https://doi.org/10.1007/BF00124891), Whitfield Diffie and Paul C. Van Oorschot and Michael J. Wiener, 1992.


<!--
En el paso 1, las claves públicas tienen que estar autenticadas (certificados, PKI, o claves conocidas de antemano). Si Alice y Bob se intercambian claves públicas "a pelo", Malloy puede sustituirlas por las suyas y firmar él mismo: volvemos al man in the middle.

En el paso 2, recuerda que, en la realidad, Alice y Bob no usarán g y p cualquiera sino números conocidos que están en los estándares actuales y que sabemos que funcionan correctamente: p primo grande y g generador de un subgrupo de orden grande.

Es decir: Alice y Bob firman los parámetros A y B y, si la firma verifica, Bob sabe que está hablando con Alice y al revés.

Esta versión está simplificada. El protocolo del artículo citado, Station-to-Station (STS), firma los dos valores juntos $(g^a, g^b)$: así cada firma está ligada a esta sesión concreta (frescura, porque incluye el valor aleatorio del otro) y no se puede reutilizar en otra conversación. TLS 1.3 hace algo equivalente firmando todo el handshake.

Por supuesto, esto mismo se puede hacer con Diffie-Hellman sobre curvas elípticas
-->

---

Let's encrypt ([sesión protocolos](A2-protocolos.html)) también usa desafío-respuesta para comprobar la identidad

![center](images/pki/letsencrypt-challenge.png)

## NTLM

NTLMv1: protocolo de autenticación de Windows NT. Mejorado con NTLMv2. En dominios, Kerberos lo sustituye como protocolo por defecto desde Windows 2000 (lo veremos más adelante), pero NTLM se sigue usando como alternativa

Es un protocolo *desafío-respuesta*:

1. Un usuario se conecta a un PC cliente con un dominio, usuario y contraseña
1. El PC cliente crea un hash de la contraseña
1. El PC cliente envía al servidor el nombre de usuario
1. El servidor crea un número aleatorio de 8B y se lo envía al cliente: el *desafío*
1. El cliente cifra el challenge con DES, usando como clave el hash de la contraseña: *respuesta*
1. El servidor envía al controlador de dominio la respuesta para que la valide


> https://www.calcomsoftware.com/ntlm-v1-and-v2-vs-kerberos/
> https://learn.microsoft.com/en-us/windows-server/security/kerberos/ntlm-overview
> https://blog.quest.com/ntlm-authentication-what-it-is-and-why-you-should-avoid-using-it/

<!--
Vemos NTLMv1 simplemente como ejemplo, Microsoft no recomienda seguir usándolo en la actualidad y debería ser sustituido por Kerberos

Los Windows actuales aún soportan NTLM para dar servicio a PCs antiguos. Microsoft declaró obsoleto todo NTLM en 2024, y NTLMv1 se eliminó en Windows 11 24H2 y Windows Server 2025

Detalle técnico: el hash NT (16 bytes) se rellena hasta 21 bytes y se parte en tres claves DES de 7 bytes; cada una cifra el desafío y la respuesta son los 24 bytes resultantes
-->


# Autenticación por contraseña
<!-- _class: lead -->

En esta sección: "contraseña" es algo guardado en una BBDD (una clave, un PIN...)

<!--
La biometría es distinta: cada lectura de una huella es ligeramente diferente, así que no se puede guardar como un hash y comparar hashes. Se guardan plantillas (opcionalmente protegidas con técnicas como los fuzzy extractors) y se comparan por parecido. En los móviles, la plantilla nunca sale del chip seguro (Secure Enclave, TEE).
-->

## "Solución 1": contraseña en claro en la BBDD
<!-- _class: two-columns with-warning -->

![](images/auth/proceso-contrasenyas1.png)

- En la base de datos se guarda el usuario y contraseña
- Si roban la base de datos... ¡roban las contraseñas!
    - Los usuarios suelen reutilizar contraseñas
    - El administrador de la BBDD conoce nuestra contraseña

Nunca uses este método para almacenar contraseñas

<!--
La BBDD podría cifrar las contraseñas, pero eso es una solución parcial: si alguien es capaz de robar la base de datos, es muy posible que también sea capaz de robar la contraseña de cifrado.

Aún así, guardar las contraseñas cifradas es sin duda mejor que guardarlas en claro. Simplemente, hay soluciones mejores que no requieren una contraseña de cifrado, como veremos a continuación

Que el administrador de la BBDD conozca la contraseña es un problema: ¿realmente podemos confiar en él? No sería la primera vez que el ladrón está dentro de casa, y que sea el administrador de sistemas

Diagrama editable: https://mermaid-js.github.io/mermaid-live-editor/edit/#pako:eNp9jzsLwjAUhf9KuKst7hkKljo5KIhblmtyq4EmqXkgUvrfTWtLN890Oee7rwGkUwQcAr0SWUmNxodHIyzLOnRaUllVu9rdObuFhF47tmcXDOHtvPpROZyZumn-QDnNVDlPOp-2zsmc92z2KijAkDeoVT5wmDIB8UmGBPBcKmoxdVGAsGNGU68w0lHp6DzwFrtABWCK7vqxEnj0iVZoeXKhxi_lzVGW
-->

## Solución 2: hash de la contraseña
<!-- _class: two-columns with-warning -->

![](images/auth/proceso-contrasenyas2.png)

- Ventaja: la BBDD no guarda las contraseñas sino sus hashes. Si alguien roba la BBDD, tiene que romper los hashes

Intenta evitar este método para almacenar contraseñas

<!--
Nota: Alice podría enviar o bien su contraseña, o bien su hash. Es normal que Alice envíe a Bob (una página web) la contraseña, pero Bob calcula inmediatamente el hash: Alice se fía de Bob, pero Bob no se fía de la base de datos

Diagrama editable: https://mermaid-js.github.io/mermaid-live-editor/edit/#pako:eNp1kLsOwjAMRX8l8gSiFXuHSlRlYgCpYstiGpdGahPIQwhV_XfSl8oAHu89tq_dQakFQQKWnp5USbnEu8GWKxbq0MiS4jTdZfqWsKv1aKRme3ZBa1_aiIkK5shkeb5CsxW04MVjP4cCG8eBCWqYn7j_EyJWo603y6rtj4Hn03d7PKZd1aUggpZMi1KEM7vB4-BqaonDkElQhX6IxVUfUP8Q6OgopNMGkgobSxGgd7p4qxISZzwt0PyqSew_ELlmNQ
-->

## Análisis de seguridad

- En realidad, queremos un hash criptográfico pero **no un hash rápido**:
    - Bob solo hará la operación una vez, no pasa nada si es costosa
    - Un atacante tiene que hacer fuerza bruta: **interesa que cada intento lleve mucho tiempo**
- Se suele implementar como una serie de hashes. Ejemplo: "calculamos el hash de la contraseña 1024 veces". Así obligaríamos a un atacante a hacer un número descomunal de operaciones para cada prueba. Hoy, PBKDF2 se usa con cientos de miles de iteraciones (OWASP: 600 000 con HMAC-SHA256)
- Problemas:
    - si varios usuarios tienen la misma contraseña... la BBDD lo sabe
    - si se usan contraseñas comunes... se pueden romper con *rainbow tables* o tablas precalculadas de contraseñas

## Solución 3: hash de contraseña + salt
<!-- _class: two-columns with-success -->

![](images/auth/proceso-contrasenya3.png)

- El "*salt*" es algo parecido al "*nonce*" ([Tema 3](03-simetrica.html)): se puede guardar en claro en la BBDD
- El *salt* tiene que ser un valor **totalmente aleatorio y diferente para cada usuario**
- Ya no es posible tener tablas precomputadas

Esta es la solución usada en la actualidad

<!--

Diagrama editable: https://mermaid-js.github.io/mermaid-live-editor/edit/#pako:eNptkE8LwjAMxb9KyUlxw3sPA8c8eVAY3nqJa-YK26r9g8jYd7edmyiYY94vLy8ZoNKSgIOlu6e-okLh1WAnehZq16qK0izb5PrC2dl6NEqzLTuhtQ9t5JsK4sTkRfGBZiW0gpRO4wJKbJ0AJqll_gf7Y5CwBm2ziiOcL_vWf2yPh2-TdIocu5BAR6ZDJcN1Q2QEuIY6EhCzSKrRxziiHwPqbxId7aVy2gCvsbWUAHqny2dfAXfG0wLNH5qp8QUjTmYe

-->

## Análisis de seguridad
<!-- _class: with-info -->

- La BBDD guarda `SALT:hash(SALT:PASSWORD)`
    - No es vulnerable a tablas precalculadas de contraseñas
    - Si dos usuarios tienen la misma contraseña, con gran probabilidad tendrán *salt* diferente así que la BBDD no sabe que las contraseñas son iguales
    - La BBDD no conoce la contraseña original, solo el hash
- La salt tiene que ser aleatoria y diferente para cada usuario
- Es el mecanismo usado en Linux, macOS... y en la mayor parte de las webs
- Excepción importante: Windows. El hash NT es MD4 **sin salt**, por eso funcionan los ataques *pass-the-hash* y las tablas precalculadas

## BCRYPT: Cifrado como "hash", nonce como "salt"
<!-- _class: with-warning -->

![center w:35em](images/auth/bcrypt.png)

Esto es lo que guarda la BBDD para cada usuario

Alternativas más actuales, que además obligan a usar mucha memoria: **Argon2id** (RFC 9106, primera recomendación de OWASP) y scrypt

<!--
- Entrada:
	- `password`. Cuidado: bcrypt solo usa los primeros 72 bytes de la contraseña e ignora el resto
	- `cost`, 10 o 12 son valores usuales
	- `salt`, que se escoge automáticamente. La *salt* cumple un papel parecido al del *nonce*: no es secreta, pero tiene que ser distinta cada vez
- Derivación de clave, que es el proceso lento de Blowfish, se hace $2^{cost}$ veces.
- Cifra con la clave derivada la cadena estándar *OrpheanBeholderScryDoubt* 64 veces.

¿Por qué importa la memoria? Los atacantes usan GPU y hardware específico (ASIC), que calculan miles de hashes en paralelo pero tienen poca memoria por núcleo. Argon2id y scrypt necesitan mucha memoria para cada cálculo, lo que reduce esa ventaja. Argon2id ganó la Password Hashing Competition en 2015.

-->

## Ejemplos
<!-- _class: smaller-font -->

PWD|Bcrypt
--|--
abracadabra|`$2a$12$sWfsiB42yT.LvoyCqAHURujcDUTmEHVUjQHqTP4kL1Zs1p.j4G6Lu`
sesamo|`$2a$12$kWTGyiUbTha.bKpGXyz8ieRIYMAVNaO7gvrZMZ86DKZNgpiJzh49u`
sesamo|`$2a$12$LQbVUSGksM2vCoZiBhmKCerSTe/Uq7BWVgbxFAe8eY/9y3y1P8dzS`

```python
from Crypto.Protocol.KDF import bcrypt, bcrypt_check

password = 'sesamo'

hpwd = bcrypt(password, 12)
# $2a$12$kWTGyiUbTha.bKpGXyz8ieRIYMAVNaO7gvrZMZ86DKZNgpiJzh49u

bcrypt_check(password, hpwd)
# No devuelve nada si es correcta; lanza ValueError si no lo es
```

<!--
Fijaos que ejecutar bcrypt sobre la misma contraseña "sesamo", da resultados diferentes. De esta forma se puede guardar las contraseñas repetidas sin que nadie pueda saber que son repetidas

En PyCryptodome, bcrypt_check() no devuelve True/False: si la contraseña es incorrecta lanza una excepción ValueError. Hay que capturarla con try/except.
-->

## Windows: contraseñas en C:\Windows\System32\config\SAM

```
# cmd como administrador
reg save hklm\sam dump_sam
reg save hklm\system dump_system
# Kali
impacket-secretsdump -sam dump_sam -system dump_system LOCAL

Administrator:500:aad3b435b51404eeaad3b435b51404ee:31d6cfe0d16ae931b73c59d7e0c089c0:::
Guest:501:aad3b435b51404eeaad3b435b51404ee:31d6cfe0d16ae931b73c59d7e0c089c0:::
DefaultAccount:503:aad3b435b51404eeaad3b435b51404ee:31d6cfe0d16ae931b73c59d7e0c089c0:::
WDAGUtilityAccount:504:aad3b435b51404eeaad3b435b51404ee:24808320c9cea82de7d097a7684552ce:::
Juan:1001:aad3b435b51404eeaad3b435b51404ee:8846f7eaee8fb117ad06bdd830b7586c:::
```

> https://www.windows-active-directory.com/windows-security-account-manager.html
> https://medium.com/@petergombos/lm-ntlm-net-ntlmv2-oh-my-a9b235c58ed4

<!--
Formato: usuario:RID:hash LM:hash NT:::

- aad3b435b51404eeaad3b435b51404ee es el hash LM vacío: LM está desactivado desde Windows Vista
- 31d6cfe0d16ae931b73c59d7e0c089c0 es el hash NT de la contraseña vacía (cuentas sin contraseña o desactivadas)
- 8846f7eaee8fb117ad06bdd830b7586c es el hash NT de "password". Como no hay salt, es el mismo en todos los Windows del mundo: búscalo en Internet y lo encontrarás

Desde Windows 10 1607 los hashes del SAM están cifrados con AES y herramientas antiguas como samdump2 ya no funcionan; impacket-secretsdump sí. Las cuentas de dominio no están en el SAM, sino en el archivo NTDS.dit de los controladores de dominio.
-->

## Linux: contraseñas en /etc/shadow

```
sudo cat /etc/shadow

systemd-timesync:*:18111:0:99999:7:::
systemd-network:*:18111:0:99999:7:::
systemd-resolve:*:18111:0:99999:7:::
juanvi:$6$NBwuq8iqV6NYjJz6$jUHQcX51818121212yKjklasfjksf871l120kskLkjsadslkfok11l210io0/.:18293:0:99999:7:::
messagebus:*:18293:0:99999:7:::
```

Formato `$id$salt$hash`: `$6$` es SHA-512-crypt; Debian 11+ y Ubuntu 22.04+ usan por defecto yescrypt (`$y$`)

# Sesiones por tokens
<!-- _class: lead -->

En esta sección, *credenciales* es lo que el usuario tenga para autenticarse: 2FA, contraseñas, certificados...

## Problema

Imagina una petición con HTTP (o HTTPS)

```http
GET / HTTP/1.1
Host: www.vuelasim.com
Authorization: Basic YWxpY2U6c2VzYW1l
...
```

La cabecera *Authorization* (esquema *Basic*) incluye el usuario y la contraseña en claro, solo codificados en Base64

```bash
$ echo 'YWxpY2U6c2VzYW1l' | base64 -d
alice:sesame
```

Para evitar enviar siempre la contraseña: sesiones por tokens

<!--
Base64 no es cifrado: cualquiera que vea la cabecera tiene la contraseña. Por eso Basic solo es aceptable dentro de HTTPS.

Existe otro esquema, Digest, que envía un hash de la contraseña combinado con un desafío del servidor, pero hoy apenas se usa.
-->


## Sesiones por token

1. El usuario envía sus credenciales
2. Si es correcto (ver sección anterior), el usuario recibe un token: **token de sesión**
3. Para el resto de peticiones el usuario envía **solo** el token
4. En cada petición, el servidor verifica que el token es correcto
    - el token **podría** estar firmado digitalmente, o protegido con un MAC o cifrado autenticado con una clave que solo conoce el servidor
    - el token **podría** ser un número aleatorio guardado en la base de datos
    - (opcional, pero muy recomendable) con cada nueva petición, el token se renueva

> https://sherryhsu.medium.com/session-vs-token-based-authentication-11a6c5ac45e4

## Proceso
<!-- _class: two-columns -->

![](images/auth/proceso-tokens.png)

- Hay una verificación inicial de usuario
- El token es $E_ {K_{Bob}}(Alice, caducidad)$, con cifrado autenticado (AEAD)
- Una vez obtenido el token, Alice lo incluye siempre en las siguientes peticiones: mientras no caduque el token, no tiene que volver a enviar credenciales
- Cuando Bob recibe una nueva petición, comprueba:
    - que el token es auténtico (la etiqueta de autenticación verifica)
    - que el token no ha caducado

<!--
Observa: El token está cifrado con una clave **que solo conoce Bob**

Cuidado: cifrar no es suficiente. Con un cifrado sin autenticación (por ejemplo AES-CTR o AES-CBC a secas), un atacante podría modificar bits del token (cambiar "Alice" por "Admin", alargar la caducidad...) y Bob lo descifraría sin notar nada. Hay que usar cifrado autenticado (AES-GCM, ChaCha20-Poly1305), un MAC (HMAC) o una firma digital, como hacen los JWT.

En esta transparencia se muestra el caso de que el usuario utilice nombre/contraseña para autenticarse, pero funciona exactamente igual si usa un servicio no-password como el de Google:

1. El usuario entra en la web manolita.com, que utiliza Google como autenticación
2. Google confirma la identidad del usuario en el móvil y avisa a manolita.com
3. manolita.com envía al usuario un token de autenticación

Diagrama editable: https://mermaid-js.github.io/mermaid-live-editor/edit/#pako:eNptkU1OwzAQha8ymlUrHCG2liiiDasuilSx82aIJ8QisYN_hFDVU3EELobzU1SkeDnzvffs5xNWTjNKDPyR2FZcGnrz1CkL-Ty2puJis7nZulcJLyGRNw5u4ZlC-HReT1Rejsy2LP-geZNHeVWMcoVHaqNC0NxC-octGAhoKDSrQSIvcesF18P-2qMYbywhune2cA87U3vSbjXHiTtonKf10ut6jqYyP99WTOpr2xGYPA_7h6VAz6FPHCIpiwI79h0ZnWs9DbDC2HDHCocSNNeUhh6UPWc09ZoiP2kTnUdZUxtYIKXojl-2Qhl94gs0f800PP8Cu0KNqw
-->

## Tipos de token

1. $E_ {K_{Bob}}(Alice, caducidad)$: cifrado autenticado (o firma) de la identidad de Alice y una caducidad
1. Un número completamente aleatorio generado para cada usuario y guardado en la base de datos
    - En este caso, cada nueva petición puede exigir un nuevo token: en la respuesta se incluye el token a utilizar en la siguiente petición

## ¿Dónde se guarda el token?

En un entorno web, es común guardar el token dentro de una cookie asociada a una página web. Las cookies se envían en la cabecera de la petición HTTP. Atributos recomendados: `HttpOnly`, `Secure`, `SameSite`

En APIs, lo habitual es la cabecera `Authorization: Bearer <token>`

Los elementos ocultos de un formulario POST se usan sobre todo para tokens anti-CSRF

![center w:15em](images/auth/token-locations.png)

<!--
- HttpOnly: el JavaScript de la página no puede leer la cookie, así que un ataque XSS no puede robarla
- Secure: la cookie solo se envía por HTTPS
- SameSite: el navegador no envía la cookie en peticiones que vienen de otras webs, lo que frena los ataques CSRF
-->

> [How To Submit Your Security Tokens to an API Provider](https://medium.com/@robert.broeckelmann/how-to-submit-your-security-tokens-to-an-api-provider-pt-1-4a68df35843a). Robert Broeckelmann, 2017


## Análisis de seguridad

- Un atacante podría robar tokens: [Mimikatz](https://github.com/gentilkiwi/mimikatz), [Koh](https://specterops.io/blog/2022/07/07/koh-the-token-stealer/), [RedLine](https://flare.io/learn/resources/blog/redline-stealer-malware/)...
- Si un atacante consigue el token de seguridad, solo será válido hasta que caduque
- Un atacante podría obligarnos a enviar un token válido a una página web:
    - [Cross site scripting](https://owasp.org/www-community/attacks/xss/)
    - [Cross-site request forgery](https://blog.cobalt.io/a-pentesters-guide-to-cross-site-request-forgery-csrf-57adedbad4be)

Para solucionarlo: usa tokens con caducidad tan corta como sea posible. Idealmente: tokens de un solo uso. Cada respuesta incluye el token que hay que usar en la petición siguiente

## Servidores de autenticación
<!-- _class: two-columns -->

![](images/auth/proceso-servidores.png)

- El uso de tokens nos permite tener servidores especializados en la autenticación, que son independientes del servicio
- El servicio final no necesita conocer usuario y contraseña, solo validar que el token viene desde el servidor de autenticación.
    - Verificación: el token está firmado con la clave privada del servidor de autenticación

<!-- Diagrama editable: https://mermaid-js.github.io/mermaid-live-editor/edit/#pako:eNpdkEFOAzEMRa9ieQViKsQ2EkUFuuoCJMQuG5N4mIiZZHAcEKp6Ko7AxQhNixBeWf7v-8veokue0WDm18LR8W2gZ6HJRqi1GoPjxXJ5tio6ZJY3FgOPuZCEBOdwTzm_J_EH-JepjsXeakDTC0e4hJvQC_l0Upq5u4AhCZ3-i7lOTwZm1uDC12fsmrsxVarEHmg77zZXf5VjoHCeC2clG7HDiWWi4Ot92x_Yog48sUVTW889lVEt2riraJk9Ka990CRoehozd0hF08NHdGhUCh-hw4_acPcNO9hsng-->

---

![](images/auth/payment-tokenization.png)

> https://es.wikipedia.org/wiki/Token_(inform%C3%A1tica)

<!--
En el ejemplo un sistema de pagos por tokens: queremos poder comprar desde una APP o una web, pero no nos interesa darle a la web nuestra tarjeta de crédito o nuestra contraseña de Paypal

Podemos usar tokens, que se validan y caducan en cada paso, y así no hace falta decirle nuestra tarjeta de crédito a nadie
-->

## Security Assertion Markup Language

Security Assertion Markup Language (SAML) es un estándar abierto de **autenticación** basado en XML

- **Proveedor de identidad**: realiza la autenticación del usuario y provee tokens al usuario
- **Proveedor de servicio**: confía en el proveedor de identidad y da acceso al servicio

> https://en.wikipedia.org/wiki/SAML-based_products_and_services
> https://www.okta.com/identity-101/saml-vs-oauth/

---

![center w:40em](images/auth/SAML-flow-21.png)

> https://learn.microsoft.com/en-us/entra/architecture/auth-saml?source=recommendations

## Beneficios de SAML

- Mejora en la experiencia de usuario: solo tienes que autenticarte en un sitio
- Las credenciales solo se envían a un solo proveedor de identidad
- Gestión centralizada de identidades, que es muy útil en empresas

## Autenticación por tokens

Una vez el usuario está autenticado por un proveedor de identidad, puede autenticarse en otros servicios usando tokens

Veremos:

- Un **formato** de token: JSON Web Token (JWT)
- Un protocolo de **autorización**: OAuth 2.0
- Un protocolo de **autenticación** construido sobre OAuth: OpenID Connect
- Un protocolo de **autenticación** para redes corporativas: Kerberos

## JSON Web Token (JWT)

![center w:35em](images/auth/jwt.png.webp)

> <https://www.cronj.com/blog/what-is-json-web-token-jwt>

---

![center](images/auth/jwt_ng1_en.png)

> <https://research.securitum.com/jwt-json-web-token-security/>

## OAuth
<!-- _class: smaller-font -->

OAuth es un gestor de **autorizaciones**. Un usuario puede delegar el acceso a terceros a su cuenta de Google, Facebook, X (Twitter)... sin necesidad de compartir contraseña

1. El usuario accede a un servicio de terceros (aplicación, página web...) que necesita acceder a su cuenta de X, sus fotos de Google...
2. X o Google autentican al usuario en su propia web (el tercero nunca ve la contraseña)
3. X o Google preguntan al usuario si realmente quiere delegar el acceso a un tercero
4. X o Google envían a la aplicación de terceros un **token de acceso** que la aplicación puede usar para acceder al contenido protegido

![bg right:40% w:100%](images/auth/oauth_overview.png)

> https://aaronparecki.com/oauth-2-simplified/
> https://docs.oracle.com/cd/E55956_01/doc.11123/oauth_guide/content/oauth_intro.html

<!--
El token de acceso de OAuth dice "esta aplicación puede leer las fotos de este usuario", pero no está pensado para decirle a la aplicación quién es el usuario. Usar OAuth a secas como sistema de login ha provocado muchas vulnerabilidades: para eso existe OpenID Connect (siguiente diapositiva).

La versión en preparación, OAuth 2.1, recoge las buenas prácticas actuales: PKCE obligatorio y elimina flujos inseguros como el "implicit grant".
-->

---
<!-- _class: with-warning -->

[![center](images/auth/twitter-oauth.png)](https://twitter.com/LittleJoeTables/status/1366098640482230281)

Cuidado: ¡implementar OAuth es complicado!

## OpenID Connect (OIDC)
<!-- _class: with-info -->

Capa de **autenticación** sobre OAuth 2.0: es lo que hay detrás de los botones "Iniciar sesión con Google / Microsoft / Apple"

- Mismo flujo que OAuth, pero el proveedor de identidad entrega además un **ID token**
- El ID token es un JWT firmado por el proveedor con la identidad del usuario: quién es (`sub`, `email`...), para qué web es (`aud`), quién lo emite (`iss`) y cuándo caduca (`exp`)
- La web verifica la firma con la clave pública del proveedor

SAML y OIDC resuelven el mismo problema: SAML (XML) domina en entornos corporativos y OIDC (JSON) en webs y aplicaciones móviles

> https://openid.net/developers/how-connect-works/

## Kerberos

- Desarrollado en el MIT en los 80
- Separa:
    - el servidor de autenticación (AS)
    - el servidor de tickets (TGS)
    - servicios finales
- Redes Windows corporativas: el *Authserver* es el *Domain Controller*


![right:50% w:100% bg](images/auth/kerberos-protocol.svg)

> Fuente: https://es.wikipedia.org/wiki/Kerberos
> [The Kerberos Network Authentication Service (V5) (RFC 4120, 2005)](https://datatracker.ietf.org/doc/html/rfc4120)

<!--
Kerberos se utiliza, por ejemplo, en redes Windows corporativas: un usuario de dominio se autentica en el DC y obtiene un token que luego puede utilizar en cualquier ordenador de la empresa

CUIDADO: en los ciberataques actuales, los atacantes buscan por todos los medios hacerse con estos tokens
-->

## Windows

![bg right w:100%](images/auth/sspi.png)

- Identidades gestionadas de forma centralizada: **Active Directory**
- Atenticación: Smartcard, PIN, contraseña, biometría...
- Los hashes de las contraseñas locales se guardan en el SAM; los de dominio, en `NTDS.dit` en el controlador de dominio
- Los tickets/hashes se mantienen en la RAM del PC: LSASS
    - Tickets Kerberos
    - Hashes NT o LM

> https://www.elastic.co/blog/introduction-to-windows-tokens-for-security-practitioners

---

![](images/auth/1-windows-logon-session-access-blog-windows-tokens-for-defenders.png)

## Ataques

Se han descrito ataques contra TODOS estos sistemas

- [Reflection attack](https://en.wikipedia.org/wiki/Reflection_attack)
- [Pass the hash](https://en.wikipedia.org/wiki/Pass_the_hash)
- [Pass the token](https://o365blog.com/post/prt/)
- ...

El problema de la autenticación segura aún está a medio resolver en entornos complejos

![bg right:60% w:100%](images/auth/mimikatz.png)

## *Lateral movement*

Piensa en una red Windows: si un atacante controla un equipo y se pone a escuchar las contraseñas que los trabajadores usan en ese equipo en concreto... ¡podría aprovechar estas contraseñas en otros equipos!

Esto no es tan raro: es la etapa *lateral movement* en cualquier ataque cibernético

![bg right w:100%](images/auth/lateralmovement.jpg)

# Ataques contra el doble factor de autenticación
<!-- _class: lead -->

## Ataques

- Captura de tokens con página *Adversary-in-the-middle*
- Ataques de ingeniería social por SMS / mensajería / llamadas
    - "Tengo que verificar su identidad: dígame el número que le han enviado por SMS"
- Fatiga de MFA: inundar a la víctima de notificaciones hasta que acepte una
- *SIM swapping*: duplicado de la SIM para recibir los SMS de la víctima
- Robo del token desde el dispositivo de la víctima: *pass the cookie*
- Soporte a protocolos antiguos que no necesitan 2FA
- Códigos de recuperación en espacios no protegidos

## Adversary-in-the-middle

![center w:30em](images/auth/2fa-attack1.png)

- El adversario presenta una web falsa y tiene abierta una sesión con la legítima
- Cuando la legítima pregunta por el 2FA... el adversario se lo pregunta a la víctima

<!--
Hay kits de phishing que automatizan este ataque, como Evilginx: hacen de proxy entre la víctima y la web real y se quedan con la cookie de sesión una vez superado el 2FA.

Funciona contra contraseñas, SMS, códigos TOTP (Google Authenticator) y notificaciones push. No funciona contra passkeys / FIDO2: la firma está ligada al dominio, y en la web falsa no hay nada que firmar.
-->

> https://argonsys.com/microsoft-cloud/library/token-tactics-how-to-prevent-detect-and-respond-to-cloud-token-theft/
> https://vimeo.com/308709275

## Pass-the-cookie

![center](images/auth/2fa-attack2.png)

- El adversario compromete el dispositivo de la víctima y le roba el token de autenticación

> https://argonsys.com/microsoft-cloud/library/token-tactics-how-to-prevent-detect-and-respond-to-cloud-token-theft/

## Defensa: MFA resistente al *phishing*
<!-- _class: with-success -->

- **Passkeys / FIDO2**: la firma está ligada al dominio, así que una web falsa no consigue nada útil. Frena el *adversary-in-the-middle*, el phishing y la ingeniería social ("dígame el código")
- Evita SMS y llamadas como segundo factor
- Notificaciones push con **número de confirmación** (el usuario teclea el número que ve en la pantalla de login) para frenar la fatiga de MFA
- Desactiva los protocolos antiguos sin 2FA
- Tokens de sesión de corta duración y ligados al dispositivo

> https://www.cisa.gov/sites/default/files/publications/fact-sheet-implementing-phishing-resistant-mfa-508c.pdf

<!--
Ningún método protege contra pass-the-cookie si el dispositivo está comprometido: una vez el usuario ha superado el 2FA, la cookie de sesión es lo único que hace falta. Por eso se trabaja en ligar los tokens al dispositivo (por ejemplo, Device Bound Session Credentials en Chrome, o los Primary Refresh Tokens de Microsoft ligados al TPM) y en acortar su duración.
-->

# Resumen y referencias
<!-- _class: lead -->

## Resumen

- La autenticación es el servicio para probar que realmente estamos hablando con otra persona
- Si tenemos su clave pública, podemos desafiarle a que firme algo con su clave privada
- Si usamos usuario y contraseña, la base de datos no puede guardar esa información en claro
    - hash + salt
    - Argon2id / scrypt / bcrypt
- Lo ideal es que solo tengamos que "probar nuestra identidad" una vez, y el resto de peticiones funcionamos con tokens
- Las *passkeys* (FIDO2) sustituyen la contraseña por un desafío-respuesta con firma digital, resistente al phishing

## Recomendaciones generales

1. No uses datos personales o reconocibles en tus contraseñas
2. Usa contraseñas fuertes. Idealmente: totalmente aleatorias
3. No uses la misma contraseña en varios sitios
4. Implementa comprobación de contraseñas:
    - Detección de contraseñas comunes o sencillas
    - Detección de contraseñas que ya se han usado
    - Detección de contraseñas que ya se han hecho públicas: https://haveibeenpwned.com/
5. Acompáñalas siempre de un doble factor de autenticación (2FA), idealmente resistente al phishing (passkeys, FIDO2)
6. Usa un gestor de contraseñas. Ejemplos: KeePass, 1Password, LogMeOnce, Bitwarden...
7. Educa a tus usuarios contra ataques de phishing

---

Pero procura no forzar a usar las "reglas tontas"

[![center](images/auth/dumbpass.png)](https://dumbpasswordrules.com/sites/)

¿Sabrías explicar por qué?

<!--
Si fuerzas "reglas para las contraseñas"...

- Baja la entropía de las contraseñas: los atacantes ya no tienen que probar contraseñas que no contengan  números
- No evitas que los usuarios acaben usando contraseñas sencillas que cumplan las reglas: S3samo!
- No evitas "trucos" como "Sesamo2022" "Sesamo2023"

El NIST SP 800-63B-4 (2025) prohíbe exigir reglas de composición (mayúsculas, números, símbolos...) y cambios periódicos. En su lugar: longitud mínima (15 caracteres si la contraseña es el único factor, 8 si hay 2FA), permitir al menos 64 caracteres y comprobar las contraseñas contra listas de contraseñas filtradas o comunes.
-->

## Referencias

- [WebAuthn 101 - Demystifying WebAuthn](https://i.blackhat.com/USA-19/Thursday/us-19-Brand-WebAuthn-101-Demystifying-WebAuthn.pdf). Christiaan Brand, Google. Blackhat 2019
- [Kerberos Authentication Explained | A deep dive](https://www.youtube.com/watch?v=5N242XcKAsM)
- [What is OAuth really all about - OAuth tutorial - Java Brains](https://www.youtube.com/watch?v=t4-416mg6iU)
- [Why We Hash Passwords](https://dzone.com/articles/why-we-hash-passwords)
- [How SAML Authentication Works](https://auth0.com/blog/how-saml-authentication-works/#What-is-SAML)
- [NTLM v1 and NTLM v2 vs Kerberos](https://www.calcomsoftware.com/ntlm-v1-and-v2-vs-kerberos/)

---
<!-- _class: last-slide -->

