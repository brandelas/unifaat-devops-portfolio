# Evidências pendentes — Aula 10

Guardar aqui apenas capturas reais, feitas depois de executar cada etapa. Não fabricar imagens nem apresentar validação local como execução no GitHub Actions ou na AWS.

| Arquivo | O que deve aparecer |
|---|---|
| `plan-pr-comment.png` | Comentário do `terraform-plan.yml` em um PR que altera `aula-10/terraform/` |
| `apply-success.png` | Execução verde do `terraform-apply.yml` após o merge, com os outputs |
| `cd-pipeline-green.png` | `cd.yml` com lint → test → build-push → deploy verdes |
| `health-check-pass.png` | Log do step "Health check pos-deploy" com `Health check OK (HTTP 200)` |

Antes de capturar, confira que nenhum print mostra credenciais, o conteúdo dos secrets, a chave SSH ou o Account ID completo.
