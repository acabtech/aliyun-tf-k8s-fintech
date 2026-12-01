locals {
  name_prefix = "${var.project}-${var.environment}"
  common_tags = merge({
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
    Stack       = "fintech-ack-baseline"
  }, var.tags)
}

module "network" {
  source = "../../modules/network"

  name_prefix        = local.name_prefix
  vpc_cidr           = var.vpc_cidr
  availability_zones = var.availability_zones
  public_cidrs       = var.public_cidrs
  app_cidrs          = var.app_cidrs
  data_cidrs         = var.data_cidrs
  tags               = local.common_tags
}

module "security" {
  source = "../../modules/security"

  name_prefix         = local.name_prefix
  vpc_id              = module.network.vpc_id
  allowed_admin_cidrs = var.allowed_admin_cidrs
  app_port            = 8080
  tags                = local.common_tags
}

module "kms" {
  source = "../../modules/kms"

  name_prefix = local.name_prefix
  tags        = local.common_tags
}

module "oss" {
  source = "../../modules/oss"

  name_prefix = local.name_prefix
  kms_key_id  = module.kms.kms_key_id
  tags        = local.common_tags
}

module "rds" {
  source = "../../modules/rds"

  name_prefix           = local.name_prefix
  vpc_id                = module.network.vpc_id
  vswitch_ids           = module.network.data_vswitch_ids
  security_group_id     = module.security.data_security_group_id
  availability_zones    = var.availability_zones
  instance_class        = var.db_instance_class
  db_name               = var.db_name
  db_username           = var.db_username
  db_password           = var.db_password
  allowed_ingress_cidrs = var.app_cidrs
  kms_key_id            = module.kms.kms_key_id
  tags                  = local.common_tags
}

module "redis" {
  source = "../../modules/redis"

  name_prefix           = local.name_prefix
  vpc_id                = module.network.vpc_id
  vswitch_id            = module.network.data_vswitch_ids[0]
  security_group_id     = module.security.data_security_group_id
  instance_class        = var.redis_instance_class
  primary_zone_id       = var.availability_zones[0]
  secondary_zone_id     = var.availability_zones[1]
  allowed_ingress_cidrs = var.app_cidrs
  kms_key_id            = module.kms.kms_key_id
  tags                  = local.common_tags
}

module "kafka" {
  source = "../../modules/kafka"

  name_prefix       = local.name_prefix
  vpc_id            = module.network.vpc_id
  vswitch_id        = module.network.data_vswitch_ids[0]
  security_group_id = module.security.data_security_group_id
  instance_type     = var.kafka_instance_type
  disk_size         = var.kafka_disk_size
  tags              = local.common_tags
}

module "ack" {
  source = "../../modules/ack"

  name_prefix         = local.name_prefix
  vpc_id              = module.network.vpc_id
  vswitch_ids         = module.network.app_vswitch_ids
  pod_vswitch_ids     = module.network.app_vswitch_ids
  security_group_id   = module.security.app_security_group_id
  kubernetes_version  = var.kubernetes_version
  cluster_spec        = var.ack_cluster_spec
  node_instance_types = var.ack_node_instance_types
  node_desired_size   = var.ack_node_desired_size
  node_min_size       = var.ack_node_min_size
  node_max_size       = var.ack_node_max_size
  app_port            = 8080
  tags                = local.common_tags
}

module "observability" {
  source = "../../modules/observability"

  name_prefix = local.name_prefix
  tags        = local.common_tags
}
