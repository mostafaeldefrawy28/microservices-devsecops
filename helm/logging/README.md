# Logging Stack

This Helm chart deploys the logging stack (Loki) for the microservices app.

## Usage

1. Add the Grafana Helm repo:
   ```sh
   helm repo add grafana https://grafana.github.io/helm-charts
   helm repo update
   ```
2. Install the logging stack:
   ```sh
   helm install loki grafana/loki-stack -n logging --create-namespace
   ```

- The namespace is defined in `namespace.yaml`.
- Customize values in `values.yaml` as needed.
