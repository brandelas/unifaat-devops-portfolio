# Evidências — Aula 09

Capturas reais, feitas em 30/11/2026.

| Arquivo | Evidência |
|---|---|
| `ecr-console.png` | Repositório `technova-api` no console do Amazon ECR (`us-east-1`) com as tags `sha-f5121b9`, `latest`, `1.0.0`, `1.0` e `1` |
| `ecr-push-ok.png` | Fim da execução do `ecr-push.sh` listando as cinco tags publicadas |
| `ai-review-comment.png` | Comentário do AI Review no PR #4 (0 CRITICAL, 3 WARNING) e checks aprovados |
| `quality-gate-block.png` | PR #5 de demonstração bloqueado por um CRITICAL (`eval` com valor fictício); fechado sem merge |

O workflow manual de publicação no ECR pelo GitHub Actions não foi executado; a publicação foi feita pelo script local, que é o fluxo principal do laboratório.
