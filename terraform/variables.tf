variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "use_emulator" {
  type    = bool
  default = false
}

variable "cluster_name" {
  description = "Name of the Amazon EKS cluster"
  type        = string
  default     = "project-bedrock-cluster"
}

variable "kubernetes_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.37"
}

variable "node_group_name" {
  description = "Name of the EKS managed node group"
  type        = string
  default     = "bedrock-nodes"
}

variable "node_instance_type" {
  description = "EC2 instance type for EKS worker nodes"
  type        = string
  default     = "t3.medium"
}
