
# Create a Secrets Manager secret for the Redis connection.
resource "aws_secretsmanager_secret" "redis" {
  name        = "project-bedrock/cart-redis"
  description = "Redis connection details for the Online Boutique cart service"

  tags = {
    Name = "project-bedrock-cart-redis"
  }
}

# Store the Redis endpoint and port in the secret.
resource "aws_secretsmanager_secret_version" "redis" {
  secret_id = aws_secretsmanager_secret.redis.id

  secret_string = "${aws_elasticache_cluster.redis.cache_nodes[0].address}:6379"
}
