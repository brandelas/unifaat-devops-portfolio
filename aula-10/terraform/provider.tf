terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Backend remoto (Aula 05): S3 + DynamoDB lock.
  # Configuracao parcial: bucket e tabela de lock sao informados no
  # `terraform init -backend-config=...` (localmente via backend.config,
  # no GitHub Actions via variaveis TF_STATE_BUCKET e TF_LOCK_TABLE).
  # Sem state remoto, cada apply no CI comecaria de um state vazio e
  # tentaria recriar toda a infraestrutura.
  backend "s3" {
    key     = "aula-10/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

# Credenciais vem do ambiente (Learner Lab: AWS_ACCESS_KEY_ID,
# AWS_SECRET_ACCESS_KEY e AWS_SESSION_TOKEN), nunca do codigo.
provider "aws" {
  region = var.region

  default_tags {
    tags = local.common_tags
  }
}
