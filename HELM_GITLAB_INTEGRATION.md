# 🚀 Helm + GitLab CI/CD Integration Guide

**تم تحديث pipeline لاستخدام Helm بدل Ansible للـ deployment**

---

## 📊 Updated Pipeline Stages

```
1. LINT           → flake8 check
2. TEST           → pytest + npm test
3. BUILD          → docker build backend + frontend
4. SECURITY       → Trivy + Kubesec scanning
5. PUSH           → 🆕 docker push to registry ⭐
6. DEPLOY         → 🆕 HELM DEPLOYMENT ⭐
   ├─ helm-lint
   ├─ deploy-helm-dev (auto)
   └─ deploy-helm-prod (manual)
7. NOTIFY         → Telegram notification
```

---

## 🎯 How Helm Deployment Works Now

### Stage 5: PUSH (نقل الصور)

```yaml
push-backend:
  stage: push
  image: docker:24.0.6
  script:
    - docker login -u $CI_REGISTRY_USER -p $CI_REGISTRY_PASSWORD $CI_REGISTRY
    - docker build -t $BACKEND_IMAGE -t $BACKEND_IMAGE_LATEST ./backend
    - docker push $BACKEND_IMAGE          # Tag: branch-name
    - docker push $BACKEND_IMAGE_LATEST   # Tag: latest
```

**ما يحصل:**
1. ✅ بناء image جديد
2. ✅ تسجيل دخول GitLab Registry
3. ✅ push الصورة مع tag الـ branch (مثلاً `main`)
4. ✅ push الـ latest tag

---

### Stage 6: DEPLOY (Helm Deployment)

#### 6a. helm-lint (التحقق من Chart)

```yaml
helm-lint:
  stage: deploy
  image: alpine/helm:3.12.0
  script:
    - helm lint ./helm/microservices-app
    - helm template microservices-app ./helm/microservices-app > /tmp/manifests.yaml
```

**ما يحصل:**
1. ✅ التحقق من صحة Helm chart
2. ✅ توليد manifests بدون تطبيق (dry-run)
3. ✅ التأكد من عدم وجود أخطاء

---

#### 6b. deploy-helm-dev (Development Auto-Deploy)

```yaml
deploy-helm-dev:
  stage: deploy
  image: alpine/helm:3.12.0
  needs: ["push-backend", "push-frontend", "helm-lint"]
  script:
    - helm upgrade --install microservices-app ./helm/microservices-app 
        --namespace default 
        --create-namespace 
        --set backend.image.tag=$CI_COMMIT_REF_SLUG        # branch-name
        --set frontend.image.tag=$CI_COMMIT_REF_SLUG 
        -f ./helm/microservices-app/values.yaml 
        --wait --timeout 5m
```

**ما يحصل:**
1. ✅ Set image tags من اسم الـ branch (مثلاً `main`)
2. ✅ قراءة `values.yaml` للـ dev settings
3. ✅ تطبيق Helm release
4. ✅ انتظار الـ pods تصير ready (5 دقائق max)
5. ✅ عرض status الـ pods

**Trigger**: يشتغل تلقائياً كل push على `main` branch

---

#### 6c. deploy-helm-prod (Production Manual Deploy)

```yaml
deploy-helm-prod:
  stage: deploy
  image: alpine/helm:3.12.0
  needs: ["push-backend", "push-frontend", "helm-lint"]
  script:
    - helm upgrade --install microservices-app ./helm/microservices-app 
        --namespace default 
        --create-namespace 
        --set backend.image.tag=$CI_COMMIT_SHA            # commit hash
        --set frontend.image.tag=$CI_COMMIT_SHA 
        -f ./helm/microservices-app/values-prod.yaml 
        --wait --timeout 5m
```

**ما يحصل:**
1. ✅ Set image tags من commit hash (مثلاً `f4df03b`)
2. ✅ قراءة `values-prod.yaml` للـ production settings
3. ✅ تطبيق Helm release مع production configs
4. ✅ انتظار الـ pods تصير ready

**Trigger**: يحتاج manual approval (زر في GitLab)

---

## 🔄 What Happens When You Push

```
git push origin main
    ↓
GitLab detects push
    ↓
Pipeline starts
    ↓
LINT → TEST → BUILD → SECURITY → PUSH → DEPLOY
    ↓
    └─ push-backend: build image + push to registry
    └─ push-frontend: build image + push to registry
    ↓
DEPLOY stage:
    ├─ helm-lint: validate chart ✓
    ├─ deploy-helm-dev: auto-deploy to dev ✓
    ├─ deploy-helm-prod: wait for manual click 🎯
    ↓
NOTIFY:
    └─ Send Telegram message ✅
```

---

## 📋 Values Files

### `values.yaml` (Dev)
```yaml
replicaCount: 2
backend:
  image:
    repository: registry.gitlab.com/hjjhhhhhhgi/microservices-devsecops/backend
    tag: main          # ← CI sets this dynamically
  service:
    port: 5000
frontend:
  image:
    repository: registry.gitlab.com/hjjhhhhhhgi/microservices-devsecops/frontend
    tag: main          # ← CI sets this dynamically
  service:
    port: 80
```

### `values-prod.yaml` (Production)
```yaml
replicaCount: 3        # More replicas for prod
backend:
  resources:
    requests:
      cpu: 200m
      memory: 256Mi
    limits:
      cpu: 1000m
      memory: 512Mi
frontend:
  resources:
    requests:
      cpu: 100m
      memory: 128Mi
    limits:
      cpu: 500m
      memory: 256Mi
```

---

## 🎮 How to Trigger Deployment

### Automatic (Development)
```bash
git commit -m "feature: add new API endpoint"
git push origin main
# ✅ Pipeline runs automatically
# ✅ helm-lint validates
# ✅ deploy-helm-dev deploys automatically
# ✅ Telegram notification sent
```

### Manual Approval (Production)
```bash
git push origin main
# Pipeline runs...
# At deploy-helm-prod job:
# 🔴 WAITING FOR APPROVAL
# Click the blue "play" button in GitLab UI
# ✅ Production deployment starts
```

---

## 🐛 Troubleshooting

### Issue: `docker push` fails

**Cause**: Registry credentials not set

**Fix**:
```bash
# GitLab automatically provides:
# - $CI_REGISTRY_USER (project deploy token)
# - $CI_REGISTRY_PASSWORD (project deploy token)
# - $CI_REGISTRY (registry.gitlab.com)

# Verify in GitLab:
# Settings → CI/CD → Variables → CI_REGISTRY* (protected)
```

---

### Issue: `helm upgrade` timeout

**Cause**: Pods not becoming ready in 5 minutes

**Fix**:
```bash
# Check pod logs
kubectl logs -n default deployment/backend

# Increase timeout in .gitlab-ci.yml
--timeout 10m   # Change from 5m to 10m
```

---

### Issue: Image not found in registry

**Cause**: Image tag mismatch

**Debug**:
```bash
# Check what tags were pushed
docker image ls | grep backend

# Check GitLab Registry
curl -H "PRIVATE-TOKEN: $GITLAB_TOKEN" \
  https://gitlab.com/api/v4/projects/ID/registry/repositories
```

---

## 📊 Helm Commands Used in Pipeline

```bash
# 1. Validate chart syntax
helm lint ./helm/microservices-app

# 2. See what will be deployed (dry-run)
helm template microservices-app ./helm/microservices-app

# 3. Deploy/Update release
helm upgrade --install microservices-app \
  ./helm/microservices-app \
  --namespace default \
  --create-namespace \
  --set backend.image.tag=main \
  --set frontend.image.tag=main \
  --wait --timeout 5m

# 4. Check deployment status
helm status microservices-app -n default

# 5. Rollback if needed
helm rollback microservices-app 1 -n default
```

---

## 🎯 Benefits of Helm over Ansible

| Feature | Ansible | Helm | Winner |
|---------|---------|------|--------|
| Kubernetes Native | ❌ | ✅ | Helm |
| Templating | Limited | Powerful | Helm |
| Version Management | Manual | Built-in | Helm |
| Rollback | Manual | One command | Helm |
| Package Management | ❌ | ✅ Helm Hub | Helm |
| Environment Management | Inventory files | values files | Helm |
| Learning Curve | Moderate | Steep | Ansible |
| Community Support | Large | Growing | Tie |

---

## 📝 Next Steps

1. **Monitor First Deployment**
   ```bash
   # Watch the pipeline
   https://gitlab.com/hjjhhhhhhgi/microservices-devsecops/-/pipelines
   
   # Check pod status
   kubectl get pods -n default
   ```

2. **Verify Deployment**
   ```bash
   curl http://microservices.local/api/tasks
   curl http://microservices.local/health
   ```

3. **Test Manual Approval**
   - Push to main
   - Wait for dev to deploy
   - Click deploy-helm-prod button
   - Verify production deployment

4. **Add More Values Files** (if needed)
   ```bash
   # For staging environment
   values-staging.yaml
   
   # Then add job:
   deploy-helm-staging:
     -f ./helm/microservices-app/values-staging.yaml
   ```

---

## ✨ Summary

✅ **Helm fully integrated with GitLab CI/CD**
✅ **Automatic dev deployments on push to main**
✅ **Manual production deployments with approval**
✅ **Image tagging with branch names and commit SHAs**
✅ **Values files for environment-specific configs**
✅ **Rollback capability with helm rollback**

**Status**: 🚀 Ready for production use!

