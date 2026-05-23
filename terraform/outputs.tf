output "alb_dns_name" {
  description = "URL publica de la aplicacion via el ALB"
  value       = "http://${aws_lb.main.dns_name}"
}

output "ecr_repository_url" {
  description = "URL del repositorio ECR (usar en el repo ecs-demo-app)"
  value       = aws_ecr_repository.app.repository_url
}

output "ecr_repository_name" {
  description = "Nombre del repositorio ECR (secret ECR_REPOSITORY en ecs-demo-app)"
  value       = aws_ecr_repository.app.name
}

output "ecs_cluster_name" {
  description = "Nombre del cluster ECS (secret ECS_CLUSTER en ecs-demo-app)"
  value       = aws_ecs_cluster.main.name
}

output "ecs_service_name" {
  description = "Nombre del servicio ECS (secret ECS_SERVICE en ecs-demo-app)"
  value       = aws_ecs_service.app.name
}

output "container_name" {
  description = "Nombre del contenedor en la task definition (secret CONTAINER_NAME en ecs-demo-app)"
  value       = "${var.project_name}-app"
}

output "github_actions_role_arn" {
  description = "ARN del rol IAM para GitHub Actions (secret AWS_ROLE_ARN en ambos repos)"
  value       = aws_iam_role.github_actions.arn
}

output "vpc_id" {
  description = "ID de la VPC"
  value       = aws_vpc.main.id
}

# Instrucciones post-apply
output "next_steps" {
  description = "Pasos a seguir despues del apply"
  value       = <<-EOT

    ============================================================
    PROXIMOS PASOS - Configurar secrets en magobit2026-code
    ============================================================
    Ir a: https://github.com/ccarop/magobit2026-code/settings/secrets/actions

    Agregar los siguientes secrets:
      AWS_ROLE_ARN    = ${aws_iam_role.github_actions.arn}
      ECR_REPOSITORY  = ${aws_ecr_repository.app.name}
      ECS_CLUSTER     = ${aws_ecs_cluster.main.name}
      ECS_SERVICE     = ${aws_ecs_service.app.name}
      CONTAINER_NAME  = ${var.project_name}-app

    URL de la aplicacion (disponible tras el primer deploy):
      http://${aws_lb.main.dns_name}
    ============================================================
  EOT
}
