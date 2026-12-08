---
marp: true
title: Criptografía - Cifrado de dispositivos de almacenamiento
author: Juan Vera
keywords: criptografía, discos
paginate: true
footer: '[Inicio](index.html)'
headingDivider: 2
theme: marp-viu
math: mathjax
---

<style>
section.a-story ul li {
    list-style-type: none;
    text-align: center;
    line-height: 1.15em;
    margin-bottom: 1em;
}
section.a-story blockquote {
    margin-top: inherit;
}
</style>

# Cifrado de dispositivos de almacenamiento
<!-- _class: first-slide -->

Juan Vera del Campo - <juan.vera@professor.universidadviu.com>

# Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Introducción al cifrado de discos](#3)
1. [BitLocker](#18)
1. [FileVault](#28)
1. [LUKS](#32)
1. [Dispositivos USB y Pendrives](#36)
1. [Recomendaciones](#42)

# Introducción al cifrado de discos
<!-- _class: lead -->


## Cifrado de dispositivos de almacenamiento
<!-- _class: cool-list -->

1. *Ventajas*
  - Protección frente a pérdida o robo del dispositivo
  - Requisito para normativas de cumplimiento. Ejemplo: [NIST SP 800-171](https://csrc.nist.gov/pubs/sp/800/171/r3/final)
  - Permite compartir equipos con menos riesgos
  - *Backups* seguros
  - Viajes con dispositivos con *dual-boot*
2. *Desventajas*
  - Posible impacto en el rendimiento
  - Riesgo de pérdida de acceso si no se gestionan bien las claves

> https://www.nist.gov/publications/guide-storage-encryption-technologies-end-user-devices

## Cómo se guardan archivos en un disco o pendrive

- Los discos se dividen en particiones/volúmenes
- Los archivos se dividen en bloques
- Los bloques pueden guardarse desordenados dentro de una partición
- Podemos cifrar:
    - El disco completo, incluyendo todas las particiones
    - Solo una partición completa
    - Los archivos por separado

![bg right:40% w:100%](images/disk/files.png)

## Propiedades deseables del cifrado de disco

- Los datos deben permanecer confidenciales (¡obvio!)
- El cifrado y el descifrado de archivos debe ser eficiente, da igual dónde esté el archivo
- El cifrado de archivos no debe utilizar más espacio de disco

Opcionales:

- Permitir que cargue el sistema operativo aunque no se carguen los datos. Ver también: [Ransomware](08-ransomware.html)
- Permitir recuperación incluso si la clave se pierde
- ¿Negar que existan datos? [Esteganografía](09-esteganografia.html), [Plausible deniability](https://veracrypt.eu/en/Plausible%20Deniability.html)

> https://en.wikipedia.org/wiki/Disk_encryption_theory

<!--

Imagina que se utilice AES-OFB sobre un disco entero y queremos descifrar un archivo que esté al final: ¡tendríamos que calcular primero el flujo de clave de todos los bloques anteriores!

-->

---

Capacidades esperadas de los atacantes (adversarios):

- Podrían leer cualquier bloque del disco
- Podrían copiar cualquier bloque del disco en otra posición del disco
- Podrían modificar cualquier bloque del disco y pedir que se cifre

## ¿Qué es un ataque de reubicación de bloques?

- Es un tipo de ataque en el que el atacante copia bloques cifrados de una parte del disco a otra sin necesidad de descifrarlos
- Si el modo de cifrado no está bien diseñado, podría alterar el comportamiento del sistema sin modificar los datos descifrados directamente
    - Ejemplo: mover un archivo cifrado de configuración desde un usuario con menos privilegios a una zona del sistema donde sea interpretado como un archivo legítimo

## Ejemplo 1: el adversario es un usuario legítimo del disco

1. Un usuario legítimo con acceso físico al PC, puede sacar el disco, mover datos y volver a poner el disco en el PC
1. Podría copiar el bloque de un archivo de otro usuario en un bloque de un archivo suyo
1. Al volver a poner el disco en el PC, pide al sistema descifrar "su archivo"

## Ejemplo 2: el adversario puede copiar archivos entre directorios

1. Un atacante con acceso físico al PC, puede sacar el disco, mover datos y volver a poner el disco en el PC
1. Podría copiar un archivo de configuración en el directorio de un usuario al directorio del sistema
1. Al volver a poner el disco en el PC, el sistema arranca con la nueva configuración

## Cifrado de Disco, Volumen y Archivo

| Tipo de Cifrado | Nivel | Ejemplos | Ventajas | Desventajas |
|----------------|-------|----------|----------|-------------|
| Disco completo | Físico | BitLocker, FileVault, LUKS | Protege todo el contenido, arranque seguro | Pérdida total si se corrompe el arranque. Solo protege mientras el dispositivo esté apagado |
| Volumen        | Lógico | VeraCrypt, LUKS en contenedor | Se puede mover entre dispositivos | Requiere montaje manual |
| Archivo        | Individual | eCryptfs, fscrypt | Muy sencillo de implementar | No protege metadatos del archivo |

## ¿Podemos usar los modos clásicos de AES?

- Si usamos un modo AES como OFB en el que el flujo de clave de un bloque depende de los anteriores... si queremos descifrar un archivo que esté al final del disco ¡tenemos que calcular el flujo de clave de todo el disco!
- Solución: reiniciar el modo en cada sector, con un IV que dependa del número de sector. Pero aparecen otros problemas:
    - CBC: si el IV es predecible, hay ataques de *watermarking*. Y es maleable: cambiar bits de un bloque cifrado cambia esos mismos bits del bloque siguiente descifrado
    - CTR: al reescribir un sector se reutiliza el mismo flujo de clave, y el XOR de las dos versiones cifradas revela el XOR de los textos en claro
- Necesitamos un modo específico para discos

## Estándar de Cifrado: XTS-AES
<!-- _class: smaller-font -->

- [XTS-AES](https://en.wikipedia.org/wiki/Disk_encryption_theory#XEX-based_tweaked-codebook_mode_with_ciphertext_stealing_(XTS)): XTS-AES-128 (256 bits de clave en total) o XTS-AES-256 (512 bits):
  - Específico para cifrado de discos
  - Mejora seguridad frente a manipulación de bloques
- Ventajas:
  - No ocupa espacio extra en el disco
  - La velocidad de cifrado/descifrado no depende de la posición del bloque en el disco
  - Resistente a ataques de reubicación de bloques
- Desventajas:
  - No protege la integridad del contenido: modificar un bloque cifrado produce basura al descifrar, pero no se detecta
  - Es determinista: quien vea el disco en varios momentos sabe qué bloques de 16 bytes han cambiado
  - No evita volver un sector a una versión cifrada anterior (*rollback*)


---

XTS-AES utiliza la técnica ["XOR-encrypt-XOR"](https://en.wikipedia.org/wiki/Xor%E2%80%93encrypt%E2%80%93xor) (XEX) con dos claves:

- $K_1$ cifra los datos
- $K_2$ cifra el número de sector $i$ para obtener un *tweak* $T = E_{K_2}(i) \otimes \alpha^j$, que depende de la posición $j$ del bloque. Se hace XOR del *tweak* antes y después de cifrar

XTS añade a XEX el *ciphertext stealing*, para sectores que no sean múltiplo de 16 bytes. El uso de este modo también permite un cifrado rápido y eficiente de bloques consecutivos

![bg right w:75%](https://upload.wikimedia.org/wikipedia/commons/a/ae/Xor_Encrypt_Xor.svg)

---

![width:40em center](https://upload.wikimedia.org/wikipedia/commons/b/b5/XEX_mode_encryption.svg)

<!--
- i es el número de sector del disco
- j es el número del bloque dentro del sector
- alpha es parte de un polinomio conocido
-->

## ¿Por qué XTS-AES es ideal para discos duros?
<!-- _class: with-success -->

- Diseñado específicamente para almacenamiento en bloques
- Evita patrones repetitivos en datos cifrados (problema en ECB)
- Usa dos claves independientes:
  - Una para el contenido del bloque
  - Otra para calcular el *tweak* a partir de la posición del bloque
- Proporciona protección contra ataques de reubicación de bloques
- No protege integridad, solo confidencialidad.
- Es determinista: el mismo dato en la misma posición siempre da el mismo cifrado

XTS-AES es el estándar recomendado por [IEEE P1619](https://en.wikipedia.org/wiki/IEEE_P1619) y [NIST SP 800-38E](https://csrc.nist.gov/pubs/sp/800/38/e/final) para proteger discos duros y SSDs.

---

Vamos a ver como ejemplos:

- BitLocker: Windows
- FileVault: macOS
- LUKS: Linux
- Pendrives y archivos individuales

# BitLocker
<!-- _class: lead -->

## BitLocker (Windows)
<!-- _class: smaller-font -->

- Cifrado de disco completo desde arranque
- Integrado en Windows (Pro, Enterprise). Windows Home tiene una versión reducida: el "cifrado de dispositivo", que Windows 11 24H2 activa por defecto guardando la clave de recuperación en la cuenta Microsoft
- Utiliza XTS-AES desde Windows 10 (por defecto XTS-AES-128)
- Métodos de autenticación:
  - Contraseña
  - PIN
  - [TPM](https://en.wikipedia.org/wiki/Trusted_Platform_Module) (Trusted Platform Module), chip en la placa base
  - Clave de recuperación

> https://en.wikipedia.org/wiki/BitLocker

![bg right:40% w:100%](images/disk/bitlocker.png)

---

- Ventajas:
  - Fácil de usar e integrar en entornos Windows
  - Fácil de integrar y gestionar en redes corporativas
  - Compatible con TPM para mayor seguridad
- Desventajas:
  - Requiere versiones específicas de Windows
  - Dependencia de herramientas Microsoft

## Trusted Platform Module

![bg right w:40em](https://upload.wikimedia.org/wikipedia/commons/e/eb/TPM_1.2_diagram.svg)

- [TPM 2.0 obligatorio a partir de Windows 11](https://support.microsoft.com/en-us/windows/enable-tpm-2-0-on-your-pc-1fd5a332-360d-4f46-a1e7-ae6b0c90645c)
- Generador de números aleatorios seguro
- Generación y almacenamiento de claves RSA y ECC
- **Sellado** de claves: el TPM mide cada paso del arranque (registros PCR) y solo libera la clave del disco si la cadena de arranque no ha cambiado

> https://en.wikipedia.org/wiki/Trusted_Platform_Module

<!--
El diagrama es de TPM 1.2, pero la arquitectura de TPM 2.0 es similar
-->

---

![center w:30em](images/disk/bitlocker-tpm.png)

> https://blog.elcomsoft.com/2021/01/understanding-bitlocker-tpm-protection/

---

Cuidado: con solo TPM (sin PIN), el equipo arranca y descifra el disco sin que nadie se autentique. Ataques conocidos:

- Leer la clave en el bus entre el TPM y la CPU (*TPM sniffing*)
- [*bitpixie*](https://neodyme.io/en/blog/bitlocker_screwed_without_a_screwdriver/) (CVE-2023-21563): arrancar un gestor de arranque antiguo y vulnerable para extraer la clave de memoria

Recomendación: usar **TPM + PIN**

## Clave de recuperación

En caso de que se nos olvide el PIN de desbloqueo, aún podemos usar la *clave de recuperación*

¿Dónde está esa clave?

- Es un número largo que **hemos tenido que guardar externamente** (¡no en el mismo PC!) cuando hemos cifrado el disco
- En entornos corporativos, se guarda en el *Active Directory* o en Entra ID / Intune
- En equipos personales, puede estar en la cuenta Microsoft

![w:20em center](images/disk/bitlocker-recovery.png)

> https://support.microsoft.com/en-us/windows/find-your-bitlocker-recovery-key-6b71ad27-0b89-ea08-f143-056f5ab347d6

## BitLocker y Active Directory

- Integración con *Active Directory Domain Services*
- Almacenamiento centralizado de claves de recuperación
- Políticas de grupo:
  - Activación automática en equipos unidos al dominio
  - Requerir autenticación multifactor (TPM + PIN)
  - Cifrado obligatorio para discos extraíbles (BitLocker To Go)

## Configuración básica

1. Configurar GPO (Group Policy Object):
   - Ubicación: `Configuración del equipo > Plantillas administrativas > Componentes de Windows > Cifrado de unidad BitLocker`
2. Habilitar almacenamiento de claves de recuperación en AD
3. Aplicar GPO a equipos del dominio
4. Verificar claves en la consola de Usuarios y Equipos de Active Directory o mediante PowerShell

> https://learn.microsoft.com/en-us/windows/security/operating-system-security/data-protection/bitlocker/operations-guide?tabs=powershell


## Ejemplo práctico

Supongamos que el usuario `jfernandez` ha cifrado la unidad `C:` con BitLocker en su equipo `PC-JFERNANDEZ`, unido al dominio. La clave de recuperación se guarda en el objeto del **equipo**, no del usuario. Para recuperarla:

1. Abre PowerShell con permisos de administrador en un controlador de dominio.
2. Ejecuta el siguiente comando para buscar la clave de recuperación:

```powershell
$pc = Get-ADComputer -Identity "PC-JFERNANDEZ"
Get-ADObject -Filter 'objectClass -eq "msFVE-RecoveryInformation"' `
    -SearchBase $pc.DistinguishedName -Properties 'msFVE-RecoveryPassword', whenCreated |
    Select-Object Name, 'msFVE-RecoveryPassword', whenCreated
```

> https://stackoverflow.com/questions/50411539/retrieving-bitlocker-recovery-keys-from-ad

---

3. También puedes usar la interfaz gráfica:
   - Ir a "Usuarios y equipos de Active Directory"
   - Buscar el equipo (por ejemplo, PC-JFERNANDEZ)
   - Clic derecho > Propiedades > pestaña BitLocker Recovery
   - La pestaña solo aparece si está instalada la característica "BitLocker Recovery Password Viewer"

> https://support.microsoft.com/en-us/windows/find-your-bitlocker-recovery-key-6b71ad27-0b89-ea08-f143-056f5ab347d6

# FileVault
<!-- _class: lead -->

## FileVault (macOS)
<!-- _class: smaller-font -->

- Cifrado de disco completo desde arranque
- Utiliza XTS-AES-128 con clave de 256 bits
- Autenticación con cuenta de usuario o clave de recuperación
- Integración con iCloud para recuperación
- En lugar de TPM, usa el *Secure Enclave*: en el [chip T2](https://en.wikipedia.org/wiki/Apple_T2) (Macs Intel de 2018-2020) o integrado en el procesador (Apple Silicon)
- En estos equipos el SSD interno siempre está cifrado por hardware: FileVault añade que la clave dependa de la contraseña del usuario

![bg right:40% width:100%](images/disk/filevault.png)

> https://support.apple.com/en-me/guide/mac-help/mh11785/mac

---

- Ventajas:
  - Alta integración con el sistema y la cuenta de Apple
  - Transparente para el usuario final
- Desventajas:
  - Recuperación dependiente de iCloud si no se configura MDM

## MDM y FileVault

- MDM: Mobile Device Management, para redes corporativas
- Activación remota de FileVault
- Gestión de claves de recuperación institucionales
- Integración con Apple Business Manager
- Cumplimiento normativo (GDPR, etc.)
- Ventajas:
  - Control centralizado de cifrado
  - Reducción de errores de configuración manual
- Desventajas:
  - Requiere inversión en soluciones MDM

> https://support.apple.com/guide/deployment/manage-filevault-with-mdm-dep0a2cb7686/1/web/1.0

# LUKS
<!-- _class: lead -->

## Cifrado en Linux

- `dm-crypt`: el módulo del kernel que cifra dispositivos de bloque
- LUKS (Linux Unified Key Setup): el formato estándar de cabecera y gestión de claves para `dm-crypt`
  - Cifrado a nivel de partición
  - Se gestiona con la herramienta `cryptsetup`
  - LUKS2: por defecto `aes-xts-plain64` y derivación de clave con Argon2id
  - Varias ranuras de clave: varias contraseñas o métodos para el mismo disco
- Otros métodos: eCryptfs (*deprecated*), fscrypt (para sistemas de archivos)
- Métodos de autenticación: contraseña, TPM (`systemd-cryptenroll`), llave USB / FIDO2

> https://docs.redhat.com/en/documentation/red_hat_enterprise_linux/9/html/security_hardening/encrypting-block-devices-using-luks_security-hardening

---

- Ventajas:
  - Alta personalización y control
  - Compatible con múltiples sistemas de arranque
- Desventajas:
  - Configuración más compleja
  - Menor integración visual

## Comando de configuración con LUKS:

```bash
# ¡Cuidado! luksFormat borra todos los datos de /dev/sdX
sudo cryptsetup luksFormat /dev/sdX
sudo cryptsetup open /dev/sdX secure_volume
sudo mkfs.ext4 /dev/mapper/secure_volume
sudo mount /dev/mapper/secure_volume /mnt
# Al terminar:
sudo umount /mnt
sudo cryptsetup close secure_volume
```

# Dispositivos USB y Pendrives
<!-- _class: lead -->

## Dispositivos USB y Pendrives

- Riesgos de pérdida y robo
- Soluciones de cifrado:
  - BitLocker To Go (Windows)
  - VeraCrypt: volúmenes y contenedores cifrados, multiplataforma
  - Cifrado de volúmenes con LUKS o APFS
  - Cifrado a nivel "hardware"
  - Cifrar archivos uno a uno
- Buenas prácticas:
  - Contraseñas fuertes
  - Políticas de uso

---

- Ventajas:
  - Protección inmediata de datos portátiles
  - Herramientas disponibles en todos los SO
- Desventajas:
  - Posibles problemas de compatibilidad entre sistemas

## VeraCrypt

![center](images/disk/veracrypt.png)

> https://www.veracrypt.fr/en/Home.html
> https://www.redeszone.net/tutoriales/seguridad/veracrypt-cifra-archivos-gratis/

## Cifrado a nivel hardware
<!-- _class: smaller-font -->

![bg right:40%](images/disk/secure-pendrive.png)

- Dispositivos con hardware que solo permite acceso con contraseña
- Totalmente transparentes para el usuario
- Ejemplos:
  - https://securedrive.com.au/
  - https://apricorn.com
  - https://www.kingston.com/en/usb-flash-drives/encrypted
- Cuidado: no siempre podemos auditar el cifrado. En 2019 se encontraron [fallos graves en discos SSD con cifrado por hardware](https://www.ru.nl/publish/pages/909275/draft-paper_1.pdf) (Meijer y van Gastel), y desde entonces BitLocker no confía en él por defecto


## Cifrado de archivos individuales
<!-- _class: two-columns smaller-font -->

![](images/disk/7zip.png)

- RAR, ZIP, 7Zip permiten crear archivos cifrados con AES-256. En el caso de 7zip: AES-CBC
- ¡Cuidado con ZIP! El cifrado clásico (ZipCrypto), el que usa por ejemplo el compresor integrado de Windows, está roto ([bkcrack](https://github.com/kimci86/bkcrack)). Solo es seguro ZIP con AES
- Todos usan algún mecanismo para convertir una contraseña en una clave: [Key Derivation](https://en.wikipedia.org/wiki/Key_derivation_function)
    - [En el caso de 7zip](https://documentation.help/7-Zip/7z.htm): SHA-256 iterado $2^{19}$ veces
    - Otros: [PBKDF2](https://en.wikipedia.org/wiki/PBKDF2), Argon2
- ¡No solo el contenido en sí! Cifrado de **nombres de archivos**: 7z lo permite, con Zip puedes ver qué archivos incluye el contenedor



# Recomendaciones
<!-- _class: lead -->

## Recomendaciones Generales

- Evaluar necesidades específicas (empresa, usuario individual)
- Usar cifrado por defecto en todos los dispositivos
- Integrar con herramientas de gestión centralizada en entornos corporativos (AD, Entra ID, MDM)
- Usar TPM + PIN, no solo TPM
- Recuerda: el cifrado de disco solo protege con el equipo apagado o hibernado. En suspensión, la clave sigue en memoria (ataques *cold boot*)
- Capacitación de usuarios
- **Establecer un proceso de recuperación de claves** para el caso de pérdida / olvido / salida del trabajador

# ¡Gracias!
<!-- _class: last-slide -->
