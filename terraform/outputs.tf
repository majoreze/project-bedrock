output "region" {
  description = "AWS region hosting Project Bedrock."
  value       = var.aws_region
}

output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.bedrock.name
}

output "cluster_endpoint" {
  description = "Endpoint of the EKS cluster."
  value       = aws_eks_cluster.bedrock.endpoint
}

output "vpc_id" {
  description = "ID of the Project Bedrock VPC."
  value       = aws_vpc.bedrock.id
}

output "ecr_repository_prefix" {
  description = "Full ECR registry and repository prefix."
  value       = trimsuffix(aws_ecr_repository.boutique["frontend"].repository_url, "/frontend")
}

output "redis_endpoint" {
  description = "Endpoint of the Redis cluster."
  value       = aws_elasticache_cluster.redis.cache_nodes[0].address
}

output "redis_secret_name" {
  description = "Name of the Redis connection secret."
  value       = aws_secretsmanager_secret.redis.name
}

output "github_actions_role_arn" {
  description = "IAM role assumed by GitHub Actions through OIDC."
  value       = aws_iam_role.bedrock_github_actions.arn
}
