# Architecture

## Goal

Evolve the medium-throughput fintech platform from the ECS baseline to **Kubernetes on Alibaba Cloud ACK Managed Pro**, while keeping the data/security foundation stable for a smooth migration.

## Selected decisions

| Decision | Choice | Rationale |
|---|---|---|
| Kubernetes | ACK Managed Pro | Managed control plane, stronger SLA/governance for fintech; minimizes node/control-plane ops |
| Infra boundary | Shared-foundation reuse | Keep VPC/RDS/Redis/Kafka/OSS/KMS/observability modules; replace only compute/delivery |
| Config | Kustomize + Konfigure layers | Konfigure renders env/app config; Kustomize owns declarative manifests/overlays |
| Ingress | ALB Ingress Controller | Preserves ALB/HTTPS/health-check model; enables parallel ECS->ACK cutover |
| Backend | Go container image | Same app, packaged as container; unchanged `/healthz` `/readyz` contract |

## Migration map (non-changes first)

```mermaid
flowchart LR
    subgraph Keep[Reused / minimal change]
      N[network]
      S[security]
      D1[RDS]
      D2[Redis]
      D3[Kafka]
      D4[OSS]
      D5[KMS]
      O[observability]
      A[Go app + health endpoints]
    end
    subgraph Replace[Compute/delivery swap]
      E[ECS ASG + static ALB] --> K[ACK Managed Pro + node pool]
      U[user_data env wiring] --> C[Konfigure + Kustomize ConfigMap/Secret refs]
      T[ALB server group attachment] --> I[ALB Ingress Controller]
    end
    Keep --> Replace
```

## High-level component diagram

```mermaid
flowchart TB
    U[Clients / Partners] --> ALB[ALB\nmanaged by ALB Ingress Controller]

    subgraph VPC[VPC 10.20.0.0/16]
      subgraph AZA[AZ A]
        PUBA[Public vSwitch]
        APPA[App/Node vSwitch]
        DATAA[Data vSwitch]
      end
      subgraph AZB[AZ B]
        PUBB[Public vSwitch]
        APPB[App/Node vSwitch]
        DATAB[Data vSwitch]
      end

      subgraph ACK[ACK Managed Pro]
        NP[Managed Node Pool]
        POD[fintech-api Pods]
        SVC[ClusterIP Service]
        ING[Ingress / AlbConfig]
      end

      subgraph DATA[Private Data Tier - unchanged]
        RDS[(RDS PostgreSQL\nPrimary/Standby)]
        REDIS[(Redis HA)]
        KAFKA[(Aliyun Kafka)]
        OSS[(OSS SSE-KMS)]
      end

      KMS[KMS]
      LOG[Log Service / CloudMonitor]
    end

    ALB --> SVC --> POD
    POD --> RDS
    POD --> REDIS
    POD --> KAFKA
    POD --> OSS
    RDS --> KMS
    OSS --> KMS
    POD --> LOG
```

## Config and delivery flow

```mermaid
flowchart LR
    KD[konfigure/defaults + envs] --> R[render-konfigure.py]
    R --> G[k8s/overlays/<env>/generated/*]
    G --> K[kustomize build]
    B[k8s/base + overlay patches] --> K
    K --> AP[kubectl apply / GitOps]
    AP --> ACK[ACK cluster]
```

## Request flow

```mermaid
sequenceDiagram
    autonumber
    participant C as Client
    participant A as ALB (Ingress Controller)
    participant S as K8s Service
    participant P as fintech-api Pod
    participant R as Redis
    participant D as PostgreSQL
    participant K as Kafka

    C->>A: HTTPS request + Idempotency-Key
    A->>S: Route by Ingress
    S->>P: Forward to healthy pod
    P->>R: Idempotency/rate-limit check
    alt Duplicate
        P-->>C: Stored response
    else New
        P->>D: TX: business state + outbox
        P->>K: Async publish/drain outbox
        P-->>C: 200/201
    end
```

## Advantages

- **Smooth migration**: data plane and most Terraform modules unchanged.
- **Operational model upgrade**: rolling deployments, HPA/PDB, self-healing pods.
- **Declarative delivery**: Kustomize overlays + Konfigure-generated config give auditable env diffs.
- **ALB continuity**: ALB Ingress Controller keeps familiar edge/L7 model.

## Tradeoffs

- **More moving parts**: Kubernetes, ingress controller, config rendering, cluster addons.
- **Addon/version sensitivity**: ACK addon and Kubernetes version compatibility must be validated per region.
- **Secret/config discipline**: Konfigure values must not contain plaintext production secrets; use External Secrets/KMS.
- **Dual-run complexity**: blue/green cutover is safer but temporarily costs more.
