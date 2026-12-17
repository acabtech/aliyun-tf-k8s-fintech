resource "alicloud_kvstore_instance" "this" {
  db_instance_name  = "${var.name_prefix}-redis"
  instance_class    = var.instance_class
  instance_type     = "Redis"
  engine_version    = "7.0"
  vswitch_id        = var.vswitch_id
  security_group_id = var.security_group_id
  zone_id           = var.primary_zone_id
  secondary_zone_id = var.secondary_zone_id # Multi-AZ HA replica placement.
  payment_type      = "PostPaid"
  password          = null                      # Prefer secret injection patterns; set if required by your policy.
  security_ips      = var.allowed_ingress_cidrs # Empty whitelist defaults to loopback and would block app access.
  tags              = var.tags

  # For production, configure backup policy, whitelist via private IP/security group, and auth.
  # No ssl_enable here: the provider only supports SSL on Redis 2.8/4.0/5.0 per
  # alicloud_kvstore_instance docs, so enabling it on this 7.0 instance fails apply.
  # Note: alicloud_kvstore_instance in this provider version exposes no CMK/TDE argument; validate
  # provider schema before assuming at-rest encryption is wired for Redis.
}
