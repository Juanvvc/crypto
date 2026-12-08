---
marp: true
title: Criptografía - Blockchain y Smart Contracts
author: Juan Vera
keywords: criptografía,hash,sha256,bitcoin,blockchain,proof of work,merkle,ethereum,smart contracts,solidity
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

# Blockchain y Smart Contracts
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

## Hoy hablamos de...
<!-- _class: cool-list toc -->

1. [Bitcoin](#3)
1. [Proof of work y minería](#11)
1. [Consenso](#22)
1. [Smart Contracts](#27)
1. [Resumen y referencias](#40)

# Bitcoin
<!-- _class: lead -->

## El problema: dinero digital sin banco

Los hashes y las firmas tienen muchos usos en criptografía. Vamos a ver cómo se combinan en las monedas digitales

Un "billete digital" es un fichero, y los ficheros se pueden copiar: ¿cómo evitamos que alguien gaste dos veces la misma moneda (*double spending*)?

- Solución tradicional: un tercero de confianza (el banco) lleva el registro de quién tiene qué
- Bitcoin: un **registro público** (*ledger*) que mantienen entre todos, sin nadie al mando, y que nadie puede modificar

![bg right:35%](images/blockchain/logo1.jpg)

## Bitcoin

![center w:15em](images/blockchain/bitcoin-logo.svg)

- Propuesto en 2008 por Satoshi Nakamoto (¡no se sabe quién es!). Primer bloque: 3 de enero de 2009
- Sistema descentralizado de pagos digitales
- Utiliza firma digital, hashes y *proof-of-work*

> [Bitcoin: A Peer-to-Peer Electronic Cash System](https://bitcoin.org/bitcoin.pdf), Satoshi Nakamoto 2008

<!--
El paper original de "Satoshi Nakamoto" es sencillo de entender al menos en su primera parte, y se recomienda su lectura

El primer bloque (bloque génesis) incluye el titular de The Times de ese día sobre el rescate a los bancos: "Chancellor on brink of second bailout for banks". Sirve como prueba de que el bloque no se creó antes de esa fecha, y como declaración de intenciones.

Hoy Bitcoin es un activo financiero regulado en muchos países: en EE. UU. hay fondos cotizados (ETF) de bitcoin desde enero de 2024, y en la UE se aplica el reglamento MiCA (Markets in Crypto-Assets) desde diciembre de 2024.
-->

---

![center w:35em](images/blockchain/howitworks.jpg)

> https://www.investopedia.com/news/how-bitcoin-works/

## Mecanismos criptográficos

| Mecanismo | Para qué | Tema |
|--|--|--|
| Firma digital: ECDSA y Schnorr sobre la curva secp256k1 | Solo el dueño puede gastar sus monedas | [5](05-asimetrica.html), [A4](A4-firmadigital.html) |
| Hash: SHA-256 doble | Encadenar bloques, *proof of work*, árbol de Merkle | [6](06-hashes.html) |
| Hash: SHA-256 + RIPEMD-160 | Direcciones | [6](06-hashes.html) |
| Números aleatorios | Generar claves privadas | [A2](A2-rng.html) |

No hay cifrado: todo es público. Bitcoin no es anónimo sino **seudónimo**

<!--
Las firmas Schnorr (BIP-340) se añadieron en 2021 con la actualización Taproot.

Seudónimo: las direcciones no llevan nombre, pero todas las transacciones son públicas para siempre. Si una dirección se asocia a una persona (por ejemplo, al comprar bitcoins en una plataforma que pide el DNI), se puede seguir todo su historial. Hay empresas dedicadas a este análisis, y la policía lo usa habitualmente para seguir pagos de ransomware.
-->

## Claves y direcciones

- Cada usuario genera un par de claves: la clave privada es un número aleatorio de 256 bits
- La **dirección** es un hash de la clave pública: $RIPEMD160(SHA256(pk))$, codificado en Base58 o Bech32
- Para cobrar, das tu dirección. Para gastar, firmas con tu clave privada
- No hay recuperación de contraseña: **quien tiene la clave privada tiene las monedas**. Si la pierdes, las pierdes

Una cartera (*wallet*) es simplemente un programa o dispositivo que guarda claves privadas

<!--
Ejemplo de dirección: bc1q... (Bech32, formato SegWit) o 1... (Base58, formato antiguo)

Las carteras hardware (Ledger, Trezor...) son pequeños HSM: la clave privada no sale nunca del dispositivo (anexo A2)

Si la clave privada se genera con un mal generador de números aleatorios, cualquiera puede calcularla: recuerda los casos de las carteras de Android de 2013 y de Profanity en 2022 (anexo A2)
-->

## Transacciones

![w:25em center](images/blockchain/bc-transactions.png)

Cada transacción dice "estas monedas pasan al dueño de esta clave pública", y la **firma quien paga**, el dueño actual

<!--
Figura del paper original de Bitcoin. Para transferir monedas, el dueño actual (por ejemplo, Owner 1) firma con su clave privada el hash de la transacción anterior (de donde vienen sus monedas) junto con la clave pública del siguiente dueño (Owner 2). Cualquiera puede verificar la firma con la clave pública de Owner 1, que aparece en la transacción anterior.

Así cada moneda es una cadena de firmas que se puede seguir hasta su origen.

Lo que la firma NO resuelve es el doble gasto: Owner 1 podría firmar dos transacciones distintas, gastando las mismas monedas con Owner 2 y con Owner 3. Para eso hace falta el registro público y el consenso que veremos a continuación.
-->

---

Bitcoin no tiene "cuentas con saldo", sino **salidas no gastadas** (*UTXO*, *Unspent Transaction Output*):

- Una transacción consume salidas anteriores (sus entradas) y crea salidas nuevas
- Cada salida se gasta entera: si quiero pagar 0,3 de una salida de 1 BTC, creo una salida de 0,3 para el destinatario y otra de "cambio" para mí
- La diferencia entre entradas y salidas es la **comisión** para el minero
- Tu "saldo" es la suma de las salidas no gastadas que puedes firmar

> https://learnmeabitcoin.com/technical/transaction/utxo/

# Proof of work y minería
<!-- _class: lead -->

## Proof of work: Hashcash

Hashcash fue propuesto por Adam Back en 1997 para reducir el spam

- Problema a resolver: queremos que un ordenador solo pueda enviar un correo electrónico por minuto
- Solución: obliguémosle a calcular millones de hashes antes de que pueda enviar un correo
- Pero comprobar que lo ha hecho tiene que ser muy fácil: un solo hash

> [Hashcash - A Denial of Service Counter-Measure](http://hashcash.org/papers/hashcash.pdf), Adam Back 2002

---

1. Crea una cadena con la dirección de correo destino
1. Añade la fecha de envío
1. Busca un número (contador) tal que el hash de todo esto empiece por $n$ bits a cero

La única manera de hacerlo es "entreteniéndose" probando números uno después de otro: cada bit a cero más **duplica** el trabajo esperado

La idea es ajustar el número de ceros iniciales para que tarde más o menos un minuto en encontrar el número

![bg w:100% right:40%](images/blockchain/proof-of-work.jpg)

> http://ronny-roehrig.com/criptoavances/que-es-el-algoritmo-proof-of-work-pow-como-funciona/

---

```
X-Hashcash: 1:52:380119:calvin@comics.net:::9B760005E92F0DAE
```

Campos separados por `:`

- versión: `1`
- bits: número de bits iniciales del hash que tienen que ser cero: `52`
- fecha: `380119` (19 de enero de 2038)
- recurso: dirección de correo, transacción...: `calvin@comics.net`
- extensiones y valor aleatorio (vacíos en este ejemplo)
- contador: la *proof of work*, el valor que hace que el hash tenga los ceros pedidos

```
echo -n 1:52:380119:calvin@comics.net:::9B760005E92F0DAE | sha1sum
0000000000000756af69e2ffbdb930261873cd71  -
```

<!--
52 bits a cero son 13 ceros hexadecimales: compruébalo en el hash. Encontrar este contador requiere de media 2^52 intentos, aunque comprobarlo solo requiere un hash.

En la práctica Hashcash usaba unos 20 bits: aproximadamente un millón de hashes por correo.
-->

## Bloques

Bitcoin adaptó Hashcash. Las transacciones se agrupan en bloques, y cada bloque tiene una cabecera de 80 bytes:

```
* VERSIÓN
* HASH DE LA CABECERA DEL BLOQUE ANTERIOR
* RAÍZ DEL ÁRBOL DE MERKLE DE LAS TRANSACCIONES DEL BLOQUE
* FECHA
* DIFICULTAD (cuántos ceros hacen falta)
* NONCE (el contador de Hashcash)
```

La primera transacción de cada bloque es especial (*coinbase*): crea monedas nuevas para el minero

## Árbol de Merkle

![bg right:45% w:95%](images/blockchain/merkle-tree.svg)

Las transacciones se resumen en un único hash, la **raíz**:

- Se calcula el hash de cada transacción
- Se agrupan por parejas y se calcula el hash de cada pareja
- Y así hasta llegar a un único hash

Ventajas:

- La cabecera tiene siempre 80 bytes, aunque el bloque tenga miles de transacciones
- Para demostrar que una transacción está en un bloque basta con $\log_2(n)$ hashes

<!--
Ralph Merkle, 1979. Los árboles de Merkle también se usan en Git, en sistemas de ficheros (ZFS, Btrfs), en Certificate Transparency (tema 7) y en las firmas post-cuánticas basadas en hash como SLH-DSA (tema 10).

Un móvil con una cartera "ligera" no descarga toda la cadena: solo las cabeceras, y pide a otros nodos la prueba de Merkle de las transacciones que le interesan.
-->

## Minería

Minar es buscar un *nonce* tal que el hash (SHA-256 doble) de la cabecera sea menor que un objetivo, es decir, que empiece por un número suficiente de ceros

$$
SHA256(SHA256(cabecera)) < objetivo
$$

- El primero que lo encuentra lo anuncia a la red y cobra la recompensa: monedas nuevas + las comisiones de las transacciones del bloque
- La recompensa se reduce a la mitad cada 210 000 bloques, unos 4 años (*halving*): 50 BTC en 2009, 3,125 BTC desde abril de 2024
- Nunca habrá más de 21 millones de bitcoins

<!--
Como el nonce solo tiene 32 bits, los mineros agotan sus 4.000 millones de valores en una fracción de segundo. Entonces cambian otros campos (la fecha, o un valor "extranonce" dentro de la transacción coinbase, lo que cambia la raíz de Merkle) y vuelven a empezar.

Hoy se mina con hardware específico (ASIC) que calcula cientos de billones de hashes SHA-256 por segundo. Minar con un ordenador normal no tiene sentido económico.
-->

---


![center w:30em](images/blockchain/btccom.png)

La dificultad se ajusta cada 2016 bloques (unas dos semanas) para que se encuentre un bloque cada **10 minutos** de media

A finales de 2026, los hashes de los bloques empezaban por unos 20 ceros hexadecimales (unos 100 bits a cero)

> https://blockchair.com/bitcoin/blocks

---

Pincha en cualquiera de los bloques y verás las transacciones

![w:25em center](images/blockchain/btccom2.png)

---

![center w:30em](images/blockchain/btccom3.png)

> https://hashrateindex.com/hashrate/pools

## Por qué no se puede modificar la cadena

Cada bloque incluye el hash del anterior:

- Si alguien modifica una transacción antigua, cambia la raíz de Merkle de su bloque y, por tanto, el hash del bloque
- Ese bloque ya no cumple la *proof of work*: hay que volver a minarlo
- Y como el bloque siguiente incluía el hash antiguo, hay que volver a minar también todos los bloques posteriores
- ...y hacerlo más rápido que el resto de la red, que sigue añadiendo bloques

Por eso se espera a que una transacción tenga varios bloques encima (habitualmente 6, una hora) antes de considerarla definitiva

# Consenso
<!-- _class: lead -->

## Consenso distribuido
<!-- _class: smaller-font -->

![bg right:50% w:200%](images/blockchain/consenso2.jpg)

Red P2P de nodos sin nadie al mando: ¿cómo se ponen de acuerdo sobre qué bloques son válidos?

- Cada nodo verifica por su cuenta cada bloque: firmas, que no haya doble gasto, la *proof of work*
- A veces dos mineros encuentran un bloque casi a la vez: la cadena se bifurca temporalmente
- **Regla de Nakamoto**: la cadena válida es la que acumula más trabajo (informalmente, "la más larga"). Los mineros siguen siempre esa
- El bloque de la rama perdedora queda huérfano y sus transacciones vuelven a la cola

<!--
Pero estamos hablando de dinero... un tema en el que pocas veces hay consenso y sí mucha competitividad. ¿Qué pasa si algún nodo es egoísta? La regla de Nakamoto funciona porque a cada minero le interesa económicamente minar sobre la cadena que el resto aceptará: si mina sobre otra, sus recompensas no valdrán nada.

Llegar a un consenso entre nodos que pueden mentir es el problema de los generales bizantinos: https://es.wikipedia.org/wiki/Tolerancia_a_faltas_bizantinas. Bitcoin fue la primera solución práctica para una red abierta, en la que cualquiera puede participar y no se sabe cuántos nodos hay.
-->

## Ataque del 51 %
<!-- _class: with-warning -->

Si un atacante controla **más de la mitad de la potencia de cálculo** (no de los nodos), puede minar una cadena alternativa más rápido que el resto:

- Paga con sus monedas, espera a recibir lo comprado y luego publica una cadena más larga en la que ese pago no existe: **doble gasto**
- No puede robar monedas de otros: no puede falsificar sus firmas

Ha pasado en criptomonedas pequeñas, con poca potencia de minado: Bitcoin Gold (2018), Ethereum Classic (2019 y 2020)

Con *selfish mining* (Eyal y Sirer, 2013), un atacante puede sacar ventaja con bastante menos del 50 %

> https://academy.binance.com/en/articles/what-is-a-51-percent-attack

<!--
Bifurcaciones permanentes (hard forks): cuando parte de la comunidad cambia las reglas y la otra parte no las acepta, nacen dos monedas distintas. Ejemplos: Bitcoin Cash (2017) o Ethereum Classic (2016, después del ataque a The DAO que veremos más adelante). No es un mecanismo para resolver conflictos de consenso, sino una ruptura de la comunidad.
-->

## Proof of stake

La *proof of work* consume muchísima energía: el consumo eléctrico de Bitcoin es comparable al de un país mediano

Alternativa: **proof of stake**

- Los validadores depositan (*stake*) monedas como garantía
- El protocolo escoge al azar quién propone cada bloque, en proporción a lo depositado
- Si un validador hace trampas (por ejemplo, firma dos bloques distintos), pierde parte de su depósito (*slashing*)

Ethereum pasó de *proof of work* a *proof of stake* en septiembre de 2022 (*The Merge*) y redujo su consumo en más de un 99,9 %

> https://ethereum.org/en/developers/docs/consensus-mechanisms/pos/
> https://ccaf.io/cbnsi/cbeci

## Limitaciones de Bitcoin

- **Escalabilidad**: unas 7 transacciones por segundo, frente a miles de Visa. Soluciones "de capa 2", como Lightning Network, procesan pagos fuera de la cadena
- **Energía**: ver diapositiva anterior
- **Privacidad**: seudónimo, no anónimo
- **Irreversibilidad**: un pago por error o un robo no se pueden deshacer
- **Computación cuántica**: el algoritmo de Shor rompería ECDSA y Schnorr ([tema 10](10-postcuantica.html)). Están en riesgo las monedas cuya clave pública ya es visible en la cadena

<!--
Computación cuántica: las direcciones son un hash de la clave pública, así que mientras no se gaste desde una dirección, su clave pública no se conoce y está protegida por el hash (que solo sufre el algoritmo de Grover). Pero las direcciones más antiguas (incluido el millón de bitcoins que se atribuye a Satoshi), las direcciones reutilizadas y las de tipo Taproot exponen la clave pública. Hay propuestas para migrar Bitcoin a firmas post-cuánticas, pero cambiar las reglas de Bitcoin requiere un consenso muy amplio y lento.
-->

# Smart Contracts
<!-- _class: lead -->

## ¿Qué es un smart contract?

Un **programa** que se guarda en una blockchain y se ejecuta en todos sus nodos

- Cualquiera puede llamarlo enviando una transacción
- Todos los nodos ejecutan el mismo código y llegan al mismo resultado
- Su código y su estado son públicos
- Una vez publicado, **no se puede modificar**

Idea: contratos que se cumplen solos, sin intermediarios. "*Code is law*"

<!--
El término "smart contract" es de Nick Szabo (1994), mucho antes de las blockchains. El ejemplo clásico de Szabo es una máquina de vending: si introduces la moneda, el contrato se cumple automáticamente.

Bitcoin ya tiene un lenguaje de script muy limitado (por ejemplo, para pagos que requieren 2 de 3 firmas). Ethereum generalizó la idea a programas completos.

Cuidado con el nombre: no son "inteligentes", y casi nunca son "contratos" en sentido jurídico.
-->

## Ethereum

- Propuesto por Vitalik Buterin en 2013, en funcionamiento desde 2015
- **EVM** (*Ethereum Virtual Machine*): máquina virtual que ejecutan todos los nodos
- Lenguaje más usado: **Solidity**, que se compila a código de la EVM
- Además de cuentas de usuario, hay **cuentas de contrato**, con su código y su saldo
- **Gas**: cada instrucción cuesta una cantidad de gas, que se paga en ether

<!--
¿Por qué el gas? La EVM es Turing-completa, así que un contrato podría tener un bucle infinito, y no se puede saber de antemano si un programa terminará (problema de la parada). Con el gas, cada transacción indica cuánto está dispuesta a pagar: si se acaba el gas, la ejecución se detiene y se deshacen los cambios. Además, el gas hace caro atacar la red llenándola de cálculos.

Muchas otras blockchains usan la EVM o una muy parecida, así que lo que veremos se aplica a muchas de ellas.
-->

## Usos de los smart contracts

- **Tokens y *stablecoins***: monedas propias, o ligadas al dólar o al euro (USDC, USDT, EURC)
- **Finanzas descentralizadas (DeFi)**: intercambio de tokens sin intermediario (Uniswap), préstamos con garantía (Aave), derivados
- **Custodia y pagos condicionados** (*escrow*): el dinero se libera cuando se cumple una condición o cuando firman 2 de 3 partes
- **Carteras multifirma**: mover fondos requiere la firma de varias personas
- **Organizaciones autónomas descentralizadas (DAO)**: los poseedores de un token votan y el contrato ejecuta lo votado

---

- **NFT**: arte digital, entradas para eventos, objetos de videojuegos
- **Notaría y registros**: sellado de tiempo de documentos, títulos y credenciales verificables
- **Trazabilidad**: cadenas de suministro, origen de alimentos o materias primas
- **Seguros paramétricos**: pagos automáticos cuando un oráculo informa de un hecho (un retraso de vuelo, una sequía)
- **Tokenización de activos reales**: inmuebles, bonos, fondos de inversión
- **Puentes** (*bridges*) entre blockchains distintas

<!--
Fíjate en que muchos de estos usos dependen de algo externo a la blockchain: un oráculo que informa del retraso del vuelo, un emisor que respalda la stablecoin con dólares reales, un registro de la propiedad que reconoce el token del inmueble... El contrato es tan fiable como esas piezas externas.

Y, como veremos enseguida, los puentes y las aplicaciones DeFi concentran los mayores robos de la historia de las criptomonedas.
-->

## Ejemplo: notaría digital en Solidity

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract Notaria {
    // hash del documento => fecha de registro
    mapping(bytes32 => uint256) public registro;

    function registrar(bytes32 hashDocumento) external {
        require(registro[hashDocumento] == 0, "Ya registrado");
        registro[hashDocumento] = block.timestamp;
    }
}
```

Quien registra el hash de un documento puede demostrar después que el documento existía en esa fecha, sin revelar su contenido

<!--
Fíjate: el contrato no guarda el documento, solo su hash (tema 6). Guardar datos en una blockchain es muy caro, y además todo lo que se guarda es público para siempre.

Para comprobar el registro, cualquiera calcula el hash del documento y consulta registro[hash]: la consulta es gratuita porque no modifica el estado.
-->

## Tokens: ERC-20 y NFT

![bg left:35%](images/blockchain/nft.jpg)

Un **token** es un smart contract que lleva la cuenta de quién tiene qué:

- **ERC-20**: tokens intercambiables entre sí, como monedas: *stablecoins* (USDC, USDT), tokens de gobernanza...
- **ERC-721**: tokens no intercambiables (**NFT**): cada uno es único

Cuidado: un NFT es solo un registro de propiedad que normalmente apunta a una URL. La imagen no suele estar en la blockchain: si el servidor desaparece, el NFT apunta a nada. Y tener el NFT no da derechos de autor sobre la imagen

## Oráculos

Un smart contract solo ve lo que está en la blockchain: no sabe el precio del euro, el tiempo que hace o quién ganó un partido

Un **oráculo** es un servicio que escribe datos del mundo exterior en la blockchain (por ejemplo, Chainlink)

Problema: el contrato es tan fiable como su oráculo. Si el oráculo miente o se manipula, el contrato ejecuta decisiones erróneas de forma automática e irreversible

<!--
Muchos ataques a aplicaciones financieras descentralizadas (DeFi) han consistido en manipular el precio que usa un contrato como oráculo, por ejemplo con préstamos instantáneos (flash loans): el atacante pide prestada una cantidad enorme, mueve el precio de un mercado pequeño, aprovecha el precio falso en el contrato víctima y devuelve el préstamo, todo dentro de la misma transacción.
-->

## Vulnerabilidades de los smart contracts

Un smart contract es un programa, con los mismos fallos que cualquier programa... pero:

- **Público**: cualquiera puede leer el código y buscar fallos
- **Inmutable**: no se puede parchear
- **Maneja dinero directamente**: un fallo se convierte en un robo inmediato
- **Irreversible**: no hay banco al que reclamar

Fallos típicos: reentrada, errores de control de acceso, manipulación de oráculos, errores aritméticos, dependencia del orden de las transacciones (*front-running*)

> https://owasp.org/www-project-smart-contract-top-10/

## The DAO (2016): reentrada
<!-- _class: smaller-font -->

```solidity
// VULNERABLE
function retirar() external {
    uint256 cantidad = saldos[msg.sender];
    (bool ok, ) = msg.sender.call{value: cantidad}("");  // 1. envía el dinero
    require(ok);
    saldos[msg.sender] = 0;                              // 2. actualiza el saldo
}
```

Si quien llama es otro contrato, al recibir el dinero se ejecuta su código, que puede volver a llamar a `retirar()` antes del paso 2: su saldo aún no es cero y vuelve a cobrar, una y otra vez

The DAO perdió así unos 3,6 millones de ether. Para recuperarlos, Ethereum reescribió su historia con un *hard fork*; quienes no lo aceptaron siguieron con la cadena original: **Ethereum Classic**

Solución: primero actualizar el estado y después enviar el dinero (patrón *checks-effects-interactions*)

<!--
The DAO era un fondo de inversión gestionado por un smart contract, que había recaudado unos 150 millones de dólares en ether.

El hard fork fue muy polémico: si "el código es la ley", el atacante solo había usado el código tal como estaba escrito. Por eso parte de la comunidad se quedó en la cadena original.
-->

## Otros incidentes

- **Parity, 2017**: un usuario ejecutó por accidente una función que destruyó una librería compartida por muchas carteras multifirma. Unos 500 000 ether quedaron bloqueados para siempre
- **Ronin, 2022**: robo de unos 600 millones de dólares de un puente (*bridge*) entre blockchains. Los atacantes (atribuidos a Corea del Norte) consiguieron 5 de las 9 claves de los validadores
- **Bybit, 2025**: robo de unos 1500 millones de dólares en ether. Los atacantes manipularon la interfaz web de la cartera multifirma para que los firmantes aprobasen sin saberlo una transacción maliciosa

Fíjate: los dos últimos no son fallos del contrato, sino de **gestión de claves** y de seguridad clásica

<!--
Bybit: el FBI lo atribuyó al grupo Lazarus (Corea del Norte). Los atacantes comprometieron el equipo de un desarrollador del proveedor de la cartera multifirma (Safe) e inyectaron código en su web. Los firmantes vieron en pantalla una transacción normal, pero lo que firmaron fue un cambio del contrato que dio el control de los fondos al atacante. Es un caso de "lo que ves no es lo que firmas" (recuerda el anexo de firma digital).
-->

## Buenas prácticas

- Usar librerías probadas (OpenZeppelin) en lugar de reinventar
- Patrón *checks-effects-interactions* y protecciones contra reentrada
- Tests, *fuzzing* y verificación formal
- Auditorías externas y programas de *bug bounty*
- Funciones de administración protegidas con multifirma y retardo (*timelock*)
- Mínimo privilegio: que un contrato controle el menor dinero posible

## ¿Necesito usar todo esto?

Antes de usar una *blockchain*, pregúntate: **¿hay un tercero en el que todos confíen?** Si lo hay, una base de datos firmada es más barata, rápida y privada

Una blockchain pública tiene sentido cuando varias partes que no confían entre sí necesitan un registro común

# Resumen y referencias
<!-- _class: lead -->

## Resumen

- Bitcoin combina firmas digitales (quién puede gastar), hashes (encadenar bloques, árboles de Merkle) y *proof of work* (quién añade el siguiente bloque)
- Modificar un bloque obliga a rehacer la *proof of work* de todos los bloques posteriores
- El consenso sigue la cadena con más trabajo. Con más del 50 % de la potencia de cálculo se puede hacer doble gasto
- *Proof of stake* sustituye el trabajo por depósitos en garantía
- Los smart contracts son programas públicos, inmutables y que manejan dinero: sus fallos se convierten en robos irreversibles
- Muchos robos famosos son, en realidad, fallos de gestión de claves

## Referencias

- [Bitcoin: A Peer-to-Peer Electronic Cash System](https://bitcoin.org/bitcoin.pdf), Satoshi Nakamoto 2008
- [But how does bitcoin actually work?](https://www.youtube.com/watch?v=bBC-nXj3Ng4), 3Blue1Brown
- [Hashcash - A Denial of Service Counter-Measure](http://hashcash.org/papers/hashcash.pdf), Adam Back 2002
- [Mastering Bitcoin](https://github.com/bitcoinbook/bitcoinbook), Andreas M. Antonopoulos y David A. Harding
- [Ethereum Whitepaper](https://ethereum.org/en/whitepaper/), Vitalik Buterin 2013
- [Solidity: Security Considerations](https://docs.soliditylang.org/en/latest/security-considerations.html)
- [OWASP Smart Contract Top 10](https://owasp.org/www-project-smart-contract-top-10/)

---
<!-- _class: last-slide -->
