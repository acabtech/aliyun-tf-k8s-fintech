# Terraform

## Layout

```text
terraform/
├── envs/prod/                # Foundation + ACK environment
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── versions.tf
│   └── terraform.tfvars.example
└── modules/
    ├── network/              # Reused: VPC, vSwitches, NAT
    ├── security/             # Reused: SGs (app SG used by ACK nodes)
    ├── rds/                  # Reused: PostgreSQL
    ├── redis/                # Reused: Redis HA
    ├── kafka/                # Reused: Aliyun Kafka
    ├── oss/                  # Reused: OSS SSE-KMS
    ├── kms/                  # Reused: KMS CMK/alias
    ├── observability/        # Reused: log placeholders
    └── ack/                  # New: ACK Managed Pro + node pool + addons
```

## Migration boundary

```mermaid
flowchart TD
    subgraph Reused[Reused foundation modules]
      N[network] --> S[security]
      N --> RDS[rds]
      N --> REDIS[redis]
      N --> KAFKA[kafka]
      KMS[kms] --> OSS[oss]
      KMS --> RDS
      KMS --> REDIS
      OBS[observability]
    end
    subgraph New[New compute module]
      N --> ACK[ack]
      S --> ACK
    end
```

## Key ACK inputs

| Variable | Purpose |
|---|---|
| `kubernetes_version` | ACK version; validate per region |
| `ack_cluster_spec` | `ack.pro.small` recommended for fintech |
| `ack_node_instance_types` | Node pool instance types |
| `ack_node_desired_size/min/max` | Managed node pool scaling |

## Outputs

| Output | Description |
|---|---|
| `ack_cluster_id` | ACK cluster ID |
| `ack_cluster_name` | ACK cluster name |
| `rds_connection_string` | Sensitive RDS endpoint |
| `redis_connection_string` | Sensitive Redis endpoint |
| `kafka_bootstrap_servers` | Kafka endpoint |
| `oss_bucket_name` | OSS bucket |

## Validation

```bash
terraform fmt -recursive -check
terraform init -backend=false
terraform validate
terraform plan
```

> The ACK module uses Aliyun CS resources/addons; run plan/apply validation in a real region/account to confirm version, addon names, and quota availability.
