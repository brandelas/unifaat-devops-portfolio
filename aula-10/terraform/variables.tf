variable "region" {
  description = "Regiao AWS do Learner Lab."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefixo usado nos nomes e tags dos recursos."
  type        = string
  default     = "technova-aula10"
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC do ambiente de deploy."
  type        = string
  default     = "10.10.0.0/16"
}

variable "public_subnet_cidr" {
  description = "Bloco CIDR da subnet publica onde fica a EC2."
  type        = string
  default     = "10.10.1.0/24"
}

variable "instance_type" {
  description = "Tipo da instancia EC2 (Free Tier / Learner Lab)."
  type        = string
  default     = "t3.micro"
}

variable "instance_profile_name" {
  description = "Instance profile pre-existente no Learner Lab (LabRole). Permite que a EC2 use a AWS CLI sem chaves fixas."
  type        = string
  default     = "LabInstanceProfile"
}

variable "ec2_public_key" {
  description = "Chave publica SSH (conteudo do .pub) usada pelo deploy via appleboy/ssh-action."
  type        = string
}

variable "ssh_allowed_cidrs" {
  description = "Origens permitidas na porta 22. O deploy parte dos runners do GitHub Actions, que usam IPs variaveis; por isso o padrao do lab e 0.0.0.0/0."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "app_port" {
  description = "Porta publicada pelo container technova-api."
  type        = number
  default     = 3000
}
