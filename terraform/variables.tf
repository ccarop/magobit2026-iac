variable "aws_region" {
  description = "Region de AWS donde se desplegara la infraestructura"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nombre del proyecto (usado para nombrar recursos)"
  type        = string
  default     = "ecs-demo"
}

variable "environment" {
  description = "Ambiente de despliegue (dev, staging, prod)"
  type        = string
  default     = "dev"

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "El ambiente debe ser dev, staging o prod."
  }
}

variable "vpc_cidr" {
  description = "CIDR block para la VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zones" {
  description = "Zonas de disponibilidad a usar"
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "app_port" {
  description = "Puerto en el que corre la aplicacion"
  type        = number
  default     = 3000
}

variable "app_cpu" {
  description = "CPU para la tarea ECS (unidades Fargate: 256 = 0.25 vCPU)"
  type        = number
  default     = 256
}

variable "app_memory" {
  description = "Memoria para la tarea ECS (en MB)"
  type        = number
  default     = 512
}

variable "app_desired_count" {
  description = "Numero de tareas ECS a correr"
  type        = number
  default     = 2
}

variable "app_image_tag" {
  description = "Tag de la imagen Docker inicial (el pipeline de app lo actualiza despues)"
  type        = string
  default     = "latest"
}

# IMPORTANTE: reemplazar con tu usuario/org y nombre de los repos
variable "github_app_repo" {
  description = "Repositorio GitHub de la app en formato 'usuario/repo'"
  type        = string
  default     = "ccarop/magobit2026-code"
}

variable "github_infra_repo" {
  description = "Repositorio GitHub de infra en formato 'usuario/repo'"
  type        = string
  default     = "ccarop/magobit2026-iac"
}
