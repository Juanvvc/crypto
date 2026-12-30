---
marp: true
title: Criptografía - Ransomware
author: Juan Vera
keywords: ransomware,incident response,blue team,forensics,raas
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

<!--
Nota: esta presentación funciona como introducción a Incident Response y es "un descanso" entre otras sesiones más densas

Los datos deberían actualizarse anualmente
-->

# Cybersecurity and Ransomware
<!-- _class: first-slide -->

Juan Vera del Campo

<juan.vera@professor.universidadviu.com>

# Hoy hablamos de...
<!-- _class: cool-list with-warning -->

1. [Incident Response](#3)
1. [Ransomware](#11)
1. [Examples: Venus, Conti, Babuk, LockBit](#20)
1. [Managing an incident](#34)
1. [Recommendations and references](#43)

Las transparencias de esta sesión están en inglés


# Incident Response
<!--
_class: lead
header: 'Incident Reponse'
-->

![bg left:30%](images/actors/kevin-mitnick4.jpg)

---
<!-- _class: vertical-bottom no-logo -->

<style scoped>
    blockquote a{
        background: #000a;
        color: white;
        padding: 0.5em;
    }
</style>

![bg](images/actors/cyberdomains.png)

> https://www.linkedin.com/pulse/cybersecurity-domain-map-ver-30-henry-jiang/

<!--
These are the different roles in the cybersecurity field. Each one of the colors is a general domain, and each of the bubbles a specialist. You will probably develop your career moving from bubble to bubble, and occasionally from domain to domain.
-->


---
<!-- _class: no-logo -->
![bg](images/actors/cyberdomains2.svg)

<!--
These are the main domains in cybersecurity:

- Defense, avoiding the bad guys to enter the premises
- Firefighters, fixing things when things go down
- Reactive, or forensic analysts. They act after a security incident
- Hacking, to find vulnerabilities, test the security of the system or learn about new things
- Engineers, to develop the security systems
- Management roles
-->


## Cybersecurity roles
<!-- _class: cool-list -->

1. *Security engineers*
1. *Blue Team*
1. *Incident Responders*
1. *Forensics Analysts*
1. *Red team*
1. *White team*

This is not an exhaustive list!

---
<!-- _class: center -->

![](images/actors/20190112171520.png)

In this session, we will focus on the Incident Management team, part of the Blue Team

<!--
This is a typical organigram for the cybersecurity departments of a big company

The CISO (Chief Information Security Officer) is the main responsible of the cybersec in an organization. It can report directly to the CEO (general manager of the company) or to the CIO (Chief Information Officer, who manages all other aspects of the information technologies) Check: https://blogs.cisco.com/security/should-the-ciso-report-to-the-cio

Many companies cannot afford to have dedicated departments, and some of these are outsourced. For example, it is common outsourcing the Security Operations Center, the Incident Management and the Red Teams, especially if cyber is not your core business.
-->

## Blue Team
<!-- _class: with-info -->

![bg left:30%](images/actors/Kimberly-Blackwell.jpg)

- Security **operation/analyst**
- Filter logs, set alarms...
- Identify bad behavior: monitoring
- Define security policies and good practices: policy makers
- Other specialists: threat intelligence / analysts
- Also: help desk

**Goal**: defensive security

> https://csrc.nist.gov/glossary/term/Blue_Team

<!--

There are several "sub-roles" inside the blue team:

- Security Operations Center (SOC) tier 1: monitor systems and respond to common security events
- SOC tier 2: respond to exceptional security events
- SOC tier 3: configure alarms, filter data...
- Threat intelligence: learn about current attacks and check if your company has the defenses against them
- Define alarms and playbooks

They are usually the security department of a company, in the IT department, and they work on-premises.

Large companies are starting to outsource the monitoring of the security systems,
and the SOC (i.e., "the monitoring") is run by an external entity.

Skills: reading, detail-oriented, knowledge about a security product. No coding required!
-->

## Incident Responders
<!-- _class: with-info -->

- Something happened!
- Identify affected systems
- How did the attackers enter the system?
- Remediate
- Eradicate
- Negotiate with the attackers
- Time is important!

![bg left:30%](images/actors/firefighter.jpg)

**Goal**: mitigate and remediate security breaches

<!--
Incident responders act when an intrusion is confirmed.

You have seen this many times in movies: https://www.youtube.com/watch?v=msX4oAXpvUE

They must identify:

-  which systems were affected. It is not an easy task. For example, during a ransomware, the entry point used by the attackers is probably NOT encrypted.
- the attackers usually leave "persistence mechanisms" to be able to enter the company again after the incident
- is there information leak apart from the ransomware?

Notice: when an incident responder acts, the security systems already failed. Firewalls, antiviruses... they are of little use. The tools and skills they use are different.

The Incident Response team is nearly always externalized, outsourced to a specialized company

Skills: very good communication skills and cold blood

-->

## Forensic Analysts
<!-- _class: with-info -->

- Investigate special security events
- What happened, in depth?
- Can we prosecute the attackers?
- Time is not important
- They are usually independent consultants, or they work in law enforcement

![bg left:30%](images/actors/Forensic_Scene_Investigator.jpg)

**Goal**: identify causes and criminals

<!--

You have seen this many times in movies: https://www.youtube.com/watch?v=Vxq9yj2pVWk

A forensic analyst:

- investigates some special security events that the SOC cannot decide if there was an intrusion or not. For example, there are some logon attempts from the machine used by the company CEO and monitoring is not enough. The antivirus does not say something. Is it compromised?
- Find out who the bad guys are. Can we prosecute them? Did they receive assistance from someone inside?
- Act as Expert Witness in a trial

Forensics analysts check very carefully a security event. Time is usually not important to them.

Forensic analysts, especially if they must act as Expert Witness, are external to a company

-->

# Ransomware
<!--
_class: lead
header: 'Ransomware'
-->


---

[![](images/ransomware/ransomware3.png)](https://www.youtube.com/watch?v=WqD-ATqw3js)

> [John Oliver - Ransomware](https://www.youtube.com/watch?v=WqD-ATqw3js)
> [Ransomware - Anatomy of an Attack](https://www.youtube.com/watch?v=6h9yh_A80fs) ESI & CISCO, 2018

## Ransomware: a definition

- Malware that encrypts the victim's files, making them inaccessible, and demands a ransom payment to decrypt them
- recovering the files without the decryption key is usually "not possible" (a few flawed families have free decryptors: <https://www.nomoreransom.org/>)
- You pay for the decryption key using Bitcoin or similar cryptos (Monero)
- Typically carried out using a Trojan disguised as a legitimate file that the user is tricked into downloading or opening when it arrives as an email attachment
- Also, attackers are known to compromise a company infrastructure and once they are inside, run ransomware

> https://en.wikipedia.org/wiki/Ransomware

---

![center w:30em](images/ransomware/Ransom+Payments.png)

> https://www.coveware.com/blog/2025/4/29/the-organizational-structure-of-ransomware-threat-actor-groups-is-evolving-before-our-eyes

<!--
Ransomware is one of the biggest dangers for a company, and also one of the most profitable attacks...

...but payments are going down: companies have better backups and pay less often. We will see soon how attackers reacted: exfiltration and extortion
-->

## Ransomware groups

![center](images/ransomware/ransom-criminals.png)

<!--
The attackers are well known, wealthy and they do not hide themselves.

They say the plate on that automobile says, in Russian, "THIEF"
-->

---

![bg left:40%](images/ransomware/apt41.png)

- APT41 is a threat group that researchers have assessed as Chinese state-sponsored espionage group that also conducts financially-motivated operations.
- APT41 has been active since as early as 2012.
- The group has been observed targeting healthcare, telecom, technology, and video game industries in 14 countries.

> https://www.fbi.gov/wanted/cyber/apt-41-group
> https://attack.mitre.org/groups/G0096/
> https://cloud.google.com/security/resources/insights/apt-groups (Mandiant)
> https://en.wikipedia.org/wiki/Double_Dragon_(hacking_group)

<!--
Notice:

- The group is perfectly identified
- The group has been active for 10 years
- They are suspected to be supported by the Chinese goverments
- This is APT 41... and that implies that there are at least other 40 identified groups! Check the link to MITRE, they have the list of other groups and their methods and techniques
-->

## The infection chain

![center w:30em](images/ransomware/infection-chain.png)

> https://www.trendmicro.com/en_us/research/21/i/examining-the-cring-ransomware-techniques.html
> Steps standardized in the MITRE ATT&CK matrix: https://attack.mitre.org/

## Ransomware-as-a-service
<!-- _class: smaller-font -->

![center w:35em](images/ransomware/raas.png)

- Ransomware as a service (RaaS) is a subscription-based model that enables affiliates to use already-developed ransomware tools to execute ransomware attacks
- Affiliates earn a percentage of each successful ransom payment

<!--
- There are perfectly organized gangs behind ransomware, and it is fully professionalized
- Big groups care about their "reputation": if victims who pay do not get their files back, word spreads and fewer victims pay
- BUT: paying does not guarantee anything. Decryptors are often slow or buggy, and stolen data may be sold or published anyway

For example: we have detected the "modus operandi" associated with APT41 several times. But that does not mean it was APT41! Several groups can be using the same software, or the same manual, or APT41 can be collaborating with other groups (this is common: APT41 spies, then sells the access to other groups that deploy ransomware)
-->

---
<!-- _class: two-columns smaller-font -->

![](images/ransomware/trendmicro-raas.jpg)

- The ransomware is created by a central group of **developers**. They provide:
    - the "brand name"
    - "the infrastructure"
    - documentation
    - support to the affiliates
    - Examples: Conti, Lockbit...
- They sell a service to the **affiliates**, for a percentage of the gains
- Access is usually carried out by other group that sells the credentials: **initial access brokers**
    - Credentials are often stolen with *infostealers* such as RedLine (disrupted by the police in 2024)

> https://www.trendmicro.com/vinfo/us/security/definition/ransomware-as-a-service-raas

# Examples: Venus, Conti, Babuk, LockBit
<!--
_class: lead
header: 'Ransomware examples'
-->

---

![center w:32em](images/ransomware/ransomware-type.png)

> [The organizational structure of ransomware threat actor groups is evolving before our eyes](https://www.coveware.com/blog/2025/4/29/the-organizational-structure-of-ransomware-threat-actor-groups-is-evolving-before-our-eyes)
> [The New Ransomware Groups Shaking Up 2025](https://thehackernews.com/2025/03/the-new-ransomware-groups-shaking-up.html)
> [Ransomware groups in 2026: who is active, how they operate and how to track them](https://www.cyfirma.com/cyberpedia/ransomware-groups/)

<!--
Notice that there are not that many ransomware variants: only a few families. Notice also that they change very fast: of the 10 most used variants, 5 appeared in the last 3 months and another 5 disappeared. It is a world that changes VERY FAST

Why are there so few ransomware families?

Because the code of several big families has leaked, and new groups reuse it: Babuk's source code (2021), Conti's source code (2022) and the LockBit 3.0 builder (2022). Many "new" ransomware families are rebranded versions of these
-->

## Venus

Old ransomware, code can be examined:

- Sample run: <https://app.any.run/tasks/5f7f7b45-bdf8-441e-bbe2-3ef2553214d0/>
- source code: <https://colab.research.google.com/github/Juanvvc/crypto/blob/master/ejercicios/08/Ransomware%20Venus.ipynb>

## Conti

![bg left:40% w:100%](images/ransomware/ransomware-conti-leak.png)

The most active RaaS group during 2021 and early 2022

On August, 2021, a disgruntled member of the Conti ransomware program [leaked the manuals and technical guides used by the Conti gang to train affiliate members](https://threatpost.com/affiliate-leaks-conti-ransomware-playbook/168442/)

On February 2022, the war in Ukraine divided the group between supporters of each side and a new leak occurred. [Check all four parts of this article](https://krebsonsecurity.com/2022/03/conti-ransomware-group-diaries-part-i-evasion/)

Shortly after that, in May 2022, the group disappeared

<!--
The image shows part of the manuals, translated into English. The original material has the manuals only in Russian.

You do not need much technical knowledge to carry out a ransomware attack: you can buy the malware and detailed manuals, and they offer "cybercriminal tech support" to help you use it. Then developers and attackers share the profits.

Notice: this way, a ransomware developer is not exposed, and it is unlikely that they will ever be arrested.
-->
---

![center w:20em](images/ransomware/babuk-leaks.png)

> Check: <https://www.ransomware.live/>
> Alternative: <https://darkfeed.io/ransomgroups/>

<!--
Example of the web page of a very successful group during 2021: Babyk/Babuk. Here you can see their latest successful attacks and the threat to publish the stolen data.

These groups have pages in the dark web that can be visited with Tor or similar

- Researchers know these pages
- Attacker groups know these pages
- If your information is there, you must consider it compromised
- The proposed link https://www.ransomware.live/ (run by security researchers) periodically tracks the .onion pages of many known groups
- You can find a "List of ransomware groups" in several places. The links often stop working
-->


## Babuk

Modern Ransomware and exfiltration

- First, it kills security services: antivirus, backup services...
- Next, it **removes** existing backups and shadow copies
- It uses its own implementation of SHA256 hashing, ChaCha8 encryption, and Elliptic-curve Diffie–Hellman (ECDH) key generation and exchange algorithm to protect its keys and encrypt files

> https://socradar.io/what-is-babuk-the-ransomware-gang-you-should-know-about/

---

1. Babuk uses RtlGenRandom to generate 4 random buffers. Two of which are used as ChaCha8 keys, and the other two are used as ChaCha8 nonces.
1. It will encrypt the second ChaCha8 key using the first key and nonce. After that, the first key is then encrypted using the encrypted second key and nonce.
1. This encrypted first key is treated as the Elliptic-curve Diffie–Hellman (ECDH) private key for the local machine.
1. It generates a shared secret using the local private key and the author’s hard-coded public key.
1. This shared secret goes through a SHA256 hashing algorithm to generate 2 ChaCha8 keys, which are used to encrypt files later.
1. In order to be able to decrypt files, Babuk stores the local public key in the file `ecdh_pub_k.bin` in the APPDATA folder.

---

1. Using FindFirstFileW and FindNextFileW calls, it goes through each directory to look for files and sub-directories.
1. Babuk only goes down 16 directory layers deep, so it potentially does not encrypt every single folder in the drive to save time.
1. For small files that are less than 41943040 bytes (40 MiB) in size, the file is mapped entirely and encrypted with ChaCha8 two times.
1. With large files, encryption is a bit different. To save time, the entire file is divided into three equally-large regions. For each of these regions, only the first 10485760 bytes (10 MiB) will be encrypted.
1. Babuk uses the two ChaCha8 keys generated from the ECDH shared secret’s SHA256 hash as the encrypting keys and the first 12 bytes of the shared secret as nonce.

---

![center](images/ransomware/babuk-loader.png)


## LockBit

- LockBit first surfaced in 2019
- The group operates on a ransomware-as-a-service (RaaS) model
- The group regularly updates its tactics and techniques
- It was the major ransomware group in 2023

> https://darkfeed.io/2023/04/27/lockbit-overview/
> https://www.trendmicro.com/en_us/research/24/b/lockbit-attempts-to-stay-afloat-with-a-new-version.html
> https://socradar.io/dark-web-profile-lockbit-3-0-ransomware/

---

Steps:

1. If affiliate didn't update the license: stop
1. If the system is already infected: stop
1. Stop security tools
1. Delete *shadow copies* and backups
1. Create an AES key for each file and protect it using the **public** RSA key
1. Encrypt files:
    - Small files: full encryption
    - Large files: only the first 1KB, or intermediate sections

> https://www.trendmicro.com/content/dam/trendmicro/global/en/research/24/b/lockbit-attempts-to-stay-afloat-with-a-new-version/technical-appendix-lockbit-ng-dev-analysis.pdf

---

![center w:25em](images/ransomware/lockbitweb.png)

The blog is in the Dark Web (onion) and the address changes frequently

> https://www.ransomware.live/

---

May 2024: lockbit defaced, again

![center w:25em](images/ransomware/lockbit-deface.png)

The mastermind behind LockBit, one of the most prolific and damaging ransomware groups in history, is a 31-year-old Russian named Dmitry Yuryevich Khoroshev, aka “LockbitSupp.”: https://www.wired.com/story/lockbitsupp-lockbit-ransomware/

## Current situation (2025)

- Poor quality of decryption tools. Declining rate of payments. Less skilled programmers.
- Cyber extortion is less anonymous:
    - [Black Basta exposed: A look at a cybercrime data leak](https://intel471.com/blog/black-basta-exposed-a-look-at-a-cybercrime-data-leak)
    - [NCA published the identities of key Lockbit affiliates](https://www.nationalcrimeagency.gov.uk/news/lockbit-leader-unmasked-and-sanctioned)
    - [Snowflake hacker was identified and arrested in October 2024](https://www.wired.com/story/connor-moucka-snowflake-hack-arrest-extradition/)
- Supply chain is under constant threat of disturbance.

> https://www.coveware.com/blog/2025/4/29/the-organizational-structure-of-ransomware-threat-actor-groups-is-evolving-before-our-eyes

# Managing an incident
<!--
_class: lead
header: 'Managing an incident'
-->

---

1. **Preparation**: plans, playbooks, contacts, tested backups... before anything happens
1. **Identification**: what happened?
1. **Containment**: Examples: isolate the network segment that is under attack; temporary fixes to allow systems to be used in production
1. **Eradication**: remove malware from all affected systems; change passwords
1. **Recovery**: rebuild clean systems and bring them back online carefully
1. **Lessons learned**: what should we change?

![bg right:40% w:90%](images/ransomware/incident-management.png)

> https://www.eccouncil.org/cybersecurity-exchange/incident-handling/what-is-incident-response-life-cycle/
> [NIST SP 800-61 Rev. 3](https://doi.org/10.6028/NIST.SP.800-61r3), 2025 (replaces Rev. 2, aligned with NIST CSF 2.0)

## What happened?

**Initial detection rarely tells a complete story**

- What was the entry vector? Is it fixed?
- Is there any persistence? Are the attackers still in the system?
- Can we recover normal operations? Are backups working?
- Was there any data exfiltration?
- Do we need a public communication? Legal deadlines: GDPR (72 h for personal data breaches), NIS2 (24 h early warning). In Spain, report to INCIBE-CERT / police

![bg left:40% height:100%](images/actors/critical-thinking.jpg)

Remediating too early is as dangerous as too late!

<!--
Image: https://s3-us-west-2.amazonaws.com/courses-images-archive-read-only/wp-content/uploads/sites/1110/2016/02/19004252/Critical_Thinking_Infographic-e1345139343418.jpg
-->

## Entry point

![center w:25em](images/ransomware/entrypoint.png)

> https://www.coveware.com/blog/2025/4/29/the-organizational-structure-of-ransomware-threat-actor-groups-is-evolving-before-our-eyes

## Techniques

![center w:35em](images/ransomware/objectives.png)

<!--
- Exfiltration of data
- Lateral movement to other PCs
- Evasion
- Impact: ransomware
- C&C
-->

---

![](images/ransomware/ransomware2.png)

## Defense against ransomware
<!-- _class: smaller-font -->

- Backup your assets!
- **Not in the same machine**: offline or immutable copies
- **Test that you can restore** them
- Patch Internet-facing devices (VPN, firewalls) and use MFA
- Train your employees not to open suspicious links
- Good endpoint protection

![bg right:60% w:100%](images/ransomware/3-2-1-backup-rule.png)

> https://insights.sei.cmu.edu/blog/3-ransomware-defense-strategies/
> https://www.cybereason.com/blog/three-keys-to-a-reliable-ransomware-defense-strategy
> https://cloudian.com/blog/new-ransomware-protection-from-veeam-and-cloudian/

## Triple Extortion

1. Encrypt data -> Pay to recover your data
1. Data exfiltration -> Pay to keep your data private
1. Extra pressure (DDoS, contacting your customers, partners or regulators) -> Pay to make it stop

![center](images/ransomware/unplanned-backup.png)

> https://www.sentinelone.com/cybersecurity-101/what-is-triple-extortion/
> https://news.sky.com/story/who-are-scattered-spider-the-infamous-young-hacking-group-linked-to-mands-cyber-attack-13358559

<!--
Since attackers have seen their profits go down because companies are using their backups...

They decided to extort with the data. Some groups, like Babyk, announced (April 2021) that they would not encrypt anymore: they would just steal information and threaten to publish it
-->


## Negotiations
<!-- _class: center -->

Call a professional negotiator: they will

Learn from the attackers

What did they get?

Ask for proof of exfiltration

Gain time

Reduce the money request

![bg opacity:0.2](images/generic/anom-person.jpg)

> https://edition.cnn.com/2021/07/13/tech/ransomware-negotiations/index.html
> https://searchsecurity.techtarget.com/feature/Ransomware-negotiations-An-inside-look-at-the-process
> https://www.newyorker.com/magazine/2021/06/07/how-to-negotiate-with-ransomware-hackers
> https://www.lmgsecurity.com/ransomware-negotiation-dos-and-donts/
> https://analyst1.com/blog-negotiating-with-lockbit-uncovering-the-evolution-of-operations-and-newly-established-rules/


# Recommendations and references
<!--
_class: lead
header: ''
-->


## Recommendations
<!-- _class: smaller-font -->

- Ransomware is only the last step of the attack:
    - Aim to detect the first steps
    - Train your employees at least for phishing
    - Keep your response team trained
    - Consider using external help
- Ransomware uses state-of-the-art encryption mechanisms: **files usually cannot be decrypted without the attacker's key**. Check <https://www.nomoreransom.org/> just in case. And paying does not guarantee anything
- Backup your files: https://www.coveware.com/blog/2023/1/19/improved-security-and-backups-result-in-record-low-number-of-ransomware-payments
    - Do not store the backup in the same machine or it will be encrypted as well! Keep offline or immutable copies and test them
- After a ransomware event, **check carefully if the attacker is still inside!**

## References

- [John Oliver - Ransomware](https://www.youtube.com/watch?v=WqD-ATqw3js)
- [Ransomware - Anatomy of an Attack](https://www.youtube.com/watch?v=6h9yh_A80fs) ESI & CISCO, 2018
- [Reverse engineering of PLAY ransomware](https://chuongdong.com/reverse%20engineering/2022/09/03/PLAYRansomware/)
- [The organizational structure of ransomware threat actor groups is evolving before our eyes](https://www.coveware.com/blog/2025/4/29/the-organizational-structure-of-ransomware-threat-actor-groups-is-evolving-before-our-eyes)
- [The New Ransomware Groups Shaking Up 2025](https://thehackernews.com/2025/03/the-new-ransomware-groups-shaking-up.html)
- [Ransomware groups in 2026: who is active, how they operate and how to track them](https://www.cyfirma.com/cyberpedia/ransomware-groups/)


# ¡Gracias!
<!-- _class: last-slide -->
