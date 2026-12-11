variable "project" {
  description = "Project name used for resource naming."
  type        = string
  default     = "fintech"
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "region" {
  description = "Aliyun region."
  type        = string
  default     = "cn-hangzhou"
}

variable "availability_zones" {
  description = "Two availability zones for Multi-AZ deployment."
  type        = list(string)
  default     = ["cn-hangzhou-h", "cn-hangzhou-i"]

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Provide exactly two availability zones for the Multi-AZ reference."
  }
}

variable "vpc_cidr" {
  description = "VPC CIDR block."
  type        = string
  default     = "10.20.0.0/16"
}

variable "public_cidrs" {
  description = "Public subnet CIDRs, one per AZ."
  type        = list(string)
  default     = ["10.20.0.0/24", "10.20.1.0/24"]
}

variable "app_cidrs" {
  description = "Application/node subnet CIDRs, one per AZ."
  type        = list(string)
  default     = ["10.20.10.0/24", "10.20.11.0/24"]
}

variable "data_cidrs" {
  description = "Data subnet CIDRs, one per AZ."
  type        = list(string)
  default     = ["10.20.20.0/24", "10.20.21.0/24"]
}

variable "kubernetes_version" {
  description = "ACK Kubernetes version. Validate per region."
  type        = string
  default     = "1.32.1-aliyun.1"
}

variable "ack_cluster_spec" {
  description = "ACK managed cluster spec (Pro recommended for fintech)."
  type        = string
  default     = "ack.pro.small"
}

variable "ack_node_instance_types" {
  description = "ACK managed node pool instance types."
  type        = list(string)
  default     = ["ecs.g7.large"]
}

variable "ack_node_min_size" {
  description = "Minimum nodes in managed node pool."
  type        = number
  default     = 2
}

variable "ack_node_max_size" {
  description = "Maximum nodes in managed node pool."
  type        = number
  default     = 6
}

variable "ack_node_desired_size" {
  description = "Desired nodes in managed node pool."
  type        = number
  default     = 2
}

variable "db_instance_class" {
  description = "RDS PostgreSQL instance class."
  type        = string
  default     = "pg.n4.2c.2m"
}

variable "db_name" {
  description = "Application database name."
  type        = string
  default     = "fintech"
}

variable "db_username" {
  description = "RDS master username. Provide via tfvars or secret injection."
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "RDS master password. Provide via secure secret injection, not VCS."
  type        = string
  sensitive   = true
}

variable "redis_instance_class" {
  description = "Redis instance class."
  type        = string
  default     = "redis.master.mid.default"
}

variable "kafka_spec_type" {
  description = "Aliyun Kafka instance spec type (e.g. professional). Validate against region."
  type        = string
  default     = "professional"
}

variable "kafka_disk_size" {
  description = "Kafka disk size in GB."
  type        = number
  default     = 500
}

variable "allowed_admin_cidrs" {
  description = "CIDRs allowed for administrative access (SSH/bastion). Keep tight."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Additional resource tags."
  type        = map(string)
  default     = {}
}
