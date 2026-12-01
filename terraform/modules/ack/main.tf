resource "alicloud_cs_managed_kubernetes" "this" {
  name                = "${var.name_prefix}-ack"
  cluster_spec        = var.cluster_spec
  version             = var.kubernetes_version
  worker_vswitch_ids  = var.vswitch_ids
  pod_vswitch_ids     = var.pod_vswitch_ids
  service_cidr        = var.service_cidr
  new_nat_gateway     = false
  security_group_id   = var.security_group_id
  deletion_protection = true

  # Managed node pool is created separately for clearer lifecycle control.
  # Keep control plane managed; validate addons/versions per region.

  addons {
    name = "terway-eniip"
  }
  addons {
    name = "csi-plugin"
  }
  addons {
    name = "csi-provisioner"
  }
  addons {
    name = "logtail-ds"
    config = jsonencode({
      IngressDashboardEnabled = "true"
    })
  }
  addons {
    name = "alb-ingress-controller"
  }

  maintenance_window {
    enable = false
  }

  tags = var.tags
}

resource "alicloud_cs_kubernetes_node_pool" "app" {
  node_pool_name       = "${var.name_prefix}-app-pool"
  cluster_id           = alicloud_cs_managed_kubernetes.this.id
  vswitch_ids          = var.vswitch_ids
  instance_types       = var.node_instance_types
  desired_size         = var.node_desired_size
  system_disk_category = var.node_system_disk_category
  system_disk_size     = var.node_system_disk_size
  security_group_ids   = [var.security_group_id]

  scaling_config {
    enable   = true
    min_size = var.node_min_size
    max_size = var.node_max_size
  }

  management {
    auto_repair     = true
    auto_upgrade    = false
    max_unavailable = 1
  }

  labels {
    key   = "workload"
    value = "fintech-app"
  }

  tags = var.tags
}
