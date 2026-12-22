# Case Study: Credential Harvesting Campaign & Phishing Kit Investigation

> *Simulated SOC investigation based on the TryHackMe "Snapped Phish-ing Line" lab environment. All emails, domains, and credentials are fictional lab data.*

**Executive Summary:** Investigated a targeted credential-harvesting campaign disguised as a vendor quote ("Quote for Services Rendered") from a fake sender ("Group Marketing Online"), delivered via PDF and HTML attachments. The HTML redirect led to a spoofed Microsoft-style login page hosted on a compromised WordPress domain (`kennaroads[.]buzz`). Pivoting to the host exposed an open `/data/` directory containing the phishing kit (`Update365.zip`, 32/66 VirusTotal detections) and a plaintext credential log. Identified the attacker's exfiltration email (`m3npat@yandex[.]com`), mapped the attack to MITRE ATT&CK, and delivered prioritized containment and remediation recommendations.

---

## Overview

In this simulated scenario, several employees at a fictional company (SwiftSpend Financial) received the same suspicious email on one day, and some entered their login details and were locked out of their accounts. My task was to analyze the emails, work out how the attacker operated, and judge how far the attack had spread.

The investigation went further than a normal email check, because the attacker had left files exposed on their own website. I followed the phishing link to the fake login page, recovered the phishing kit used to build it, and found a log file of captured credentials.

## Tools Used

* **Thunderbird:** Reading the reported emails
* **Firefox (analysis VM):** Opening the phishing link and browsing the attacker's site safely
* **VirusTotal:** Checking the phishing kit archive
* **sha256sum:** Hashing the archive before opening it
* **Basic Linux commands:** Extracting and reading the kit's files

---

## Investigation

### 1. Reviewing the reported emails

The first email went to an employee (`william.mcclean@swiftspend[.]finance`) with the subject "Quote for Services Rendered". It came from a "Group Marketing Online" sender (`Accounts.Payable@groupmarketingonline[.]icu`) with a PDF attachment (`Quote.pdf`). The same sender address was used across the whole campaign.

![Quote for Services Rendered email](./images/email.png)
*Figure 1: Phishing email sent from the attacker's address (`Accounts.Payable@groupmarketingonline[.]icu`)*

### 2. The HTML attachment

A second email in the batch carried an HTML attachment (`Direct Credit Advice.html`) instead of a PDF. Opening the attachment revealed a redirect link to `kennaroads[.]buzz`. Using an HTML file lets the attacker send victims straight to the phishing site without a visible link in the email body.

### 3. Following the redirect

I opened the link inside the VM to see where it led.

![kennaroads.buzz homepage](./images/kennaroads.png)
*Figure 2: The site's home page looks like an ordinary WordPress blog, most likely a legitimate site that was compromised and reused to host the phishing page*

The full redirect led to a fake login page designed to imitate a Microsoft sign-in prompt, pre-filled with the victim's email address to look convincing.

![Fake Microsoft-style login page](./images/microsoft.png)
*Figure 3: Spoofed Microsoft-style login page asking for the victim's password*

### 4. Exposed directory

Because the page lived on a real website, I checked whether the attacker had left directory browsing enabled. The `/data/` path showed an open directory listing.

![Index of /data directory](./images/kennaroads_data.png)
*Figure 4: The open `/data` directory contained `Update365.zip`, the phishing kit*

### 5. Hashing the phishing kit

I downloaded the archive into the VM and hashed it before opening it.

![sha256sum of the zip file](./images/terminal_1.png)
*Figure 5: SHA256 hash of `Update365.zip`*

```text
ba3c15267393419eb08c7b2652b8b6b39b406ef300ae8a18fee4d16b19ac9686
```

### 6. VirusTotal analysis

Searching the hash on VirusTotal showed 32 of 66 vendors flagging the file as malicious. Besides phishing, it carries a **trojan** category and labels such as `phishmailer`, `phishingms`, and `hacktool`. That tells me it is a packaged phishing kit that security vendors treat as malware, not just a static fake page.

![VirusTotal detection for the zip](./images/virustotal_hash.png)
*Figure 6: VirusTotal detections for `Update365.zip` (32/66 vendors)*

![VirusTotal bundle details](./images/virustotal_folder.png)
*Figure 7: Bundle metadata showing the archive contains 49 files*

### 7. Exposed credential log

The open `/data` directory also contained a log file (`log.txt`) with captured credentials in plain text, each with an IP address, user agent, country, and timestamp.

![Log file with captured credentials](./images/log.png)
*Figure 8: Log of captured credentials (lab data)*

Multiple employee accounts appeared in the log, meaning those users submitted credentials on the fake form.

### 8. Analyzing the kit: where credentials go

I extracted the archive in the VM and looked through its structure for the script that handles submitted credentials.

![Extracted kit folder structure](./images/terminal_2.png)
*Figure 9: Extracted kit, with the phishing pages and scripts in the `Validation` folder*

The `submit.php` script builds a message containing the victim's email, password, IP address, browser, and country, then emails it to a hard-coded address (`m3npat@yandex[.]com`). This means credentials are exfiltrated even if the server log is later deleted.

![submit.php contents](./images/terminal_3.png)
*Figure 10: `submit.php` collecting the details and sending them by email*

---

## Indicators of Compromise (IOCs)

Domains and emails are defanged with `[.]` so they cannot be clicked by accident.

| Indicator | Type | Context |
| :--- | :--- | :--- |
| `Accounts.Payable@groupmarketingonline[.]icu` | Sender email | Used for the whole campaign |
| `kennaroads[.]buzz` | Domain | Compromised site hosting the redirect, fake login, and kit |
| `kennaroads[.]buzz/data/` | URL path | Exposed directory with the kit and credential log |
| `Update365.zip` | File name | Phishing kit archive (49 files) |
| `ba3c15267393419eb08c7b2652b8b6b39b406ef300ae8a18fee4d16b19ac9686` | SHA256 | Phishing kit, 32/66 vendors flag it |
| `m3npat@yandex[.]com` | Email | Collection address configured in `submit.php` |

## MITRE ATT&CK Mapping

| Tactic | Technique | How It Appeared in This Case |
| :--- | :--- | :--- |
| **Initial Access** | Phishing: Spearphishing Attachment (`T1566.001`) | PDF and HTML attachments redirecting victims to the fake login page |
| **Credential Access** | Credentials from Web Browsers / Input Capture | Spoofed Microsoft-style login page (`submit.php`) capturing passwords |
| **Exfiltration** | Exfiltration Over Alternative Protocol | `submit.php` emailing stolen credentials to `m3npat@yandex[.]com` |

---

## Impact & Conclusion

All employee accounts listed in the exposed `log.txt` should be treated as compromised.

This was a larger and better organized campaign than a single phishing email. The attacker used one sender address, disguised the lure as a business quote ("Quote for Services Rendered"), delivered victims to a spoofed Microsoft-style login page through PDF and HTML attachments, and hosted the page on what looks like a compromised legitimate website. Because the attacker left a directory open, I could recover the phishing kit, read the captured credentials, and identify the address collecting them.

## Recommendations

### Immediate (0–24 hours)
* Force a password reset and revoke active sessions for every account in the exposed log.
* Audit those accounts for suspicious activity such as new mailbox rules, forwarding, or sign-ins from unusual locations.
* Block `Accounts.Payable@groupmarketingonline[.]icu` and the `kennaroads[.]buzz` domain at the email gateway and web proxy.

### Short-Term Follow-Up
* Scan email gateway logs for any other recipients of the same sender address or attachment hash.
* Report the compromised site to its hosting provider so the phishing kit and log file can be removed.

### Long-Term Hardening
* Enforce multi-factor authentication (MFA) on all accounts—phishing-resistant where possible—so a stolen password alone is not enough.
* Continue training staff to inspect senders and links, recognize HTML attachment lures, and report suspicious emails quickly.

## Key Takeaways

* How a phishing kit is structured, and how scripts like `submit.php` collect and forward stolen credentials.
* That attackers often host phishing pages on compromised legitimate websites instead of newly registered domains.
* How exposed directories and logs can provide valuable extra evidence during an investigation.
* How to triage an archive with VirusTotal and interpret its threat categories and file count.
* How to document findings as defanged IOCs, map them to MITRE ATT&CK, and provide prioritized recommendations.