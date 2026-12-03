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
    CW["Amazon CloudWatch Logs"]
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

## AWS Services

| Service | Role | Why We Chose It |
|---|---|---|
| Amazon Cognito | User authentication | Managed authentication instead of building our own password system. |
| Amazon DynamoDB | Persistent flashcard decks | Serverless storage with user-based partition keys and no database server to manage. |
| Amazon ECR | Backend and LLM container images | Native integration with ECS instead of an external container registry. |
| Amazon ECS with Fargate | Runs FastAPI and Qwen3 containers | Runs our containers without managing EC2 servers. |
| Elastic Load Balancing | Routes requests to FastAPI | Provides managed routing and health checks for the backend. |
| Amazon S3 | Stores the React production build | Static frontend hosting without a dedicated web server. |
| Amazon CloudFront | HTTPS delivery and private API routing | Provides a single public endpoint for the frontend and backend. |
| Amazon CloudWatch | Container logging | Centralized AWS-native logging. Alarms are planned for Milestone 7. |
| AWS IAM | Infrastructure and application permissions | Provides scoped permissions without embedding AWS credentials in containers. |

IAM and basic CloudWatch logging are supporting services and are not
counted independently toward the required nine-service minimum.

Additional monitoring and SNS notifications are planned for Milestone 7.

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
Terraform state backend.

Initialize and validate Terraform:

```bash
cd terraform
terraform init
terraform validate
terraform plan -var="domain_prefix=studybuddy-nscook19-2026"
```

Review all Terraform plans before applying changes. Coordinate deployments
with both project members because the Terraform state is shared.

The backend and LLM container images are currently built and pushed to
ECR manually. Automated image publishing is planned for Milestone 7.

The frontend is built with Vite using the production Cognito configuration,
uploaded to S3, and served through CloudFront.

## Security

- Cognito authentication with authorization code flow and PKCE.
- FastAPI validates access tokens before protected operations.
- DynamoDB decks are associated with authenticated user IDs.
- S3 blocks public access and permits access through CloudFront.
- The backend load balancer is internal.
- ECS security groups restrict incoming backend traffic.
- The Qwen3 model is not directly exposed to the internet.
- ECS uses IAM roles instead of stored AWS access keys.
- Browser traffic uses HTTPS. Backend origin traffic uses private HTTP.

## Testing

- Backend automated tests passed during Milestone 5.
- React production build passed.
- Production API health check passed.
- Production authentication and topic-based flashcard generation passed.
- Saving and retrieving decks in production passed.
- Persistence after refresh and signing back in passed.

Production PDF testing and additional end-to-end validation are planned
for Milestone 8.

AI-generated flashcards should be reviewed against the original study
material for accuracy.

## Project Status

See [PROJECT_STATUS.md](PROJECT_STATUS.md) for milestone progress.

## Repository Link

https://github.com/Nscook19/StudyBuddy
