
# Security group for the ElastiCache Redis cluster.
resource "aws_security_group" "redis" {
  name        = "bedrock-cache-sg"
  description = "Allow Redis access within the project VPC"
  vpc_id      = aws_vpc.bedrock.id

  ingress {
    description = "Redis access from the project VPC"
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "bedrock-cache-sg"
  }
}

# Private subnet group for ElastiCache.
resource "aws_elasticache_subnet_group" "redis" {
  name        = "bedrock-cache-subnets"
  description = "Private subnets for Project Bedrock Redis"

  subnet_ids = [
    aws_subnet.private_a.id,
    aws_subnet.private_b.id
  ]

  tags = {
    Name = "bedrock-cache-subnets"
  }
}

# Redis cluster for the Online Boutique cart service.
resource "aws_elasticache_cluster" "redis" {
  cluster_id                 = "bedrock-cart-redis"
  engine                     = "redis"
  node_type                  = "cache.t4g.micro"
  num_cache_nodes            = 1
  transit_encryption_enabled = false

  subnet_group_name  = aws_elasticache_subnet_group.redis.name
  security_group_ids = [aws_security_group.redis.id]

  tags = {
    Name = "bedrock-cart-redis"
  }
}
