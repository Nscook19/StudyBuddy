# StudyBuddy

- Nathan Cook (nsc38@pitt.edu)
- Ilya Abbasian (ila18@pitt.edu)

## Project Overview

StudyBuddy is a cloud-based study application that generates flashcards
from topics, pasted notes, and text-based PDF documents using a privately
hosted Qwen3 AI model.

Users can create accounts, generate flashcards, study their cards, and
save decks for future study sessions.

## Live Application

https://d26ysrf97tsalg.cloudfront.net/

## Verified Deployment

As of December 4, 2026, ECS task definition revision 3 runs one task with
8192 CPU units (8 vCPU) and 16384 MiB (16 GiB). The LLM container has 6144
CPU units and 12288 MiB; FastAPI has 2048 CPU units and 4096 MiB.

The deployed backend and LLM images both use commit SHA
`f28abb81b13249ff1b13b298b85881667ab87818`. The latest repository commit is
`7979b0ccc8713bb58103cd80048c27433fbe0679`; its GitHub Actions run succeeded
and published SHA-tagged images, but that SHA is not the image currently
running in ECS.

## Architecture Diagram

```mermaid
flowchart TD
    User["User / Web Browser"]
    CF["Amazon CloudFront"]
    S3["Amazon S3 - React Frontend"]
    Cognito["Amazon Cognito"]
    Function["CloudFront Function - API Rewrite"]
    Origin["CloudFront VPC Origin"]
    ECR["Amazon ECR"]
    DB["Amazon DynamoDB"]
    CW["Amazon CloudWatch - Logs and Alarms"]
    SNS["Amazon SNS - Alerts"]
    Email["Team Email"]
    Git["GitHub Actions - Tests and Builds"]
    OIDC["IAM - GitHub OIDC Role"]
    IAM["AWS IAM Roles"]

    subgraph VPC["AWS VPC"]
        subgraph Private["Private Subnets"]
            ALB["Internal Application Load Balancer"]
        end

        subgraph Public["Existing Public Subnets"]
            subgraph ECS["Amazon ECS - Fargate Task"]
                API["FastAPI Backend - Port 8080"]
                LLM["Qwen3 llama.cpp - Port 8000"]
            end
        end
    end

    User -->|HTTPS| CF
    User <-->|Sign-in and tokens| Cognito
    CF -->|Website files| S3
    CF -->|API requests| Function
    Function --> Origin
    Origin -->|Private HTTP| ALB
    ALB -->|Port 8080| API
    API <-->|JWT verification keys| Cognito
    API <-->|Flashcard generation| LLM
    API <-->|Save and retrieve decks| DB
    ECR -->|Container images| ECS
    ECS -->|Container logs| CW
    IAM -.->|Task permissions| ECS
    Git -->|OIDC authentication| OIDC
    OIDC -.->|Temporary credentials| Git
    Git -->|SHA-tagged images| ECR
    ECS -->|CPU metrics| CW
    ALB -->|Target health metrics| CW
    CW -->|Alarm and recovery actions| SNS
    SNS -->|Email notifications| Email
```

## Request Flow

1. The user accesses the React frontend through CloudFront over HTTPS.
2. CloudFront retrieves the frontend files from a private S3 bucket.
3. Cognito handles user registration, authentication, and access tokens.
4. Authenticated API requests are sent through CloudFront.
5. A CloudFront Function removes the API path prefix.
6. A CloudFront VPC origin forwards requests to the internal load balancer.
7. The load balancer forwards requests to the FastAPI container.
8. FastAPI validates Cognito access tokens and communicates with the
   private Qwen3 model to generate flashcards.
9. DynamoDB stores saved flashcard decks associated with each user.
10. CloudWatch Logs collects backend and model container logs.
11. CloudWatch evaluates ECS CPU and load balancer target health metrics.
12. SNS sends alarm and recovery notifications to the subscribed email address.

The internal ALB uses private subnets in `us-east-1a` and `us-east-1b`.
ECS uses default public subnets in those same zones and assigns each task a
public IP. The selected subnets have an active default route to the internet
gateway; no NAT gateway is used. The existing diagram still needs its AZ
labels updated by the assigned team member.

## AWS Services

| Service | Role | Why We Chose It |
|---|---|---|
| Amazon Cognito | User authentication | Managed authentication instead of building our own password system. |
| Amazon DynamoDB | Persistent flashcard decks | Serverless storage with user-based partition keys and no database server to manage. |
| Amazon ECR | Backend and LLM container images | Native integration with ECS instead of an external container registry. |
| Amazon ECS with Fargate | Runs FastAPI and Qwen3 containers | Runs our containers without managing EC2 servers. |
| Elastic Load Balancing | Routes requests to FastAPI | Managed listener routing and health checks instead of exposing task IPs or implementing routing in the application. |
| Amazon S3 | Stores the React production build | Static frontend hosting without a dedicated web server. |
| Amazon CloudFront | HTTPS delivery and private API routing | One HTTPS endpoint with private S3 and VPC origins instead of separately exposing the frontend and API. |
| Amazon CloudWatch | Container logging and CPU/target health alarms | AWS-native monitoring instead of running a separate monitoring server. |
| Amazon SNS | Email notifications for CloudWatch alarms | Managed notification delivery instead of building an email alert service. |
| AWS IAM | Infrastructure and application permissions | Provides scoped permissions without embedding AWS credentials in containers. |

IAM and basic CloudWatch logging are supporting services and are not
counted independently toward the required nine-service minimum.

CloudWatch qualifies through its configured metric alarms. SNS provides
notification delivery, bringing the intended qualifying service count to nine.

### IAM permissions

The ECS task role is separate from the execution role and grants the
application only DynamoDB `PutItem` and `Query` on the StudyBuddy decks table.
The execution role uses AWS-managed `AmazonECSTaskExecutionRolePolicy` for
image pulls and CloudWatch logs. That managed policy has broad resource
permissions beyond this stack; replacing it with a custom policy scoped to
the two ECR repositories and the log group would improve least privilege.
GitHub Actions can assume its publishing role only for this repository's
`main` branch. Its ECR publishing actions are scoped to the two repositories;
`ecr:GetAuthorizationToken` uses `Resource = "*"` because ECR requires it.

## Technology Stack

- React and Vite
- Python and FastAPI
- Qwen3 and llama.cpp
- Docker and Docker Compose
- Terraform
- AWS
- GitHub Actions

## Local Development

See [setup.md](setup.md) for local setup and AWS configuration instructions.

From the repository root:

```bash
docker compose up --build -d
```

Frontend: http://localhost:5173/

Backend health endpoint: http://localhost:8080/health

Stop the local containers:

```bash
docker compose down
```

## AWS Infrastructure

Application-specific AWS infrastructure is defined in the `terraform`
directory. The deployment reuses the existing default VPC and shared
Terraform state backend. These instructions target the shared AWS account
`430313600954` in `us-east-1`. The configured remote-state bucket
`studybuddy-tfstate-430313600954` and the GitHub OIDC provider must already
exist; this project stack does not create them. A different AWS account also
requires adapting the account-specific backend and GitHub Actions settings.

### First deployment

```bash
cd terraform
terraform init
terraform validate
```

The ECS task definition requires the same `image_tag` to exist in both ECR
repositories before the full deployment. For a new stack in the shared
account, create the repositories and GitHub publishing role first. This
one-time targeted apply is only needed if they do not already exist:

```bash
terraform plan -out=bootstrap.tfplan \
  -target=aws_ecr_repository.backend \
  -target=aws_ecr_repository.llm \
  -target=aws_iam_role.github_actions \
  -target=aws_iam_role_policy.github_ecr_publish \
  -var="domain_prefix=studybuddy-nscook19-2026" \
  -var="image_tag=bootstrap"
terraform apply bootstrap.tfplan
```

After bootstrap, trigger the image-publishing workflow and wait for the
`publish-images` job to succeed. Push the desired source commit to `main`; if
it was already pushed, rerun its workflow after bootstrap (for example,
`gh run rerun <run-id> --repo Nscook19/StudyBuddy`). The workflow pushes both
images with that commit's full SHA. Verify the tag exists in both
repositories, then plan and apply the full stack with that SHA:

```bash
IMAGE_TAG=<successful-commit-sha>
aws ecr describe-images --repository-name studybuddy-backend --image-ids imageTag="$IMAGE_TAG"
aws ecr describe-images --repository-name studybuddy-llm --image-ids imageTag="$IMAGE_TAG"
terraform plan -out=studybuddy.tfplan \
  -var="domain_prefix=studybuddy-nscook19-2026" \
  -var="image_tag=$IMAGE_TAG"
terraform apply studybuddy.tfplan
```

Review the plan and coordinate changes with both project members because the
Terraform state is shared. Do not use a tag until both image pushes succeed.

### Publish the frontend

After the full apply, build with the deployed Cognito settings, sync the
build to the private frontend bucket, and invalidate CloudFront:

```bash
cd ..
export VITE_COGNITO_USER_POOL_ID="$(terraform -chdir=terraform output -raw user_pool_id)"
export VITE_COGNITO_CLIENT_ID="$(terraform -chdir=terraform output -raw client_id)"
export VITE_COGNITO_DOMAIN="$(terraform -chdir=terraform output -raw cognito_domain)"
CLOUDFRONT_URL="$(terraform -chdir=terraform output -raw cloudfront_url)"
export VITE_COGNITO_CALLBACK_URL="$CLOUDFRONT_URL/"
export VITE_COGNITO_LOGOUT_URL="$CLOUDFRONT_URL/"
npm --prefix frontend run build

FRONTEND_BUCKET="$(terraform -chdir=terraform output -raw frontend_bucket_name)"
DISTRIBUTION_ID="$(terraform -chdir=terraform output -raw cloudfront_distribution_id)"
aws s3 sync frontend/dist "s3://$FRONTEND_BUCKET" --delete
aws cloudfront create-invalidation --distribution-id "$DISTRIBUTION_ID" --paths "/*"
aws cloudfront wait distribution-deployed --id "$DISTRIBUTION_ID"
```

### Teardown

Export any data you need first. The destroy plan permanently deletes saved
DynamoDB decks and Cognito users. The Terraform S3 bucket has
`force_destroy = true`, so its frontend files are deleted; the ECR
repositories have `force_delete = true`, so their images are deleted too.
Review the destroy plan carefully and coordinate with both project members:

```bash
cd terraform
terraform plan -destroy -out=studybuddy-destroy.tfplan \
  -var="domain_prefix=studybuddy-nscook19-2026" \
  -var="image_tag=<currently-deployed-commit-sha>"
terraform apply studybuddy-destroy.tfplan
```

The shared remote-state bucket and state key are not managed by this stack;
destroy updates the state but does not remove that backend. **Do not manually
delete the shared bucket or state file.**

## GitHub Actions Image Publishing

The workflow in `.github/workflows/ci.yml` runs backend tests and a frontend
build on pull requests and pushes to `main`. On a push to `main`, after both
checks pass, it assumes a Terraform-managed IAM role through GitHub OIDC,
builds both container images, and pushes them to ECR with the full commit SHA
as the tag. No long-lived AWS access keys are required by the workflow.

The workflow publishes backend and LLM images with the same commit SHA and
does not automatically redeploy ECS. The deployed SHA is recorded above;
the latest repository commit is not necessarily the image currently running.
Terraform requires an `image_tag` for future deployments.

The frontend is built with Vite using the production Cognito configuration,
uploaded to S3, and served through CloudFront.

## Monitoring

Terraform defines two CloudWatch alarms and an SNS email subscription:

- `studybuddy-high-cpu`: average ECS CPU above 80% for five one-minute periods.
- `studybuddy-unhealthy-targets`: at least one unhealthy ALB target for two one-minute periods.
- `studybuddy-alerts`: SNS topic for alarm and recovery notifications.

The subscription is confirmed. Both alarms were observed in the OK state.
A simulated CPU alarm successfully executed the SNS action without disrupting
the production API. Inbox delivery of the test notification remains to be
confirmed. Missing metrics are treated as non-breaching, so these alarms
are not comprehensive outage detection.

## Security

- Cognito authentication with authorization code flow and PKCE.
- FastAPI validates access tokens before protected operations.
- DynamoDB decks are associated with authenticated user IDs.
- S3 blocks public access and permits access through CloudFront.
- The backend load balancer is internal.
- ECS security groups restrict incoming backend traffic.
- The Qwen3 model is not directly exposed to the internet.
- ECS uses IAM roles instead of stored AWS access keys.
- GitHub Actions uses OIDC with a role restricted to the repository main branch.
- Browser traffic uses HTTPS. Backend origin traffic uses private HTTP.

## Testing

- Current backend test suite: 32 tests passed.
- React production build passed.
- Production API health check passed.
- Production authentication and topic-based flashcard generation passed.
- Production generation successfully returned five- and ten-card decks.
- Larger PDF requests may still time out; the frontend displays a user-friendly
  timeout message instead of a JSON parsing error.
- Saving and retrieving decks in production passed.
- Persistence after refresh and signing back in passed.
- CloudWatch-to-SNS simulated alarm action passed.
- Production API health passed after the monitoring test.
- Terraform formatting and validation passed.

AI-generated flashcards should be reviewed against the original study
material for accuracy.

## AI Usage
ChatGPT and GitHub Copilot were used to assist with frontend and backend development, Terraform configuration, GitHub Actions workflows, debugging, testing, and documentation. The project team reviewed and tested AI-assisted changes and made the final implementation and architectural decisions.

## Project Status

See [PROJECT_STATUS.md](PROJECT_STATUS.md) for milestone progress.

## Repository Link

https://github.com/Nscook19/StudyBuddy
