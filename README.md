# ecs-demo-infra

Repositorio de infraestructura. Contiene todo el Terraform para desplegar la plataforma AWS.

> El codigo de la aplicacion vive en el repo [magobit2026-code](https://github.com/ccarop/magobit2026-code).

## Arquitectura

```
Internet
   │
   ▼
[ALB]  ← subnets publicas (AZ-a, AZ-b)
   │
   ▼
[ECS Fargate Tasks]  ← subnets privadas (AZ-a, AZ-b)
   │
   ├── [ECR]  ← imagenes Docker (pusheadas por ecs-demo-app)
   ├── [CloudWatch Logs]
   └── [NAT Gateway]  ← acceso saliente a internet
```

## Estructura

```
ecs-demo-infra/
├── terraform/
│   ├── main.tf             # Provider y backend
│   ├── variables.tf        # Variables de entrada
│   ├── outputs.tf          # Valores de salida (ARNs, URLs, nombres)
│   ├── terraform.tfvars    # Valores concretos (NO subir a git)
│   ├── vpc.tf              # VPC, subnets, IGW, NAT, rutas
│   ├── security_groups.tf  # Reglas de firewall
│   ├── ecr.tf              # Registro de imagenes Docker
│   ├── iam.tf              # Roles para ECS y GitHub Actions (OIDC)
│   ├── alb.tf              # Load Balancer y Target Group
│   └── ecs.tf              # Cluster, Task Definition, Service
└── .github/workflows/
    ├── terraform-plan.yml  # Plan comentado en cada PR
    └── terraform-apply.yml # Apply automatico al mergear a main
```

## Pipelines

### `terraform-plan.yml`
Se ejecuta en cada Pull Request que toca archivos de `terraform/`.
- Corre `fmt`, `validate` y `plan`
- Publica el resultado del plan como comentario en el PR
- Borra comentarios anteriores para no acumular

### `terraform-apply.yml`
Se ejecuta al hacer merge a `main`.
- Requiere aprobacion del environment `infrastructure` (configurar en GitHub)
- Corre `plan` + `apply`
- Muestra los outputs en el resumen del workflow

## Primeros pasos

### 1. Configurar el backend de estado remoto (recomendado)

```bash
# Crear bucket S3 para el estado
aws s3api create-bucket \
  --bucket ecs-demo-terraform-state \
  --region us-east-1

# Habilitar versionado
aws s3api put-bucket-versioning \
  --bucket ecs-demo-terraform-state \
  --versioning-configuration Status=Enabled

# Crear tabla DynamoDB para locks
aws dynamodb create-table \
  --table-name ecs-demo-terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

Luego descomentar el bloque `backend "s3"` en `terraform/main.tf`.

### 2. Actualizar `terraform.tfvars`

```hcl
github_app_repo   = "TU_USUARIO/ecs-demo-app"
github_infra_repo = "TU_USUARIO/ecs-demo-infra"
```

### 3. Primer apply manual

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 4. Configurar secrets en GitHub

Tras el apply, Terraform muestra los valores necesarios. Configurar en ambos repos:

**En `magobit2026-iac`** → Settings → Secrets → Actions:
| Secret | Valor |
|--------|-------|
| `AWS_ROLE_ARN` | ARN del rol `ecs-demo-dev-github-actions-role` |

**En `magobit2026-code`** → Settings → Secrets → Actions:
| Secret | Valor |
|--------|-------|
| `AWS_ROLE_ARN` | ARN del rol `ecs-demo-dev-github-actions-role` |
| `ECR_REPOSITORY` | Nombre del repo ECR (output: `ecr_repository_name`) |
| `ECS_CLUSTER` | Nombre del cluster (output: `ecs_cluster_name`) |
| `ECS_SERVICE` | Nombre del servicio (output: `ecs_service_name`) |
| `CONTAINER_NAME` | Nombre del contenedor (output: `container_name`) |

### 5. Configurar el environment `infrastructure` en GitHub

Ir a **Settings → Environments → New environment** → nombre: `infrastructure`
- Agregar reviewers requeridos para aprobar el apply

## Limpieza

```bash
cd terraform
terraform destroy
```

## Preguntas para reflexionar

1. ¿Por que separar el repo de app del de infra? ¿Que problemas resuelve?
2. ¿Que ventaja tiene el `lifecycle { ignore_changes = [task_definition] }` en el servicio ECS?
3. ¿Por que el rol IAM de GitHub Actions permite acceso desde ambos repos?
4. ¿Que pasaria si el pipeline de app falla a mitad del deploy?
5. ¿Como agregarias un ambiente `staging` sin duplicar todo el codigo Terraform?
