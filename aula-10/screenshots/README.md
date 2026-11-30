# Evidências — Aula 10

Capturas reais, feitas em 30/11/2026 no AWS Academy Learner Lab (`us-east-1`).

| Arquivo | Evidência |
|---|---|
| `plan-pr-comment.png` | Comentário do `terraform-plan.yml` no PR #7: fmt, validate e plan com sucesso; todos os checks aprovados |
| `apply-success.png` | Step "Outputs" do `terraform-apply.yml` após o merge do PR #7 (IP público, ID da instância e VPC) |
| `cd-pipeline-green.png` | `cd.yml` após o merge do PR #8: ESLint → Jest → build/push no ECR → deploy, com status Success |
| `health-check-pass.png` | Step "Health check pos-deploy": `Health check OK (HTTP 200)` e resposta `{"status":"ok"}` |

O rollback (`docs/runbook-rollback.md`) não foi executado. A infraestrutura foi criada apenas para a validação e deve ser removida com `terraform destroy` ao fim da sessão.
