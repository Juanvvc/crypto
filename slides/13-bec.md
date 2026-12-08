---
marp: true
title: Criptografía - Business Email Compromise
author: Juan Vera
keywords: criptografía, bec, email, autenticación
paginate: true
footer: '[Inicio](index.html)'
headingDivider: 2
theme: marp-viu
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

# Business Email Compromise
<!-- _class: first-slide -->

Juan Vera del Campo - <juan.vera@professor.universidadviu.com>

<!--
Las transparencias de hoy están en inglés
-->

---
<!-- _class: with-warning -->

¿Qué es el *business email compromise*?

¿Cómo podemos aprovechar la criptografía para autenticar al remitente de un correo electrónico?

Esta presentación está en inglés

![bg left:40%](images/generic/pexels-photo-4050291.jpeg)

> Note: background stock images from pexels: https://www.pexels.com/

<!-- background: https://www.pexels.com/photo/woman-working-at-home-using-laptop-4050291/ Vlada Karpovich, free to use-->

# Contents
<!-- _class: cool-list toc -->

1. [Business Email Compromise (BEC)](#4)
1. [Types of Business Email Compromise (BEC)](#13)
1. [Investigating a BEC](#23)
1. [Prevention](#34)
1. [References](#55)

# Business Email Compromise (BEC)
<!-- _class: lead -->

---
<!-- _class: a-story -->

![bg left:40%](images/generic/pexels-pixabay-38533.jpg)

- You work for the finance department of a big company (100MM EUR)
- Your job involves transferring large amounts of money
- One day, you receive a phone call from an attorney

<!-- background: -->


---
<!-- _class: a-story -->

![bg left:40%](images/generic/pexels-august-de-richelieu-4427610.jpg)

- You can google her name, she is involved in very important international operations
- She knows what she is talking about
- "Your company is in the middle of an urgent and confidential operation. We need your help. Your CEO will contact you, please check the email"

---
<!-- _class: a-story -->

![bg left:40%](images/generic/pexels-oleg-magni-2764678.jpg)

Dear employeer,

We are in the middle of a very important finantial operation to acquire one of our competitors. It is of the upmost importance that this operation remains confidential until it can be safely announced.

I will be busy with the details. Please, get in touch with *important-lawyer* (in copy of this email). Keep me in the email loop.

I hope you undestand the confidentiality and urgency of this operation.

Your boss

---
<!-- _class: a-story -->

![bg left:40%](images/generic/pexels-energepiccom-175045.jpg)

- The important lawyer sends you a document, which includes a transfer order for 4M€
- The order is signed by your boss
- You transfer the money
- ...
- A couple of days later, your boss calls you about an unauthorized money transfer you made to some unregistered location 

---

Do you believe you would never fall for this?

- [Lithuanian Man Sentenced To 5 Years In Prison For Theft Of Over $120 Million In Fraudulent Business Email Compromise Scheme](https://www.justice.gov/usao-sdny/pr/lithuanian-man-sentenced-5-years-prison-theft-over-120-million-fraudulent-business), Google and Facebook, 2013-2015
- ['CEO Spoofing' costs drug company $50 million](https://www.fox9.com/news/ceo-spoofing-costs-drug-company-50-million), 2015
- [Unusual CEO Fraud via Deepfake Audio Steals US$243,000 From UK Company](https://www.trendmicro.com/vinfo/us/security/news/cyber-attacks/unusual-ceo-fraud-via-deepfake-audio-steals-us-243-000-from-u-k-company), 2019
- [Un mail, una llamada y 4 millones robados a la EMT de València que volaron a Hong Kong: así fue el 'fraude del CEO' más salvaje de España ](https://www.eldiario.es/comunitat-valenciana/llamada-fabulosa-millones-emt-valencia_1_1243386.html), 2019
- [Social engineering. CEO fraud of 9 million euros in the phishing scam to the biopharmaceutical company Zendal](https://kymatio.com/en/social-engineering-ceo-fraud-of-9-million-euros-in-the-phishing-scam-to-the-biopharmaceutical-company-zendal/), 2020.
- [460,242 euro invoice due to pay to the Bilbao Club](https://www.majorcadailybulletin.com/news/local/2021/12/10/94245/mallorca-crime-alleged-ceo-scam-spain.html), 2021
- [Finance worker pays out $25 million after video call with deepfake 'chief financial officer'](https://edition.cnn.com/2024/02/04/asia/deepfake-cfo-scam-hong-kong-intl-hnk/index.html), Arup, 2024

Most of them are covered up by the companies and never hit the news

---

![center w:40em](images/BEC/stats2024-1.png)

> https://abnormalsecurity.com/blog/bec-vec-attacks

---
<!-- _class: with-warning -->

![center w:30em](images/BEC/stats2024-2.png)

If you work for a large company, you are receiving BEC attacks

According to the FBI, BEC caused losses of about $2.8 billion in the US in 2024

> https://abnormalsecurity.com/blog/bec-vec-attacks
> [FBI Internet Crime Report 2024](https://www.ic3.gov/AnnualReport/Reports/2024_IC3Report.pdf)

---

![center](images/BEC/ransom-chikli.png)

> https://fr.wikipedia.org/wiki/Gilbert_Chikli
> https://www.dw.com/en/france-fraudsters-sentenced-over-bizarre-impersonation-scam/a-52729296
> https://mashable.com/article/gilbert-chikli-scam

<!--
Gilbert Chikli is an international cyberattacker specialized in this kind of scam. He has a huge team and he was able to steal millions of euros. His method is still in use today.

There is a movie about his life: Je Compte sur Vous
-->

# Types of Business Email Compromise (BEC)
<!-- _class: lead -->

---

- [**The Bogus Invoice Scheme**](https://www.trendmicro.com/vinfo/us/security/news/cybercrime-and-digital-threats/business-email-compromise-bec-schemes): attackers pretend to be suppliers requesting payments to an account owned by fraudsters
- [**CEO Fraud**](https://www.knowbe4.com/ceo-fraud): Attackers pose as the company CEO or any executive, requesting employees to "urgently and silently" transfer money to the account they control
- **Account Compromise**: An executive or employee's email account is hacked and used to request invoice payments to vendors listed in their email contacts
- **Attorney Impersonation**: Attackers pretend to be a lawyer or someone from the law firm supposedly in charge of crucial and confidential matters
- [**Payroll fraud**](https://www.proofpoint.com/us/blog/cybersecurity-essentials/understanding-bec-scams-payroll-diversion): Attackers pretend to be an employee who has just changed their bank account, and request the next payroll payment to be done in the new bank account

> https://www.trendmicro.com/vinfo/us/security/definition/business-email-compromise-(bec)

<!--
- BEC attackers rely heavily on social engineering tactics: attackers carefully research and closely monitor their potential target victims and their organizations
- Often, they impersonate CEO or any executive authorized to do wire transfers
- Some of the sample email messages have subjects containing words such as request, payment, transfer, and urgent, among others
-->

## How it happens

- **Phishing emails**:
    - Employee Awareness gaps
- **Direct account compromise**:
    - Weak passwords
    - No MFA
    - Legacy protocols
- **Audit issues**:
    - Mailbox takeover
    - Unmonitored Accounts

## BEC process

- The attacker impersonates a party sending a series of spoofed emails
    - Usually implies previous compromise to gain intelligence
- The first email may be from a legit **email address**
    - ... but not necessarily a legit **email server** 
- `Reply-to` is changed
- Addresses similar to real ones, so that victims confuse them:
    - `worker@bigconnpany.com` instead of `worker@bigcompany.com`
    - `worker@bigcompany.us` instead of `worker@bigcompany.com`
    - `goodworker@bigcompany.com` instead of `good.worker@bigcompany.com`

<!--

Question: this only works in a very precise moment: near the end of the service, when billing is about to be exchanged and trust is already built between the two parties. How does the attacker know about the perfect moment?

- Infiltration
- Luck
- Assistance from an insider
- Patience

If the attacker infiltrates the infrastructure, most probably, all real emails between the two parties are going to "disappear". Check for automatic mail rules!. Beware: the compromised infrastructure may be the victim's infrastructure or the other end of the communication!

-->

## Mail in the middle

![center w:28em](images/BEC/bec-mailinthemiddle.png)


<!--
Impersonation example: man-in-the-middle

The attacker sends an email to both ends with similar addresses but not quite the same. The text is "send further communications to..." or the "reply-to" address is changed.

Corporate or publicly available email accounts of employees related to finance are either spoofed or compromised

Objective: get an "email thread" where the other party is not involved

Beware: The attacker may impersonate several people: several accounts in CC, from several people...
-->

---

![center w:28em](images/BEC/bec2.png)

<!--
Most communications are transparently passed from one channel to the other: you won't find anything strange in the communication apart from the fake address

The attacker intervenes when billing information is exchanged: in this moment, he/she presents her/his bank account
-->

## CEO Fraud

![center](images/BEC/bec3.png)

<!--
This is another type of this fraud. In this case, all mails are fake. There is no need to compromise the infrastructure. Acting skills are required.
-->

---

![bg right w:100%](images/BEC/bec5.png)

The CEO needs something from me!

- "*I need help, fast and in confidence*"
- "*You’ll be contacted by an attorney/an important partner*"
- "*I can’t be contacted ATM*"

Some acting is usually involved. Someone might call you!

---

![](images/BEC/bec4.png)

> Other examples: <https://www.tessian.com/blog/covid-19-real-life-examples-of-opportunistic-phishing-emails-2/>

## Sextortion

![center](images/BEC/bec6.png)

- These fake extortions may include personal information collected from public sources!
- The sender could be your own account to "prove" it was hacked

# Investigating a BEC
<!-- _class: lead -->

## Something happened!

- The investigation usually starts with little knowledge: "I suspect we have been victim of fraud! The money just disappeared!" 
- You identify a probable BEC by running questions. Then, you review logs

---

![center w:30em](images/BEC/bec-timeline.png)

## Objectives of the investigation

- Are we compromised, or was it the other side of the communications?
- When did the intrusion begin?
- For how long did the threat actor maintain access?
- What did the threat actor learn?
- Is the actor still inside?
- Is someone internal involved? 
- How to prevent future attacks?
- Insurance: who is at fault?

> These are only an introduction for this presentation. Check: https://raw.githubusercontent.com/PwC-IR/Business-Email-Compromise-Guide/main/PwC-Business_Email_Compromise-Guide.pdf

![bg left:40%](images/generic/pexels-photo-5428832.webp)

<!-- background: https://www.pexels.com/photo/question-marks-on-paper-crafts-5428832/ Leeloo the first, free to use-->

---

[![](images/BEC/trendmicro.png)](https://www.youtube.com/watch?v=k0eECA2vwjQ)

## Opportunistic attacks
<!-- _class: with-warning -->

The attackers know exactly when to attack. They know...

- Which person they have to contact
- When the CEO is away from the office and cannot be reached
- The precise moment they have to change bank accounts
- All the parties involved

How did the attacker send the first email?

How did the attacker know it was the right moment?

A BEC attack usually begins as a phishing attack, and inboxes are controlled since long before the detection

## Entry points for attackers:

- Phishing emails to get credentials
- 2FA attacks / social engineering:
    - Adversary-in-the-middle phishing (Evilginx...) that steals session cookies
    - MFA fatigue: flooding the victim with push notifications until they accept
    - OAuth consent and device code phishing
- Old protocols that do not support 2FA (Microsoft disabled basic authentication in Exchange Online in 2022)
- [InfoStealers](https://en.wikipedia.org/wiki/Infostealer) (virus)
- Direct modification of emails!
- Internal help!

## Identifying inbox compromise

- Check for unexpected rules:
    - Rules to forward emails to another account
    - Rules to move emails out of the inbox
    - Rules to delete emails
- Identifying suspicious login activity
- Permission changes on existing or newly created accounts
- Assessing which emails or data have been accessed and/or exfiltrated is critical for determining the impact on an organization
- Threat intelligence is an important part of the investigative process

## Control of the inbox

Email Collection : https://attack.mitre.org/techniques/T1114/

1. Identify accounts that could have been under the control of the attackers
1. Identify **time period of the compromise**
1. **Any automatic rules: forward, move...**
1. **Authentication from unusual places**
1. Is 2FA activated? Even with 2FA: is legacy authentication activated?
1. Was the device (not the account) compromised?

![bg contrast:0.1 brightness:1.9](images/BEC/technofaq-email-collection.png)

<!--
When an attacker accesses an account, he forwards emails to his own account. He is not interested only in past emails, also in future emails: when a deal is going to be closed, is there any additional email thread I must be aware...

Most of the times, they even hide these emails. His objective is that the victim won't receive any email from the other side, he is going to control all emails.
-->

## Where are the logs?

- On-premises: Exchange, dovecot...
- "In the cloud": Google Workspace, Microsoft 365... they usually have [audit logs](https://support.google.com/a/answer/4579579?hl=en) and [litigation hold](https://learn.microsoft.com/en-us/purview/ediscovery-create-a-litigation-hold). Warning: advanced logs and long retention [cost extra](https://workspace.google.com/pricing.html) and they must be activated BEFORE the incident
- Since 2023, Microsoft includes more logs (such as `MailItemsAccessed`) in its basic license, with 180 days of retention

![bg right:40% w:100%](images/BEC/ransom-o365logs.png)

> https://answers.microsoft.com/en-us/msoffice/forum/all/office-365-admin-portal-logs/70ca8227-0c69-408f-a2c3-e2c8a8cadfb5

## Fake documents

Attackers may use fake documents to "prove" their claims

- Old invoices, modified with fake data
- "Digitally/Hand signed documents", that are actually not signed
- Fake "Bank certificates"

![bg right](images/BEC/digitally-signed.pdf.png)

<!--
Notice: you MUST check digital signatures, it is not enough to see them: they can be a drawing!
-->

# Prevention
<!-- _class: lead -->

## Best prevention: awareness!
<!-- _class: smaller-font -->

- Train your users to identify BEC attacks, especially HR and finance
- Set up a process to validate changes of bank account for suppliers/clients/employees
    - Request (and check!) official documents
    - Validate a request through another channel: call a phone number you already knew, not the one in the email
    - Require two people to approve large transfers
- Agree on code words to defeat deepfake calls
- Tell your bank to check the identity of international money transfers

![bg left:40%](images/BEC/training.png)

## Threat intelligence

https://en.wikipedia.org/wiki/Cyber_threat_intelligence

- Learn about attacks before they happen
- Identify the registration of domains similar to your name: McDonals, ChinaExpor...
- Identify leaked passwords


<!--
BlueLiv is a company from Barcelona specialized in Threat Intelligence, acquired by Outpost24 in 2022
-->


## Signing / encrypting emails: PGP and S/MIME
<!-- _class: smaller-font -->

- **PGP**: your contacts send their public keys to you manually. All communications from a contact must be signed using one of the accepted keys.
- **S/MIME**: the same idea, but using X.509 certificates issued by a CA ([PKI](07-pki.html)). Integrated in Outlook and common in companies

The perfect solution: sender signs the email, the receiver only accepts emails from trusted parties

![bg right:40% w:100%](images/BEC/pgp-process.png)

Bad news: PGP and S/MIME are rarely used in real life!

> https://docs.deistercloud.com/mediaContent/Axional%20development%20libraries.20/Server%20side%20javascript.50/AX%20Library.10/crypt/media/PGP.png

---

![center](images/pki/mailvelope.png)

Tools: Mailvelope, Flowcrypt, Thunderbird (built-in OpenPGP), Gpg4win...

<!-- This is an example of Mailvelope, an open-source browser extension for webmail such as Gmail-->


## Protecting the channel, not the emails

Protecting emails end-to-end is not going to happen in the near future

Current solution: protecting emails in the middle

- Protect the channel between servers: TLS (STARTTLS, MTA-STS, DANE)
- Authenticate the sending domain: SPF, DKIM, DMARC

![center w:40em](images/BEC/email_process.png)


<!--
Ideally, we should be able to protect emails from one side to the other. Since PGP is not well implemented out of companies, the current solution is protecting an email when they travel between servers, and trust in the authentication methods used by the servers to protect the final link to the users

Process to send an email:

1. a user sends the email to the mail server controlled by their company
2. the sender email server sends the email to the receiver server. Here, it is possible to have several "jumps" between different servers due to aliases, groups or forwards.
3. The receiver server sends the email to the final recipients

TLS between servers (STARTTLS, and MTA-STS or DANE to make it mandatory) protects the confidentiality of the channel. Three technologies authenticate the sending domain: SPF, DKIM and DMARC

Image source: > https://statics.esputnik.com/photos/shares/Blog/images/AMP/image4.png

-->

## Envelopes and emails

![bg left w:100%](images/BEC/email-headers.png)

The email protocol is SMTP

There is an envelope, many headers and the body (with or without attachments)

Most email clients only show the body and some headers, but not the envelope

Notice: both the envelope sender (`MAIL FROM`) and the header sender (`From:`) can be forged. SPF checks the envelope, but not the header

Impersonation: setting any fake address in the header is "easy"

> https://www.mybluelinux.com/what-is-email-envelope-and-email-header/

<!--

Legitimate reasons for not matching addresses in the header and envelope: https://stackoverflow.com/questions/1750194/why-does-email-need-an-envelope-and-what-does-the-envelope-mean   

-->

## SPF

Sender: the DNS includes **the list of IP addresses of email servers** allowed to send emails "from" the domain

Receiver: check in the DNS if the IP of the email sender is authorized to send emails on behalf of the sender (**envelope**)

![bg right:60% w:100%](images/BEC/spf-process.png)

> [Short Primer on SPF, DKIM, and DMARC](https://medium.com/@pendraggon87/short-primer-on-spf-dkim-and-dmarc-9827eb2f359d)
> [SPF Records For ClickDimensions
](https://support.clickdimensions.com/hc/en-us/articles/115001162874-SPF-Records-For-ClickDimensions)

---

![center w:30em](images/BEC/dns-txt-universidadviu.jpg)

> https://mxtoolbox.com/SuperTool.aspx?action=mx%3auniversidadviu.com&run=toolpage

<!--

Tool in the screen: mxtoolbox

Command line: dig universidadviu.com TXT

-->

---
<!-- _class: with-warning -->

```
> dig universidadviu.com TXT
...
universidadviu.com. TXT "v=spf1 mx ip4:5.57.227.88 include:spf.planeta.es include:_spf.explore-blue.com ~all"
...
```

- Emails from `universidadviu.com` can be sent from IP `5.57.227.88` and whatever is configured in `spf.planeta.es` or `_spf.explore-blue.com`
- If you receive an email NOT from these IPs:
    - `~all` means soft fail and `-all` means hard fail. Your email client might show warnings for soft fail and classify the email as spam for hard fails.
    - `+all` means allow all mail to pass and `?all` means neutral. Not recommended, equivalent to not having SPF

Notice SPF tells receivers what to do. SPF won't protect you, but your receivers

## Email protection: DomainKeys Identified Mail (DKIM)

The receiving **server** checks the digital signature of the sending **server**

Your server (not you!) authenticates the content received from the sending **server**, not the sending **user**!

i.e.: your email provider authenticates that an email sent from <someone@gmail.com> was not modified since it left `gmail.com`

![bg right:40% w:90%](images/BEC/dkim-process.png)

> Fuente: https://dmarcian.es/what-is-dkim/
> RFC 6376: [DomainKeys Identified Mail (DKIM) Signatures](https://www.rfc-editor.org/info/rfc6376) September 2011

---

Received mails have an additional header:

```
DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed; d=blackboard.com;
 s=sep2018; t=1670602715; bh=cS05YrQmiEH2S8VAGWK3wheZ287IPz+hfGXR1TsDY70=;
  h=Date:From:Subject:Reply-To; 
  b=gGHlf9eKK51Zw09JP98lOUgODgF61ZF7juJKDLjWLBxDDndvM8QMe4122XUO2wKgC
    4SkqQkabmXk66gUsKIge9Z2pjnabs9klfTgZcCT13wxAUsIQur4SIJ+8f3a1sBnGTT
    (...)
    6miGagayTXZANUbsdmtYtoPmxxdAuoOHiClnoXrdxhBFED8VrnhH8dMjd3ADZ1LaOA
    LVRFXW1djkSrg==
```

- `d`: domain: `blackboard.com`
- `s`: selector `sep2018`
- `h`: headers fields: `Date:From:Subject:Reply-To;`
- `bh`: body **hash**
- `b`: `Base64(E_{RSA}(hash(Date:From:Subject:Reply-To:bh), DKIM_{key}))`

<!-- "b" is the digital signature -->

## Verification process

- Get the body content, run canonicalization algorithm `c`, calculate the hash value (`bh`). Check.
- Concatenate the headers in `h` and the `dkim` header (removing `b` but not `bh`)
- Download the server's public key from DNS using `d` and `s` (next slide)
- Validate the digital signature

---

Public key of the server, published in the DNS as `<selector>._domainkey.<domain>`:

```
> dig sep2018._domainkey.blackboard.com TXT
...
sep2018._domainkey.blackboard.com. 3600 IN TXT
v=DKIM1;k=rsa;g=*;p=MIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKCAQEAvs5qVO9zW6c
82vTZNGUA9YYZKfoxtSXGdG/+QEHe0Kg9D0wIuHobngn/+NmvYSmZ2KtdnQssTF93MhXBlQ8jX3
mjndj0tIaW6Snsm0+q68sJdzA7NtJBr4ljcEQRjq3jI6RQUrhs9gJ1DaKtws3SXMR8M72pQIbku
c5vkMxPCU5GPTj6TW9QweD/dZclLZ3o2AlcgONifoQY/7x2fV5GE9r55+xGB2m8yXKGeOybEkOA
G9goPDp4/XQVPHfX6+Icv/OflXQ+mAuzutgyeWAe0NvYaO6NiN0I2MkcgXACsuOVwCnLs9lPkWb
G9grZUEVz4wsJquAXgNQkse3eCpadIQIDAQAB
```

> https://www.dmarcanalyzer.com/dkim/dkim-checker/
> https://www.metaspike.com/leveraging-dkim-email-forensics/

## X-Google-DKIM: DomainKeys Identified Mail
<!-- _class: extra-slide -->

```
X-Google-DKIM-Signature: v=1; a=rsa-sha256; c=relaxed/relaxed;
        d=1e100.net; s=20161025;
        h=x-gm-message-state:mime-version:from:date:message-id:subject:to;
        bh=s7gErmNKwESPKSP6VW9kvRoEY/oQ8b6V1OFgRMqAjtU=;
        b=lB+wgPGej/d1HNLxj7oP1L9Mi56hwji5GA3hLrVYCRKohiAs3L7uI6fEq7sp7wBXKm
         9mOGnbIrSXMeOfOa/YnAnJgsmall/4x6U5gvVtoisigFMR/bGxoPQRO6LUqvunBhR3il6f+OX
         ZRJIsZsvigsesD1vZcarlVr5D0QL2Cw2l1o1T6zVNH3Z8cmZNTCpfzmD3YmVCm+Cgdz9
         RQgX/iL12TxzzOmx+8yInGYnL9ZyaNY6Wsbi7LOBp7kRNLWrMKVtUlwuS2WSzQ5Jvwkm
         0SZ90S524hBquiF8WAzsmallJI95AD/L5fr69sjaN/wM6pk8l6fTapm8+K6TsMPYrEhHtRFZ2
         vLYQ==
```

Google uses another DKIM signature that uses other headers. This is probably a signature to be used only inside Google. Still, it is a valid DKIM signature.

> https://mailarchive.ietf.org/arch/msg/apps-discuss/_blROpC5GpEPk96nBqKoNUaO5rg/

## DMARC: Domain-based Message Authentication, Reporting & Conformance

![center](images/BEC/dmarc-logo.png)

- An email authentication, policy, and reporting protocol
- Passes if SPF **or** DKIM passes **and** its domain is aligned with the domain in the `From:` header
- With DMARC you can tell the world how to handle the unauthorized use of your email domains by instituting a policy in your DNS
    - `p=none`: monitors your email traffic. No further actions are taken.
    - `p=quarantine`: sends unauthorized emails to the spam folder.
    - `p=reject`: unauthorized email doesn’t get delivered at all.
- Since 2024, Google and Yahoo (and Microsoft since 2025) require SPF, DKIM and DMARC from bulk senders

> https://dmarc.org/

---

![center w:40em](images/BEC/dmarc-2-how-dmarc-works-final.png)

> https://www.agari.com/blog/pros-cons-dmarc-reject-vs-quarantine

## BIMI: Brand Indicators for Message Identification

Graphically shows to the user that the email passes DMARC

It is configured in the DNS, after a certification process

![center w:30em](images/BEC/BIMI.png)

## Email authentication: summary
<!-- _class: smaller-font -->

Technology|Use|If not configured...
--|--|--
SPF|Check the IP of the sender is allowed to send emails from this domain (envelope)|Anyone in the Internet can send an email "from" mycompany.com
DKIM|Digital signature of emails sent from a domain (headers and body)|Anyone in the middle could change emails sent from mycompany.com
DMARC|Check that the `From:` header is aligned with SPF or DKIM. Inform receivers about the recommended actions|Receivers "don't know what to do" if an email from mycompany.com doesn't pass SPF or DKIM
None|-|Emails from mycompany.com are going to be classified as "spam" or "suspicious" automatically

List of authorized IPs, public key and policies are announced in the domain's DNS entry

<!--
Warning: since emails without SPF/DKIM are going to be classified as spam or suspicious, the sender could request whitelisting them in your email system

Do not whitelist emails "from mycompany.com" if mycompany.com has not configured SPF!!. No SPF means anyone can send emails "from mycompany.com" and you cannot distinguish good from bad emails
-->

## The bad news...

- PGP and S/MIME are rarely used in real life
- These mechanisms do not protect against an email sent from `macdonalds.com`: the attackers can configure SPF and DKIM too!
- "*SPF passed*" means the envelope is allowed to send on behalf of that domain, **not the header**
- "*DMARC passed*" means that the domain in the `From:` header is authenticated, but it says nothing about the rest of the email: **the email can still contain malware or a fraudulent request**

```
Delivered-To: juan.vera@professor.universidadviu.com
(...)
Received: from out208-194.dm.aliyun.com (...)
Received-SPF: pass (google.com: domain of prod@aliyun.com designates 203.0.113.194 as permitted sender)
...
From: "Paul" <prod@kairo.com>
Return-Path: <prod@aliyun.com>
To: <juan.vera@professor.universidadviu.com>
```

<!--

- Los malos pueden configurar también sus servidores
- estos mecanismos no te protegerán contra direcciones "parecidas"
- SPF y DKIM solo autentican desde el servidor. ¿Quién estaba realmente escribiendo el mensaje?
    - Si el atacante ha conseguido crear cuentas: b0ss@company.com también pasará el DKIM de company.com
    - Si el atacante ha conseguido las credenciales de boss@company.com pasará el DKIM de company.com

Notice: the envelope is not shown by most email clients, we have to check directly in the SMTP server or inspect some of the headers that the server added. The SPF checks the envelope, and we can find the domain of the envelope there. Notice that, in the example, envelope and from header do not match
-->

## Recommendations
<!-- _class: two-columns-list -->

<style scoped>
    ol { list-style-type: none}
    li ul { margin-top: 1em;}
    li li { margin-left: -1em; ; width: 95%; }
</style>

1. **Admins**
    - Enable phishing-resistant MFA (FIDO2, passkeys), disable legacy login
    - Enable mailbox auditing
    - Regularly, check automatic rules
    - Train your users
1. **Users**
    - Check the address of the other participant in the communication
    - Be careful if the address changes
    - Be careful if the language of the other participants changes
    - Many email clients do alert when an address changes
    - Many email clients do alert if an Internet header is spoofed

# References
<!-- _class: lead -->

---

- [What is Business Email Compromise (BEC)? How Does it Work? ](https://www.tessian.com/blog/bec-business-email-compromise/), Tessian 2021
- [Business Email Compromise](https://www.fbi.gov/scams-and-safety/common-scams-and-crimes/business-email-compromise) FBI
- [FBI Internet Crime Report 2024](https://www.ic3.gov/AnnualReport/Reports/2024_IC3Report.pdf)
- [Business Email Compromise Guide for O365](https://github.com/PwC-IR/Business-Email-Compromise-Guide/tree/main) - PwC 2021
- [Phishing investigation](https://learn.microsoft.com/en-us/security/operations/incident-response-playbook-phishing) - Microsoft 2023
- [Anatomy of a Business Email Compromise Investigation](https://www.magnetforensics.com/blog/anatomy-of-a-business-email-compromise-investigation/?utm_source=Pardot&utm_medium=Email&utm_campaign=2021_MonthlyNewsletterDecember) - Magnet Forensics 2021
- [Awesome-BEC: repository of information](https://github.com/randomaccess3/Awesome-BEC/blob/main/README.md)
- [¡Que no te la líen con un BEC!](https://www.youtube.com/watch?v=LviLZP3kQDQ&list=PLoWTLhDgfllKB6WqUqFNXWJW3oNHdzFUC&index=9) Lorenzo Martínez, DanaCON 2024


# ¡Gracias!
<!-- _class: last-slide -->
