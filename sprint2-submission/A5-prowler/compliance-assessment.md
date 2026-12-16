# MediCare – Compliance Assessment (A5, Example 12)

**Framework:** CIS AWS Foundations Benchmark **v6.0** (`cis_6.0_aws`) · Prowler 5.55.0 · us-east-1 · 16 Dec 2026

## Result
**34 FAIL / 32 PASS → 48.48 % of controls passed** (0 muted).

| CIS section | Level 1 | Level 2 | Main causes |
|---|---|---|---|
| 2 Identity and Access Management | FAIL (7) | FAIL (1) | Password policy, AdministratorAccess policy, root usage, hardware MFA |
| 3 Storage | FAIL (1) | FAIL (2) | Account-level Block Public Access, MFA delete, HTTPS-only bucket policy |
| 4 Logging | FAIL (1) | FAIL (3) | No CloudTrail trail, no VPC Flow Logs |
| 5 Monitoring | FAIL (9) | FAIL (7) | No CloudWatch metric filters / alarms |
| 6 Networking | FAIL (3) | PASS (0) | Default NACL allows any port, 22 and 3389 |

The largest gap is **Logging and Monitoring (20 failures)**, matching Example 11.

## Compliance mapping table

| Security requirement | AWS service | Evidence | Status |
|---|---|---|---|
| Root MFA enabled | IAM | Example 8 – virtual MFA, `AccountMFAEnabled = 1` | Remediated (Prowler confirmation pending credential report refresh) |
| Public SSH restricted | EC2 | Example 9 – lab SG `IpPermissions: []` | Remediated on SG; default NACL documented |
| Public storage restricted | S3 | Example 10 – bucket public access block, all four true | Partial – account-level block not set |
| Cloud activity logging | CloudTrail | Example 11 – `describe-trails` → no trail | Not met – pending remediation |
| Network monitoring | VPC | Example 11 – no Flow Logs | Not met – pending remediation |

Other frameworks available in this Prowler version include `hipaa_aws`, `iso27001_2022_aws`, `nist_csf_2.0_aws`, `pci_4.0_aws` and `soc2_aws`.

> Passing automated compliance checks does not automatically certify an organization as compliant.
