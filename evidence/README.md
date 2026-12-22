# Project Bedrock — Evidence Index

This directory contains evidence collected during the implementation, deployment, testing and security validation of Project Bedrock.

## 1. Application Deployment and Testing
| Evidence file | Purpose | Assessment coverage |
|---|---|---|
| `application-testing/app-01-app-03-kubernetes-state.png` | Shows application deployments, pods, ingress and services. | APP-01, APP-03 |
| `application-testing/app-05-homepage-products.png` | Shows the Online Boutique storefront and product catalogue. | APP-05 |
| `application-testing/app-05-cart.png` | Shows a selected product in the shopping cart. | APP-05 |
| `application-testing/app-05-order-confirmation.png` | Shows successful checkout and order confirmation. | APP-05 |
## 2. CI/CD and Deployment Workflow
| Evidence file | Purpose | Assessment coverage |
|---|---|---|
| `deployment/ci-cd-deployment-success-terminal.png` | Terminal evidence of the successful deployment workflow. | CI/CD |
| `deployment/ci-cd-deployment-success-github.png` | GitHub Actions browser evidence showing successful workflow execution. | CI/CD |
Deployment details:

- Workflow: Online Boutique Deployment
- Branch: `main`
- Run ID: `51127905775`
- Commit: `99ebaf7f1f7fe8d36a380224c5005f7a3768b926`

## 3. Kubernetes Evidence
| Evidence file | Purpose | Assessment coverage |
|---|---|---|
| `kubernetes/app-02-load-balancer-controller-pod-identity.png` | Shows AWS Load Balancer Controller and Pod Identity configuration. | APP-02 |
| `kubernetes/bedrock-lbc-installation-check.txt` | Records the Load Balancer Controller installation check. | Kubernetes / APP-02 |
## 4. Infrastructure as Code Evidence
| Evidence file | Purpose | Assessment coverage |
|---|---|---|
| `emulator-apply.txt` | Records Terraform emulator apply output. | Infrastructure as Code |
| `emulator-replan.txt` | Records Terraform emulator replan output. | Infrastructure as Code |
## 5. Security and IAM Evidence
| Evidence file | Purpose | Assessment coverage |
|---|---|---|
| `security/bedrock-github-actions-trust-policy.png` | GitHub Actions IAM trust policy evidence. | Security / CI/CD |
| `security/bedrock-lbc-iam-policy-v1.json` | Load Balancer Controller IAM policy document. | Security / IAM |
| `security/bedrock-lbc-iam-policy-v1.png` | Load Balancer Controller IAM policy evidence. | Security / IAM |
| `security/bedrock-lbc-iam-trust-policy.png` | Load Balancer Controller IAM trust policy evidence. | Security / IAM |
| `security/bedrock-lbc-policy-attachment.png` | Evidence of IAM policy attachment. | Security / IAM |
| `security/eks-pod-identity-association.png` | Evidence of EKS Pod Identity association. | Security / IAM |
## 6. Evidence Management Notes

- Keep one authoritative evidence file per proof point where possible.
- Avoid duplicate screenshots unless they demonstrate a distinct requirement or a meaningful later state.
- Retain the original evidence files and directory structure.
- Verify evidence files exist before final submission.
- Preserve Terraform state and its S3 backend until infrastructure teardown is complete.
