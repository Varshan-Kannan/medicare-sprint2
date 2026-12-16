# Sprint 2 – Cloud-Native Security & Container Hardening

| | |
|---|---|
| **Student name** | Varshan Ramasamy Kannan |
| **USN** | AU24UG040 |
| **Project** | MediCare – Healthcare Appointment Manager (MERN) |
| **GitHub repository** | https://github.com/Varshan-Kannan/medicare-sprint2 |

| Artifact | Folder | Contents |
|---|---|---|
| A1 – Dockerization | `A1-dockerization/` | Dockerfile (multi-stage), docker-compose.yml, nginx.conf, screenshots |
| A2 – Trivy | `A2-trivy/` | Image and filesystem scan reports, `trivy-summary.md` (findings and fixes) |
| A3 – Terraform | `A3-terraform/` | Terraform `.tf` files, screenshots |
| A4 – Checkov | `A4-checkov/` | Before/after reports, `checkov-summary.md`, corrected Terraform |
| A5 – Prowler | `A5-prowler/` | Before/after Prowler reports, evidence, risk register, compliance assessment, final report |
| A6 – Hardening | `A6-hardening/` | Hardened Dockerfiles, compose.yaml, secrets.js, before/after inspect evidence, Kubernetes (pending) |
| A7 – Pipeline | `A7-pipeline/` | GitHub Actions workflow, remediation summary |

## Security notes
- No passwords, access keys or credentials are included. `backend/.env` and `secrets/` are git-ignored and never copied.
- The AWS account ID is masked as `ACCOUNT-ID` in all Prowler files.
- Environment variables were removed from `docker inspect` evidence files.
- `A7-pipeline/security.yml` sets `JWT_SECRET=$(openssl rand -hex 32)` – a random test value generated at runtime, not a stored secret (reviewed).
