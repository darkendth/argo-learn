# ArgoCD Quick Reference 📋

## Essential CLI Commands

### Application Management
```bash
# Create application
argocd app create my-app --repo https://github.com/user/repo --path manifests --dest-server https://kubernetes.default.svc --dest-namespace default

# List applications
argocd app list

# Get application details
argocd app get my-app

# Sync application
argocd app sync my-app

# Delete application
argocd app delete my-app

# Rollback to previous revision
argocd app rollback my-app --revision 2
```

### Monitoring & Troubleshooting
```bash
# Watch sync progress
argocd app sync my-app --watch

# Get sync history
argocd app history my-app

# Show last operation details
argocd app get my-app --show-operation

# Refresh application (check for changes)
argocd app get my-app --refresh

# Hard refresh (force refresh from Git)
argocd app get my-app --hard-refresh
```

### Repository Management
```bash
# Add Git repository
argocd repo add https://github.com/user/my-configs

# List repositories
argocd repo list

# Remove repository
argocd repo rm https://github.com/user/my-configs
```

## Common Kubectl Commands

### ArgoCD Resources
```bash
# Get all applications
kubectl get applications -n argocd

# Describe application
kubectl describe application my-app -n argocd

# Get ArgoCD pods status
kubectl get pods -n argocd

# Check ArgoCD logs
kubectl logs -n argocd deployment/argocd-server
kubectl logs -n argocd deployment/argocd-application-controller
```

### Application Resources
```bash
# Get all resources in namespace
kubectl get all -n my-app-namespace

# Check pod logs
kubectl logs -l app=my-app

# Describe pods for troubleshooting
kubectl describe pods -l app=my-app

# Port forward to access application
kubectl port-forward svc/my-app-service 8080:80
```

## Application YAML Templates

### Basic Application
```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: my-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/user/my-app
    path: k8s
    targetRevision: HEAD
  destination:
    server: https://kubernetes.default.svc
    namespace: my-app
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
    syncOptions:
    - CreateNamespace=true
```

### Helm Application
```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: my-helm-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://charts.helm.sh/stable
    chart: nginx-ingress
    targetRevision: 4.0.6
    helm:
      valueFiles:
      - values-prod.yaml
      parameters:
      - name: controller.service.type
        value: LoadBalancer
  destination:
    server: https://kubernetes.default.svc
    namespace: ingress-nginx
```

### Kustomize Application
```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: my-kustomize-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/user/my-app
    path: overlays/production
    targetRevision: HEAD
    kustomize:
      images:
      - my-app:v1.2.3
      commonLabels:
        environment: production
  destination:
    server: https://kubernetes.default.svc
    namespace: production
```

## Sync Policy Options

### Automated Sync
```yaml
syncPolicy:
  automated:
    prune: true       # Delete resources not in Git
    selfHeal: true    # Correct manual changes
```

### Manual Sync Only
```yaml
syncPolicy:
  # No automated section = manual sync only
  syncOptions:
  - CreateNamespace=true
```

### Sync Options
```yaml
syncPolicy:
  syncOptions:
  - CreateNamespace=true              # Create target namespace if missing
  - PrunePropagationPolicy=foreground # How to delete resources
  - PruneLast=true                   # Delete resources after applying new ones
  - ApplyOutOfSyncOnly=true          # Only apply out-of-sync resources
  - Validate=false                   # Skip kubectl validation
```

## Project Configuration

### Basic Project
```yaml
apiVersion: argoproj.io/v1alpha1
kind: AppProject
metadata:
  name: my-project
  namespace: argocd
spec:
  description: My application project
  sourceRepos:
  - https://github.com/my-org/*
  destinations:
  - namespace: '*'
    server: https://kubernetes.default.svc
  clusterResourceWhitelist:
  - group: ''
    kind: Namespace
  namespaceResourceBlacklist:
  - group: ''
    kind: Secret
```

## ApplicationSet Patterns

### List Generator
```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: multi-env-apps
spec:
  generators:
  - list:
      elements:
      - cluster: dev
        namespace: dev-namespace
      - cluster: prod
        namespace: prod-namespace
  template:
    metadata:
      name: '{{cluster}}-my-app'
    spec:
      source:
        repoURL: https://github.com/user/my-app
        path: overlays/{{cluster}}
      destination:
        server: https://kubernetes.default.svc
        namespace: '{{namespace}}'
```

### Git Directory Generator
```yaml
apiVersion: argoproj.io/v1alpha1
kind: ApplicationSet
metadata:
  name: git-dirs
spec:
  generators:
  - git:
      repoURL: https://github.com/user/multi-app-repo
      revision: HEAD
      directories:
      - path: apps/*
  template:
    metadata:
      name: '{{path.basename}}'
    spec:
      source:
        repoURL: https://github.com/user/multi-app-repo
        path: '{{path}}'
      destination:
        server: https://kubernetes.default.svc
        namespace: '{{path.basename}}'
```

## Troubleshooting Guide

### Application Won't Sync
1. Check application status: `argocd app get my-app`
2. Check repository access: `argocd repo list`
3. Verify YAML syntax in Git repository
4. Check ArgoCD server logs: `kubectl logs -n argocd deployment/argocd-server`

### Resources Not Healthy
1. Check pod status: `kubectl get pods -n my-app-namespace`
2. Check pod logs: `kubectl logs -l app=my-app`
3. Check events: `kubectl get events -n my-app-namespace --sort-by=.metadata.creationTimestamp`
4. Verify resource definitions in Git

### Sync Takes Too Long
1. Check if resources are large (like CRDs)
2. Enable parallel sync: Add annotation `argocd.argoproj.io/sync-options: Prune=false`
3. Use sync waves to control order
4. Check network connectivity to Git repository

### Permission Issues
1. Verify ArgoCD has access to target namespace
2. Check AppProject permissions
3. Verify repository credentials
4. Check RBAC configurations

## Environment Setup Commands

### Local Development
```bash
# Create local cluster
kind create cluster --name argocd-learning

# Install ArgoCD
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Get admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

# Port forward
kubectl port-forward svc/argocd-server -n argocd 8080:443

# Install CLI (Linux)
curl -sSL -o argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64
chmod +x argocd && sudo mv argocd /usr/local/bin/
```

### Production Considerations
```bash
# Use Helm for production installation
helm repo add argo https://argoproj.github.io/argo-helm
helm install argocd argo/argo-cd -n argocd --create-namespace

# Configure ingress
# Set up RBAC
# Configure SSO (OIDC/SAML)
# Set up monitoring and alerts
```

## Useful Annotations

```yaml
# Application annotations
metadata:
  annotations:
    # Sync wave (order of sync)
    argocd.argoproj.io/sync-wave: "1"
    
    # Sync options
    argocd.argoproj.io/sync-options: Prune=false,Delete=false
    
    # Compare options
    argocd.argoproj.io/compare-options: IgnoreExtraneous
    
    # Refresh interval
    argocd.argoproj.io/refresh: normal
```

## Health Check Customization

```yaml
# Custom health check for CRD
apiVersion: v1
kind: ConfigMap
metadata:
  name: argocd-cm
  namespace: argocd
data:
  resource.customizations.health.my-crd_v1alpha1_MyResource: |
    hs = {}
    if obj.status ~= nil then
      if obj.status.phase == "Ready" then
        hs.status = "Healthy"
        hs.message = "Resource is ready"
      else
        hs.status = "Progressing"
        hs.message = "Resource is not ready yet"
      end
    end
    return hs
```

## Quick URLs

- **ArgoCD Documentation**: https://argo-cd.readthedocs.io/
- **Example Applications**: https://github.com/argoproj/argocd-example-apps
- **Best Practices**: https://argo-cd.readthedocs.io/en/stable/user-guide/best_practices/
- **Troubleshooting**: https://argo-cd.readthedocs.io/en/stable/operator-manual/troubleshooting/
