# Aula 10 — Terraform Automatizado (GitOps) e Pipeline CD

Projeto do TF da Aula 10: infraestrutura gerenciada por Pull Request (plan no PR, apply no merge) e deploy contínuo da `technova-api` no Amazon ECR + EC2, no AWS Academy Learner Lab (`us-east-1`).

> **Status:** executado de ponta a ponta em 30/11/2026 no AWS Academy Learner Lab: plan comentado no PR #7, apply após o merge, pipeline CD do PR #8 com deploy na EC2 e health check HTTP 200. Veja "Evidências" no final.

## Estrutura

```
.github/workflows/              # na raiz do portfólio (único local que o GitHub executa)
├── terraform-plan.yml          # PR -> fmt, init, validate, plan -> comentário no PR
├── terraform-apply.yml         # push na main -> init, apply -auto-approve
└── cd.yml                      # lint -> test -> build/push ECR -> deploy SSH -> health check

aula-10/
├── technova-api/               # API da Aula 09 (Dockerfile multi-stage, testes Jest, ESLint)
├── terraform/
│   ├── provider.tf             # provider AWS + backend S3 (partial config)
│   ├── main.tf                 # VPC, subnet pública, IGW, SG, key pair, EC2 AL2023
│   ├── variables.tf
│   ├── outputs.tf
│   ├── user-data.sh            # instala Docker na EC2 (AWS CLI já vem no AL2023)
│   ├── backend.config.example
│   └── terraform.tfvars.example
├── gitops-cd-analise.md        # análise e decisões
├── docs/runbook-rollback.md    # procedimento de rollback
└── screenshots/                # evidências reais da execução
```

O enunciado mostra `aula-10/.github/workflows/` e `aula-10/Dockerfile`. Aqui os workflows ficam em `.github/workflows/` na raiz, porque o GitHub ignora workflows em subpastas. O Dockerfile fica em `aula-10/technova-api/`, que é o contexto de build e a pasta conferida pelo avaliador automático.

## Configuração no GitHub (Settings → Secrets and variables → Actions)

**Secrets**

| Nome | Valor |
|---|---|
| `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN` | Credenciais da sessão do Learner Lab (atualizar a cada sessão) |
| `AWS_ACCOUNT_ID` | Account ID do Lab (monta o URI do ECR na EC2) |
| `EC2_HOST` | `terraform output ec2_public_ip` |
| `EC2_USERNAME` | `ec2-user` (opcional; é o padrão) |
| `EC2_SSH_KEY` | Conteúdo da chave **privada** correspondente a `EC2_PUBLIC_KEY` |

**Variables**

| Nome | Valor |
|---|---|
| `EC2_PUBLIC_KEY` | Conteúdo da chave **pública** (`.pub`) |
| `TF_STATE_BUCKET` | Bucket de state criado na Aula 05 |
| `TF_LOCK_TABLE` | Tabela DynamoDB de lock da Aula 05 |

Crie também o environment `production` (*Settings → Environments*). Adicionar *Required reviewers* transforma o fluxo em Continuous Delivery.

## Como reproduzir

### 1. Validação local (sem custo)

```bash
cd aula-10/terraform
terraform fmt -check -recursive
terraform init -backend=false
terraform validate

cd ../technova-api
npm ci && npm run lint && npm run test:ci
docker build -t technova-api:local .
```

### 2. Primeira infraestrutura (gera custo no Lab)

```bash
ssh-keygen -t ed25519 -f ~/.ssh/technova-aula10 -C "aula10-deploy"
cd aula-10/terraform
cp backend.config.example backend.config      # bucket/tabela da Aula 05
cp terraform.tfvars.example terraform.tfvars  # conteúdo de ~/.ssh/technova-aula10.pub
terraform init -backend-config=backend.config
terraform plan
```

Pelo fluxo GitOps, o `apply` não deve ser rodado à mão: abra um PR com a mudança em `aula-10/terraform/`, revise o plan comentado e faça o merge.

**Recursos e custo estimado:** 1 EC2 `t3.micro` (~US$ 0,0104/h), volume gp3 de 30 GB (~US$ 2,40/mês), IPv4 público (~US$ 0,005/h), VPC/subnet/IGW/SG sem custo, além de armazenamento de imagens no ECR. No Learner Lab o valor é debitado do crédito da turma. Para encerrar: `terraform destroy` (de forma consciente e fora do fluxo automático).

### 3. Deploy contínuo

Depois do apply, cadastre `EC2_HOST` e faça push de uma alteração em `aula-10/technova-api/` na `main`. O `cd.yml` executa lint, testes, build/push no ECR e deploy, e falha se `/health` não responder.

### 4. Rollback

[`docs/runbook-rollback.md`](docs/runbook-rollback.md).

## Evidências

Execução em 30/11/2026 (Learner Lab, `us-east-1`):

| Item | Resultado |
|---|---|
| Validação local | `terraform fmt -check` e `terraform validate` sem erros; `npm run lint` sem erros e 9/9 testes Jest |
| Backend remoto | Bucket S3 versionado e tabela DynamoDB `technova-terraform-locks` recriados via AWS CLI (o Lab havia sido reiniciado) |
| Plan comentado no PR | PR #7: fmt, validate e plan com sucesso — [`plan-pr-comment.png`](screenshots/plan-pr-comment.png) |
| Apply após merge | `Terraform Apply (Aula 10) #1` com sucesso; outputs com IP, instância e VPC — [`apply-success.png`](screenshots/apply-success.png) |
| Pipeline CD | PR #8 mergeado; ESLint → Jest → build/push no ECR → deploy em 1m30s — [`cd-pipeline-green.png`](screenshots/cd-pipeline-green.png) |
| Health check pós-deploy | `Health check OK (HTTP 200)` com `{"status":"ok"}` — [`health-check-pass.png`](screenshots/health-check-pass.png) |
| AI Review nos PRs #7 e #8 | 0 CRITICAL; WARNINGs esperados sobre `0.0.0.0/0` e `console.log` |
| Rollback | Procedimento documentado; **não executado** |

Capturas reais vão em [`screenshots/`](screenshots/README.md).
