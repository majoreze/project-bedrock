# Project Bedrock – Cloud Engineering Capstone

Project Bedrock deploys the Google Online Boutique microservices application to Amazon EKS using Terraform, Docker, Amazon ECR, Helm and Kubernetes.

The infrastructure is provisioned in AWS using Infrastructure as Code. GitHub Actions uses OpenID Connect (OIDC) to authenticate to AWS without storing long-lived AWS access keys in GitHub.

## Architecture

![Project Bedrock architecture](architecture.png)

The architecture consists of:

- **Networking:** A VPC spanning two Availability Zones, with two public and two private subnets. Public subnets support internet-facing load balancing and NAT; private subnets host the EKS worker nodes and managed Redis service.
- **Compute:** An Amazon EKS cluster running a managed node group.
- **Application:** The 11 Online Boutique microservices deployed into the `online-boutique` namespace using Helm.
- **Data layer:** Amazon ElastiCache for Redis provides the cart service's managed data store. The in-cluster Redis deployment is disabled.
- **Container registry:** Amazon ECR stores the application container images.
- **Secrets:** AWS Secrets Manager stores the Redis connection string, which is retrieved during deployment.
- **Ingress:** The AWS Load Balancer Controller provisions an internet-facing Application Load Balancer from the Kubernetes Ingress resource.
- **Delivery:** GitHub Actions authenticates through OIDC and assumes the `bedrock-github-actions` IAM role.
- **Monitoring:** kube-prometheus-stack provides Prometheus and Grafana monitoring, while EKS control-plane logging is configured through AWS CloudWatch.

## Prerequisites

Required tools:

- Git
- Docker Desktop
- Terraform 1.17.2
- AWS CLI v2
- kubectl
- Helm 3
- jq

You also need an AWS account with the required infrastructure permissions and a GitHub repository configured for AWS OIDC authentication.

The example AWS CLI profile used in this project is `starttech-admin`, with region `us-east-1`.

Set the environment:

    export AWS_PROFILE=starttech-admin
    export AWS_SDK_LOAD_CONFIG=1
    export AWS_REGION=us-east-1

Verify the AWS identity before making infrastructure changes:

    aws sts get-caller-identity


## Rehearsal on the AWS Emulator

The AWS Emulator provides a local environment for rehearsing supported Terraform infrastructure operations without applying them to the live AWS account.

Build the emulator image from the repository root:

    docker build -t aws-emulator .

Start the emulator:

    docker run -d --name aws-emulator \
      --publish 127.0.0.1:9297:9297 \
      --memory 2g \
      aws-emulator

Configure the local AWS CLI environment:

    unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN AWS_PROFILE
    export AWS_ENDPOINT_URL=https://127.0.0.1:9297
    export AWS_SHARED_CREDENTIALS_FILE="$HOME/.aws/emulator/9297/emulator_credentials"
    export AWS_CONFIG_FILE="$HOME/.aws/emulator/9297/config"
    export AWS_CA_BUNDLE="$HOME/.aws/emulator/9297/ca.pem"
    export AWS_REGION=us-east-1
    export AWS_EC2_METADATA_DISABLED=true
    export AWS_DISABLE_HOST_PREFIX_INJECTION=true

Verify the emulator identity:

    aws sts get-caller-identity

The expected emulator account ID is 000000000000.

The emulator configuration is intended for isolated local testing. The Terraform emulator rehearsal was not validated in this environment. Do not treat it as a completed deployment or use the local backend for production infrastructure.

## Deploy

The production infrastructure is managed by Terraform using the S3 remote backend configured in terraform/backend.tf.

The backend uses:

- S3 bucket: bedrock-tfstate-altsoebar0260057
- State key: project-bedrock/terraform.tfstate
- Region: us-east-1
- State encryption and S3 lock-file support

Infrastructure changes are delivered through the Terraform GitHub Actions workflow. Application changes are delivered through the Online Boutique deployment workflow.

The application deployment workflow can be started manually from GitHub Actions using workflow_dispatch. It also runs automatically when relevant application, Helm or Kubernetes files are changed and pushed to main.

The deployment workflow:

1. Authenticates to AWS through GitHub Actions OIDC.
2. Reads the required infrastructure outputs from Terraform.
3. Builds and pushes the 11 microservice images to Amazon ECR.
4. Configures access to the EKS cluster.
5. Installs the AWS Load Balancer Controller.
6. Retrieves the Redis connection string from AWS Secrets Manager.
7. Deploys Online Boutique using Helm.
8. Applies the Kubernetes Ingress resource.
9. Checks the Application Load Balancer health endpoint and expects HTTP 200.

After deployment, the application is accessible through the internet-facing Application Load Balancer.

## Pipeline

Project Bedrock uses two GitHub Actions workflows.

### Terraform CI/CD

Workflow: .github/workflows/terraform.yml

Pull requests affecting Terraform files:

1. Check Terraform formatting.
2. Initialise Terraform using the committed provider lock file.
3. Validate the Terraform configuration.
4. Generate a Terraform plan.
5. Post the plan as a pull-request comment.

Pushes to main affecting Terraform files:

1. Check formatting.
2. Initialise Terraform.
3. Validate the configuration.
4. Apply the infrastructure changes.

The apply job uses the GitHub production environment and authenticates to AWS through OIDC.

### Online Boutique Deployment

Workflow: .github/workflows/deploy.yml

The deployment workflow runs when relevant application, Helm or Kubernetes files change on main, or when manually started.

It has three jobs:

1. **Prepare:** Authenticates to AWS through OIDC, initialises Terraform and reads the required deployment outputs.
2. **Build:** Builds the 11 microservice container images for linux/amd64 and pushes them to their respective ECR repositories, tagged with the Git commit SHA.
3. **Deploy:** Configures EKS access, installs the AWS Load Balancer Controller, retrieves the Redis connection string from Secrets Manager, deploys the application through Helm, applies the Ingress and checks the ALB health endpoint.

The Redis connection string is retrieved at deployment time and masked in GitHub Actions logs. Long-lived AWS credentials are not required in the workflow.


## Teardown

**Do not perform teardown while the assessment is being graded or while the deployed application is required for review.** Complete teardown only after the grade has been published and the grading period has ended.

When teardown is authorised, follow this order:

1. Remove the Kubernetes Ingress and wait for its Application Load Balancer to be deleted:

       kubectl delete -f k8s/ingress.yaml

2. Uninstall the Helm releases:

       helm uninstall kps -n monitoring
       helm uninstall onlineboutique -n online-boutique
       helm uninstall aws-load-balancer-controller -n kube-system

3. Destroy the Terraform-managed infrastructure:

       AWS_PROFILE=starttech-admin AWS_SDK_LOAD_CONFIG=1 terraform -chdir=terraform destroy

4. If Terraform has not removed the bedrock-dev-view access key, delete it manually. Once the infrastructure is no longer needed, empty and delete the Terraform state bucket.

Verify the target AWS account and resources before carrying out any destructive operation. Preserve any required assessment evidence before deleting infrastructure.
