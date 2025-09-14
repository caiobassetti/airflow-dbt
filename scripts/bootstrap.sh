#!/usr/bin/env bash
set -euo pipefail

DIRS=(
  /opt/airflow/dags
  /opt/airflow/logs
  /opt/airflow/plugins
  /opt/airflow/dbt_project
  /opt/airflow/dbt_profiles
)

for d in "${DIRS[@]}"; do
  mkdir -p "$d"
done

if [ "$(id -u)" = "0" ]; then
  chown -R airflow:root "${DIRS[@]}"
  chmod -R g+rwX "${DIRS[@]}"
fi

echo "bootstrap: directories ensured and permissions aligned (if root)."
