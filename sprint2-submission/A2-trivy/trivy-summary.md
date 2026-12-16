# A2 – Trivy: identified vulnerabilities and suggested fixes

## Counts per report

| Report | CRITICAL | HIGH | MEDIUM | LOW |
|---|---|---|---|---|
| backend-before.json | 2 | 35 | 15 | 1 |
| filesystem-before.json | 1 | 1 | 0 | 0 |
| frontend-before.json | 0 | 13 | 11 | 9 |

## Critical and high findings – suggested fix = upgrade to the fixed version

| Report | Severity | ID | Package | Installed | Fixed in |
|---|---|---|---|---|---|
| backend-before.json | HIGH | CVE-2026-102276 | brace-expansion | 2.0.2 | 5.0.10, 3.0.7, 2.1.5, 1.1.19 |
| backend-before.json | HIGH | CVE-2026-102278 | brace-expansion | 2.0.2 | 5.0.11, 3.0.8, 2.1.6, 1.1.20 |
| backend-before.json | HIGH | CVE-2026-13149 | brace-expansion | 2.0.2 | 5.0.7, 1.1.16, 2.1.2 |
| backend-before.json | HIGH | CVE-2026-14257 | brace-expansion | 2.0.2 | 5.0.8, 3.0.3, 2.1.3, 1.1.17 |
| backend-before.json | HIGH | CVE-2026-69152 | brace-expansion | 2.0.2 | 1.1.18, 2.1.4, 3.0.6, 5.0.9 |
| backend-before.json | CRITICAL | CVE-2026-137199 | cross-spawn | 7.0.6 | 7.1.0, 6.0.7 |
| backend-before.json | HIGH | CVE-2026-137197 | cross-spawn | 7.0.6 | 7.1.1, 6.0.8 |
| backend-before.json | HIGH | CVE-2026-137198 | cross-spawn | 7.0.6 | 7.1.0, 6.0.7 |
| backend-before.json | HIGH | CVE-2026-69192 | ip-address | 10.1.0 | 10.3.1 |
| backend-before.json | CRITICAL | CVE-2026-126837 | mongodb | 6.20.0 | 7.8.0 |
| backend-before.json | HIGH | CVE-2026-119179 | mongodb | 6.20.0 | 6.22.0, 7.8.0 |
| backend-before.json | HIGH | CVE-2026-9496 | pacote | 19.0.2 | 21.5.1 |
| backend-before.json | HIGH | CVE-2026-33671 | picomatch | 4.0.3 | 4.0.4, 3.0.2, 2.3.2 |
| backend-before.json | HIGH | CVE-2026-48815 | sigstore | 3.1.0 | 4.1.1 |
| backend-before.json | HIGH | CVE-2026-140118 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140119 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140229 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140230 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140231 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140234 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140235 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140236 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140238 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140239 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140240 | tar | 7.5.22 | 8.0.2 |
| backend-before.json | HIGH | CVE-2026-140241 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140242 | tar | 7.5.22 | 7.5.24 |
| backend-before.json | HIGH | CVE-2026-140244 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140245 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140246 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140247 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140248 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140249 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140250 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140251 | tar | 7.5.22 | 8.0.0 |
| backend-before.json | HIGH | CVE-2026-140252 | tar | 7.5.22 | 8.0.0 |
| frontend-before.json | HIGH | CVE-2026-140044 | busybox | 1.37.0-r31 | 1.37.0-r32 |
| frontend-before.json | HIGH | CVE-2026-140044 | busybox-binsh | 1.37.0-r31 | 1.37.0-r32 |
| frontend-before.json | HIGH | CVE-2026-107494 | libcrypto3 | 3.5.9-r1 | 3.5.10-r0 |
| frontend-before.json | HIGH | CVE-2026-124709 | libcrypto3 | 3.5.9-r1 | 3.5.9-r2 |
| frontend-before.json | HIGH | CVE-2026-107494 | libssl3 | 3.5.9-r1 | 3.5.10-r0 |
| frontend-before.json | HIGH | CVE-2026-124709 | libssl3 | 3.5.9-r1 | 3.5.9-r2 |
| frontend-before.json | HIGH | CVE-2026-11979 | libxml2 | 2.13.9-r3 | 2.13.9-r5 |
| frontend-before.json | HIGH | CVE-2026-86138 | libxml2 | 2.13.9-r3 | 2.13.9-r4 |
| frontend-before.json | HIGH | CVE-2026-86139 | libxml2 | 2.13.9-r3 | 2.13.9-r4 |
| frontend-before.json | HIGH | CVE-2026-86140 | libxml2 | 2.13.9-r3 | 2.13.9-r4 |
| frontend-before.json | HIGH | CVE-2026-86142 | libxml2 | 2.13.9-r3 | 2.13.9-r4 |
| frontend-before.json | HIGH | CVE-2026-86143 | libxml2 | 2.13.9-r3 | 2.13.9-r4 |
| frontend-before.json | HIGH | CVE-2026-140044 | ssl_client | 1.37.0-r31 | 1.37.0-r32 |

## General fixes

- Rebuild images on the latest patched base image (`node:22-alpine`, `nginx-unprivileged:alpine`).
- Upgrade npm packages to the fixed versions above (`npm update` / bump in package.json) and rebuild.
- Use multi-stage builds and `npm ci --omit=dev` so build tools and dev dependencies are not in the final image.
- Re-scan with Trivy after every rebuild.
