# ArgoCD Installation & Setup 🔧

## Prerequisites ✅

Before installing ArgoCD, you need:
- Kubernetes cluster (local or remote)
- `kubectl` configured to access your cluster
- Basic understanding of Kubernetes concepts

### Check Prerequisites
```bash
# Check kubectl access
kubectl cluster-info

# Check if you can create namespaces (admin access)
kubectl auth can-i create namespaces

# Recommended: Check Kubernetes version (1.19+)
kubectl version --short
```

## Installation Options 🎯

### Option 1: Quick Start (Recommended for Learning)

#### 1. Create ArgoCD Namespace
```bash
kubectl create namespace argocd
```

#### 2. Install ArgoCD
```bash
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

#### 3. Wait for Pods to Start
```bash
# Watch pods come up (Ctrl+C to exit)
kubectl get pods -n argocd -w

# Or check status
kubectl get pods -n argocd
```

You should see pods like:
```
NAME                                  READY   STATUS    RESTARTS   AGE
argocd-application-controller-0       1/1     Running   0          2m
argocd-dex-server-xxx                1/1     Running   0          2m
argocd-redis-xxx                     1/1     Running   0          2m
argocd-repo-server-xxx               1/1     Running   0          2m
argocd-server-xxx                    1/1     Running   0          2m
```

### Option 2: Using Helm (Production-Ready)

#### 1. Add ArgoCD Helm Repository
```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
```

#### 2. Create Custom Values
```yaml
# values.yaml
server:
  service:
    type: LoadBalancer
  config:
    repositories: |
      - type: git
        url: https://github.com/argoproj/argocd-example-apps.git
  extraArgs:
    - --insecure
```

#### 3. Install with Helm
```bash
helm install argocd argo/argo-cd -n argocd --create-namespace -f values.yaml
```

## Access ArgoCD UI 🖥️

### Method 1: Port Forward (Easiest)
```bash
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

Then open: https://localhost:8080

### Method 2: LoadBalancer (Cloud)
```bash
kubectl patch svc argocd-server -n argocd -p '{"spec": {"type": "LoadBalancer"}}'

# Get external IP
kubectl get svc argocd-server -n argocd
```

### Method 3: Ingress (Advanced)
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: argocd-server
  namespace: argocd
  annotations:
    kubernetes.io/ingress.class: nginx
    nginx.ingress.kubernetes.io/ssl-redirect: "true"
    nginx.ingress.kubernetes.io/force-ssl-redirect: "true"
spec:
  rules:
  - host: argocd.example.com
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: argocd-server
            port:
              number: 443
```

## Get Admin Password 🔑

```bash
# Get initial admin password
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d; echo
```

**Default Credentials:**
- Username: `admin`
- Password: Output from above command

## Install ArgoCD CLI 💻

### Linux/Mac
```bash
# Download latest version
curl -sSL -o argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64

# Make executable
chmod +x argocd

# Move to PATH
sudo mv argocd /usr/local/bin/argocd

# Verify installation
argocd version
```

### Using Package Managers
```bash
# Homebrew (Mac)
brew install argocd

# Chocolatey (Windows)
choco install argocd-cli

# Arch Linux
sudo pacman -S argocd
```

## Configure CLI 🔧

### Login to ArgoCD
```bash
# Port-forward method
kubectl port-forward svc/argocd-server -n argocd 8080:443 &

# Login (in another terminal)
argocd login localhost:8080

# Enter admin credentials when prompted
```

### Useful CLI Commands
```bash
# List applications
argocd app list

# Get application details
argocd app get my-app

# Sync application
argocd app sync my-app

# Check server version
argocd version

# Get current context
argocd context
```

## Local Development Setup 🏠

For learning and testing, here's a complete local setup:

### 1. Start Local Kubernetes
```bash
# Using kind (Kubernetes in Docker)
kind create cluster --name argocd-learning

# Or using minikube
minikube start --profile argocd-learning
```

### 2. Install ArgoCD
```bash
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
```

### 3. Quick Access Script
```bash
#!/bin/bash
# save as: start-argocd.sh

echo "Starting ArgoCD port-forward..."
kubectl port-forward svc/argocd-server -n argocd 8080:443 &

echo "Getting admin password..."
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d

echo ""
echo "ArgoCD UI: https://localhost:8080"
echo "Username: admin"
echo "Password: (shown above)"
```

## Troubleshooting 🔍

### Common Issues

#### 1. Pods Not Starting
```bash
# Check pod status
kubectl describe pods -n argocd

# Check resources
kubectl top nodes
kubectl describe nodes
```

#### 2. Can't Access UI
```bash
# Check service
kubectl get svc -n argocd

# Check port-forward
ps aux | grep port-forward
kill <pid>  # Kill old port-forward
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

#### 3. CLI Connection Issues
```bash
# Check if server is running
kubectl get pods -n argocd

# Try different connection methods
argocd login localhost:8080 --insecure
argocd login <external-ip>:443
```

## Verification ✅

After installation, verify everything works:

```bash
# 1. Check all pods are running
kubectl get pods -n argocd

# 2. Access UI at https://localhost:8080
kubectl port-forward svc/argocd-server -n argocd 8080:443 &

# 3. Test CLI login
argocd login localhost:8080 --insecure

# 4. List applications (should be empty initially)
argocd app list
```

## What's Next? 🚀

Now that ArgoCD is installed:

1. **[Deploy Your First Application](../02-basic-apps/first-application.md)** - Create a simple app
2. **Explore the UI** - Navigate around the dashboard
3. **Try CLI Commands** - Get familiar with argocd CLI
4. **Check out Examples** - Look at the sample applications

## Configuration Tips 💡

### Change Admin Password
```bash
# Login first
argocd login localhost:8080

# Update password
argocd account update-password
```

### Add Git Repository
```bash
# Via CLI
argocd repo add https://github.com/user/my-app-configs

# Or via UI: Settings → Repositories → Connect Repo
```

### Enable Auto-Sync Globally
```yaml
# In argocd-cm ConfigMap
apiVersion: v1
kind: ConfigMap
metadata:
  name: argocd-cm
  namespace: argocd
data:
  application.instanceLabelKey: argocd.argoproj.io/instance
  server.enable.default.ingress: "false"
  policy.default: role:readonly
  policy.csv: |
    p, role:admin, applications, *, *, allow
    g, argocd-admins, role:admin
```

Ready to deploy your first application? Let's go! 🎯
