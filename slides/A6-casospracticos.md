---
marp: true
title: Criptografía - Casos Prácticos
author: Juan Vera
paginate: true
keywords: casos prácticos,autenticación,drm,dlp,supernote,bambu,bambulabs
footer: '[Inicio](index.html)'
headingDivider: 2
theme: marp-viu
---

<style>
    /* You can add custom style here. VSCode supports this.
    Other editor might need these custom code in
    the YAML header: section: | */
</style>

# Casos Prácticos
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Bambu Labs](#4)
1. [Supernote](#26)
1. [Resumen y referencias](#44)

---

**Advertencia**:

En esta presentación vamos a hablar de productos comerciales para explorar sus capacidades y problemas de seguridad si los hubiera

Esta presentación no está apoyada por ninguno de estos productos comerciales, ni los respalda, ni los critica

Simplemente aprovecha estos casos para hablar sobre comunicación en ciberseguridad, DRM, actualizaciones, implementación de medidas de seguridad...

# Bambu Labs
<!--
_class: lead
header: Bambu Labs
-->

Reinventar la rueda, comunicación de la seguridad, actualizaciones de dispositivos

## Impresoras 3D

![bg right](images/cases/printer.jpg.png)

Existen varias marcas: Anycubic, Elegoo, BambuLabs...

Vamos a ver un caso que sucedió en enero de 2025 con el ecosistema de BambuLabs

---
<!-- _class: two-columns-33 -->

- **Ecosistema original**
- Acceso preferente a través de la cloud
- Aplicaciones de terceros
- Filamento de terceros
- Periféricos de terceros

![center w:30em](images/cases/BambuEcosystem.png)

<!--

Puedes conectar a la impresora:

- Con Studio desde red local
- Con Studio desde la nube
- Con la aplicación móvil
- Con la interfaz táctil de Bambu
- Gestor de filamento AMS
    - Con filamento marca Bambu
    - Con filamento de terceros
- De terceros:
    - Interfaz táctil extra
    - Aplicaciones extra

-->

## Actualización de seguridad enero de 2025

*As part of our ongoing commitment to enhance the overall security of our products, we are introducing an authorization and authentication protection mechanism for the connection and control of Bambu Lab 3D printers. This step is a significant security enhancement to ensure only authorized access and operations are permitted.*

*This change is mitigating any risk of [remote hacks](https://www.bitdefender.com/en-au/blog/hotforsecurity/someone-is-hacking-3d-printers-to-warn-owners-of-a-security-flaw) or [printer exposure issues](https://www.csoonline.com/article/566223/over-3700-exposed-3d-printers-open-to-remote-attackers.html) that have happened in the past and also lower the risk of [abnormal traffic or attacks](https://wiki.bambulab.com/en/security-incidents-cloud-traffic)*

> [Firmware Update Introducing New Authorization Control System](https://blog.bambulab.com/firmware-update-introducing-new-authorization-control-system-2/)

---
<!-- _class: two-columns-33 -->

- Acceso a través de cloud
- Otras aplicaciones: necesidad de un puente "Bambu Connect" que se ejecuta en local
- Todo firmado digitalmente por la cloud o Bambu Connect
- Filamento de terceros aún permitido

![center w:30em](images/cases/BambuEcosystem2.png)

## El anuncio provocó "una revuelta" en la comunidad

- 16 de enero de 2025: [Anuncio inicial de Bambu](https://blog.bambulab.com/firmware-update-introducing-new-authorization-control-system-2/)
    - Actualización de firmware que exigirá control de acceso mediante firma digital para el uso de la impresora
- 17 de enero: [Why you should care about Bambu Labs removing third-party printer access, and what you can do about it ](https://www.reddit.com/r/BambuLab/comments/1i3gq1t/why_you_should_care_about_bambu_labs_removing/)
    - Llamadas a "boicot" / "desactiva actualizaciones" / "este es el primer paso hacia el modelo de impresión en papel de HP"
- 20 de enero, [respuesta de Bambu](https://blog.bambulab.com/updates-and-third-party-integration-with-bambu-connect/)
    - Posibilidad de uso de un "developer mode" que desactiva la seguridad de las impresoras

---

- Bambu dice que quiere evitar:
    - Que no se pueda imprimir sin autorización: Access Control
    - "Hackeos": que se pueda usar la impresora como medio de acceso a una red
    - [Dar soporte de seguridad a granjas comerciales](https://blog.zaxe.com/how-to-start-and-maintain-a-3d-printing-farm/)
    - Uso excesivo de su propia cloud
- Los usuarios temen:
    - "Bambu quiere que todo pase por sus servidores"
    - Bambu quiere evitar que se use filamento / software / interfaces de terceros
    - ¿Se puede imprimir sin conexión a Internet? La nube de BambuLabs falla a veces

## Problemas
<!-- _class: with-warning -->

1. La importancia de la comunicación en seguridad
1. ¿Realmente es necesario?
1. ¿Cómo se actualiza un hardware?
1. ¿Realmente es una solución?

No te quedes en el detalle de impresoras 3D. Todos estos problemas se pueden aplicar también a otros escenarios

## La importancia de la comunicación en seguridad

O cómo tener un problema reputacional cuando intentas solucionar un problema de seguridad

- Los usuarios no notaban que fuese una necesidad... incluso percibían que estaban perdiendo funcionalidad
- No hubo comunicación previa con terceros afectados: [Panda](https://biqu3d.com/blogs/news/pandas-love-bamboo), [Orca](https://github.com/SoftFever/OrcaSlicer/pull/8103#issuecomment-2612855023)
- Comunicación deficiente: [Bambu's Gaslighting Masterclass: Denying their own documented restrictions ](https://www.youtube.com/watch?v=W6MybDJfmmY)

![bg right:15% h:100%](images/cases/youtubers-rant.png)

---
<!-- _class: smaller-font -->

Los equipos de seguridad necesitamos comunicar conceptos complejos a gente que no tiene ningún interés en ellos

- Cómo "vender" algo que el cliente no ha pedido
- Empatía
- Comunicación efectiva de qué ha sucedido y por qué
- Comunicar sin alarmar
- Dificultades añadidas en entornos internacionales

![bg left](images/cases/softskills.png)


> [The myth of "soft skills": Why intelligence teams need strong communicators](https://redcanary.com/blog/threat-intelligence/strong-communicators/)
> [The Essential Soft Skills that Cybersecurity Professionals Need to Succeed](https://www.eccu.edu/blog/cybersecurity/soft-skills-cybersecurity-professionals/)
> [Mind the Tech Gap Addressing the Conflicts between IT and Security Teams](https://www.routledge.com/Mind-the-Tech-Gap-Addressing-the-Conflicts-between-IT-and-Security-Teams/Robinson/p/book/9781032206172)

## ¿Realmente es necesario?

[![center w:40em](images/cases/printing-penises.png)](https://www.reddit.com/r/BambuLab/comments/1i3euzi/comment/m7m6ar2/)

---
![center](images/cases/anycubic-hacked.png)

> [Someone is hacking 3D printers to warn owners of a security flaw ](https://www.bitdefender.com/en-au/blog/hotforsecurity/someone-is-hacking-3d-printers-to-warn-owners-of-a-security-flaw)
> [Over 3,700 exposed 3D printers open to remote attackers](https://www.csoonline.com/article/566223/over-3700-exposed-3d-printers-open-to-remote-attackers.html?ref=blog.bambulab.com)
> [ 30 million unauthorized requests per day to Bambu Cloud](https://wiki.bambulab.com/en/security-incidents-cloud-traffic)

---
<!-- _class: smaller-font -->

- La seguridad de tu casa / oficina es tan fuerte como el eslabón más débil
- Peligro de [movimiento lateral](https://www.crowdstrike.com/en-us/cybersecurity-101/cyberattacks/lateral-movement/)
- Riesgo de [redes de bots](https://www.a10networks.com/glossary/what-is-a-botnet-iot-botnet/)
- Consumo excesivo de recursos, para el usuario y para el operador de la nube
- Problemas de reputación de Bambu por hardware / software de terceros
- Necesidad de sistemas robustos para controlar [granjas de impresión](https://www.reddit.com/r/BambuLab/comments/1an244o/i_was_told_you_guys_might_think_my_bambu_farm_is/)

> [What are Internet of Things (IoT) attacks?](https://www.paubox.com/blog/what-are-internet-of-things-iot-attacks)
> [The Rise of IoT Attacks: Endpoint Protection Via Trending Technologies](https://www.eccouncil.org/cybersecurity-exchange/ethical-hacking/the-rise-of-iot-attacks-endpoint-protection-via-trending-technologies/)


![bg left](images/cases/smarthome.png)

<!-- background: https://www.investopedia.com/terms/s/smart-home.asp -->

---

Riesgos:

- Protección de la propiedad intelectual
- Robo de propiedad intelectual
- Defectos intencionales en los modelos a imprimir
- Disponibilidad: dejar sin servicio una granja de impresión

Propuestas:

- Evaluación de riesgos
- Inspeccionar la seguridad de los sistemas
- Usar segmentación de red
- Protocolos de seguridad y autenticación
- Cifrado


> [Cybersecurity Best Practices for 3D Printing Operations](https://3dprint.com/306615/cybersecurity-best-practices-for-3d-printing-operations/)

## ¿Cómo se actualiza un hardware?

**Problema**: ecosistemas con muchos dispositivos diseñados para durar décadas: [IoT](https://es.wikipedia.org/wiki/Internet_de_las_cosas), pero también redes [SCADA](https://es.wikipedia.org/wiki/SCADA) e [infraestructuras críticas](https://es.wikipedia.org/wiki/Infraestructura_cr%C3%ADtica)

**Problema**: ¿cómo evitar que un atacante "actualice" un dispositivo (iluminación / router / impresora...) con un firmware comprometido?

**Solución**: firma digital de las actualizaciones de firmware

**Problema**: los certificados tienen una fecha de caducidad, ¿podrán actualizarse los dispositivos DESPUÉS de la fecha de caducidad del certificado del fabricante? ¿Y si se rompen los algoritmos de firma? ¿O se compromete la clave privada del fabricante? ¿Es un caso de obsolescencia programada?

---

![bg left:60% w:100%](images/cases/firmware-update.png)

- Integridad y autenticidad... con y sin un atacante con capacidades cuánticas
- Posibilidad de volver atrás
- ¿Acceso físico? ¿Carga segura del sistema operativo? Ejemplo: la Nintendo Switch ([Fusée Gelée](https://en.wikipedia.org/wiki/Boot_ROM), 2018), un fallo en la ROM de arranque que no se puede parchear

> [Firmware Security: Testing & Certification of your Firmware Update Loader](https://www.tuvit.de/en/services/hardware-software-evaluation/secure-firmware-updates/)
> [Next Steps for the Cybersecurity for IoT Program in the Development of a Federal Profile of NISTIR 8259A](https://pages.nist.gov/FederalProfile-8259A/nontechnical/update/)

---
<!-- _class: with-success -->

Los dispositivos que fabricamos hoy seguirán funcionando cuando haya que retirar RSA y las curvas elípticas: sus firmas de firmware deben poder migrar a [criptografía post-cuántica](10-postcuantica.html)

Fecha|NIST (EEUU)|Unión Europea
--|--|--
Finales de 2026|-|Empezar la transición: inventario y planes nacionales
2030|RSA/ECC de 112 bits obsoletos|Migrar los sistemas de alto riesgo y las infraestructuras críticas
2035|RSA/ECC prohibidos|Migrar todos los sistemas que sea posible

Primer paso: **inventario** de dónde y cómo se usa la criptografía (incluido el firmware de los dispositivos)

> [NIST IR 8547](https://csrc.nist.gov/pubs/ir/8547/ipd), noviembre 2024. [Coordinated Implementation Roadmap for the transition to Post-Quantum Cryptography](https://digital-strategy.ec.europa.eu/en/library/coordinated-implementation-roadmap-transition-post-quantum-cryptography), Comisión Europea, junio 2025. Más detalles en el [tema 10](10-postcuantica.html)

## ¿Bambu Connect es una solución?

- Bambu Connect solo se autentica a sí mismo, no al usuario
- Bambu Connect (una aplicación que instalas en tu PC) **incluye su certificado X.509 y la clave privada con la que firma los comandos**: una clave privada que se distribuye a todos los usuarios deja de ser privada
- Al día siguiente de presentar Bambu Connect... [Bambu Connect’s Authentication X.509 Certificate And Private Key Extracted](https://hackaday.com/2025/01/19/bambu-connects-authentication-x-509-certificate-and-private-key-extracted/)

[![center](images/cases/bambu-private.png)](https://hackaday.com/2025/01/19/bambu-connects-authentication-x-509-certificate-and-private-key-extracted/)

---

Cuidado: hemos visto mecanismos de autenticación de entidades diferentes

- En la [sesión de firma electrónica](A4-firmadigital.html), vimos la diferencia entre firma y sello, y sus niveles (simple, avanzada y cualificada)
    - Las firmas y sellos avanzados y cualificados usan la misma tecnología (clave pública y certificados)
    - Pero la firma es para personas físicas y el sello para personas jurídicas. La firma cualificada (certificado y dispositivo cualificados) equivale a la manuscrita
- En la [sesión de BEC](13-bec.html), vimos que el DKIM es una firma electrónica que se añade a los correos electrónicos e identifica al dominio que firma (el del remitente o su proveedor), no a la persona que lo envía
- En la [sesión de autenticación](11-autenticacion.html), vimos que OAuth sirve para delegar autorizaciones a una aplicación, y que para autenticar al usuario hace falta OpenID Connect
- La solución de Bambu Connect... solo identifica al propio Bambu Connect frente a la impresora, no al usuario

---
<!-- _class: with-success -->

- Todos los clientes (impresora, software, usuarios...) deberían usar tokens gestionados con OAuth (o similar) para autenticarse en la cloud
- Confirmación física en la impresora para comandos "peligrosos"
-  Cifrado extremo a extremo (desde el cliente a la impresora) de los comandos que se envían, de forma que la cloud no pueda leerlos: [modelo WhatsApp](https://faq.whatsapp.com/820124435853543)
- API estable y comunicación con todas las partes involucradas

No reinventes la rueda con la seguridad, usa mecanismos conocidos

> [The Best Architecture Design to Solve All Those Security Issues](https://www.reddit.com/r/BambuLab/comments/1i5t1fy/the_best_architecture_design_to_solve_all_those/)

## Para los curiosos, más argumentos contra Bambu
<!-- _class: with-success -->

- [Why Bambu's “developer mode” breaks security and how they can fix it](https://www.youtube.com/watch?v=iA9dVMcRrhg) Video muy recomendable sobre los problemas de añadir elementos de seguridad en el desarrollo de software, y sistemas de clave pública / asimétrica en particular
- [[Mega Thread] Discussion on Authorization Control System / Third-Party Integration / Bambu Connect ](https://www.reddit.com/r/BambuLab/comments/1i5xvgc/mega_thread_discussion_on_authorization_control/)
- [The real reason Bambu is locking down their firmware… (and why Developer Mode is NOT enough)](https://www.youtube.com/watch?v=yJPWP1Yti1I)

Situación a principios de 2025... uso de un modo desarrollador sin seguridad

## Lecciones aprendidas

- Piensa en la gestión de comunicaciones, incluso aquellas para mejorar la seguridad
- La gestión de las actualizaciones de firmware es un problema complejo
- El peligro de las soluciones parciales como Bambu Connect
- No reinventes la rueda, usa soluciones conocidas: OAuth y OpenID Connect, criptografía de clave pública, cifrado extremo a extremo...

# Supernote
<!--
_class: lead
header: Supernote
-->

Seguridad física de dispositivos, DRM, DLP

## Libretas en sistemas de tinta electrónica

Tablets con pantalla de tinta electrónica

Varias marcas: reMarkable, Supernote, Boox, Kindle...

Vamos a estudiar el caso de Supernote

![bg right](images/cases/supernote.png)

## Problemas de seguridad

- Seguridad física del dispositivo
- Sistemas de DRM
- Gestión de información confidencial: DLP en empresas

## Seguridad física del dispositivo
<!-- _class: with-warning -->

- Sin un control eficaz de acceso:
    - Autenticación del usuario: solo por PIN de desbloqueo... pero si conectas por cable USB tienes acceso libre a todo el contenido
    - Posibilidad de limitación de acceso con contraseñas a libretas individuales... pero no están cifradas
- Sin cifrado de disco
- Sistema operativo con problemas de seguridad
    - [Versión de Android que ya no recibe actualizaciones de seguridad](https://github.com/TA1312/supernote-a5x)
    - Permiso para instalar cualquier aplicación Android


Con acceso físico, el dispositivo no debería considerarse seguro

> [Supernote Users: How Secure Do You Feel About Your Data?](https://www.reddit.com/r/Supernote/comments/1eqttur/supernote_users_how_secure_do_you_feel_about_your/)

<!--
(Situación en 2024-2025: puede cambiar con nuevas versiones del firmware)

Nota que eso no impide que sea un dispositivo útil

 -->

## Sistemas de DRM

Uno de los usos de estas libretas es la lectura de libros con protección anticopia: sistemas de DRM

- Los dispositivos tienen que autenticarse con el proveedor de contenidos
- Los contenidos tienen que ir marcados
- Trazabilidad de las operaciones

## Ejemplo: HDCP / DRM en contenido de vídeo

High-Bandwidth Digital Content Protection (HDCP) funciona cifrando la señal digital entre la fuente (como un reproductor de Blu-ray o un dispositivo de streaming) y la pantalla (como un televisor o un monitor).

- **Autenticación**: Al conectar una fuente compatible con HDCP a una pantalla, se realiza un protocolo de enlace (handshake) para verificar que ambos dispositivos estén autorizados.
- **Cifrado**: Si la autenticación es correcta, el contenido se cifra antes de la transmisión.
- **Descifrado**: El dispositivo receptor descifra el contenido para su visualización.
- **Verificación continua**: Este proceso se repite periódicamente para garantizar la seguridad de la conexión.

<!--
Como casi todos los DRM, HDCP ha acabado roto: en 2010 se filtró la clave maestra de HDCP 1.x, con la que cualquiera puede generar claves de dispositivo válidas. También existen aparatos que eliminan HDCP 2.2
-->

> https://www.hp.com/us-en/shop/tech-takes/what-is-hdcp#:~:text=Authentication:%20When%20you%20connect%20an,decrypts%20the%20content%20for%20display

---

![center w:35em](images/cases/hdcp.png)

> https://www.cablematters.com/Blog/HDMI/what-is-hdcp-the-complete-guide

---

![bg left](images/cases/streaming.png)

El proceso funciona de una forma similar en el streaming de vídeo: el vídeo está cifrado, y como cliente pides la clave de descifrado al gestor de derechos (DRM), que solo te la devolverá después de comprobar tu identidad y permisos

Sistemas más usados: Widevine (Google), PlayReady (Microsoft) y FairPlay (Apple)

> https://callaba.io/what-is-drm-how-it-works-for-video-streaming

## DRM en documentos

![center w:20em](images/cases/drm.png)

- Prueba que el cliente ha pagado por acceder al documento
- Que el cliente está utilizando una aplicación visora permitida
- Que solo se pueden realizar las acciones que se han contratado (lectura, escritura, impresión, por un periodo de tiempo...)
- Watermarking: en caso de que el documento aparezca online, permite identificar qué cliente lo ha publicado

> [How Does DRM Work? A Comprehensive Guide to DRM Protection](https://www.vitrium.com/blog/how-does-drm-work-comprehensive-guide-drm-protection)


---

Cada proveedor puede implementar el DRM de una forma diferente, y de hecho no son compatibles entre sí. Típicamente, la clave de descifrado de un documento está formada por varias claves encadenadas

- **Clave del documento**
- **Clave del usuario**, de forma que solo un usuario específico puede verlo
- **Clave de aplicación/dispositivo**, de forma que solo puede verse en una aplicación aceptada por el editor

Diferentes documentos del mismo usuario y dentro del mismo dispositivo tendrán claves de descifrado diferentes

> [Complete guide on ePUB DRM security](https://kitaboo.com/epub-drm-security-guide/#adobes-drm)
> [EPUB 3.3. W3C Recommendation 27 March 2025](https://www.w3.org/TR/epub-33/#sec-container-metainf-encryption.xml)

![bg right:40% w:100%](images/cases/epub-drm.png)

---

[Adobe ADEPT DRM](https://en.wikipedia.org/wiki/Adobe_Digital_Editions) protege archivos ePUB y PDF

1. Al activar un lector (Adobe Digital Editions, un e-reader...) con tu cuenta, el servidor le entrega el par de claves RSA del usuario
2. El archivo ePUB se cifra usando un algoritmo simétrico, típicamente AES-128-CBC con clave *Content Encryption Key* o (CEK)
3. Cuando compras el libro, el servidor cifra la CEK con la clave pública del usuario y la incluye en un archivo auxiliar `rights.xml`
4. Al abrir el ePUB, el lector lee la configuración de seguridad en `encryption.xml`. No necesita conectarse a ningún servidor
5. El lector usa la clave privada RSA del usuario, guardada en el dispositivo, para descifrar la CEK
6. Con la CEK descifrada, el lector puede descifrar el contenido del ePUB en tiempo real para su visualización

<!--
El proceso en Amazon Kindle es similar, aunque diferente

Punto débil: la clave privada del usuario está guardada en el dispositivo. Las herramientas que eliminan el DRM de ADEPT (como DeDRM) simplemente la extraen de la instalación de Adobe Digital Editions
-->

---

Finalmente, es habitual que los documentos incluyan marcas invisibles (*watermarking*) para identificar quién publicó un documento que no debería publicarse. Más información en la [sesión de esteganografía](09-esteganografia.html)

![center](images/stego/stego-beach.jpg)

## Gestión de información confidencial: DLP en empresas

Supernote permite sincronizar documentos en su propia nube, en Dropbox, en Google o en OneDrive

Para uso empresarial, puede que las políticas de uso impidan sincronización con nubes en China o EEUU

¿Pueden las empresas identificar si estás compartiendo datos?

## Data Loss Prevention: técnicas
<!-- _class: smaller-font  -->

Técnica|Descripción
--|--
Indexed Document Matching (IDM)|Fingerprint (hashes, watermarking) de documentos
Exact Data Matching (EDM)|Valores exactos de una base de datos (registros reales de clientes, empleados...)
Described Content Matching (DCM)|Palabras clave y patrones de datos (tarjetas de crédito, nóminas...)
Optical Character Recognition (OCR)|Conversión de imagen a texto
Custom data classification tags|Etiquetas
True file type filtering|Tipos de archivo
File size filtering|Tamaño de las comunicaciones

> https://docs.fortinet.com/document/fortigate/7.6.1/administration-guide/153498/data-loss-prevention

## Pero... ¿las comunicaciones no van cifradas?

Si las comunicaciones van cifradas... ¿cómo sabe la empresa qué documentos estoy compartiendo?

- Agentes en el dispositivo
- SSL inspection

## Agentes en el dispositivo: endpoint DLP

- La empresa instala aplicaciones especiales en tu dispositivo
- Recuerda: las comunicaciones van cifradas en internet, pero no para el sistema operativo
- Implementación:
    - Netskope: "agente" monitorizando las comunicaciones a webs especiales (Google Drive o similares)
    - Trellix: "plugins" del navegador web
    - GPOs que prohíben conexión de dispositivos externos en tu PC

> [What is Endpoint Data Loss Prevention (DLP)?](https://www.crowdstrike.com/en-us/cybersecurity-101/data-protection/endpoint-data-loss-prevention-dlp/)

## SSL inspection
<!-- _class: smaller-font  -->

![center w:20em](images/cases/ssl-inspection.png)

- Es un ataque *man-in-the-middle*, pero aceptado: el firewall empresarial se pone entre tú y el banco y se hace pasar por el banco
    1. La empresa ha instalado en tu PC su propio certificado como Root-CA
    1. Cuando te conectas con una web a través del firewall, el firewall inicia una conexión segura con la web y otra contigo de forma separada
    1. Recibes un certificado "esta es la clave pública de la web", pero en realidad es la del firewall, firmado por la empresa
    1. Aceptas esa clave pública como la de la web e inicias una conexión "segura" que en realidad está siendo descifrada en el firewall
- Limitaciones: no funciona con aplicaciones que fijan el certificado (*certificate pinning*), y muchas empresas excluyen por privacidad bancos y webs de salud
- Recuerda las CAs corporativas del [tema 7](07-pki.html)

> [The Risks of SSL-inspection](https://insights.sei.cmu.edu/blog/the-risks-of-ssl-inspection/)

## Lecciones aprendidas

- Es necesario evaluar la seguridad física de los dispositivos y decidir si es conveniente para nosotros
- DRM: mecanismos para la protección del visionado de documentos (libros, vídeos...) en dispositivos no permitidos
- DLP: detección por parte de las empresas cuándo un empleado está filtrando información confidencial hacia el exterior. Implementación:
    - Sistemas de watermarking
    - Endpoint DLP
    - SSL inspection

# Resumen y referencias
<!--
_class: lead
header: Resumen y referencias
-->

## Resumen

- **Comunicar** la seguridad es tan importante como implementarla: una medida que los usuarios no entienden se percibe como una pérdida
- **No reinventes la rueda**: usa mecanismos conocidos (OAuth y OpenID Connect, certificados, cifrado extremo a extremo) en vez de soluciones parciales como Bambu Connect
- Una clave privada distribuida en una aplicación o dispositivo **deja de ser privada**: DRM y Bambu Connect acaban rotos por el mismo motivo
- **Actualizar firmware** de forma segura es difícil: firmas, caducidad de certificados, vuelta atrás y migración post-cuántica
- Con **acceso físico**, un dispositivo sin cifrado de disco ni arranque seguro no es seguro
- **DLP**: watermarking, agentes en el dispositivo y SSL inspection, que es un *man in the middle* autorizado

## Referencias

- [Firmware Update Introducing New Authorization Control System](https://blog.bambulab.com/firmware-update-introducing-new-authorization-control-system-2/), Bambu Lab, enero 2025
- [Bambu Connect's Authentication X.509 Certificate And Private Key Extracted](https://hackaday.com/2025/01/19/bambu-connects-authentication-x-509-certificate-and-private-key-extracted/), Hackaday, enero 2025
- [Why Bambu's "developer mode" breaks security and how they can fix it](https://www.youtube.com/watch?v=iA9dVMcRrhg)
- [EPUB 3.3](https://www.w3.org/TR/epub-33/#sec-container-metainf-encryption.xml), W3C, 2025
- [The Risks of SSL-inspection](https://insights.sei.cmu.edu/blog/the-risks-of-ssl-inspection/), SEI CMU
- [Coordinated Implementation Roadmap for the transition to Post-Quantum Cryptography](https://digital-strategy.ec.europa.eu/en/library/coordinated-implementation-roadmap-transition-post-quantum-cryptography), Comisión Europea, junio 2025

# ¡Gracias!
<!-- _class: last-slide -->