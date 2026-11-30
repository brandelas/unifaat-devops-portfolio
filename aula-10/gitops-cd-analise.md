# Aula 10 — Análise: Terraform GitOps e Pipeline CD

> **Status de execução:** os workflows, o Terraform e a documentação desta pasta foram escritos e validados **apenas estaticamente** (sintaxe YAML, sintaxe dos scripts, ESLint/sintaxe da API). Até o momento, **nenhum** `terraform plan`/`apply` foi executado no GitHub Actions ou no AWS Academy Learner Lab, e nenhum deploy foi realizado. As evidências reais ficam em `screenshots/` depois da execução.

## 1. Fluxo GitOps: plan no PR, apply no merge

```
branch -> PR (aula-10/terraform/**) -> terraform-plan.yml
          fmt -check -> init (backend S3) -> validate -> plan -> comentário no PR
          revisão humana do plan -> merge na main -> terraform-apply.yml
          init -> apply -auto-approve -> outputs no log
```

- **Plan no PR:** quem revisa vê exatamente o que vai mudar na AWS antes de aprovar. O comentário mostra fmt, validate e plan, e é **atualizado** a cada novo push (um único comentário por PR, identificado por um marcador HTML).
- **Apply no merge:** o merge na `main` é a aprovação humana. O `-auto-approve` é aceitável porque o plan já foi revisado e o CI não tem terminal interativo.
- **Falha bloqueia:** se `fmt`, `validate` ou `plan` falharem, o job termina com erro. Com *branch protection* exigindo esse check, o PR não pode ser mergeado.
- **Destruição sinalizada:** se o resumo do plan tiver `N to destroy` com N > 0, o comentário recebe um alerta pedindo revisão explícita.
- **State remoto:** o backend S3 + DynamoDB da Aula 05 é obrigatório aqui. Com state local, cada execução no runner começaria vazia e o apply tentaria recriar toda a infraestrutura. Bucket e tabela entram por `-backend-config` (variáveis `TF_STATE_BUCKET` e `TF_LOCK_TABLE`), sem fixar nomes no código.
- **Filtros de caminho:** o portfólio guarda várias aulas no mesmo repositório; os workflows só disparam quando `aula-10/` (ou o próprio workflow) muda.

## 2. Autenticação no Learner Lab

O Learner Lab **não permite** criar OIDC provider nem roles IAM. Por isso, os workflows usam as três credenciais temporárias da sessão, cadastradas como GitHub Secrets:

| Secret | Uso |
|---|---|
| `AWS_ACCESS_KEY_ID` | `configure-aws-credentials` e login no ECR na EC2 |
| `AWS_SECRET_ACCESS_KEY` | idem |
| `AWS_SESSION_TOKEN` | obrigatório para credenciais temporárias (STS) |

Limitação: as credenciais expiram ao fim de cada sessão do Lab. Antes de cada execução é preciso atualizar os três secrets; um erro `ExpiredToken` indica isso.

**Em produção (fora do Lab)** isso seria substituído por **OIDC + role IAM**: o GitHub emite um token de identidade por execução, a AWS confia no provider `token.actions.githubusercontent.com` e o workflow assume uma role (`role-to-assume`) com permissões mínimas, restrita ao repositório e à branch. Não há chave armazenada, as credenciais duram minutos e o acesso pode ser revogado na própria role. Não há `oidc.tf` nesta entrega porque o Lab não permite criá-lo.

## 3. Estratégia de deploy: Recreate

O job `deploy` conecta por SSH (`appleboy/ssh-action`) e executa, nesta ordem:

1. `aws ecr get-login-password | docker login` — **login no ECR antes do pull**;
2. `docker stop` / `docker rm` do container atual (`|| true` para o primeiro deploy);
3. `docker pull` da imagem pela tag `sha-<commit>`;
4. `docker run` da nova versão;
5. health check em `/health`, com 20 tentativas; o pipeline falha se a API não responder.

| Prós | Contras |
|---|---|
| Simples, uma única instância, sem balanceador | Há indisponibilidade entre o `stop` e o `run` |
| Nunca há duas versões atendendo ao mesmo tempo | Rollback exige novo deploy da tag anterior |
| Barato (Free Tier) | Não serve para tráfego que exige zero downtime |

Quando usar: ambientes de desenvolvimento/homologação, aplicações internas ou janelas de manutenção aceitas. Para zero downtime, Blue/Green ou Canary (Aula 11).

**Rastreabilidade:** o deploy usa a tag `sha-<7 caracteres do commit>` (e não `latest`), então cada versão em execução aponta para um commit. `latest` continua sendo publicada por conveniência.

## 4. Continuous Delivery vs Continuous Deployment

| | Continuous Delivery | Continuous Deployment |
|---|---|---|
| Até onde vai sozinho | Até um artefato pronto para produção | Até produção |
| Gatilho do deploy | Aprovação humana | Automático após os testes |
| Neste projeto | Ativado configurando *Required reviewers* no environment `production` | Comportamento padrão do `cd.yml` (environment sem revisores) |

O `cd.yml` implementa **Continuous Deployment**. Para virar **Continuous Delivery**, basta exigir aprovação no environment `production` (*Settings → Environments*), sem alterar o YAML.

## 5. Rollback

Procedimento completo em [`docs/runbook-rollback.md`](docs/runbook-rollback.md). Resumo: identificar no ECR a última tag `sha-*` estável, entrar na EC2, **fazer login no ECR**, recriar o container com a tag anterior e verificar `/health`.

## 6. Limitações e melhorias

- **Credenciais efêmeras do Lab:** pipelines falham quando a sessão expira. Melhoria: OIDC em produção.
- **SSH aberto a `0.0.0.0/0`:** os runners do GitHub usam IPs variáveis. Melhoria: restringir aos ranges publicados em `api.github.com/meta`, usar runner self-hosted ou SSM Session Manager (sem porta 22).
- **Credenciais passadas à EC2 para o login no ECR:** a EC2 usa `LabInstanceProfile`, então em produção o login poderia depender só da role da instância, sem repassar chaves.
- **Downtime no Recreate** e instância única (sem alta disponibilidade).
- **Rollback manual:** melhoria seria um workflow `workflow_dispatch` que recebe a tag e reaproveita o job de deploy.
- **Plan no CI depende de `vars.EC2_PUBLIC_KEY`, `TF_STATE_BUCKET` e `TF_LOCK_TABLE`:** se não estiverem configurados, o init/plan falha (falha explícita, não silenciosa).
