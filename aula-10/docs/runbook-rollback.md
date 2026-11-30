# Runbook: Rollback de Deploy — technova-api (Aula 10)

> Procedimento documentado, **ainda não executado** em ambiente real. Ao testá-lo, registre a data, as tags usadas e o resultado no final deste arquivo.

## Quando usar

- O health check do `cd.yml` falhou após o deploy.
- O health check passa, mas uma funcionalidade está quebrada.
- Um bug crítico foi detectado depois do deploy.

## Pré-requisitos

- Sessão ativa do Learner Lab (`us-east-1`) e AWS CLI configurada com as credenciais temporárias.
- Chave privada SSH da EC2 (a mesma do secret `EC2_SSH_KEY`), fora do repositório.
- IP público da EC2: `terraform output ec2_public_ip` em `aula-10/terraform/`.

## Procedimento

1. **Identificar a última versão estável** no ECR (console *Elastic Container Registry → technova-api*) ou pela CLI:

   ```bash
   aws ecr describe-images --repository-name technova-api --region us-east-1 \
     --query 'sort_by(imageDetails,&imagePushedAt)[*].[imageTags,imagePushedAt]' --output table
   git log --oneline -5   # mapear sha-XXXXXXX ao commit
   ```

2. **Conectar na EC2:**

   ```bash
   ssh -i ~/.ssh/technova-aula10.pem ec2-user@<EC2_PUBLIC_IP>
   ```

3. **Login no ECR antes do pull** e recriar o container com a tag estável:

   ```bash
   ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
   REGISTRY="${ACCOUNT_ID}.dkr.ecr.us-east-1.amazonaws.com"
   aws ecr get-login-password --region us-east-1 \
     | docker login --username AWS --password-stdin "$REGISTRY"

   TAG=sha-COMMIT_ESTAVEL
   docker pull "$REGISTRY/technova-api:$TAG"
   docker stop technova-api || true
   docker rm technova-api || true
   docker run -d --name technova-api -p 3000:3000 \
     --restart unless-stopped -e NODE_ENV=production -e GIT_SHA="$TAG" \
     "$REGISTRY/technova-api:$TAG"
   ```

   Fazer o `pull` antes do `stop` reduz o tempo fora do ar.

   Na EC2, a AWS CLI usa o `LabInstanceProfile`. Se o `get-login-password` for negado, exporte as credenciais da sessão do Lab no shell antes do comando.

4. **Verificar:**

   ```bash
   curl -s http://localhost:3000/health
   docker inspect technova-api --format '{{.Config.Image}}'
   ```

5. **Registrar** o incidente (tag com problema, tag restaurada, horário) e abrir uma correção. O próximo push na `main` fará um novo deploy normalmente.

## Registro de execuções

| Data | Tag com problema | Tag restaurada | Resultado |
|---|---|---|---|
| — | — | — | (pendente: ainda não executado) |
