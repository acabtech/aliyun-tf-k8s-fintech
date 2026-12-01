output "cluster_id" {
  description = "ACK cluster ID."
  value       = alicloud_cs_managed_kubernetes.this.id
}

output "cluster_name" {
  description = "ACK cluster name."
  value       = alicloud_cs_managed_kubernetes.this.name
}

output "api_server_intranet" {
  description = "Intranet API server endpoint."
  value       = try(alicloud_cs_managed_kubernetes.this.connections[0].api_server_intranet, null)
  sensitive   = true
}

output "node_pool_id" {
  description = "Managed node pool ID."
  value       = alicloud_cs_kubernetes_node_pool.app.node_pool_id
}
