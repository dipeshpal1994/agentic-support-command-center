# Command Reference: Agentic Support Command Center

Run commands from the project root unless stated otherwise.

```bash
# Setup and quality
cp .env.example .env
make install
make test
make lint
make frontend-check

# Development (separate terminals)
make dev-backend
make dev-frontend

# Health and contract
curl -fsS http://localhost:8000/health/live | jq .
curl -fsS http://localhost:8000/health/ready | jq .
curl -fsS http://localhost:8000/openapi.json | jq '.info'
.venv/bin/python scripts/smoke_test.py

# Containers
docker compose config
docker compose build --pull
docker compose up -d
docker compose ps
docker compose logs -f --tail=100
docker compose down

# Python focused work
.venv/bin/pytest backend/tests/test_api.py -vv
.venv/bin/ruff check backend
.venv/bin/ruff format --check backend

# Frontend focused work
cd frontend && npm ci
npm run typecheck
npm run build
npm audit --omit=dev
cd ..

# Terraform read-only gates
terraform -chdir=infra/aws fmt -check
terraform -chdir=infra/aws init
terraform -chdir=infra/aws validate
terraform -chdir=infra/aws plan
terraform -chdir=infra/azure fmt -check
terraform -chdir=infra/azure init
terraform -chdir=infra/azure validate
terraform -chdir=infra/azure plan

# Kubernetes validation/diagnosis
kubectl apply --dry-run=server -f k8s/deployment.yaml
kubectl get pods,svc
kubectl get events --sort-by=.metadata.creationTimestamp
kubectl logs <pod> --all-containers --tail=200
```

Use `terraform apply`, cloud resource deletion, Kubernetes production changes and broad Docker cleanup only with the correct identity, reviewed target/plan and explicit authorization. The primary workflow is `case creation → classification → plan → tool selection → policy check → approval gate → execution → audit → resolution`; exact payload commands are in `GETTING_STARTED.md`.
