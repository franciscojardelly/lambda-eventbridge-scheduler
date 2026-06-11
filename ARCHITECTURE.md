# Lambda Scheduler Stack — Architecture

## Overview

Stack Terraform que provisiona uma função Lambda Python 3.13 invocada a cada **10 minutos** pelo **EventBridge Scheduler**. A função roda dentro de uma VPC, busca credenciais no **Secrets Manager**, e tem suas dependências Python empacotadas em um **Lambda Layer** versionado. Todos os valores que variam por ambiente são controlados via variáveis Terraform, com um arquivo `.tfvars` dedicado por ambiente.

---

## Diagrama

```
┌──────────────────────────────────────────────────────────────────────┐
│  AWS Account / VPC                                                   │
│                                                                      │
│  ┌───────────────────────────┐                                       │
│  │  EventBridge Scheduler    │                                       │
│  │  rate(10 minutes)         │──── Invoke (IAM role) ────────────┐  │
│  │  state: ENABLED/DISABLED  │                                    │  │
│  └───────────────────────────┘                                    ▼  │
│                                              ┌─────────────────────┐ │
│  ┌──────────────────────────┐                │  Lambda Function    │ │
│  │  Secrets Manager         │◀── GetSecret ──│                     │ │
│  │  oracle-credentials      │                │  runtime: Python    │ │
│  │  postgres-credentials    │                │  3.13               │ │
│  └──────────────────────────┘                │                     │ │
│                                              │  Layer:             │ │
│  ┌──────────────────────────┐                │  dependencies       │ │
│  │  Lambda Layer            │◀───────────────│  (requirements.txt) │ │
│  │  dependencies            │                │                     │ │
│  └──────────────────────────┘                │  VPC: private       │ │
│                                              │  subnets + SG       │ │
│  ┌──────────────────────────┐                └─────────────────────┘ │
│  │  CloudWatch Log Group    │◀──── JSON logs ────────────────────────│ │
│  │  /aws/lambda/{name}-{env}│                                        │ │
│  └──────────────────────────┘                                        │
└──────────────────────────────────────────────────────────────────────┘
```

---

## Recursos Terraform

| Arquivo | Recurso | Descrição |
|---|---|---|
| `lambda.tf` | `aws_lambda_function.this` | Função Python 3.13 com VPC, layer e env vars |
| `layer.tf` | `aws_lambda_layer_version.dependencies` | Layer com dependências do `requirements.txt` |
| `layer.tf` | `terraform_data.pip_install` | Executa `pip install` quando `requirements.txt` muda |
| `scheduler.tf` | `aws_scheduler_schedule.every_10_min` | Schedule `rate(10 minutes)` |
| `iam.tf` | `aws_iam_role.lambda_exec` | Role de execução da Lambda (com permissions boundary opcional) |
| `iam.tf` | `aws_iam_role.scheduler_exec` | Role do Scheduler para invocar a Lambda |
| `iam.tf` | `aws_iam_policy.lambda_read_secrets` | Permite `secretsmanager:GetSecretValue` nos ARNs configurados |
| `network.tf` | `aws_security_group.lambda` | Security group outbound-only para a Lambda na VPC |
| `cloudwatch.tf` | `aws_cloudwatch_log_group.lambda` | Log group com retenção configurável |

---

## IAM

```
lambda.amazonaws.com
  └── assume → lambda_exec role
        ├── AWSLambdaVPCAccessExecutionRole (managed)
        │     └── logs:* + ec2:CreateNetworkInterface + ec2:DeleteNetworkInterface + ...
        ├── lambda_read_secrets policy (inline)
        │     └── secretsmanager:GetSecretValue → local.secret_arns
        └── permissions_boundary (opcional, via var.lambda_role_permissions_boundary)

scheduler.amazonaws.com
  └── assume → scheduler_exec role
        │   (restrito a aws:SourceAccount — previne confused-deputy attack)
        └── scheduler_invoke_lambda policy (inline)
              └── lambda:InvokeFunction → aws_lambda_function.this.arn
```

> `AWSLambdaVPCAccessExecutionRole` é superset de `AWSLambdaBasicExecutionRole` — inclui CloudWatch Logs + permissões de ENI para VPC. Não é necessário anexar as duas.

---

## Lambda Layer

O layer empacota as dependências listadas em `lambda/requirements.txt`:

```
requirements.txt muda? (trigger = MD5)
        │
        ▼
terraform_data.pip_install
  └── python3 -m pip install -r requirements.txt -t lambda/layer/python
        │
        ▼
data.archive_file.layer  →  lambda/layer.zip
        │
        ▼
aws_lambda_layer_version.dependencies  →  nova versão publicada
        │
        ▼
aws_lambda_function.this  →  layers = [layer.arn]
```

> Em pipelines CI/CD o diretório `lambda/layer/` deve ser gerado com um step de `pip install` antes do `terraform apply`, pois está no `.gitignore`.

---

## Variáveis de ambiente da Lambda

| Variável | Fonte Terraform | Descrição |
|---|---|---|
| `ENVIRONMENT` | `var.environment` | Nome do ambiente (`dev`, `staging`, `prod`) |
| `LOG_LEVEL` | `var.app_log_level` | Nível de log da aplicação |
| `DB_HOST` | `var.db_host` | Host do banco de dados |
| `DB_PORT` | `var.db_port` | Porta do banco de dados |
| `DB_NAME` | `var.db_name` | Nome do banco de dados |
| `API_ENDPOINT` | `var.api_endpoint` | URL base da API externa |
| `API_TIMEOUT_MS` | `var.api_timeout_ms` | Timeout HTTP para chamadas à API |
| `ORACLE_DB_SECRET_ARN` | `var.oracle_db_secret_arn` | ARN da secret com credenciais Oracle |
| `POSTGRES_DB_SECRET_ARN` | `var.postgres_db_secret_arn` | ARN da secret com credenciais PostgreSQL |

---

## Variáveis Terraform

### Infraestrutura

| Variável | Tipo | Padrão | Descrição |
|---|---|---|---|
| `project_name` | `string` | — | Prefixo de todos os recursos |
| `environment` | `string` | — | `dev`, `staging` ou `prod` |
| `aws_region` | `string` | — | Região AWS alvo |

### Rede

| Variável | Tipo | Padrão | Descrição |
|---|---|---|---|
| `vpc_id` | `string` | — | ID da VPC |
| `subnet_ids` | `list(string)` | — | Subnets privadas da Lambda |

### IAM

| Variável | Tipo | Padrão | Descrição |
|---|---|---|---|
| `lambda_role_permissions_boundary` | `string` | `null` | ARN do permissions boundary (opcional) |

### Secrets Manager

| Variável | Tipo | Padrão | Descrição |
|---|---|---|---|
| `oracle_db_secret_arn` | `string` | — | ARN da secret Oracle |
| `postgres_db_secret_arn` | `string` | — | ARN da secret PostgreSQL |

### Lambda

| Variável | Tipo | Padrão | Descrição |
|---|---|---|---|
| `lambda_timeout` | `number` | `60` | Timeout em segundos |
| `lambda_memory_size` | `number` | `128` | Memória em MB |
| `log_retention_days` | `number` | `14` | Retenção dos logs em dias |
| `app_log_level` | `string` | `INFO` | Nível de log (`DEBUG`, `INFO`, `WARN`, `ERROR`) |
| `db_host` | `string` | — | Host do banco |
| `db_port` | `string` | `5432` | Porta do banco |
| `db_name` | `string` | — | Nome do banco |
| `api_endpoint` | `string` | — | URL da API externa |
| `api_timeout_ms` | `string` | `5000` | Timeout da API em ms |

### Scheduler

| Variável | Tipo | Padrão | Descrição |
|---|---|---|---|
| `scheduler_timezone` | `string` | `UTC` | Timezone da expressão do schedule |
| `scheduler_enabled` | `bool` | `true` | Ativa/desativa o schedule sem destruir |

---

## Secrets Manager — padrão de múltiplas secrets

Cada secret tem sua própria variável nomeada. O `locals.tf` consolida os ARNs em uma lista usada pela policy IAM:

```hcl
# locals.tf
secret_arns = [
  var.oracle_db_secret_arn,
  var.postgres_db_secret_arn,
  # adicionar novos ARNs aqui
]
```

A policy IAM usa `local.secret_arns` como `resources`, garantindo que um único statement cubra todas as secrets. Para adicionar uma nova secret: criar a variável, adicionar ao local, e adicionar a env var na Lambda.

---

## Remote Backend

State armazenado no Terraform Enterprise / HCP Terraform corporativo. Configurado diretamente em `backend.tf`:

```hcl
backend "remote" {
  hostname     = "terraform.corp.com"
  organization = "my-org"
  workspaces {
    name = "lambda-scheduler-{env}"
  }
}
```

Token via variável de ambiente: `TF_TOKEN_<hostname>` (ex: `TF_TOKEN_terraform_corp_com`).

---

## Estrutura de arquivos

```
lambda-scheduler-stack/
├── ARCHITECTURE.md
├── backend.tf               ← remote backend (TFE/HCP Terraform)
├── versions.tf              ← aws ~> 6.49, archive ~> 2.8, Terraform >= 1.5
├── main.tf                  ← provider + data sources (caller_identity, region)
├── locals.tf                ← name_prefix, secret_arns, common_tags
├── variables.tf             ← todas as variáveis de input
├── iam.tf                   ← roles e policies (lambda_exec, scheduler_exec)
├── network.tf               ← security group da Lambda
├── cloudwatch.tf            ← log group
├── lambda.tf                ← archive_file + aws_lambda_function
├── layer.tf                 ← pip_install + archive_file + aws_lambda_layer_version
├── scheduler.tf             ← aws_scheduler_schedule
├── outputs.tf               ← ARNs e nomes dos recursos
├── .gitignore               ← exclui lambda/layer/, *.zip, .terraform/
├── environments/
│   ├── dev.tfvars
│   ├── staging.tfvars
│   └── prod.tfvars
└── lambda/
    ├── index.py             ← handler Python 3.13
    ├── requirements.txt     ← dependências do layer
    └── layer/               ← gerado pelo pip install (gitignored)
```

---

## Deploy

```bash
cd lambda-scheduler-stack/

# Primeira vez (ou ao trocar de ambiente)
terraform init

# Planejar
terraform plan -var-file="environments/dev.tfvars"

# Aplicar
terraform apply -var-file="environments/dev.tfvars"
```

### GitHub Actions (exemplo)

```yaml
env:
  TF_TOKEN_terraform_corp_com: ${{ secrets.TF_TOKEN }}

steps:
  - name: Install Lambda layer dependencies
    run: |
      python3 -m pip install \
        -r lambda-scheduler-stack/lambda/requirements.txt \
        -t lambda-scheduler-stack/lambda/layer/python --quiet

  - name: Terraform Init
    run: terraform init

  - name: Terraform Apply
    run: terraform apply -var-file="environments/${{ env.ENVIRONMENT }}.tfvars" -auto-approve
```

---

## Como estender

### Adicionar nova secret
1. Nova variável em `variables.tf`
2. Adicionar `var.nova_secret_arn` em `local.secret_arns` no `locals.tf`
3. Adicionar env var no bloco `environment` do `lambda.tf`
4. Preencher valor nos três `.tfvars`

### Adicionar dependência Python
1. Adicionar pacote em `lambda/requirements.txt`
2. Rodar `terraform apply` — o `terraform_data.pip_install` detecta a mudança pelo MD5 e reinstala automaticamente

### Adicionar permissão IAM à Lambda
Criar novo `aws_iam_policy` + `aws_iam_role_policy_attachment` em `iam.tf` apontando para `aws_iam_role.lambda_exec`.

### Desativar o schedule sem destruir recursos
Setar `scheduler_enabled = false` no `.tfvars` e aplicar.
