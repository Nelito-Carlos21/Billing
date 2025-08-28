# Exportação de Faturamento (Billing) do Google Cloud para BigQuery
> Repositório com passo-a-passo, scripts e exemplos para exportar os dados de faturamento da sua organização / conta de faturamento para o BigQuery.

## Visão geral
Exportar o faturamento para o BigQuery permite armazenar, consultar e analisar com mais detalhe os custos por projeto, serviço, etiqueta (label) e muito mais usando SQL e ferramentas de BI (Data Studio, Looker, etc.). Este repositório contém instruções manuais e scripts prontos para criar o dataset, dar permissões e preparar a exportação.

---

## Pré-requisitos
1. Conta com permissões necessárias:
   - **Billing Account Administrator** (na conta de faturamento) para ativar exportações, ou acesso equivalente.
   - **Project Owner** (ou Editor) no projeto que receberá o dataset BigQuery.
2. `gcloud` CLI e `bq` (BigQuery CLI) instalados e configurados localmente (opcional para usar os scripts).
3. Ter o **Billing Account ID** e o **Project ID** onde será criado o dataset.
4. (Opcional) Terraform instalado, se preferir aplicar infra com IaC.
5. Permissão para criar datasets BigQuery no projeto alvo.

---

## Estrutura do repositório
```
billing-export-bigquery/
├─ README.md
├─ LICENSE
├─ .gitignore
├─ scripts/
│  ├─ 01_create_bq_dataset.sh
│  └─ 02_grant_bq_permissions.sh
├─ terraform/
│  ├─ main.tf
│  └─ variables.tf
└─ queries/
   └─ cost_by_project.sql
```

---

## Passo-a-passo (GUI + CLI)
Abaixo segue o fluxo recomendado. Os scripts em `scripts/` contêm versões CLI (bash) que você pode adaptar.

### 1) Identifique IDs necessários
- **Billing Account ID** — aparece no Console → Billing → Account management (ex: `012345-6789AB-ABCDEF`).
- **Project ID** — ID do projeto que conterá o dataset (ex: `my-finance-project`).
- **Dataset name** — escolha um nome, ex: `billing_export`.
- **Location** — ex: `US` ou `EU` (escolha de acordo com requisitos de residência de dados).

### 2) Criar dataset BigQuery (GUI)
1. Console → BigQuery → Clique em *Create dataset*.
2. Informe Dataset ID (ex: `billing_export`), selecione location e clique em *Create dataset*.
3. (Opcional) Configure a expiração padrão de tabelas e criptografia.

### 2b) Criar dataset via CLI (`bq`)
Substitua os placeholders abaixo e execute:
```bash
gcloud config set project PROJECT_ID
bq --location=US mk --dataset --description "Dataset para exportação de faturamento" PROJECT_ID:DATASET_ID
```
Exemplo:
```bash
gcloud config set project my-finance-project
bq --location=US mk --dataset --description "Dataset para exportação de faturamento" my-finance-project:billing_export
```

### 3) Identificar / conceder permissão ao *Cloud Billing service account*
A exportação é feita por uma conta gerenciada pelo Google (service account). Para que o serviço de faturamento grave as tabelas no seu dataset, conceda **roles/bigquery.dataEditor** (pelo menos) para o serviço de faturamento sobre o dataset ou no projeto (melhor aplicar somente no dataset para princípio de menor privilégio).

**Observação importante:** O email exato da service account pode variar; normalmente é um account gerenciada com sufixo `@gcp-sa-cloudbilling.iam.gserviceaccount.com` (por exemplo `service-PROJECT_NUMBER@gcp-sa-cloudbilling.iam.gserviceaccount.com`). Você pode encontrá-la no Console → IAM & Admin → Service accounts (procure por *cloudbilling*), ou durante o fluxo de ativação da exportação o Console pode indicar o account exato e oferecer um botão para conceder acesso automaticamente.

#### Conceder permissão via CLI (substitua placeholders):
```bash
# Variáveis de exemplo (substitua)
PROJECT_ID="my-finance-project"
DATASET_ID="billing_export"
SERVICE_ACCOUNT="service-1234567890@gcp-sa-cloudbilling.iam.gserviceaccount.com"

# Conceder role no projeto (alternativa)
gcloud projects add-iam-policy-binding ${PROJECT_ID} \
  --member="serviceAccount:${SERVICE_ACCOUNT}" \
  --role="roles/bigquery.dataEditor"

# Recomendado: conceder somente no dataset
bq update --set_iam_policy policy.json PROJECT_ID:DATASET_ID
# (Exigir criar um arquivo JSON com a binding apropriada; ver exemplos de IAM policy do BigQuery)
```

> Dica: se você preferir não editar IAM via CLI, abra **BigQuery → Dataset → Compartilhar dataset** e adicione o service account com a role **BigQuery Data Editor**.

### 4) Habilitar exportação no Console (passo final)
1. Console → Billing → Billing export (ou *Billing → Export*).
2. Escolha **BigQuery export** e selecione **Cost details** (ou ambas: cost and usage, conforme necessidade).
3. Selecione o projeto e o dataset que você criou (ex: `my-finance-project.billing_export`).
4. Salve. O serviço criará as tabelas no dataset automaticamente. Se houver erro de permissão, o Console mostrará instruções para consertar as permissões.

### 5) Verificar a exportação
- No Console → BigQuery → Dataset `billing_export` você deverá ver uma tabela com prefixo `gcp_billing_export_v1_...` ou um conjunto de tabelas diárias. A criação pode levar alguns minutos até os primeiros dados aparecerem.
- Exemplo CLI para listar tabelas:
```bash
bq ls --project_id=PROJECT_ID DATASET_ID
```

---

## Exemplo de consulta (SQL) — arquivo `queries/cost_by_project.sql`
Substitua `PROJECT_ID` e `DATASET` pelo seu projeto e dataset. A consulta abaixo utiliza *wildcard* para compatibilidade com tabelas diárias/por sufixo:

```sql
-- queries/cost_by_project.sql
SELECT
  EXTRACT(DATE FROM usage_start_time) AS date,
  project.id AS project_id,
  project.name AS project_name,
  service.description AS service,
  SUM(cost) AS total_cost
FROM
  `PROJECT_ID.DATASET.gcp_billing_export_v1_*`
WHERE
  DATE(usage_start_time) >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
GROUP BY date, project_id, project_name, service
ORDER BY date DESC;
```

---

## Terraform (opcional)
Arquivo exemplo em `terraform/` cria dataset e vincula uma variável `billing_service_account` (substitua pelo email correto).

---

## Scripts
- `scripts/01_create_bq_dataset.sh` — cria dataset via `bq`.
- `scripts/02_grant_bq_permissions.sh` — adiciona binding IAM no projeto (substitua SERVICE_ACCOUNT).

> ⚠️ **Importante**: os scripts usam placeholders. Antes de executar substitua:
> - `PROJECT_ID`, `DATASET_ID` e `SERVICE_ACCOUNT` com seus valores reais.

---

## Troubleshooting (problemas comuns)
- **Sem dados sendo importados**: Verifique o status do export no Console de Billing e se o serviço tem permissão **BigQuery Data Editor** no dataset.
- **Erros de permissão**: Garanta que você é Billing Account Admin para ativar a exportação; se não for, peça para o administrador executar os passos.
- **Dados duplicados**: Raramente você verá duplicação se habilitar export mais de uma vez; verifique se existem múltiplas tabelas com sufixos diferentes e ajuste suas consultas para usar o padrão desejado.

---

## Próximos passos recomendados
- Criar visualizações no Looker Studio (Data Studio) conectadas ao dataset.
- Criar relatórios de custo por etiqueta (label), por projeto, por serviço.
- Agendar consultas diárias para transformar os dados e gerar dashboards agregados.

---

## Licença
MIT — consulte `LICENSE`.