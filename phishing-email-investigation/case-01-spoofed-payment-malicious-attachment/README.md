# Case Study: Spoofed Payment Notice & Malicious Attachment Investigation

> *Simulated SOC investigation based on the TryHackMe "Greenholt Phish" lab environment. All emails, domains, and addresses are fictional lab data.*

**Executive Summary:** Investigated a reported phishing email disguised as a $149,650 SWIFT payment notification from a known customer, which bypassed the receiving spam filter. Header and DNS authentication analysis revealed a mismatched `Reply-To` address (`mail[.]com`) and an originating HostPapa IP (`192[.]119[.]71[.]157`) unauthorized by the sender domain's SPF policy. Static triage of the attached `SWT_#09674321____PDF__.CAB` file revealed a disguised **RAR archive** flagged as malicious by **48/64 VirusTotal vendors**.

---

## Overview

In this simulated scenario, a sales employee at a fictional company (Greenholt PLC) flagged an email that appeared to come from a known customer. It had a generic greeting, mentioned a money transfer the employee was not expecting, and carried an attachment. The employee said the tone did not match how this customer normally writes, so the message was sent to the security team for review.

My task was to work out who really sent the email, whether the sender could be trusted, and whether the attachment was safe. I concluded it is a phishing email carrying a malicious attachment.

## Tools Used

- **Thunderbird:** Reading the email and viewing its source (headers)
- **Cisco Talos Intelligence:** Looking up the sender IP address and its owner
- **dmarcian SPF Surveyor:** Checking the SPF record of the sender domain
- **dmarcian Domain Checker:** Checking the DMARC record of the sender domain
- **sha256sum (Linux):** Hashing the attachment safely without opening it
- **VirusTotal:** Checking the hash and verifying the true file type

---

## Investigation

### 1. Reading the email

I started with what a normal user would see. The subject contains a transfer reference number, and the body says funds were sent "via SWIFT" that morning. It gives payment details of about 149,650 USD, says a receipt is attached, and is signed by "Mr. James Jackson" from Accounts Payable at SEC Marine Services PTE LTD.

![Top part of the email](./images/email_1.png)
*Figure 1: Top part of the email*

![Bottom part of the email](./images/email_2.png)
*Figure 2: Bottom part of the email with the payment details and signature*

Red flags spotted immediately:
- The greeting uses the recipient's email address instead of a name, and the same address is repeated in the subject line.
- "As instructed" suggests the recipient asked for this payment, creating urgency to open the receipt.
- The grammar is poor for an accounts department ("funds has been transferred").
- The signature names SEC Marine Services, but the sending domain is different.
- The attachment is named `SWT_#09674321____PDF__.CAB`—meant to look like a PDF, but carrying a `.CAB` extension.

### 2. Sender details from the headers

Next, I opened the email source and read the headers.

| Item | Value |
| :--- | :--- |
| Display name | Mr. James Jackson |
| Sender address | `info@mutawamarine[.]com` |
| Reply-To address | `info.mutawamarine@mail[.]com` |
| Originating IP | `192[.]119[.]71[.]157` |

![Email source with headers](./images/email_sourcecode.png)
*Figure 3: Email source showing the Received headers, Reply-To, and the originating IP (highlighted)*

The most important finding is that the `Reply-To` differs from the sender. The email appears to come from one domain, but any reply would go to a free `mail[.]com` address. This is a common phishing trick so the attacker still receives replies even if the sender address is spoofed or blocked.

I also noticed the receiving server's spam filter marked the email as "not spam" with a score of `-0.5`, where `5.0` would mark it as spam. The filter missed it, which is why the employee's report mattered.

### 3. Who owns the sending IP?

I searched the originating IP on Cisco Talos Intelligence.

![Cisco Talos lookup](./images/cisco_talos.png)
*Figure 4: Cisco Talos lookup for the originating IP*

Talos shows the IP is in Dallas, United States, owned by **HostPapa**, a web hosting company. Its reputation is "Neutral", it has no email volume history, and it is not on common block lists (SpamCop, CBL, PBL).

While the IP is not flagged as malicious yet, that does not prove the email is safe. A legitimate company would normally send mail from its own servers or a major mail provider, not from a small hosting server with no email history.

### 4. SPF record check

SPF is a DNS record listing which servers may send email for a domain. I checked the sender domain with the dmarcian SPF Surveyor.

![SPF record](./images/spf_record.png)
*Figure 5: SPF record of the sender domain*

```text
v=spf1 include:spf.protection.outlook.com -all
```

This record allows only Microsoft 365 servers to send mail for the domain, and `-all` means every other server should be rejected. The email came from a HostPapa IP, not Microsoft, so it does not match the domain's SPF policy—indicating the sender was likely not the real domain owner.

*Note: The headers I examined did not include an SPF evaluation result from the receiving server, so this conclusion comes from comparing the published SPF record directly with the originating IP.*

### 5. DMARC record check

DMARC tells receiving servers what to do with emails that fail SPF or DKIM. I checked it with the dmarcian Domain Checker.

![DMARC record](./images/dmarc.png)
*Figure 6: DMARC record of the sender domain*

```text
v=DMARC1; p=quarantine; fo=1
```

The domain has a valid DMARC record with a `quarantine` policy, meaning failing emails should go to spam. dmarcian recommends `p=reject` for the strongest protection. Here, the email still reached the inbox, so email authentication controls did not stop it.

### 6. Hashing the attachment

The attachment is `SWT_#09674321____PDF__.CAB`, about 400 KB. I saved it inside the lab machine and ran `sha256sum` without opening it.

![SHA256 hash of the attachment](./images/hashing.png)
*Figure 7: SHA256 hash of the attachment*

```text
2e91c533615a9bb8929ac4bb76707b2444597ce063d84a4b33525e25074fff3f
```

### 7. Checking the hash on VirusTotal

I searched the hash on VirusTotal.

![VirusTotal detection result](./images/virustotal_1.png)
*Figure 8: VirusTotal detection result*

![VirusTotal file details](./images/virustotal_2.png)
*Figure 9: VirusTotal file details*

**48 of 64 security vendors** flagged the file as malicious, and it is tagged `rar`, `spreader`, and `attachment`. The filename suggests PDF and the extension says `.CAB`, but the **real file type is a RAR archive** (v5). The disguise is meant to make it look like a normal receipt and slip past basic filters.

---

## Indicators of Compromise (IOCs)

Domains, emails, and IPs are defanged with `[.]` so they cannot be clicked accidentally.

| Indicator | Type | Context |
| :--- | :--- | :--- |
| `info@mutawamarine[.]com` | Sender email | Display name "Mr. James Jackson" |
| `info.mutawamarine@mail[.]com` | Reply-To email | Different from the sender; replies go to the attacker |
| `192[.]119[.]71[.]157` | IP address | Originating IP, owned by HostPapa, unauthorized by SPF |
| `SWT_#09674321____PDF__.CAB` | File name | Disguised as a PDF; actual file type is RAR |
| `2e91c533615a9bb8929ac4bb76707b2444597ce063d84a4b33525e25074fff3f` | SHA256 | Attachment (400.26 KB), flagged by 48/64 vendors |
| `09674321` | Subject reference | Transfer reference number used as lure |

## MITRE ATT&CK Mapping

| Tactic | Technique | How It Appeared in This Case |
| :--- | :--- | :--- |
| **Initial Access** | Phishing: Spearphishing Attachment (`T1566.001`) | Fake SWIFT payment receipt carrying a malicious disguised archive |
| **Defense Evasion** | Masquerading: Double File Extension / Spoofing | Naming a RAR archive `SWT_#09674321____PDF__.CAB` to impersonate a PDF |
| **Initial Access** | Spoofed Email Headers | Mismatched `Reply-To` address and unauthorized sending IP |

---

## Conclusion

This is a confirmed **phishing email with a malicious attachment**:
- It uses a fake SWIFT payment notice to pressure the reader into opening an attachment.
- The `Reply-To` address points to a different domain (`mail[.]com`) than the sender.
- The originating IP is a HostPapa hosting server that does not match the domain's SPF record (which only permits Microsoft 365).
- The signature company name does not match the sending domain.
- The attachment pretends to be a PDF, uses a `.CAB` extension, and is actually a RAR archive flagged by 48/64 security vendors.

## Recommendations

### Immediate (0–24 hours)
- Block the sender address, `Reply-To` address, and originating IP (`192[.]119[.]71[.]157`), and purge copies of this email from all mailboxes.
- Search email and endpoint logs for the attachment SHA256 hash to identify any other recipients or executions.
- If any user opened the attachment, isolate the endpoint immediately and run a full malware scan.

### Short-Term Follow-Up
- Review spam filter thresholds and email gateway rules to catch mismatched `Reply-To` addresses and SPF/DMARC anomalies.
- Block or quarantine archive attachments (`.RAR`, `.CAB`, `.ZIP`) from external senders, and inspect true file magic bytes rather than trusting extensions.

### Long-Term Hardening
- Continue encouraging staff to report suspicious emails promptly, and enforce out-of-band verification (calling on a known number) for unexpected payment notices.

## Key Takeaways

- How to read email headers to trace the true originating IP and spot mismatched `Reply-To` fields.
- How SPF and DMARC policies work, and how to compare them against the actual sending server.
- How to use Cisco Talos, dmarcian, and VirusTotal together to enrich an investigation.
- Why filenames and extensions cannot be trusted—always verify the hash and true file type.