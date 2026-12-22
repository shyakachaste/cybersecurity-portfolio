# Phishing Email Investigation

Hands-on phishing analysis case studies completed in isolated TryHackMe lab environments. Each folder contains a structured investigation report covering my methodology, evidence screenshots, Indicators of Compromise (IOCs), MITRE ATT&CK mapping, and prioritized remediation recommendations.

> **Safety Note:** All emails, domains, IP addresses, and credentials documented here are fictional lab data. URLs, IPs, and email addresses are **defanged** (e.g., `example[.]com`), and no live malware or phishing kits are stored in this repository.

---

## Case Studies

| Case Study | Attack Summary | Key Techniques & Tools | Status |
| :--- | :--- | :--- | :--- |
| [Case 01: Spoofed Payment Notice & Malicious Attachment](./case-01-spoofed-payment-malicious-attachment/) | Analyzed a fake $149,650 SWIFT payment notification that bypassed spam filtering. Traced the originating IP, verified SPF/DMARC mismatches, and identified a malicious RAR archive disguised as a `.PDF`/`.CAB` attachment (48/64 VirusTotal detections). | Email Headers, SPF/DMARC, Cisco Talos Intelligence, dmarcian, `sha256sum`, VirusTotal | Completed |
| [Case 02: Credential Harvesting & Phishing Kit Investigation](./case-02-credential-harvesting-phishing-kit/) | Investigated a vendor quote lure delivering PDF and HTML attachments that redirected to a fake Microsoft login page. Uncovered an exposed `/data/` directory containing the phishing kit (`Update365.zip`, 32/66 VirusTotal detections), credential logs, and the attacker's exfiltration email. | Thunderbird, Linux CLI, `sha256sum`, VirusTotal, PHP Kit Analysis | Completed |

---

## Skills Practiced

- **Email Header Analysis:** Tracing originating IPs, `Received` chains, and mismatched `Reply-To` addresses.
- **Email Authentication Checks:** Validating SPF and DMARC policies against actual sending infrastructure.
- **Social Engineering Triage:** Spotting urgency cues, sender/signature mismatches, and disguised file extensions.
- **Threat Intelligence & Enrichment:** Checking IP reputation, domain records, and file hashes using OSINT tools.
- **Safe Attachment & Kit Triage:** Hashing suspicious files without executing them, analyzing phishing kit source code (e.g., `submit.php`), and identifying exfiltration paths.
- **Incident Reporting:** Documenting defanged IOCs, mapping TTPs to MITRE ATT&CK, and writing prioritized containment and hardening recommendations.

## Tools Used

Thunderbird • Cisco Talos Intelligence • dmarcian (SPF Surveyor & Domain Checker) • VirusTotal • `sha256sum` • Linux CLI
