output "vpc_id" {
  description = "ID da VPC do ambiente de deploy."
  value       = aws_vpc.main.id
}

output "ec2_instance_id" {
  description = "ID da instancia EC2 que recebe os deploys."
  value       = aws_instance.api.id
}

output "ec2_public_ip" {
  description = "IP publico da EC2. Usar no secret EC2_HOST do GitHub."
  value       = aws_instance.api.public_ip
}

output "api_health_url" {
  description = "URL do health check verificado pelo pipeline CD."
  value       = "http://${aws_instance.api.public_ip}:${var.app_port}/health"
}

output "ssh_user" {
  description = "Usuario SSH da AMI Amazon Linux 2023. Usar no secret EC2_USERNAME."
  value       = "ec2-user"
}
