---
marp: true
title: Criptografía - Esteganografía
author: Juan Vera
keywords: criptografía,esteganografía,estegoanálisis,watermarking,fingerprinting,LSB,covert channel,polyglot,SynthID
paginate: true
footer: '[Inicio](index.html)'
headingDivider: 2
theme: marp-viu
---

<style>
    /* You can add custom style here. VSCode supports this.
    Other editor might need these custom code in
    the YAML header: section: | */
	/* section header { display: none; } */
	/* section footer { display: none; } */
</style>

# Esteganografía
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

## Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Esteganografía](#3)
1. [Ejemplos](#11)
1. [Esteganografía para atacantes](#25)
1. [Detección y ataques](#34)
1. [Resumen y referencias](#42)

# Esteganografía
<!-- _class: lead -->

## Esteganografía

![left:40% bg](images/stego/gecko.jpg)

*Ocultación de información dentro de otra información más común, un documento que no sea secreto, o un documento que no levante sospechas*

- **Criptografía**: el atacante sabe que hay un mensaje, pero no puede leerlo
- **Esteganografía**: el atacante no sabe que hay un mensaje

Se pueden combinar: primero se cifra el mensaje y después se oculta

<!--
Del griego steganós (cubierto) y graphein (escribir): "escritura oculta"

¿Por qué cifrar antes de ocultar? Si alguien descubre el mensaje oculto, aún no podrá leerlo. Además, un mensaje cifrado parece aleatorio, lo que lo hace más difícil de distinguir del "ruido" del medio donde se oculta.
-->

## Un poco de historia

- [Heródoto](https://es.wikipedia.org/wiki/Her%C3%B3doto#Esteganograf%C3%ADa) (siglo V a. C.): Histieo tatuó un mensaje en la cabeza rapada de un esclavo y esperó a que le creciera el pelo
- [Tintas invisibles](https://es.wikipedia.org/wiki/Tinta_invisible): zumo de limón o leche, que aparecen con el calor
- [Micropuntos](https://es.wikipedia.org/wiki/Micropunto) (Segunda Guerra Mundial): una página entera reducida al tamaño de un punto ortográfico
- [Acrósticos](https://es.wikipedia.org/wiki/Acr%C3%B3stico): el mensaje está en la primera letra de cada línea o párrafo
- [Rejillas de Cardano](https://es.wikipedia.org/wiki/Rejilla_de_Cardano) (siglo XVI): una plantilla con agujeros indica qué letras de un texto inocente forman el mensaje

<!--
Johannes Trithemius usó por primera vez la palabra "Steganographia" como título de un libro en 1499, que aparentemente trataba de magia y en realidad era un tratado de criptografía y esteganografía.

Veremos un ejemplo moderno de rejilla más adelante.
-->

## Usos

- Confidencialidad: enviar información en un canal oculto
- Negación plausible (*plausible deniability*): ¡no estoy haciendo nada malo!
- Copyright: marcar un documento como de mi propiedad
- DLP / DRM: detectar quién ha distribuido un documento
- Identificar contenido generado por inteligencia artificial
- Atacantes: ¡llevar el malware sin que sea detectado!

<!--
DLP: Data Loss Prevention (o Data Leak Prevention)
DRM: Digital Rights Management
-->

## Técnicas de ocultación de información

![center w:30em](images/stego/5325040.fig.001.png)

> ["A Comparative Analysis of Information Hiding Techniques for Copyright Protection of Text Documents"](https://doi.org/10.1155/2018/5325040), Milad Taleby Ahvanooey, Qianmu Li, Hiuk Jae Shim y Yanyan Huang. Security and Communication Networks, 2018

## Proceso

![](images/stego/5325040.fig.002.png)

<!--
¿Es posible detectarlo?

Después de cambios en la imagen, ¿podemos seguir pasando el mensaje?

Si la imagen se imprime, ¿el mensaje oculto se mantiene?
-->

## Propiedades

Tres propiedades que compiten entre sí:

- **Capacidad**: cuánta información se puede ocultar
- **Imperceptibilidad**: que no se pueda detectar, ni por una persona ni por un análisis estadístico
- **Robustez**: que la marca sobreviva a modificaciones (recomprimir, recortar, imprimir...) y no pueda quitarse con facilidad

Mejorar una empeora las otras: ocultar más información hace más fácil detectarla

Además: coste computacional de poner y quitar la marca, y que se pueda verificar con criptografía

<!--
Lo que se busca depende del uso: la esteganografía para comunicaciones secretas prioriza la imperceptibilidad; las marcas de copyright, la robustez.

Principio de Kerckhoffs aplicado a la esteganografía: el sistema tiene que ser seguro aunque el atacante conozca el algoritmo de ocultación. El secreto tiene que estar solo en la clave (por ejemplo, la clave decide en qué píxeles se esconde cada bit).
-->

## Watermarking y fingerprinting

- **Watermarking**: se introduce una marca en el documento, visible o no. La misma marca en todas las copias: "esto es mío"
- **Fingerprinting**, con dos sentidos:
    - Una marca **diferente para cada destinatario**: si el documento se filtra, la marca identifica quién lo filtró
    - Identificar el documento por sus características, sin añadirle nada (huella perceptual): Shazam reconoce canciones, YouTube detecta vídeos con copyright

<!--
"Canary trap": técnica clásica de contrainteligencia. Se entregan a cada sospechoso versiones del mismo documento con pequeñas diferencias (una palabra, un espacio, un dato), y la versión que se filtra delata a quien la filtró.
-->

# Ejemplos
<!-- _class: lead -->

## Imágenes

![bg left:30%](images/stego/proof.jpg)

- Bit menos significativo (LSB): en los píxeles o en sus transformadas (coeficientes DCT de JPEG)
- Paleta de colores
- Campos de metadatos (EXIF)
- Datos añadidos después del final del archivo
- ...

<https://www.mobilefish.com/services/steganography/steganography.php>

<!--
Image: https://static.bhphotovideo.com/explora/sites/default/files/proof.jpg
-->

## LSB: bit menos significativo

Cada píxel tiene tres colores (rojo, verde, azul) de 8 bits. Cambiar el último bit no se nota a simple vista:

```
Rojo original:  10110100  (180)
Rojo con un 1:  10110101  (181)
```

- Capacidad: 3 bits por píxel. Una imagen de 1920×1080 puede ocultar unos 777 KB
- Problema: si la imagen se recomprime en JPEG, los LSB de los píxeles se pierden. Por eso hay técnicas que modifican los coeficientes DCT de JPEG directamente (JSteg, F5, OutGuess)

<!--
1920 x 1080 píxeles x 3 bits = 6.220.800 bits = 777.600 bytes

En la práctica no se usan todos los píxeles: cuantos más se modifican, más fácil es detectarlo con un análisis estadístico (lo veremos al final del tema).
-->

---

![center](images/stego/stego-beach.jpg)

<!--
¿Se mantiene la marca después de convertir la imagen?

Images: https://blog.fastforwardlabs.com/images/2017/06/stego_images.jpg
-->

---

![center](images/stego/scanned.jpg)

> [Look Scanned](https://lookscanned.io/)

## Impresoras: puntos amarillos

![w:20em center](images/stego/printer.jpg)

Reality Winner filtró un documento de la NSA a The Intercept, que publicó el escaneado del documento, y los puntos amarillos identificaron la impresora, la fecha y la hora en que se imprimió. Fue detenida días después: https://www.bbc.com/future/article/20170607-why-printers-add-secret-tracking-dots

<!--
Muchas impresoras láser en color añaden puntos amarillos casi invisibles con su número de serie y la fecha y hora de impresión (Machine Identification Code).

En 2017, Reality Winner filtró un documento de la NSA a The Intercept. El medio publicó el escaneado del documento, y los puntos amarillos identificaron la impresora, la fecha y la hora en que se imprimió. Fue detenida días después.
-->

---

![](images/stego/printer2.jpg)

## Mapas: trap streets

Calles falsas para marcar la propiedad intelectual e identificar copias

![w:20em center](images/stego/trap-steet.png)

> https://www.cabinetmagazine.org/issues/47/bridle.php

## Textos

![bg left:30%](images/stego/stego-julio.png)

- A la vista
- Resiste impresiones y algunas manipulaciones
- Lingüístico: cambiar palabras, sinónimos, orden de las frases...
- Estructural: espacios, marcas, tipos de letra, caracteres invisibles...

## Caracteres invisibles y homoglifos

Unicode permite esconder información en texto aparentemente normal:

- **Caracteres de anchura cero**: U+200B (*zero width space*), U+200C, U+200D, U+FEFF. No se ven, pero se copian y se pegan con el texto
- **Homoglifos**: letras de otros alfabetos idénticas a las latinas. La "а" cirílica (U+0430) y la "a" latina (U+0061) se ven igual

Usos: marcar cada copia de un documento interno para saber quién lo filtró... y también phishing con dominios que se ven idénticos a los legítimos

<!--
Prueba: copia un texto marcado con caracteres de anchura cero en un editor que muestre los caracteres especiales, o pásalo por un decodificador online.

Ataques homográficos: un dominio como "аpple.com" con "а" cirílica es distinto de "apple.com". Los navegadores muestran estos dominios en formato punycode (xn--...) para prevenirlo.
-->

## Text steganography: kerning spaces

![center](images/stego/stego-text1.png)

## Text steganography: rejillas

![center w:30em](images/stego/stego-text2.png)

## Audio

![center w:30em](images/stego/audio.png)

> https://sokaudiowm.github.io/

## Contenido generado por IA
<!-- _class: smaller-font -->

![bg right:40% w:95%](images/stego/synthid.png)

¿Cómo sabemos si una imagen, audio o texto lo ha generado una IA?

- **Marcas de agua invisibles**: [SynthID](https://deepmind.google/models/synthid/) (Google) marca imágenes, audio, vídeo y texto
- **Metadatos firmados**: [C2PA](https://c2pa.org/) (*Content Credentials*) añade al archivo un manifiesto firmado digitalmente con su origen y sus modificaciones
- Obligación legal: el [Reglamento europeo de IA](https://www.consilium.europa.eu/es/policies/artificial-intelligence-act/) (*AI Act*, art. 50) exige que el contenido generado por IA esté marcado de forma legible por máquinas, desde agosto de 2026

Ninguna técnica es infalible: los metadatos se pueden borrar, y las marcas de agua se pueden debilitar (ver más adelante)

<!--
C2PA no es esteganografía: es firma digital (anexo A4) aplicada a metadatos. Su problema es que basta con hacer una captura de pantalla para perder los metadatos. Por eso se combina con marcas de agua, que sobreviven mejor pero no prueban el origen criptográficamente.

SynthID para texto funciona modificando ligeramente las probabilidades con las que el modelo escoge cada palabra, siguiendo un patrón que depende de una clave. Google publicó la versión para texto como código abierto en 2024.
-->

# Esteganografía para atacantes
<!-- _class: lead -->

## Usos

- Evasión de antivirus: ocultar el malware dentro de archivos o protocolos aparentemente legítimos
- Evasión de cortafuegos: comunicaciones prohibidas a través de protocolos permitidos
- Ocultar la exfiltración de información a los sistemas de seguridad
- Quitar las marcas para evitar detecciones

> MITRE ATT&CK: [T1027.003](https://attack.mitre.org/techniques/T1027/003/) (ocultar código), [T1001.002](https://attack.mitre.org/techniques/T1001/002/) (ocultar comunicaciones)

## Quitar marcas

![center](images/stego/attacks.png)

> https://www.azoai.com/news/20241205/Enhancing-AI-Transparency-Researchers-Develop-Advanced-Watermarking-Techniques.aspx

## Canales encubiertos en red
<!-- _class: smaller-font -->

- **Protocolo IPv4**: StegTunnel (campo identificación datagramas IP)
- **Protocolo TCP**: Covert_tcp, StegTunnel (campo número de secuencia)
- **Protocolo ICMP**: troyano Loki (ICMP echo reply / echo request), IcmpShell, Pingtunnel...
- **Protocolo IPv6**: VoodooNet, IPV6teal...
- **Protocolo DNS**: iodine, dns2tcp, dnscat2, dnsExfiltrator...
- **Protocolo HTTP**: HttpTunnel, Firepass (transferencia de datos TCP/UDP en mensajes HTTP POST), cookies HTTP, Mística...
- **Capa de aplicación**: MailTunnel, StegTorrent...
- **[Scapy](https://scapy.net/)**: manipulación de paquetes para crear tus propios canales

> [Evasión de antivirus y seguridad perimetral usando esteganografía](https://github.com/mindcrypt/libros/blob/master/Libro%20Estegomalware%20-%20Evasi%C3%B3n%20de%20antivirus%20y%20seguridad%20perimetral%20usando%20esteganograf%C3%ADa%20-%20Dr.%20Alfonso%20Munoz%20-%20mindcrypt%2028-10-2023.pdf). Alfonso Muñoz, 2023

<!--
Un canal encubierto (covert channel) aprovecha campos de un protocolo que no están pensados para transportar datos: el campo de identificación de IP, los números de secuencia de TCP, el contenido de un ping...

El más usado en la práctica es el DNS, porque casi todas las redes permiten consultas DNS hacia el exterior.
-->

## DNS tunneling

![center w:40em](images/stego/dns-tunneling.png)

> https://help.zscaler.com/zia/about-dns-tunnel-detection
> https://www.youtube.com/watch?v=YgZJ5z7Hmhw
> https://github.com/IncideDigital/Mistica

<!--
MITRE ATT&CK: T1071.004 (Application Layer Protocol: DNS)

El atacante controla un dominio, por ejemplo atacante.com. El malware codifica los datos en subdominios: "ZGF0b3Mgcm9iYWRvcw.atacante.com". La consulta atraviesa los servidores DNS de la empresa y llega al servidor del atacante, que responde con órdenes codificadas en la respuesta.
-->

## Malware en imágenes

![bg right:40% w:95%](images/stego/metadata.jpg)

- El código malicioso se esconde en los píxeles o en los metadatos de una imagen inocente, alojada en una web legítima
- Un pequeño programa descarga la imagen, extrae el código y lo ejecuta
- Para el antivirus y el cortafuegos, solo se descargó una imagen

Ejemplos: [Stegoloader](https://www.sophos.com/es-es/research/stegoloader-a-stealthy-information-stealer) (2015), [Witchetty](https://blog.gridinsoft.com/malware-in-the-windows-logo/) (2022, escondido en un viejo logo de Windows alojado en GitHub), [Worok](https://tuxcare.com/blog/worok-the-malware-that-hides-in-png-image-files/) (2022, en imágenes PNG)

> https://blog.reversinglabs.com/blog/malware-in-images

## Polyglots

Con esta técnica, un archivo puede ser una cosa u otra según un contexto: por ejemplo, una imagen válida que también es un HTML o un ZIP válido

![bg right](images/stego/escher-mce008.gif)

> [What are polyglots and how to use them as a pentester](https://dev.to/gpiechnik/what-are-polyglots-and-how-to-use-them-as-a-pentester-109o)
> https://github.com/mindcrypt/polyglot
> [Polyglots PoC apasamar INCIDE](https://www.youtube.com/watch?v=0S61uzx-Efk)

---

![bg left](images/stego/smuggling-diagram.jpeg)

Qbot durante 2022:

```html
<embed src="data:image/svg+xml;
base64,SDKSJdisdskskjskdsk432432...."
...
```

Viejo bug en Internet Explorer: algunas imágenes podían visualizarse o ejecutarse:

```html
<img src="cat.png" />

<script src="cat.png"></script>
```

> [STEGOSPLOIT](https://www.blackhat.com/docs/eu-15/materials/eu-15-Shah-Stegosploit-Exploit-Delivery-With-Steganography-And-Polyglots.pdf)
> [Attackers use SVG files to smuggle QBot malware onto Windows systems](https://www.bleepingcomputer.com/news/security/attackers-use-svg-files-to-smuggle-qbot-malware-onto-windows-systems/)
> [Smuggling HTML using SVG](https://blog.talosintelligence.com/html-smugglers-turn-to-svg-images/)

<!--
HTML smuggling: el archivo SVG es una imagen, pero también puede contener JavaScript. Al abrirlo en el navegador, el JavaScript reconstruye un ZIP malicioso dentro del propio navegador, de forma que el cortafuegos nunca ve pasar el ZIP.

Internet Explorer "adivinaba" el tipo de un archivo por su contenido (content sniffing), así que un archivo que era a la vez PNG válido y JavaScript válido se ejecutaba si se cargaba desde una etiqueta script.
-->

---

![center w:45em](images/stego/bezzos.png)

> [Informe forense de FTI Consulting sobre el teléfono de Jeff Bezos](https://ia802801.us.archive.org/6/items/ftireportintojeffbezosphonehack/FTI-Report-into-Jeff-Bezos-Phone-Hack_text.pdf), 2020

<!--
Según este informe, encargado por el propio Bezos, un vídeo enviado por WhatsApp en 2018 desde la cuenta del príncipe heredero saudí contenía un descargador cifrado oculto: el archivo era algo más grande que el vídeo. Horas después empezó una exfiltración masiva de datos del teléfono.

Cuidado: son conclusiones de un informe privado. Expertos de la ONU las consideraron creíbles, pero el malware concreto no llegó a identificarse públicamente.
-->

# Detección y ataques
<!-- _class: lead -->

## Ataques contra las marcas

- **Activos**: el atacante quiere quitar la marca
- **Pasivos**: el atacante quiere detectar la marca
- **Colusión**: el atacante combina varias copias con marcas distintas para obtener una sin marca
- **Falsificación**: el atacante genera un documento con una marca falsa

<!--
Colusión: si tres empleados reciben copias marcadas de forma diferente del mismo documento, pueden compararlas. Las partes en las que las copias difieren son la marca: basta con quitarlas o mezclarlas para que la copia final no identifique a ninguno.
-->

## Estimación de la marca

![w:40em center](images/stego/stego-image17.gif)

> https://research.google/blog/making-visible-watermarks-more-effective/

<!--
Investigadores de Google demostraron en 2017 que, si muchas imágenes llevan la misma marca de agua visible (como las de los bancos de imágenes), se puede estimar la marca a partir de todas ellas y quitarla automáticamente. Propusieron como defensa introducir pequeñas variaciones aleatorias en la marca de cada imagen.
-->

## Entropía
<!-- _class: smaller-font -->

![bg left w:100%](images/stego/entropy1.png)

- Medida de la aleatoriedad de los bytes de un archivo, entre 0 y 1
- Texto normal: unos 0.6 (unos 4.5 bits por byte de 8)
- Datos cifrados: prácticamente 1
- Si encuentras más entropía de la esperada: ¡datos cifrados o comprimidos!
- Útil en canales que normalmente tienen poca entropía: DNS, chat, email, texto...
- **No sirve** en formatos que ya están comprimidos y tienen entropía casi máxima: JPEG, PNG, vídeo, ZIP...

---

![center](images/stego/entropy2.png)

Ejemplo del archivo cifrado del primer ejercicio. Fíjate: al principio y al final no tiene entropía, y esas son las partes "que estaban a cero"

## Estegoanálisis

Técnicas para detectar si un archivo contiene información oculta:

- **Estructura del archivo**: datos después del final (marcador `FFD9` en JPEG, bloque `IEND` en PNG), metadatos extraños, tamaño inesperado
- **Ataque chi-cuadrado** (Westfeld y Pfitzmann, 1999): ocultar datos en el LSB iguala la frecuencia de los pares de valores (2k, 2k+1), algo que no pasa en imágenes naturales
- **Análisis RS** (Fridrich, 2001): estima cuánta información se ha ocultado con LSB
- **Aprendizaje automático**: redes neuronales entrenadas con imágenes limpias y con imágenes con mensajes ocultos
- **Comparación con el original**, si se encuentra en Internet

<!--
El estegoanálisis no necesita leer el mensaje: le basta con demostrar que existe. En esteganografía, que se detecte el mensaje ya es un fracaso, aunque no se pueda descifrar.
-->

## Herramientas

| Herramienta | Uso |
|--|--|
| `steghide` | Ocultar y extraer datos en JPEG, BMP y WAV, protegidos con contraseña |
| `stegseek` | Romper la contraseña de `steghide` con un diccionario, a gran velocidad |
| `zsteg` | Detectar datos ocultos en los LSB de PNG y BMP |
| `binwalk` | Encontrar archivos incrustados dentro de otros |
| `exiftool` | Ver y editar metadatos |
| [Aperi'Solve](https://www.aperisolve.com/) | Análisis online combinando varias de estas herramientas |

<!--
Estas herramientas son habituales en las competiciones CTF (Capture The Flag), donde la esteganografía es una categoría clásica.
-->

## Defensas

- Re-codificar las imágenes y documentos que suben los usuarios ([stegowiper](https://github.com/mindcrypt/stegowiper))
- CDR (*Content Disarm and Reconstruction*): reconstruir los archivos desde cero, copiando solo el contenido válido
- Comprobar que los archivos son del tipo y tamaño esperado, y rechazar datos tras el final del archivo
- Monitorizar las librerías JavaScript usadas en la página web
- DNS: obligar a usar los servidores DNS corporativos y vigilar consultas anómalas (muy largas, con mucha entropía, muy frecuentes)
- Herramientas especializadas: IDS, cortafuegos, WAF...

# Resumen y referencias
<!-- _class: lead -->

## Resumen

- La esteganografía oculta que existe un mensaje; la criptografía oculta su contenido. Se combinan: primero cifrar, después ocultar
- Capacidad, imperceptibilidad y robustez compiten entre sí
- *Watermarking* marca la propiedad; *fingerprinting* identifica quién filtró una copia o reconoce un contenido
- Usos legítimos: copyright, DLP, contenido generado por IA... y maliciosos: ocultar malware, exfiltrar datos, canales encubiertos
- El estegoanálisis busca anomalías estadísticas y estructurales. La entropía no sirve en formatos ya comprimidos

## Referencias

- [Evasión de antivirus y seguridad perimetral usando esteganografía](https://github.com/mindcrypt/libros/blob/master/Libro%20Estegomalware%20-%20Evasi%C3%B3n%20de%20antivirus%20y%20seguridad%20perimetral%20usando%20esteganograf%C3%ADa%20-%20Dr.%20Alfonso%20Munoz%20-%20mindcrypt%2028-10-2023.pdf). Alfonso Muñoz, 2023
- [The Ancient Practice of Steganography: What Is It, How Is It Used and Why Do Cybersecurity Pros Need to Understand It](https://www.comptia.org/blog/what-is-steganography)
- [Image watermarking using Discrete Cosine Transform (DCT) and Genetic Algorithm](https://www.researchgate.net/publication/317605329_IMAGE_WATERMARKING_USING_DISCRETE_COSINE_TRANSFORM_DCT_AND_GENETIC_ALGORITHM_GA_MAHIMA_SINGH). Mahima Singh, International Journal of Innovation in Engineering Research & Management, 2017
- ["A Comparative Analysis of Information Hiding Techniques for Copyright Protection of Text Documents"](https://doi.org/10.1155/2018/5325040), Milad Taleby Ahvanooey, Qianmu Li, Hiuk Jae Shim y Yanyan Huang. Security and Communication Networks, 2018
- [MITRE ATT&CK T1027.003: Steganography](https://attack.mitre.org/techniques/T1027/003/)

---
<!-- _class: last-slide -->
