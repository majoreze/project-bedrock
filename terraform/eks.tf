
# Amazon EKS cluster control plane.
resource "aws_eks_cluster" "bedrock" {
  name     = var.cluster_name
  role_arn = aws_iam_role.eks_cluster.arn
  version  = var.kubernetes_version

  # Use the EKS API for cluster authentication.
  access_config {
    authentication_mode                         = "API"
    bootstrap_cluster_creator_admin_permissions = true
  }

  # Enable the required EKS control-plane logs.
  enabled_cluster_log_types = [
    "api",
    "audit",
    "authenticator"
  ]

  upgrade_policy {
    support_type = "STANDARD"
  }

  vpc_config {
    subnet_ids = [
      aws_subnet.public_a.id,
      aws_subnet.public_b.id,
      aws_subnet.private_a.id,
      aws_subnet.private_b.id
    ]

    endpoint_private_access = true
    endpoint_public_access  = true
  }

  tags = {
    Name = var.cluster_name
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster
  ]
}

# Managed EC2 worker nodes for the EKS cluster.
resource "aws_eks_node_group" "bedrock" {
  cluster_name    = aws_eks_cluster.bedrock.name
  node_group_name = var.node_group_name
  node_role_arn   = aws_iam_role.eks_node.arn

  subnet_ids = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]

  instance_types = [var.node_instance_type]
  ami_type       = "AL2023_x86_64_STANDARD"

  scaling_config {
    min_size     = 2
    desired_size = 3
    max_size     = 3
  }

  tags = {
    Name = var.node_group_name
  }

  depends_on = [
    aws_iam_role_policy_attachment.eks_node_worker,
    aws_iam_role_policy_attachment.eks_node_ecr,
    aws_iam_role_policy_attachment.eks_node_cni
  ]
}

# Install the four required EKS managed add-ons.


locals {
  eks_addon_versions = {
    vpc-cni                = "v1.23.3-eksbuild.2"
    coredns                = "v1.14.7-eksbuild.42"
    kube-proxy             = "v1.37.0-eksbuild.45"
    eks-pod-identity-agent = "v1.4.1-eksbuild.3"
  }
}

resource "aws_eks_addon" "bedrock" {
  for_each = local.eks_addon_versions

  cluster_name  = aws_eks_cluster.bedrock.name
  addon_name    = each.key
  addon_version = each.value

  depends_on = [
    aws_eks_cluster.bedrock,
    aws_eks_node_group.bedrock
  ]
}


# Associate the AWS Load Balancer Controller service account
# with its IAM role through EKS Pod Identity.
resource "aws_eks_pod_identity_association" "bedrock_lbc" {
  cluster_name    = aws_eks_cluster.bedrock.name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  role_arn        = aws_iam_role.bedrock_lbc.arn

  depends_on = [
    aws_eks_addon.bedrock["eks-pod-identity-agent"],
    aws_iam_role_policy_attachment.bedrock_lbc
  ]
}

# Allow the bedrock-dev-view IAM user to authenticate with EKS.
resource "aws_eks_access_entry" "bedrock_dev_view" {
  cluster_name  = aws_eks_cluster.bedrock.name
  principal_arn = aws_iam_user.bedrock_dev_view.arn
  type          = "STANDARD"
}

# Grant Kubernetes read-only access to the developer.
resource "aws_eks_access_policy_association" "bedrock_dev_view" {
  cluster_name  = aws_eks_cluster.bedrock.name
  principal_arn = aws_iam_user.bedrock_dev_view.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.bedrock_dev_view
  ]
}

# Allow GitHub Actions to administer the EKS cluster.
resource "aws_eks_access_entry" "bedrock_github_actions" {
  cluster_name  = aws_eks_cluster.bedrock.name
  principal_arn = aws_iam_role.bedrock_github_actions.arn
  type          = "STANDARD"
}

# Associate the EKS cluster-admin policy with GitHub Actions.
resource "aws_eks_access_policy_association" "bedrock_github_actions" {
  cluster_name  = aws_eks_cluster.bedrock.name
  principal_arn = aws_iam_role.bedrock_github_actions.arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [
    aws_eks_access_entry.bedrock_github_actions,
    aws_iam_role_policy_attachment.bedrock_github_actions
  ]
}
