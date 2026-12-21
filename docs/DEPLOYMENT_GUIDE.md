# AWS and Azure Deployment Guide: Agentic Support Command Center

This is a production deployment playbook, not a promise that the sample Terraform alone creates an entire regulated platform. The included `infra/aws/main.tf` and `infra/azure/main.tf` are foundations. Before live traffic, add remote state, networking, identity, container registry, compute, databases/search, queues, secrets, DNS/TLS, monitoring and organization policy through reviewed modules.

## 1. Create an immutable release

```bash
make test
make lint
make frontend-check
docker build -t ai-backend:local backend
docker build --build-arg NEXT_PUBLIC_API_URL=http://localhost:8000 -t ai-frontend:local frontend
docker compose up -d
python scripts/smoke_test.py
docker compose down
```

Tag images with the Git commit SHA, not only `latest`. Generate an SBOM, scan images, sign approved digests and promote the same digest across environments.

## 2. Prepare Terraform safely

Install Terraform, authenticate with short-lived workload identity, and never store state locally for a team deployment. Create an encrypted, versioned state backend with locking and restricted access. Then:

```bash
terraform -chdir=infra/aws fmt -check
terraform -chdir=infra/aws init
terraform -chdir=infra/aws validate
terraform -chdir=infra/aws plan -out=tfplan
terraform show tfplan
```

Use the Azure folder for Azure. A human must review created, changed and destroyed resources before `apply`. Run policy-as-code and cost estimation. Use separate accounts/subscriptions and state per environment. Never apply a plan produced from an untrusted branch.

## AWS path

The target service family is API Gateway, ECS or Lambda, Bedrock Agents, Step Functions, SQS, DynamoDB, KMS, CloudWatch and X-Ray.

1. Select a region that supports required AI models and satisfies residency rules.
2. Create or select an AWS account, budget, alert contacts and deployment role.
3. Configure remote state in encrypted S3 with locking and versioning.
4. Create VPC subnets, endpoints, security groups, NAT only where required, and private DNS.
5. Provision ECR repositories with immutable tags, scanning and lifecycle policies.
6. Authenticate and push images using `aws ecr get-login-password`; record resulting digests.
7. Provision KMS keys and Secrets Manager values. Grant task roles only `GetSecretValue` for named resources.
8. Provision durable domain services and queues; enable backups, point-in-time recovery and dead-letter queues.
9. Enable required Bedrock/model access in the selected region and constrain model invocation permissions.
10. Deploy ECS/Fargate or EKS workloads with private networking, resource limits, autoscaling and health checks.
11. Put CloudFront/ALB/API Gateway and WAF in front as appropriate; enable managed TLS and restrictive CORS.
12. Ship logs, metrics and traces to CloudWatch/X-Ray; create SLO dashboards and paging alerts.
13. Run migrations or index creation as a one-off, idempotent release job.
14. Deploy to staging, execute synthetic workflows and AI evaluations, then use canary or blue/green production rollout.

Use IAM roles for tasks/pods, not static access keys. CloudTrail, Config, GuardDuty and organization controls should cover the account.

## Azure path

The target service family is API Management, Container Apps or Functions, Azure OpenAI, Durable Functions, Service Bus, Cosmos DB, Key Vault and Azure Monitor.

1. Select a tenant, subscription and region with required model availability and residency.
2. Create a resource group, budgets, tags and a federated CI service principal with narrow scope.
3. Configure remote Terraform state in an encrypted Storage Account container with private access.
4. Create a VNet, subnets, private endpoints, private DNS and controlled egress.
5. Provision Azure Container Registry with scanning, retention and admin credentials disabled.
6. Build or import images and deploy immutable digests.
7. Store secrets in Key Vault and use managed identities plus RBAC for workload access.
8. Provision data/search/messaging resources with zone redundancy, backups, dead-lettering and diagnostic settings.
9. Deploy model resources with approved deployments, quotas, content filters and private networking.
10. Deploy Container Apps or AKS with probes, resource limits, revision/canary policy and autoscaling.
11. Front services with Front Door or Application Gateway and API Management where appropriate; configure TLS, WAF and rate limits.
12. Send telemetry to Log Analytics/Application Insights and configure action groups.
13. Execute schema/index initialization as a controlled release job.
14. Validate staging, run evaluation gates and promote a tested revision gradually.

Prefer workload identity federation and managed identity. Enable Defender for Cloud and Azure Policy appropriate to the organization.

## Kubernetes path

The included `k8s/deployment.yaml` is a baseline. Before applying it, replace image names and secrets, choose namespace/service/ingress, and review security context and resources:

```bash
kubectl create namespace ai-staging
kubectl -n ai-staging apply --server-side --dry-run=server -f k8s/deployment.yaml
kubectl -n ai-staging apply -f k8s/deployment.yaml
kubectl -n ai-staging rollout status deployment/agentic-support-command-center --timeout=5m
kubectl -n ai-staging get pods,svc
kubectl -n ai-staging get events --sort-by=.metadata.creationTimestamp
```

Use External Secrets/CSI integration, workload identity, NetworkPolicies, PodDisruptionBudgets, topology spread, non-root containers and signed-image admission. Do not commit a real Secret manifest.

## Verification and rollback

Verify DNS/TLS, authentication, CORS, probes, logs, traces, metrics, queue processing, data writes, provider calls and the product workflow. The run pauses in `awaiting_approval`; approval moves the case to `resolved` and adds a human-decision audit event. Observe at least one full request trace and confirm no sensitive payload appears in logs.

Roll back application traffic to the last known-good image digest or revision. Database changes require backward-compatible expand/migrate/contract phases. Provider prompt/model versions should be independently selectable. Pause consumers when data corruption is possible; preserve evidence before replay.

## Destruction and cost control

Production deletion requires explicit approval, retention checks, export/backup verification and a reviewed Terraform destroy plan. For temporary personal environments, list resources and costs before removal. AI endpoints, search capacity, NAT gateways, log ingestion and retained snapshots can continue charging even when application containers are stopped.
