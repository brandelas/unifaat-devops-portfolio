#!/bin/bash
# cloud-init executa este arquivo como root no primeiro boot da EC2.
# Prepara o host para o deploy Recreate do pipeline CD: Docker + AWS CLI.
# A AWS CLI v2 ja vem instalada no Amazon Linux 2023.
exec > >(tee -a /var/log/technova-setup.log) 2>&1
set -euo pipefail

dnf update -y
dnf install -y docker
systemctl enable --now docker
usermod -aG docker ec2-user

docker --version
aws --version
echo "Host pronto para receber deploys da technova-api."
