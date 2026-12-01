variable "name_prefix" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "vswitch_ids" {
  type = list(string)
}

variable "pod_vswitch_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "service_cidr" {
  type    = string
  default = "172.16.0.0/16"
}

variable "kubernetes_version" {
  type    = string
  default = "1.32.1-aliyun.1"
}

variable "cluster_spec" {
  type    = string
  default = "ack.pro.small"
}

variable "node_instance_types" {
  type    = list(string)
  default = ["ecs.g7.large"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 2
}

variable "node_max_size" {
  type    = number
  default = 6
}

variable "node_system_disk_category" {
  type    = string
  default = "cloud_essd"
}

variable "node_system_disk_size" {
  type    = number
  default = 40
}

variable "app_port" {
  type    = number
  default = 8080
}

variable "tags" {
  type    = map(string)
  default = {}
}
