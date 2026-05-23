terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend S3 para estado remoto
  # Crear el bucket y la tabla DynamoDB antes de descomentar esto
  # backend "s3" {
  #   bucket         = "ecs-demo-terraform-state"
  #   key            = "ecs-demo/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "ecs-demo-terraform-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Repo        = "ecs-demo-infra"
    }
  }
}
