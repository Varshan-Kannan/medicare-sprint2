# MediCare – Cloud Security Risk Register (A5)

**Account:** `<account-id>` (sanitized) · **Region:** us-east-1 · **Scanner:** Prowler 5.55.0 (`prowlercloud/prowler:stable`) · **Date:** 16 Dec 2026

Methodology (same as Sprint 1 / A4): **Risk Score = Likelihood × Impact**

| L \ I | Minor (1) | Moderate (2) | Severe (3) |
|---|---|---|---|
| High (3) | 3 Medium | 6 High | 9 High |
| Medium (2) | 2 Low | 4 Medium | 6 High |
| Low (1) | 1 Low | 2 Low | 3 Medium |

Only findings that actually exist in the assessed environment are listed.

| ID | Security finding | Prowler check(s) | L | I | Risk | Priority | Status |
|---|---|---|---|---|---|---|---|
| C01 | Root MFA disabled | `iam_root_mfa_enabled` (critical) | 3 | 3 | 9 | High | **Remediated** – virtual MFA assigned; CLI `AccountMFAEnabled = 1`. Prowler confirmation pending IAM credential report refresh (≤4 h). |
| C02 | Public SSH (0.0.0.0/0 :22) on lab security group | Lab SG inbound rule | 1 | 3 | 3 | Medium | **Remediated** – rule removed, `IpPermissions: []`. L=1 because the SG was unattached (no reachable workload). |
| C03 | Excessive IAM permissions (AdministratorAccess) | `iam_aws_attached_policy_no_administrative_privileges` (critical) | 2 | 3 | 6 | High | **Reviewed – accepted risk.** Attached only to the account's console-administration role; removing it would lock out the account administrator. |
| C04 | Account-level S3 Block Public Access not set | `s3_account_level_public_access_blocks` (high) | 1 | 3 | 3 | Medium | **Pending.** Lab bucket had all four bucket-level blocks = true and contained no data. |
| C05 | S3 versioning disabled | `s3_bucket_object_versioning` (medium) | 2 | 2 | 4 | Medium | **Remediated** – versioning Enabled; finding resolved in rescan (S3 FAIL 10 → 9). |
| C06 | CloudTrail logging inadequate (no trail) | `cloudtrail_multi_region_enabled` (high) + 4 related | 2 | 3 | 6 | High | **Pending remediation** – paid resource, needs approval. |
| C07 | Security monitoring alarms missing | 15 CloudWatch metric-filter/alarm checks | 2 | 2 | 4 | Medium | **Pending remediation.** |
| C08 | VPC Flow Logs / network monitoring missing | VPC + CIS 4.x logging checks | 2 | 2 | 4 | Medium | **Pending remediation.** |
| C09 | Weak IAM password policy | 7 `iam_password_policy_*` checks | 2 | 2 | 4 | Medium | **Pending** – not part of the A5 remediation scope. |
| C10 | IAM roles without confused-deputy conditions | `iam_role_cross_service_confused_deputy_prevention` ×5 (high) | 1 | 3 | 3 | Medium | **Pending** – AWS-service roles; review with administrator. |
| C11 | Default NACL allows all ingress (incl. 22/3389) | `ec2_networkacl_allow_ingress_*` ×3 | 1 | 2 | 2 | Low | **Accepted** – AWS default; no instances; security groups enforce access. |
| C12 | Root hardware MFA not used | `iam_root_hardware_mfa_enabled` (critical) | 1 | 3 | 3 | Medium | **Accepted** – virtual MFA used for the lab account. |
| C13 | Configuration drift | Checkov 111/0 vs Prowler live findings | 2 | 3 | 6 | High | **Conceptual** – A3 infrastructure not provisioned, no Terraform state. |

> Note (per A5 guide): an unattached security group is not rated with the same likelihood as a publicly reachable EC2 instance (C02, L = 1).
