# Study Buddy - Project Status

**Last updated:** December 3, 2026

**Progress:** 7 of 8 milestones implemented; Milestone 7 pending merge and final verification.

| # | Milestone | Status |
|---|---|---|
| 1 | React/FastAPI foundation, Compose, tests, CI | Complete |
| 2 | Private Qwen3 llama.cpp integration and real response verification | Complete |
| 3 | Generate and study flashcards from topics, notes, and PDFs | Complete |
| 4 | Cognito sign-up/login and authenticated requests | Complete |
| 5 | DynamoDB persistence and per-user decks | Complete |
| 6 | AWS deployment using Terraform, create architecture diagram and put it in README | Complete |
| 7 | Image publishing and monitoring | Implemented - pending merge and verification |
| 8 | End-to-end validation and final demo | Not started |

| # | Demo Structure | Assigned | Description |
|---|---|---|---|
| 1 | Problem Statement | Nate | What problem does your application solve? |
| 2 | Live Demo | Nate | Show your application working end-to-end |
| 3 | Authentication & Persistence | Nate | Demonstrate user login and data persistence |
| 4 | Architecture Walkthrough | Ilya | Explain your AWS services and how they interact |
| 5 | Infrastructure & Automation | Ilya | Walk through part of your Terraform and show a GitHub Actions run building and pushing your image |
| 6 | Challenges & Learnings | Ilya | Briefly discuss any challenges you faced |

## Milestone 3

Milestone 3 includes a React create/study interface; generation from topics,
notes, and text-based PDFs; fixed 5/10/20-card counts with five selected by
default; and review controls with session progress.

The 19 backend tests, frontend production build, Compose configuration,
and live topic and Week 5 PDF generation checks passed. Generated facts
should be reviewed against the source material.

## Milestone 4

Milestone 4 adds Cognito-hosted sign-up/sign-in with authorization code
and PKCE, browser sign-out, access-token requests, and FastAPI JWT
validation.

Terraform defines the Cognito user pool, public app client, and hosted
login domain. Real Cognito signup, login, logout, and authenticated
flashcard generation were verified.

## Milestone 5

Milestone 5 adds DynamoDB persistence and per-user flashcard decks.

- Terraform-managed DynamoDB table.
- Authenticated endpoints for saving and retrieving decks.
- User IDs derived from validated Cognito access tokens.
- Frontend saved-deck interface.
- Deck persistence across refreshes and login sessions.
- 30 backend automated tests passed.
- Frontend production build passed.

Milestone 5 was merged into main.

## Milestone 6

Milestone 6 deploys StudyBuddy to AWS using Terraform.

- ECR repositories for the backend and Qwen3 model.
- ECS Fargate task containing both application containers.
- IAM execution and task roles.
- Private subnets and an internal Application Load Balancer.
- Private S3 bucket for the React frontend.
- CloudFront distribution and private VPC origin.
- CloudFront Function for API path rewriting.
- Production Cognito callback and logout URLs.
- CloudWatch container logging.
- Architecture diagram and AWS service descriptions in README.

### Production Verification

- ECS containers and load balancer target healthy.
- Public HTTPS frontend successfully deployed.
- Backend API health endpoint passed.
- Cognito authentication passed.
- Topic-based flashcard generation passed.
- DynamoDB deck saving and retrieval passed.
- Persistence after refresh and signing back in passed.

Live application:
https://d26ysrf97tsalg.cloudfront.net/

Milestone 6 was merged into main.

## Milestone 7

- Terraform-managed GitHub Actions IAM role and scoped ECR publishing policy.
- Existing GitHub OIDC provider reused; trust restricted to the main branch.
- CI workflow configured to build and publish both images with commit SHA tags.
- CloudWatch CPU and unhealthy target alarms deployed.
- SNS alert topic and confirmed email subscription deployed.
- Both alarms observed in the OK state.
- Simulated CPU alarm successfully executed the SNS action.
- Production API health check passed after the test.
- Terraform validation passed; final plan reported no changes.

### Remaining Work

- Confirm receipt of the test alarm email.
- Merge Milestone 7 and verify successful GitHub Actions publishing.
- Verify commit SHA tags in both ECR repositories.
- Production PDF and additional end-to-end testing.
- Final service-count and rubric verification.
- Complete deployment, teardown, and AI usage documentation.
- Final demo preparation.
