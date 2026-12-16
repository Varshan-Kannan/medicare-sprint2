# Commands

Run from the `medicare_v2` folder. Docker Desktop must be running.

## 1. Setup

```bash
cp backend/.env.example backend/.env
```

Fill `backend/.env` with your MongoDB Atlas connection string:

```
PORT=5001
MONGO_URI=<MongoDB Atlas connection string>
JWT_SECRET=<32+ random characters>
CLIENT_URL=http://localhost:5173
HOSPITAL_NAME=<staff name>
HOSPITAL_EMAIL=<staff email>
HOSPITAL_PASSWORD=<staff password>
```

Generate a JWT secret:

```bash
node -e "console.log(require('crypto').randomBytes(48).toString('hex'))"
```

Add your IP in MongoDB Atlas → Network Access.

## 2. Docker (A1)

```bash
docker compose up -d --build
docker compose ps
docker compose exec backend node seed.js
docker compose logs backend
```

Open http://localhost:8080

```bash
docker images
docker compose images
docker compose down
```

## 3. Trivy (A2)

```bash
docker pull aquasec/trivy:latest
docker volume create trivy-cache
mkdir -p security-reports/trivy
docker run --rm aquasec/trivy:latest --version > security-reports/trivy/trivy-version.txt
```

Export the images:

```bash
docker compose build
docker save -o security-reports/trivy/medicare-backend.tar medicare-backend:v1
docker save -o security-reports/trivy/medicare-frontend.tar medicare-frontend:v1
```

Frontend image:

```bash
docker run --rm -v trivy-cache:/root/.cache/ -v "$PWD:/workspace" aquasec/trivy:latest image --scanners vuln --format table --output /workspace/security-reports/trivy/frontend-before.txt --input /workspace/security-reports/trivy/medicare-frontend.tar

docker run --rm -v trivy-cache:/root/.cache/ -v "$PWD:/workspace" aquasec/trivy:latest image --scanners vuln --format json --output /workspace/security-reports/trivy/frontend-before.json --input /workspace/security-reports/trivy/medicare-frontend.tar
```

Backend image:

```bash
docker run --rm -v trivy-cache:/root/.cache/ -v "$PWD:/workspace" aquasec/trivy:latest image --scanners vuln --format table --output /workspace/security-reports/trivy/backend-before.txt --input /workspace/security-reports/trivy/medicare-backend.tar

docker run --rm -v trivy-cache:/root/.cache/ -v "$PWD:/workspace" aquasec/trivy:latest image --scanners vuln --format json --output /workspace/security-reports/trivy/backend-before.json --input /workspace/security-reports/trivy/medicare-backend.tar
```

Serious findings only (for screenshots):

```bash
docker run --rm -v trivy-cache:/root/.cache/ -v "$PWD:/workspace" aquasec/trivy:latest image --scanners vuln --severity HIGH,CRITICAL --input /workspace/security-reports/trivy/medicare-backend.tar
```

Filesystem, secrets and misconfiguration:

```bash
docker run --rm -v trivy-cache:/root/.cache/ -v "$PWD:/workspace" aquasec/trivy:latest fs --scanners vuln --include-dev-deps --skip-dirs /workspace/security-reports --skip-dirs /workspace/infrastructure --format json --output /workspace/security-reports/trivy/filesystem-before.json /workspace

docker run --rm -v trivy-cache:/root/.cache/ -v "$PWD:/workspace" aquasec/trivy:latest fs --scanners secret --skip-dirs /workspace/security-reports --skip-dirs /workspace/frontend/node_modules --skip-dirs /workspace/backend/node_modules --format json --output /workspace/security-reports/trivy/secrets-before.json /workspace

docker run --rm -v trivy-cache:/root/.cache/ -v "$PWD:/workspace" aquasec/trivy:latest config --skip-dirs /workspace/security-reports --skip-dirs /workspace/infrastructure --format json --output /workspace/security-reports/trivy/misconfiguration-before.json /workspace
```

Image IDs for the report:

```bash
docker image inspect medicare-backend:v1 --format '{{.Id}}'
docker image inspect medicare-frontend:v1 --format '{{.Id}}'
```

Delete the image archives (never commit them):

```bash
rm security-reports/trivy/*.tar
```

## 4. Terraform (A3)

Install: `brew tap hashicorp/tap && brew install hashicorp/tap/terraform`

```bash
cd infrastructure/terraform
terraform init -backend=false
terraform fmt -recursive
terraform validate
cd ../..

mkdir -p security-reports/terraform
terraform -version > security-reports/terraform/version.txt
terraform -chdir=infrastructure/terraform validate -json > security-reports/terraform/validation.json
terraform -chdir=infrastructure/terraform providers > security-reports/terraform/providers.txt
ls security-reports/terraform
```

Do not run `terraform apply` in `infrastructure/terraform` (insecure baseline for A4).

## 5. Git

```bash
git status
git add .
git diff --cached --stat
git commit -m "Sprint 2: Dockerization, Trivy assessment and Terraform baseline"
git tag sprint2-iac-baseline-v1
git push origin main --tags
```

Check before committing: no `.env`, `*.tar`, `*.tfstate` or `.terraform/` in `git status`.
