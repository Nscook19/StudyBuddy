# StudyBuddy — Quick Setup

Run these commands in **PowerShell**. Install Git, Docker Desktop, AWS CLI, Terraform, Python/uv, and Node.js first.

## 1. Get the project

```powershell
git clone https://github.com/Nscook19/StudyBuddy.git
cd StudyBuddy
```

## 2. Configure local settings

Copy the example environment file. Set `COGNITO_ISSUER` and
`COGNITO_CLIENT_ID` from the Terraform `issuer` and `client_id` outputs; set
the frontend pool ID, client ID, and domain from `user_pool_id`, `client_id`,
and `cognito_domain`. Use `http://localhost:5173/` for the local callback
and logout URLs.

```powershell
Copy-Item .env.example .env
```

`.env` is ignored by Git; do not commit it. The AWS profile is configured in
the next step and mounted read-only into the local backend container.

## 3. Check AWS access

Use the AWS credentials/profile provided by your teammate. **Do not put keys in GitHub or commit them.**

```powershell
aws configure --profile studybuddy
$env:AWS_PROFILE = "studybuddy"
aws sts get-caller-identity
```

## 4. Run it locally

Start Docker Desktop, then:

```powershell
docker compose up --build -d
docker compose ps
```

Open **http://localhost:5173**.

```powershell
Invoke-RestMethod http://localhost:8080/health
```

To stop it:

```powershell
docker compose down
```

## 5. Inspect Terraform (do NOT deploy/destroy)

```powershell
cd terraform
terraform init
terraform validate
terraform state list
terraform output
terraform plan -var="domain_prefix=studybuddy-nscook19-2026" -var="image_tag=<commit-sha>"
```

Use the SHA from a successful GitHub Actions run that published both container images. The domain prefix was used previously; confirm it's still current. **Do not run `terraform apply` or `terraform destroy` without coordinating**, since this is shared infrastructure.

For the reviewed deployment and teardown procedure, including the first-time
ECR bootstrap, see the AWS Infrastructure section in [README.md](README.md).

## 6. Show GitHub Actions for the demo

Open **https://github.com/Nscook19/StudyBuddy/actions** and find a successful workflow run that builds/pushes a Docker image to ECR. If none exists, this still needs to be completed.

Remaining demo sections: **AWS architecture**, **Terraform/GitHub Actions**, and **challenges/lessons learned**.
