---
marp: true
title: Criptografía - Índice
author: Juan Vera
paginate: true
footer: '[Inicio](index.html)'
headingDivider: 2
theme: marp-viu
---

<style>
    /* You can add custom style here. VSCode supports this.
    Other editor might need these custom code in
    the YAML header: section: | */
</style>

# Criptografía y teoría de códigos
<!-- _class: first-slide -->

**Presentación**

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

## Temario
<!-- _class: cool-list -->

1. [Conceptos básicos](01-conceptos.html)
    - Anexo: [Glosario](A1-glosario.html)
1. [Criptografía clásica](02-historia.html)
1. [Criptografía de clave simétrica: ChaCha y AES](03-simetrica.html)
    - Anexo: [Números aleatorios y HSM](A5-rng.html)
1. [Teoría de la complejidad y acuerdo Diffie-Hellman](04-complejidad.html)
1. [Criptografía de clave pública: RSA y curvas elípticas](05-asimetrica.html)

---
<!-- _class: cool-list -->

<style scoped>
    ol { counter-reset: li 5; }
</style>

6. [Funciones de hash](06-hashes.html)
    - Anexo: [Blockchain y Smart Contracts](A3-blockchain.html)
1. [TLS y Public Key Infrastructure](07-pki.html)
    - Anexo: [Protocolo TLS](A2-protocolos.html)
    - Anexo: [Firma digital](A4-firmadigital.html)
1. [Criptografía post-cuántica](10-postcuantica.html)
1. [Ransomware](08-ransomware.html)
1. [Esteganografía](09-esteganografia.html)
1. [Cifrado de discos](14-disk.html)

# Presentación
<!-- _class: lead -->

## Sobre mí

![bg left:45%](images/juanvi.jpg)

Dr. Juan Vera (Juanvi)

<juan.vera@professor.universidadviu.com>

Intereses:

- DFIR: [*Digital Forensics and Incident Response*](https://en.wikipedia.org/wiki/Computer_security_incident_management)
- Miembro del Cyber Incident Response Team de [Valeo](https://es.wikipedia.org/wiki/Valeo)
- Cualquier cosa que vuele

## Objetivos

- Introducción a la criptografía moderna, para qué se usa y por qué es tan complicada
  - Confidencialidad
  - Autenticación
  - Firma digital
- Que te convenzas de que la mejor estrategia para evitar errores de seguridad son los protocolos y algoritmos abiertos
- Descubrir otros usos de la criptografía: ransomware, bitcoin...
- Prepararse para la transición a la criptografía post-cuántica

## Instrucciones de uso de las transparencias

- Acceso directo HTML: <https://juanvvc.github.io/crypto>
    - Pulsa `p` para notas de presentación
    - Puedes "Imprimir a PDF" las presentaciones si usas Chrome o Edge, pero no en Firefox o Safari
- Código Markdown: <https://github.com/juanvvc/crypto>

Es muy recomendable seguir los enlaces que aparecen en la presentación

[![Licencia de Creative Commons](images/generic/cc-by-sa-88x31.png)](https://creativecommons.org/licenses/by-sa/4.0/)

![bg right:40% w:100%](images/guia-transparencias.png)

<!--
Esto es un ejemplo de notas de profesor. Aquí habrá información adicional, aclaraciones, referencias o explicaciones más largas de los conceptos de la transparencia
-->

## Instrucciones de las actividades
<!-- _class: with-info -->

1. Después de las sesiones de AES, RSA y hashes se incluirán enlaces a Google Colab en la zona de Actividades de la asignatura
1. Los ejercicios son notebooks de Google Colab. Comandos básicos:
    - Clic en una celda: editarla
    - MAYÚS+INTRO: ejecutar la celda actual y pasar a la siguiente
1. Las actividades deben resolverse individualmente
1. No es necesario saber programar: son preguntas de texto libre
1. Entregad en un documento separado en formato PDF que solo incluya el texto de las preguntas y su respuesta

Las actividades incluyen información adicional que no está en las clases

## Evaluación

- Puntuación. Dos partes:
    - 50% examen
    - 50% actividades
- Es necesario superar con nota media de 5 **cada parte por separado**
- Actividades:
    - No es necesario superar las actividades individuales, solo que **la media de todas las actividades sea superior a 5**
    - Las actividades no presentadas se puntúan como 0
    - Se pueden presentar las actividades hasta el día del examen correspondiente
- En segunda convocatoria, se mantiene la nota de aquella parte que fue superada en primera convocatoria

## Conocimientos recomendables

- Álgebra básica, probabilidad
- Conocimientos básicos de programación. Los ejemplos se presentarán en Python, pero no se pedirá programar nada. Será suficiente con poder entenderlos.
- Conocimientos básicos de redes: cómo funciona Internet.

## Bibliografía
<!-- _class: smaller-font -->

- Del profesor: <https://juanvvc.github.io/crypto/>
- "[*A Graduate Course in Applied Cryptography*](http://toc.cryptobook.us/)". Dan Boneh y Victor Shoup. Con vídeos en:
    - <https://crypto.stanford.edu/~dabo/courses/OnlineCrypto/>
    - https://www.coursera.org/learn/crypto
    - https://www.coursera.org/learn/cryptography
- "[*The Joy of Cryptography*](https://joyofcryptography.com/)" de Mike Rosulek, 2021
- "[*A Course in Cryptography*](https://www.cs.cornell.edu/courses/cs4830/2010fa/lecnotes.pdf)" Rafael Pass & Abhi Shelat. Más ligero que el anterior.
- "[*Handbook of Applied Cryptography*](http://cacr.uwaterloo.ca/hac/)" Alfred J. Menezes, Paul C. van Oorschot y Scott A. Vanstone. Un clásico para conceptos fundamentales.
- "A Course in Cryptography" Heiko Knospe.
- "Criptografía Ofensiva. Atacando y defendiendo organizaciones". Dr. Alfonso Muñoz

---
Ejercicios opcionales pero muy recomendables:

- Del profesor: <https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/01/Seguridad%20por%20oscuridad.ipynb>
- "Introducción a cryptohack" en <https://cryptohack.org/>

# ¡Gracias!
<!-- _class: last-slide -->
