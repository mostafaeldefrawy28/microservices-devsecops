# Cloud-Native DevSecOps Pipeline with Kubernetes
### Complete Step-by-Step Setup & Run Guide

---

## 📌 What This Project Is

A full cloud-native DevSecOps infrastructure built on top of a microservices app (Flask backend + React frontend). It includes:

- **Kubernetes** orchestration (Minikube locally)
- **Helm & Kustomize** for K8s configuration management
- **ArgoCD** for GitOps continuous delivery
- **Prometheus + Grafana** for monitoring
- **ELK Stack** (Elasticsearch, Logstash, Kibana + Filebeat) for centralized logging
- **AWS** cloud integration (ECS Fargate, EC2, S3, RDS, ALB)
- **GitLab CI/CD** pipeline with security scanning (Trivy, SonarQube, Kubesec)
- **Terraform** for AWS infrastructure as code
- **Ansible** for automation playbooks

---

## 🗂️ Project Folder Structure

```
final-project/
├── README.md
├── docker-compose.yml                  # Local dev only
│
├── k8s/                                # All Kubernetes manifests
│   ├── base/                           # Base configs (applied to all envs)
│   │   ├── namespace.yaml
│   │   ├── frontend/
│   │   │   ├── deployment.yaml
│   │   │   ├── service.yaml
│   │   │   └── configmap.yaml
│   │   ├── backend/
│   │   │   ├── deployment.yaml
│   │   │   ├── service.yaml
│   │   │   ├── configmap.yaml
│   │   │   └── secret.yaml
│   │   └── database/
│   │       ├── statefulset.yaml
│   │       ├── service.yaml
│   │       ├── pvc.yaml
│   │       └── secret.yaml
│   │
│   ├── overlays/                       # Kustomize per-environment patches
│   │   ├── dev/
│   │   │   ├── kustomization.yaml
│   │   │   └── patches/
│   │   ├── staging/
│   │   │   ├── kustomization.yaml
│   │   │   └── patches/
│   │   └── production/
│   │       ├── kustomization.yaml
│   │       └── patches/
│   │
│   ├── monitoring/                     # Prometheus, Grafana, AlertManager
│   │   ├── prometheus/
│   │   │   ├── deployment.yaml
│   │   │   ├── service.yaml
│   │   │   ├── configmap.yaml
│   │   │   ├── servicemonitor.yaml
│   │   │   └── rules/
│   │   ├── grafana/
│   │   │   ├── deployment.yaml
│   │   │   ├── service.yaml
│   │   │   ├── configmap.yaml
│   │   │   └── dashboards/
│   │   └── alertmanager/
│   │       ├── deployment.yaml
│   │       ├── service.yaml
│   │       └── configmap.yaml
│   │
│   ├── logging/                        # ELK Stack manifests
│   │   ├── elasticsearch/
│   │   │   ├── statefulset.yaml
│   │   │   ├── service.yaml
│   │   │   └── pvc.yaml
│   │   ├── logstash/
│   │   │   ├── deployment.yaml
│   │   │   ├── service.yaml
│   │   │   └── configmap.yaml
│   │   ├── kibana/
│   │   │   ├── deployment.yaml
│   │   │   ├── service.yaml
│   │   │   └── configmap.yaml
│   │   └── filebeat/
│   │       ├── daemonset.yaml
│   │       └── configmap.yaml
│   │
│   └── argocd/                         # ArgoCD app declarations
│       ├── application.yaml
│       ├── app-of-apps.yaml
│       └── projects/
│
├── helm/                               # Helm charts
│   ├── microservices-app/
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   ├── values-dev.yaml
│   │   ├── values-staging.yaml
│   │   ├── values-prod.yaml
│   │   └── templates/
│   │       ├── frontend/
│   │       ├── backend/
│   │       ├── database/
│   │       ├── ingress.yaml
│   │       └── _helpers.tpl
│   ├── monitoring-stack/
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   └── templates/
│   └── logging-stack/
│       ├── Chart.yaml
│       ├── values.yaml
│       └── templates/
│
├── terraform/
│   └── aws/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── vpc.tf
│       ├── ecs.tf
│       ├── ec2.tf
│       ├── s3.tf
│       ├── rds.tf
│       └── alb.tf
│
├── ansible/
│   ├── inventory/
│   │   ├── dev.ini
│   │   ├── staging.ini
│   │   └── production.ini
│   ├── playbooks/
│   │   ├── k8s-cluster-setup.yml
│   │   ├── monitoring-setup.yml
│   │   ├── logging-setup.yml
│   │   └── argocd-setup.yml
│   └── roles/
│       ├── k8s/
│       ├── monitoring/
│       └── logging/
│
├── .gitlab-ci.yml
├── frontend/
│   ├── Dockerfile
│   ├── package.json
│   └── src/
├── backend/
│   ├── Dockerfile
│   ├── requirements.txt
│   └── app.py
└── docs/
    ├── SETUP.md
    ├── DEPLOYMENT.md
    ├── MONITORING.md
    ├── LOGGING.md
    ├── AWS-INTEGRATION.md
    └── TROUBLESHOOTING.md
```

---

## ✅ Prerequisites — Install Everything First

Run these commands to install all required tools before doing anything else.

### On macOS (Homebrew)
```bash
brew install kubectl helm kustomize argocd terraform ansible
brew install minikube
brew install awscli
```

### On Ubuntu/Debian (Linux)
```bash
# kubectl
curl -LO "https://dl.k8s.io/release/$(curl -sL https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl && sudo mv kubectl /usr/local/bin/

# helm
curl https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# minikube
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# kustomize
curl -s "https://raw.githubusercontent.com/kubernetes-sigs/kustomize/master/hack/install_kustomize.sh" | bash
sudo mv kustomize /usr/local/bin/

# argocd CLI
curl -sSL -o /usr/local/bin/argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
chmod +x /usr/local/bin/argocd

# terraform
sudo apt-get install -y gnupg software-properties-common
wget -O- https://apt.releases.hashicorp.com/gpg | gpg --dearmor | sudo tee /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform

# ansible
sudo apt update && sudo apt install -y ansible

# AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip && sudo ./aws/install
```

### Verify All Tools
```bash
kubectl version --client
helm version
kustomize version
argocd version --client
terraform version
ansible --version
minikube version
aws --version
```

---

## 🚀 PHASE 1 — Kubernetes Foundation (Week 1)

### Step 1: Start Local Kubernetes Cluster

```bash
# Start Minikube with enough resources
minikube start --cpus 4 --memory 8192

# Enable required addons
minikube addons enable ingress
minikube addons enable metrics-server

# Verify the cluster is running
kubectl cluster-info
kubectl get nodes
```

### Step 2: Create Namespaces

```bash
kubectl create namespace microservices-dev
kubectl create namespace microservices-staging
kubectl create namespace microservices-prod
kubectl create namespace monitoring
kubectl create namespace logging
kubectl create namespace argocd
```

### Step 3: Create Kubernetes Manifests

Create `k8s/base/namespace.yaml`:
```yaml
apiVersion: v1
kind: Namespace
metadata:
  name: microservices-dev
```

Create `k8s/base/backend/deployment.yaml`:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: backend
  namespace: microservices-dev
spec:
  replicas: 2
  selector:
    matchLabels:
      app: backend
  template:
    metadata:
      labels:
        app: backend
    spec:
      containers:
      - name: backend
        image: your-registry/backend:latest
        ports:
        - containerPort: 5000
        env:
        - name: DATABASE_URL
          valueFrom:
            secretKeyRef:
              name: db-secret
              key: database-url
        resources:
          requests:
            memory: "128Mi"
            cpu: "100m"
          limits:
            memory: "256Mi"
            cpu: "500m"
```

Create `k8s/base/backend/service.yaml`:
```yaml
apiVersion: v1
kind: Service
metadata:
  name: backend-service
  namespace: microservices-dev
spec:
  selector:
    app: backend
  ports:
  - port: 5000
    targetPort: 5000
  type: ClusterIP
```

Create `k8s/base/frontend/deployment.yaml`:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: frontend
  namespace: microservices-dev
spec:
  replicas: 2
  selector:
    matchLabels:
      app: frontend
  template:
    metadata:
      labels:
        app: frontend
    spec:
      containers:
      - name: frontend
        image: your-registry/frontend:latest
        ports:
        - containerPort: 80
        resources:
          requests:
            memory: "64Mi"
            cpu: "50m"
          limits:
            memory: "128Mi"
            cpu: "200m"
```

Create `k8s/base/database/statefulset.yaml`:
```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: postgres
  namespace: microservices-dev
spec:
  serviceName: "postgres"
  replicas: 1
  selector:
    matchLabels:
      app: postgres
  template:
    metadata:
      labels:
        app: postgres
    spec:
      containers:
      - name: postgres
        image: postgres:15
        ports:
        - containerPort: 5432
        env:
        - name: POSTGRES_DB
          value: appdb
        - name: POSTGRES_USER
          valueFrom:
            secretKeyRef:
              name: db-secret
              key: username
        - name: POSTGRES_PASSWORD
          valueFrom:
            secretKeyRef:
              name: db-secret
              key: password
        volumeMounts:
        - name: postgres-storage
          mountPath: /var/lib/postgresql/data
  volumeClaimTemplates:
  - metadata:
      name: postgres-storage
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 5Gi
```

Create `k8s/base/database/secret.yaml` (encode values in base64):
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: db-secret
  namespace: microservices-dev
type: Opaque
data:
  username: cG9zdGdyZXM=       # postgres (base64)
  password: cGFzc3dvcmQ=       # password (base64)
  database-url: cG9zdGdyZXNxbDovL3Bvc3RncmVzOnBhc3N3b3JkQHBvc3RncmVzOjU0MzIvYXBwZGI=
```

> **Tip:** Generate base64 values with: `echo -n "your-value" | base64`

### Step 4: Create Kustomize Overlays

Create `k8s/overlays/dev/kustomization.yaml`:
```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: microservices-dev
resources:
  - ../../base
namePrefix: dev-
commonLabels:
  environment: dev
images:
  - name: your-registry/backend
    newTag: latest
  - name: your-registry/frontend
    newTag: latest
```

### Step 5: Deploy the Application with Kustomize

```bash
# Deploy to dev
kubectl apply -k k8s/overlays/dev/

# Verify everything is running
kubectl get pods -n microservices-dev
kubectl get svc -n microservices-dev
kubectl get pvc -n microservices-dev

# Check logs if a pod fails
kubectl logs -f <pod-name> -n microservices-dev
kubectl describe pod <pod-name> -n microservices-dev
```

---

## 📦 PHASE 2 — Helm Charts (Week 1-2)

### Step 1: Create Helm Chart Structure

```bash
cd helm/
helm create microservices-app
```

### Step 2: Edit `helm/microservices-app/Chart.yaml`
```yaml
apiVersion: v2
name: microservices-app
description: Flask + React microservices application
type: application
version: 0.1.0
appVersion: "1.0.0"
```

### Step 3: Edit `helm/microservices-app/values.yaml` (base values)
```yaml
replicaCount: 2

backend:
  image:
    repository: your-registry/backend
    tag: latest
    pullPolicy: IfNotPresent
  service:
    port: 5000

frontend:
  image:
    repository: your-registry/frontend
    tag: latest
    pullPolicy: IfNotPresent
  service:
    port: 80

database:
  enabled: true
  image: postgres:15
  storage: 5Gi

ingress:
  enabled: true
  host: microservices.local
```

### Step 4: Create `helm/microservices-app/values-dev.yaml`
```yaml
replicaCount: 1
backend:
  image:
    tag: dev-latest
frontend:
  image:
    tag: dev-latest
ingress:
  host: dev.microservices.local
```

### Step 5: Install & Test Helm Chart

```bash
# Lint the chart first
helm lint ./helm/microservices-app

# Dry run to preview
helm install my-app ./helm/microservices-app \
  -f helm/microservices-app/values-dev.yaml \
  -n microservices-dev \
  --dry-run

# Install for real
helm install my-app ./helm/microservices-app \
  -f helm/microservices-app/values-dev.yaml \
  -n microservices-dev

# Verify
helm list -n microservices-dev
helm status my-app -n microservices-dev

# Upgrade after changes
helm upgrade my-app ./helm/microservices-app \
  -f helm/microservices-app/values-dev.yaml \
  -n microservices-dev

# Rollback if something breaks
helm rollback my-app 1 -n microservices-dev
```

---

## 🔄 PHASE 3 — ArgoCD GitOps (Week 2)

### Step 1: Install ArgoCD

```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait for pods to be ready
kubectl wait --for=condition=available deployment --all -n argocd --timeout=300s

# Verify
kubectl get pods -n argocd
```

### Step 2: Access ArgoCD UI

```bash
# Port-forward the ArgoCD server
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Get the initial admin password
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d && echo

# Open browser: https://localhost:8080
# Username: admin
# Password: (output from command above)
```

### Step 3: Login via ArgoCD CLI

```bash
argocd login localhost:8080 --username admin --password <password> --insecure
```

### Step 4: Create ArgoCD Application

Create `k8s/argocd/application.yaml`:
```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: microservices-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://gitlab.com/your-username/final-project.git
    targetRevision: HEAD
    path: k8s/overlays/dev
  destination:
    server: https://kubernetes.default.svc
    namespace: microservices-dev
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
      - CreateNamespace=true
```

```bash
# Apply it
kubectl apply -f k8s/argocd/application.yaml

# Or create via CLI
argocd app create microservices-app \
  --repo https://gitlab.com/your-username/final-project.git \
  --path k8s/overlays/dev \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace microservices-dev \
  --sync-policy automated

# Check status
argocd app list
argocd app get microservices-app

# Manually sync
argocd app sync microservices-app
```

### Step 5: App-of-Apps Pattern

Create `k8s/argocd/app-of-apps.yaml`:
```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: app-of-apps
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://gitlab.com/your-username/final-project.git
    targetRevision: HEAD
    path: k8s/argocd
  destination:
    server: https://kubernetes.default.svc
    namespace: argocd
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
```

```bash
kubectl apply -f k8s/argocd/app-of-apps.yaml
```

---

## 📊 PHASE 4 — Monitoring with Prometheus & Grafana (Week 2-3)

### Step 1: Add Helm Repo and Install

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

helm install prometheus prometheus-community/kube-prometheus-stack \
  -n monitoring \
  --create-namespace \
  --set grafana.adminPassword=admin123

# Wait for everything to come up
kubectl wait --for=condition=available deployment --all -n monitoring --timeout=300s
kubectl get pods -n monitoring
```

### Step 2: Access Grafana

```bash
kubectl port-forward svc/prometheus-grafana -n monitoring 3000:80
# Browser: http://localhost:3000
# Username: admin
# Password: admin123 (or prom-operator if default)
```

### Step 3: Access Prometheus UI

```bash
kubectl port-forward svc/prometheus-kube-prometheus-prometheus -n monitoring 9090:9090
# Browser: http://localhost:9090
```

### Step 4: Add Prometheus Metrics to Flask Backend

Edit `backend/app.py`:
```python
from flask import Flask
from prometheus_flask_exporter import PrometheusMetrics
from prometheus_client import Counter, Histogram

app = Flask(__name__)
metrics = PrometheusMetrics(app)

# Custom business metrics
task_created_counter = Counter('task_created_total', 'Total number of tasks created')
task_duration = Histogram('task_operation_duration_seconds', 'Duration of task operations')

@app.route('/api/tasks', methods=['POST'])
def create_task():
    task_created_counter.inc()
    # ... your logic
```

Add to `backend/requirements.txt`:
```
prometheus-flask-exporter==0.23.0
```

### Step 5: Create ServiceMonitor

Create `k8s/monitoring/prometheus/servicemonitor.yaml`:
```yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: backend-monitor
  namespace: monitoring
  labels:
    release: prometheus
spec:
  selector:
    matchLabels:
      app: backend
  namespaceSelector:
    matchNames:
      - microservices-dev
  endpoints:
  - port: http
    path: /metrics
    interval: 15s
```

```bash
kubectl apply -f k8s/monitoring/prometheus/servicemonitor.yaml
```

### Step 6: Create Alert Rules

Create `k8s/monitoring/prometheus/rules/alerts.yaml`:
```yaml
apiVersion: monitoring.coreos.com/v1
kind: PrometheusRule
metadata:
  name: app-alerts
  namespace: monitoring
  labels:
    release: prometheus
spec:
  groups:
  - name: application
    rules:
    - alert: HighErrorRate
      expr: rate(http_requests_total{status=~"5.."}[5m]) > 0.05
      for: 5m
      labels:
        severity: critical
      annotations:
        summary: "High error rate on {{ $labels.instance }}"
        description: "Error rate is above 5% for the last 5 minutes"

    - alert: PodCrashLooping
      expr: rate(kube_pod_container_status_restarts_total[15m]) > 0
      for: 5m
      labels:
        severity: warning
      annotations:
        summary: "Pod {{ $labels.pod }} is crash looping"

    - alert: HighCPUUsage
      expr: container_cpu_usage_seconds_total > 0.8
      for: 10m
      labels:
        severity: warning
      annotations:
        summary: "High CPU usage detected"
```

```bash
kubectl apply -f k8s/monitoring/prometheus/rules/alerts.yaml
```

### Grafana Dashboards to Import
Go to Grafana → Dashboards → Import and use these IDs:
- **3119** — Kubernetes cluster overview
- **1860** — Node Exporter Full
- **9628** — PostgreSQL Database
- **11074** — Flask Application Metrics

---

## 📝 PHASE 5 — ELK Stack Logging (Week 3)

### Step 1: Deploy Elasticsearch

Create `k8s/logging/elasticsearch/statefulset.yaml`:
```yaml
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: elasticsearch
  namespace: logging
spec:
  serviceName: elasticsearch
  replicas: 1          # Use 3 for production HA
  selector:
    matchLabels:
      app: elasticsearch
  template:
    metadata:
      labels:
        app: elasticsearch
    spec:
      containers:
      - name: elasticsearch
        image: docker.elastic.co/elasticsearch/elasticsearch:8.10.0
        ports:
        - containerPort: 9200
        - containerPort: 9300
        env:
        - name: discovery.type
          value: single-node
        - name: xpack.security.enabled
          value: "false"
        - name: ES_JAVA_OPTS
          value: "-Xms512m -Xmx512m"
        resources:
          requests:
            memory: "1Gi"
            cpu: "500m"
          limits:
            memory: "2Gi"
            cpu: "1000m"
        volumeMounts:
        - name: elasticsearch-storage
          mountPath: /usr/share/elasticsearch/data
  volumeClaimTemplates:
  - metadata:
      name: elasticsearch-storage
    spec:
      accessModes: ["ReadWriteOnce"]
      resources:
        requests:
          storage: 10Gi
---
apiVersion: v1
kind: Service
metadata:
  name: elasticsearch
  namespace: logging
spec:
  selector:
    app: elasticsearch
  ports:
  - name: rest
    port: 9200
  - name: inter-node
    port: 9300
```

### Step 2: Deploy Logstash

Create `k8s/logging/logstash/configmap.yaml`:
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: logstash-config
  namespace: logging
data:
  logstash.conf: |
    input {
      beats {
        port => 5044
      }
    }
    filter {
      if [kubernetes][container][name] == "backend" {
        json {
          source => "message"
        }
      }
      date {
        match => ["timestamp", "ISO8601"]
      }
    }
    output {
      elasticsearch {
        hosts => ["elasticsearch:9200"]
        index => "logstash-%{+YYYY.MM.dd}"
      }
    }
```

Create `k8s/logging/logstash/deployment.yaml`:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: logstash
  namespace: logging
spec:
  replicas: 1
  selector:
    matchLabels:
      app: logstash
  template:
    metadata:
      labels:
        app: logstash
    spec:
      containers:
      - name: logstash
        image: docker.elastic.co/logstash/logstash:8.10.0
        ports:
        - containerPort: 5044
        volumeMounts:
        - name: config
          mountPath: /usr/share/logstash/pipeline
      volumes:
      - name: config
        configMap:
          name: logstash-config
---
apiVersion: v1
kind: Service
metadata:
  name: logstash
  namespace: logging
spec:
  selector:
    app: logstash
  ports:
  - port: 5044
```

### Step 3: Deploy Kibana

Create `k8s/logging/kibana/deployment.yaml`:
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: kibana
  namespace: logging
spec:
  replicas: 1
  selector:
    matchLabels:
      app: kibana
  template:
    metadata:
      labels:
        app: kibana
    spec:
      containers:
      - name: kibana
        image: docker.elastic.co/kibana/kibana:8.10.0
        ports:
        - containerPort: 5601
        env:
        - name: ELASTICSEARCH_HOSTS
          value: "http://elasticsearch:9200"
---
apiVersion: v1
kind: Service
metadata:
  name: kibana
  namespace: logging
spec:
  selector:
    app: kibana
  ports:
  - port: 5601
```

### Step 4: Deploy Filebeat (DaemonSet)

Create `k8s/logging/filebeat/configmap.yaml`:
```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: filebeat-config
  namespace: logging
data:
  filebeat.yml: |
    filebeat.inputs:
    - type: container
      paths:
        - /var/log/containers/*.log
      processors:
        - add_kubernetes_metadata:
            host: ${NODE_NAME}
            matchers:
            - logs_path:
                logs_path: "/var/log/containers/"

    output.logstash:
      hosts: ["logstash.logging:5044"]
```

Create `k8s/logging/filebeat/daemonset.yaml`:
```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: filebeat
  namespace: logging
spec:
  selector:
    matchLabels:
      app: filebeat
  template:
    metadata:
      labels:
        app: filebeat
    spec:
      serviceAccountName: filebeat
      containers:
      - name: filebeat
        image: docker.elastic.co/beats/filebeat:8.10.0
        args: ["-c", "/etc/filebeat.yml", "-e"]
        env:
        - name: NODE_NAME
          valueFrom:
            fieldRef:
              fieldPath: spec.nodeName
        volumeMounts:
        - name: config
          mountPath: /etc/filebeat.yml
          subPath: filebeat.yml
        - name: varlog
          mountPath: /var/log
          readOnly: true
      volumes:
      - name: config
        configMap:
          name: filebeat-config
      - name: varlog
        hostPath:
          path: /var/log
```

### Step 5: Deploy the Full ELK Stack

```bash
kubectl apply -f k8s/logging/elasticsearch/
kubectl apply -f k8s/logging/logstash/
kubectl apply -f k8s/logging/kibana/
kubectl apply -f k8s/logging/filebeat/

# Verify pods are running
kubectl get pods -n logging

# Access Kibana
kubectl port-forward svc/kibana -n logging 5601:5601
# Browser: http://localhost:5601

# Verify Elasticsearch is healthy
kubectl port-forward svc/elasticsearch -n logging 9200:9200 &
curl http://localhost:9200/_cluster/health?pretty
```

### Step 6: Configure Kibana Index Patterns
1. Open Kibana at http://localhost:5601
2. Go to **Stack Management → Index Patterns**
3. Create index patterns for: `filebeat-*`, `logstash-*`
4. Set `@timestamp` as time field

### Structured Logging in Flask
Update `backend/app.py` to output JSON logs:
```python
import logging
import json

class JSONFormatter(logging.Formatter):
    def format(self, record):
        return json.dumps({
            "timestamp": self.formatTime(record),
            "level": record.levelname,
            "service": "backend",
            "message": record.getMessage(),
            "trace_id": getattr(record, "trace_id", None)
        })

handler = logging.StreamHandler()
handler.setFormatter(JSONFormatter())
app.logger.addHandler(handler)
```

---

## ☁️ PHASE 6 — AWS Cloud Integration (Week 3-4)

### Step 1: Configure AWS CLI

```bash
aws configure
# Enter: AWS Access Key ID
# Enter: AWS Secret Access Key
# Enter: Default region (e.g. us-east-1)
# Enter: Output format (json)
```

### Step 2: Create Terraform Configuration

Create `terraform/aws/main.tf`:
```hcl
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    bucket = "your-terraform-state-bucket"
    key    = "final-project/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = var.aws_region
}

module "networking" {
  source = "./modules/networking"
  vpc_cidr = var.vpc_cidr
  environment = var.environment
}

module "ecs" {
  source     = "./modules/ecs"
  vpc_id     = module.networking.vpc_id
  subnet_ids = module.networking.private_subnet_ids
  environment = var.environment
}

module "rds" {
  source     = "./modules/rds"
  vpc_id     = module.networking.vpc_id
  subnet_ids = module.networking.private_subnet_ids
  environment = var.environment
}

module "s3" {
  source      = "./modules/s3"
  environment = var.environment
}
```

Create `terraform/aws/variables.tf`:
```hcl
variable "aws_region" {
  default = "us-east-1"
}
variable "environment" {
  default = "dev"
}
variable "vpc_cidr" {
  default = "10.0.0.0/16"
}
variable "db_password" {
  sensitive = true
}
```

Create `terraform/aws/vpc.tf`:
```hcl
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true
  tags = { Name = "${var.environment}-vpc" }
}

resource "aws_subnet" "public" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  map_public_ip_on_launch = true
  tags = { Name = "${var.environment}-public-${count.index}" }
}

resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.${count.index + 10}.0/24"
  availability_zone = data.aws_availability_zones.available.names[count.index]
  tags = { Name = "${var.environment}-private-${count.index}" }
}

data "aws_availability_zones" "available" {}
```

Create `terraform/aws/ecs.tf`:
```hcl
resource "aws_ecs_cluster" "main" {
  name = "${var.environment}-cluster"
}

resource "aws_ecs_task_definition" "backend" {
  family                   = "backend"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512

  container_definitions = jsonencode([{
    name  = "backend"
    image = "${aws_ecr_repository.backend.repository_url}:latest"
    portMappings = [{
      containerPort = 5000
      protocol      = "tcp"
    }]
    environment = [{
      name  = "DATABASE_URL"
      value = "postgresql://${var.db_user}:${var.db_password}@${aws_db_instance.main.endpoint}/appdb"
    }]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        "awslogs-group"  = "/ecs/backend"
        "awslogs-region" = var.aws_region
        "awslogs-stream-prefix" = "ecs"
      }
    }
  }])
}

resource "aws_ecs_service" "backend" {
  name            = "backend-service"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.backend.arn
  desired_count   = 2
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = false
  }
}
```

Create `terraform/aws/s3.tf`:
```hcl
resource "aws_s3_bucket" "static_assets" {
  bucket = "${var.environment}-app-static-assets"
}

resource "aws_s3_bucket" "db_backups" {
  bucket = "${var.environment}-db-backups"
}

resource "aws_s3_bucket" "log_archives" {
  bucket = "${var.environment}-log-archives"
}

resource "aws_s3_bucket_versioning" "static_assets" {
  bucket = aws_s3_bucket.static_assets.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "all" {
  for_each = {
    static  = aws_s3_bucket.static_assets.id
    backups = aws_s3_bucket.db_backups.id
    logs    = aws_s3_bucket.log_archives.id
  }
  bucket = each.value
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
```

Create `terraform/aws/rds.tf`:
```hcl
resource "aws_db_instance" "main" {
  identifier           = "${var.environment}-postgres"
  engine               = "postgres"
  engine_version       = "15"
  instance_class       = "db.t3.micro"
  allocated_storage    = 20
  db_name              = "appdb"
  username             = "postgres"
  password             = var.db_password
  multi_az             = false   # Set true for production
  skip_final_snapshot  = true
  backup_retention_period = 7

  vpc_security_group_ids = [aws_security_group.rds.id]
  db_subnet_group_name   = aws_db_subnet_group.main.name

  tags = { Environment = var.environment }
}
```

### Step 3: Apply Terraform

```bash
cd terraform/aws

# Initialize (downloads providers)
terraform init

# Preview what will be created
terraform plan -var="db_password=YourSecurePassword123"

# Apply (creates all AWS resources)
terraform apply -var="db_password=YourSecurePassword123"

# After work, to destroy all resources (save costs)
terraform destroy -var="db_password=YourSecurePassword123"
```

### Step 4: Push Docker Images to ECR

```bash
# Get account ID
ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGION=us-east-1

# Login to ECR
aws ecr get-login-password --region $REGION | \
  docker login --username AWS --password-stdin \
  $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com

# Build and push backend
docker build -t backend:latest ./backend
docker tag backend:latest $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/backend:latest
docker push $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/backend:latest

# Build and push frontend
docker build -t frontend:latest ./frontend
docker tag frontend:latest $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/frontend:latest
docker push $ACCOUNT_ID.dkr.ecr.$REGION.amazonaws.com/frontend:latest
```

---

## 🔧 PHASE 7 — CI/CD Pipeline (Week 4)

### GitLab CI/CD — `.gitlab-ci.yml`

```yaml
stages:
  - build
  - test
  - security
  - push
  - deploy-dev
  - deploy-staging
  - deploy-prod
  - notify

variables:
  DOCKER_REGISTRY: $CI_REGISTRY
  HELM_CHART_PATH: ./helm/microservices-app
  KUBE_NAMESPACE_DEV: microservices-dev
  KUBE_NAMESPACE_STAGING: microservices-staging
  KUBE_NAMESPACE_PROD: microservices-prod

# ─── BUILD ────────────────────────────────────────────────────────────────────

build-backend:
  stage: build
  image: docker:24
  services:
    - docker:24-dind
  script:
    - docker build -t backend:$CI_COMMIT_SHA ./backend
    - docker save backend:$CI_COMMIT_SHA > backend.tar
  artifacts:
    paths:
      - backend.tar

build-frontend:
  stage: build
  image: docker:24
  services:
    - docker:24-dind
  script:
    - docker build -t frontend:$CI_COMMIT_SHA ./frontend

# ─── TEST ────────────────────────────────────────────────────────────────────

test-backend:
  stage: test
  image: python:3.10
  script:
    - cd backend
    - pip install -r requirements.txt
    - pytest tests/ -v --tb=short

test-frontend:
  stage: test
  image: node:18
  script:
    - cd frontend
    - npm ci
    - npm test -- --watchAll=false

# ─── SECURITY ────────────────────────────────────────────────────────────────

trivy-scan:
  stage: security
  image: aquasec/trivy:latest
  script:
    - trivy image --exit-code 0 --severity HIGH,CRITICAL backend:$CI_COMMIT_SHA
    - trivy fs --exit-code 0 --severity HIGH,CRITICAL ./backend

kubesec-scan:
  stage: security
  image: kubesec/kubesec:latest
  script:
    - kubesec scan k8s/base/backend/deployment.yaml
    - kubesec scan k8s/base/frontend/deployment.yaml

sonarqube-scan:
  stage: security
  image: sonarsource/sonar-scanner-cli:latest
  script:
    - sonar-scanner
      -Dsonar.projectKey=$CI_PROJECT_NAME
      -Dsonar.sources=.
      -Dsonar.host.url=$SONAR_HOST_URL
      -Dsonar.login=$SONAR_TOKEN
  allow_failure: true

# ─── PUSH ─────────────────────────────────────────────────────────────────────

push-images:
  stage: push
  image: docker:24
  services:
    - docker:24-dind
  script:
    - docker login -u $CI_REGISTRY_USER -p $CI_REGISTRY_PASSWORD $CI_REGISTRY
    - docker tag backend:$CI_COMMIT_SHA $CI_REGISTRY_IMAGE/backend:$CI_COMMIT_SHA
    - docker tag backend:$CI_COMMIT_SHA $CI_REGISTRY_IMAGE/backend:latest
    - docker push $CI_REGISTRY_IMAGE/backend:$CI_COMMIT_SHA
    - docker push $CI_REGISTRY_IMAGE/backend:latest
    - docker tag frontend:$CI_COMMIT_SHA $CI_REGISTRY_IMAGE/frontend:$CI_COMMIT_SHA
    - docker push $CI_REGISTRY_IMAGE/frontend:$CI_COMMIT_SHA

# ─── DEPLOY ──────────────────────────────────────────────────────────────────

deploy-dev:
  stage: deploy-dev
  image: alpine/helm:3.12.0
  script:
    - helm upgrade --install microservices-app $HELM_CHART_PATH
        --namespace $KUBE_NAMESPACE_DEV
        --set backend.image.tag=$CI_COMMIT_SHA
        --set frontend.image.tag=$CI_COMMIT_SHA
        -f $HELM_CHART_PATH/values-dev.yaml
  environment:
    name: development
    url: https://dev.microservices.example.com
  only:
    - develop

deploy-staging:
  stage: deploy-staging
  image: alpine/helm:3.12.0
  script:
    - helm upgrade --install microservices-app $HELM_CHART_PATH
        --namespace $KUBE_NAMESPACE_STAGING
        --set backend.image.tag=$CI_COMMIT_SHA
        -f $HELM_CHART_PATH/values-staging.yaml
  environment:
    name: staging
    url: https://staging.microservices.example.com
  only:
    - main

deploy-prod:
  stage: deploy-prod
  image: alpine/helm:3.12.0
  script:
    - helm upgrade --install microservices-app $HELM_CHART_PATH
        --namespace $KUBE_NAMESPACE_PROD
        --set backend.image.tag=$CI_COMMIT_SHA
        -f $HELM_CHART_PATH/values-prod.yaml
  environment:
    name: production
    url: https://microservices.example.com
  when: manual
  only:
    - main

# ─── NOTIFY ──────────────────────────────────────────────────────────────────

notify-success:
  stage: notify
  image: curlimages/curl:latest
  script:
    - |
      curl -X POST $SLACK_WEBHOOK_URL \
        -H 'Content-type: application/json' \
        --data "{\"text\":\"✅ Deploy success: $CI_COMMIT_REF_NAME ($CI_COMMIT_SHORT_SHA)\"}"
  when: on_success
```

---

## 🔐 Security Best Practices Checklist

### Kubernetes Security
```bash
# Create RBAC roles
kubectl create role backend-role \
  --verb=get,list,watch \
  --resource=pods,services \
  -n microservices-dev

kubectl create rolebinding backend-binding \
  --role=backend-role \
  --serviceaccount=microservices-dev:default \
  -n microservices-dev

# Apply Network Policy (deny all by default)
kubectl apply -f - <<EOF
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: default-deny
  namespace: microservices-dev
spec:
  podSelector: {}
  policyTypes:
  - Ingress
  - Egress
EOF
```

### AWS Security Checklist
- Never hardcode AWS credentials — use IAM roles
- Enable S3 bucket versioning and encryption
- Use Security Groups with least-privilege rules
- Enable CloudTrail for audit logging
- Use AWS Secrets Manager for DB passwords

---

## 🧪 Testing

### Unit Tests
```bash
# Backend
cd backend
pip install -r requirements.txt
pytest tests/ -v

# Frontend
cd frontend
npm install
npm test -- --watchAll=false
```

### Integration Tests
```bash
# Run a temporary curl pod inside the cluster
kubectl run curl-test --image=curlimages/curl -i --tty --rm \
  -- curl http://backend-service.microservices-dev:5000/api/health
```

### Load Testing
```bash
# Install k6
brew install k6

# Create load-test.js
cat > load-test.js <<EOF
import http from 'k6/http';
import { check, sleep } from 'k6';

export let options = {
  vus: 100,
  duration: '30s',
};

export default function () {
  let res = http.get('http://backend-service:5000/api/tasks');
  check(res, { 'status was 200': (r) => r.status === 200 });
  sleep(1);
}
EOF

k6 run --vus 100 --duration 30s load-test.js
```

### Smoke Tests After Deployment
```bash
#!/bin/bash
# scripts/smoke-tests.sh

NAMESPACE=microservices-dev

echo "Running smoke tests..."

# Check all pods are running
RUNNING=$(kubectl get pods -n $NAMESPACE --field-selector=status.phase=Running | wc -l)
echo "Running pods: $RUNNING"

# Check backend health
kubectl run smoke-test --image=curlimages/curl --rm -i \
  -- curl -f http://backend-service.$NAMESPACE:5000/api/health

echo "Smoke tests passed!"
```

---

## 🔑 Quick Reference — All Port Forwards

| Service | Command | URL |
|---|---|---|
| ArgoCD | `kubectl port-forward svc/argocd-server -n argocd 8080:443` | https://localhost:8080 |
| Grafana | `kubectl port-forward svc/prometheus-grafana -n monitoring 3000:80` | http://localhost:3000 |
| Prometheus | `kubectl port-forward svc/prometheus-kube-prometheus-prometheus -n monitoring 9090:9090` | http://localhost:9090 |
| Kibana | `kubectl port-forward svc/kibana -n logging 5601:5601` | http://localhost:5601 |
| Elasticsearch | `kubectl port-forward svc/elasticsearch -n logging 9200:9200` | http://localhost:9200 |
| Frontend | `kubectl port-forward svc/frontend-service -n microservices-dev 8081:80` | http://localhost:8081 |
| Backend | `kubectl port-forward svc/backend-service -n microservices-dev 5000:5000` | http://localhost:5000 |

---

## ⚡ Useful Commands Cheat Sheet

```bash
# ── Kubernetes ─────────────────────────────────────────────────────────────
kubectl get all -n <namespace>
kubectl get pods -A                                    # All namespaces
kubectl describe pod <pod-name> -n <namespace>
kubectl logs -f <pod-name> -n <namespace>
kubectl exec -it <pod-name> -n <namespace> -- /bin/sh
kubectl delete pod <pod-name> -n <namespace>           # Force restart
kubectl top pods -n <namespace>                        # Resource usage

# ── Helm ───────────────────────────────────────────────────────────────────
helm list -A
helm history <release> -n <namespace>
helm rollback <release> <revision> -n <namespace>
helm uninstall <release> -n <namespace>
helm template <release> ./chart > rendered.yaml        # Debug rendering

# ── ArgoCD ──────────────────────────────────────────────────────────────────
argocd app list
argocd app sync <app-name>
argocd app rollback <app-name> <revision>
argocd app get <app-name>

# ── AWS ─────────────────────────────────────────────────────────────────────
aws ecs list-clusters
aws ecs describe-services --cluster <name> --services <svc>
aws s3 ls s3://<bucket>
aws rds describe-db-instances
aws logs tail /ecs/backend --follow

# ── Terraform ───────────────────────────────────────────────────────────────
terraform init
terraform validate
terraform plan
terraform apply
terraform output                                       # Show outputs
terraform destroy
```

---

## 🐛 Troubleshooting

### Pod stuck in `Pending`
```bash
kubectl describe pod <pod-name> -n <namespace>
# Look for: Insufficient CPU/Memory, PVC issues, image pull errors
kubectl get events -n <namespace> --sort-by='.lastTimestamp'
```

### Pod stuck in `CrashLoopBackOff`
```bash
kubectl logs <pod-name> -n <namespace> --previous
kubectl describe pod <pod-name> -n <namespace>
```

### Helm deployment fails
```bash
helm status <release> -n <namespace>
helm get notes <release> -n <namespace>
helm get manifest <release> -n <namespace>
```

### ArgoCD app out of sync
```bash
argocd app diff <app-name>
argocd app sync <app-name> --force
```

### Elasticsearch not healthy
```bash
curl http://localhost:9200/_cluster/health?pretty
curl http://localhost:9200/_cat/nodes?v
# If yellow: single node is normal, not critical
```

### Terraform errors
```bash
terraform refresh                                      # Sync state
terraform import aws_s3_bucket.main bucket-name        # Import existing
terraform state list                                   # View state
terraform state rm <resource>                          # Remove from state
```

---

## 📋 Submission Checklist

### Code Repository
- [ ] All Kubernetes manifests in `k8s/`
- [ ] Helm charts with dev/staging/prod values
- [ ] Kustomize overlays working
- [ ] Terraform configs for AWS
- [ ] Ansible playbooks
- [ ] `.gitlab-ci.yml` pipeline
- [ ] Dockerfiles for backend and frontend
- [ ] All docs in `docs/`

### Running Systems (Screenshot/Demo Evidence)
- [ ] `kubectl get pods -A` showing all pods Running
- [ ] ArgoCD UI showing app synced
- [ ] Grafana dashboard showing metrics
- [ ] Kibana showing logs flowing
- [ ] AWS Console showing ECS tasks, RDS, S3
- [ ] GitLab pipeline passing all stages

### AWS Resources (via Terraform)
- [ ] VPC with subnets created
- [ ] ECS cluster running tasks
- [ ] S3 buckets: static-assets, db-backups, log-archives
- [ ] RDS PostgreSQL running
- [ ] ALB configured
- [ ] CloudWatch logging active

---

## 📚 Official Documentation Links

| Tool | Docs URL |
|---|---|
| Kubernetes | https://kubernetes.io/docs/ |
| Helm | https://helm.sh/docs/ |
| Kustomize | https://kubectl.docs.kubernetes.io/guides/introduction/kustomize/ |
| ArgoCD | https://argo-cd.readthedocs.io/ |
| Prometheus | https://prometheus.io/docs/ |
| Grafana | https://grafana.com/docs/ |
| ELK Stack | https://www.elastic.co/guide/ |
| AWS ECS | https://docs.aws.amazon.com/ecs/ |
| Terraform AWS | https://registry.terraform.io/providers/hashicorp/aws/latest/docs |
| Trivy | https://aquasecurity.github.io/trivy/ |
| SonarQube | https://docs.sonarqube.org/ |
