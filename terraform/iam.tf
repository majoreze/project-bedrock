# IAM role assumed by the Amazon EKS control plane.
resource "aws_iam_role" "eks_cluster" {
  name = "project-bedrock-eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "eks.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "project-bedrock-eks-cluster-role"
  }
}

# Attach the AWS-managed EKS cluster policy.
resource "aws_iam_role_policy_attachment" "eks_cluster" {
  role       = aws_iam_role.eks_cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

# IAM role assumed by the EC2 worker nodes.
resource "aws_iam_role" "eks_node" {
  name = "project-bedrock-eks-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }

        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "project-bedrock-eks-node-role"
  }
}

# Allows worker nodes to connect to the EKS cluster.
resource "aws_iam_role_policy_attachment" "eks_node_worker" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

# Allows worker nodes to retrieve container images from ECR.
resource "aws_iam_role_policy_attachment" "eks_node_ecr" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# Allows the VPC CNI plugin to manage pod networking.
resource "aws_iam_role_policy_attachment" "eks_node_cni" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}


# IAM role assumed by the AWS Load Balancer Controller through EKS Pod Identity.
resource "aws_iam_role" "bedrock_lbc" {
  name = "bedrock-lbc"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Service = "pods.eks.amazonaws.com"
        }

        Action = [
          "sts:AssumeRole",
          "sts:TagSession"
        ]
      }
    ]
  })

  tags = {
    Name = "bedrock-lbc"
  }
}


# IAM permissions policy for the AWS Load Balancer Controller.
resource "aws_iam_policy" "bedrock_lbc" {
  name        = "bedrock-lbc-policy"
  description = "Permissions required by the AWS Load Balancer Controller"

  policy = file("${path.module}/lbc-iam-policy.json")
}

# Attach the controller permissions to its IAM role.
resource "aws_iam_role_policy_attachment" "bedrock_lbc" {
  role       = aws_iam_role.bedrock_lbc.name
  policy_arn = aws_iam_policy.bedrock_lbc.arn
}


# IAM user for read-only developer access.
resource "aws_iam_user" "bedrock_dev_view" {
  name = "bedrock-dev-view"

  tags = {
    Name = "bedrock-dev-view"
  }
}

# Grant the developer AWS-managed read-only permissions.
resource "aws_iam_user_policy_attachment" "bedrock_dev_view" {
  user       = aws_iam_user.bedrock_dev_view.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}


# GitHub Actions OIDC identity provider.
resource "aws_iam_openid_connect_provider" "github" {
  url = "https://token.actions.githubusercontent.com"

  client_id_list = [
    "sts.amazonaws.com"
  ]

  tags = {
    Name = "github-actions-oidc"
  }
}

# IAM role assumed by GitHub Actions through OIDC.
resource "aws_iam_role" "bedrock_github_actions" {
  name = "bedrock-github-actions"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Principal = {
          Federated = aws_iam_openid_connect_provider.github.arn
        }

        Action = "sts:AssumeRoleWithWebIdentity"

        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }

          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:majoreze@79364661/project-bedrock@1503158311:*"
          }

        }
      }
    ]
  })

  tags = {
    Name = "bedrock-github-actions"
  }
}

# Allow GitHub Actions to manage the assessment infrastructure.
resource "aws_iam_role_policy_attachment" "bedrock_github_actions" {
  role       = aws_iam_role.bedrock_github_actions.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
