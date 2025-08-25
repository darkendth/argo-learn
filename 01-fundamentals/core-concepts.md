# ArgoCD Core Concepts 🎯

## Quiz Answers from Previous Section 📝
1. **GitOps**: Using Git as the single source of truth for declarative infrastructure and applications
2. **Three states**: Desired State (Git), Live State (Cluster), Target State (What ArgoCD wants to apply)
3. **Git over kubectl**: Provides audit trails, review processes, rollback capabilities, and prevents configuration drift

---

## Essential ArgoCD Terminology

### 🚀 **Application**
The main ArgoCD resource that defines what to deploy and where.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: my-app
  namespace: argocd
spec:
  source:
    repoURL: https://github.com/user/my-app
    path: manifests
    targetRevision: HEAD
  destination:
    server: https://kubernetes.default.svc
    namespace: default
  project: default
```

### 📊 **Application States**

#### **Sync Status**
- **Synced**: Live state matches desired state
- **OutOfSync**: Live state differs from desired state
- **Unknown**: Unable to determine sync status

#### **Health Status** 
- **Healthy**: All resources are running as expected
- **Progressing**: Application is being updated
- **Degraded**: Some resources are unhealthy
- **Missing**: Resources don't exist in the cluster

### 🔄 **Sync Operations**

#### **Manual Sync**
```bash
# CLI command
argocd app sync my-app

# Or via UI - click "Sync" button
```

#### **Auto Sync**
```yaml
spec:
  syncPolicy:
    automated:
      prune: true      # Delete resources not in Git
      selfHeal: true   # Correct manual changes
```

### 🎛️ **Sync Policies**

#### **Sync Options**
```yaml
spec:
  syncPolicy:
    syncOptions:
    - CreateNamespace=true    # Create namespace if missing
    - PruneLast=true         # Delete resources after applying new ones
    - PrunePropagationPolicy=foreground
```

#### **Prune vs Self-Heal**
- **Prune**: Remove resources deleted from Git
- **Self-Heal**: Revert manual cluster changes back to Git state

### 🏗️ **Projects**
Logical grouping of applications with shared policies.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: production
spec:
  description: Production applications
  sourceRepos:
  - https://github.com/company/prod-apps
  destinations:
  - namespace: '*'
    server: https://prod-cluster
  roles:
  - name: prod-admin
    policies:
    - p, proj:production:prod-admin, applications, *, production/*, allow
```

### 📦 **Repository Types**

#### **Git Repository**
```yaml
spec:
  source:
    repoURL: https://github.com/user/app
    path: k8s
    targetRevision: v1.2.3  # branch, tag, or commit
```

#### **Helm Repository**
```yaml
spec:
  source:
    repoURL: https://charts.helm.sh/stable
    chart: nginx-ingress
    targetRevision: 4.0.6
    helm:
      values: |
        controller:
          service:
            type: LoadBalancer
```

### 🔧 **Tools Integration**

#### **Kustomize**
```yaml
spec:
  source:
    path: overlays/production
    kustomize:
      images:
      - my-app:v1.2.3
      commonLabels:
        environment: prod
```

#### **Helm**
```yaml
spec:
  source:
    path: helm-chart
    helm:
      valueFiles:
      - values-prod.yaml
      parameters:
      - name: image.tag
        value: v1.2.3
```

### 🔄 **ApplicationSet**
Creates multiple Applications dynamically.

```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: multi-env-app
spec:
  generators:
  - list:
      elements:
      - cluster: dev
        namespace: dev-app
      - cluster: staging  
        namespace: staging-app
  template:
    metadata:
      name: '{{cluster}}-app'
    spec:
      source:
        repoURL: https://github.com/user/app
        path: manifests
      destination:
        server: https://kubernetes.default.svc
        namespace: '{{namespace}}'
```

## Application Lifecycle 🔄

```
1. Create Application → 2. Sync → 3. Monitor → 4. Update → 5. Repeat
     (Define)          (Deploy)   (Watch)    (Change)
```

### Detailed Flow:
1. **Create**: Define Application resource in ArgoCD
2. **Detect**: ArgoCD detects new/changed Application
3. **Compare**: Compare Git (desired) vs Cluster (actual)
4. **Sync**: Apply changes to match desired state
5. **Monitor**: Continuously watch for drift
6. **Alert**: Notify on health/sync issues

## Common Patterns 🏗️

### **App of Apps**
Main application that deploys other applications:

```yaml
# bootstrap-app manages all other apps
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: bootstrap
spec:
  source:
    repoURL: https://github.com/company/argocd-apps
    path: applications/
  # This creates all the applications defined in the repo
```

### **Multi-Environment**
```
environments/
├── dev/
│   ├── app1/
│   └── app2/
├── staging/
│   ├── app1/
│   └── app2/
└── prod/
    ├── app1/
    └── app2/
```

## Hands-On Exercise 🧪

Try to predict what happens in this scenario:

```yaml
# Git Repository State
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx
spec:
  replicas: 3

# Current Cluster State  
# nginx deployment with replicas: 5 (someone ran kubectl scale)

# ArgoCD Application Settings
syncPolicy:
  automated:
    selfHeal: true
```

**What will ArgoCD do?** 
<details>
<summary>Click for answer</summary>
ArgoCD will detect the drift (replicas: 5 vs 3) and automatically scale back to 3 replicas because selfHeal is enabled.
</details>

## Next Steps
- [Installation & Setup](./installation.md) - Get ArgoCD running locally
- [Your First Application](../02-basic-apps/first-application.md) - Deploy something real!

## Key Takeaways 💡
- Applications define **what** and **where** to deploy
- Sync status shows if Git matches cluster
- Health status shows if resources are working
- Auto-sync can automatically fix drift
- Projects group applications with shared policies
