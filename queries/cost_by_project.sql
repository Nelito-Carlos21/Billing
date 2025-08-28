-- cost_by_project.sql
-- Exemplo: custo agregado por projeto (últimos 30 dias).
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