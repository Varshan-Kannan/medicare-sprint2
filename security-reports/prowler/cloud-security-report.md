# MediCare – Cloud Security Posture Assessment Report (A5)

**Student:** Varshan Ramasamy Kannan · Atria University · CyberSecurity Sprint 2
**Account:** `<account-id>` (sanitized) · **Region:** us-east-1 · **Date:** 16 Dec 2026
**Tooling:** AWS CLI v2 (IAM Identity Center SSO, `ProwlerAudit` = SecurityAudit + ViewOnlyAccess), Prowler 5.55.0 via Docker, Checkov 3.4.14

## 1. Environment and deviations from the guide
| Guide | Used | Reason |
|---|---|---|
| Windows PowerShell | macOS (Apple Silicon) zsh in VS Code | Student machine |
| `prowlercloud/prowler:latest` | `prowlercloud/prowler:stable` | `:latest` gave `exec format error` on arm64 |
| ap-south-2 | us-east-1 | Identity Center and account region |
| `Get-ChildItem` / `Remove-Item Env:` | `ls` / `unset` | macOS equivalents |

Credentials were exported to the shell only (`aws configure export-credentials --format env`) and were never written to project files.

## 2. Baseline (Example 7)
82 findings – **39 FAIL / 43 PASS (52.44 %)**. cloudtrail 3, cloudwatch 15, ec2 0, iam 20 (3 critical), vpc 1.

## 3. Service assessments
| Example | Scope | Before | Action | After |
|---|---|---|---|---|
| 8 IAM | Root MFA, admin privileges | IAM FAIL 20, `iam_root_mfa_enabled` FAIL | Virtual root MFA assigned; AdministratorAccess reviewed (accepted) | CLI `AccountMFAEnabled = 1`; Prowler result pending credential-report refresh |
| 9 EC2 | Lab SG with SSH 0.0.0.0/0 (unattached) | EC2 FAIL 4 | Inbound SSH rule removed | `IpPermissions: []`; EC2 FAIL 4 (NACL + unused SG, documented) |
| 10 S3 | Lab bucket, versioning disabled | S3 FAIL 10 / PASS 8 | Versioning enabled | S3 FAIL 9 – `s3_bucket_object_versioning` resolved |
| 11 Logging | CloudTrail / CloudWatch / VPC | FAIL 21 / PASS 1, no trail | Documented – no paid resources created | Pending remediation |
| 12 Compliance | CIS AWS 6.0 | 34 FAIL / 32 PASS (48.48 %) | Mapping table | See compliance-assessment.md |
| 13 Drift | Checkov vs Prowler | Checkov 111 pass / 0 fail; Prowler EC2 FAIL 4 | Terraform `plan -refresh-only` explained (no state – conceptual) | Code security ≠ live cloud security |

## 4. Final assessment (Example 14)
Same scanner, account, region and service scope as the baseline.

| Metric | Before | After |
|---|---|---|
| Passed findings | 43 | 54 |
| Failed findings | 39 | 54 |
| Pass rate | 52.44 % | 50.00 % |
| Net reduction in failed findings | –15 | |
| Failed finding reduction | –38.5 % | |

**Interpretation.** The totals rose because lab resources (security group and S3 bucket) were created after the baseline, adding 26 newly evaluated checks (11 pass, 15 fail). Per-check comparison of check ID + resource ID:
- **Unchanged:** 39 (all baseline failures)
- **New:** 15 – 2 CloudTrail S3 data-event checks, 3 default-NACL checks, 1 unused SG, 9 S3 bucket/account checks
- **Resolved:** 0 at the time of the final scan. The lab-resource remediations (SSH rule removed, versioning enabled) are evidenced in Examples 9–10 because those resources did not exist at baseline. The root MFA remediation is verified via CLI and will appear as resolved after the IAM credential report refreshes.

## 5. Remediation evidence
| Finding | Before | After | Status |
|---|---|---|---|
| Public SSH rule | Allowed (0.0.0.0/0 :22) | Removed | Verified (CLI) |
| S3 versioning | Disabled | Enabled | Verified (console + Prowler) |
| Root MFA | Not enabled | Virtual MFA enabled | Verified (CLI); Prowler pending refresh |
| Excessive IAM | AdministratorAccess on admin role | Reviewed, unchanged | Accepted risk |
| Public S3 access | Bucket blocks on, account block off | Unchanged | Partial / pending |
| CloudTrail | No trail | Unchanged | Pending (approval needed) |
| VPC Flow Logs | Missing | Unchanged | Pending if not implemented |

## 6. Risk summary
See `cloud-risk-register.md` – 13 risks: 3 remediated, 3 accepted, 6 pending, 1 conceptual.

## 7. Cleanup
Lab security group and lab S3 bucket deleted after evidence was preserved; shell credentials unset and SSO session logged out. No organizational security resources were deleted.

## 8. Limitations
- IAM credential report caching delayed Prowler's confirmation of root MFA.
- Logging/monitoring remediations were not implemented (paid resources, classroom rule).
- Raw Prowler reports (contain account IDs and resource IDs) are kept locally and not committed; only these sanitized summaries are committed.
