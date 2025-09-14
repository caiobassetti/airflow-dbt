FROM apache/airflow:2.9.3-python3.11

# Create Airflow/dbt dirs
USER root
RUN mkdir -p /opt/airflow/dags \
             /opt/airflow/logs \
             /opt/airflow/plugins \
             /opt/airflow/dbt_project \
             /opt/airflow/dbt_profiles \
             /opt/airflow/scripts \
             /opt/dbt \
    && chown -R airflow:root /opt/airflow /opt/dbt

# Install dbt into its own venv
USER airflow
ENV PIP_USER=false
RUN python -m venv /opt/dbt \
 && /opt/dbt/bin/pip install --no-cache-dir \
        dbt-core==1.7.14 \
        dbt-postgres==1.7.14
ENV PATH="/opt/dbt/bin:${PATH}"

# Install Airflow Postgres provider with constraints
USER root
ARG PIP_CONSTRAINT=https://raw.githubusercontent.com/apache/airflow/constraints-2.9.3/constraints-3.11.txt
RUN pip install --no-cache-dir --constraint "${PIP_CONSTRAINT}" apache-airflow-providers-postgres

# Bootstrap script to make bind-mounts safe
COPY --chown=airflow:root scripts/bootstrap.sh /opt/airflow/scripts/bootstrap.sh
RUN chmod +x /opt/airflow/scripts/bootstrap.sh

# Checks at build time
USER airflow
RUN dbt --version
RUN python - <<'PY'
import airflow
import airflow.providers.postgres
print("airflow + postgres provider OK")
PY
