# Monitoring Stack

This Helm chart deploys the monitoring stack (Prometheus + Grafana) for the microservices app.

## Usage

1. Add the Prometheus Community Helm repo:
   ```sh
   helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
   helm repo update
   ```
2. Install the monitoring stack:
   ```sh
   helm install prometheus prometheus-community/kube-prometheus-stack -n monitoring --create-namespace
   ```

- The namespace is defined in `namespace.yaml`.
- Customize values in `values.yaml` as needed.
