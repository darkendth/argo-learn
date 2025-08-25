# Your First ArgoCD Application 🎯

Let's deploy a real application to see ArgoCD in action! We'll use the classic Kubernetes guestbook app.

## What We're Building 🏗️

A simple web application that:
- Has a frontend web interface
- Uses Redis for data storage  
- Demonstrates basic Kubernetes concepts
- Shows ArgoCD sync and monitoring

## Step 1: Create Sample Manifests 📝

First, let's create the Kubernetes manifests that ArgoCD will deploy:

```bash
mkdir -p sample-apps/guestbook
cd sample-apps/guestbook
```

### Frontend Deployment
```yaml
# frontend-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: guestbook-ui
  labels:
    app: guestbook-ui
spec:
  replicas: 3
  selector:
    matchLabels:
      app: guestbook-ui
  template:
    metadata:
      labels:
        app: guestbook-ui
    spec:
      containers:
      - name: guestbook-ui
        image: gcr.io/heptio-images/ks-guestbook-demo:0.2
        ports:
        - containerPort: 80
          name: http
        env:
        - name: REDIS_HOST
          value: "redis-service"
        resources:
          requests:
            cpu: 100m
            memory: 128Mi
          limits:
            cpu: 200m
            memory: 256Mi
```

### Frontend Service
```yaml
# frontend-service.yaml
apiVersion: v1
kind: Service
metadata:
  name: guestbook-ui-service
  labels:
    app: guestbook-ui
spec:
  type: NodePort
  ports:
  - port: 80
    targetPort: 80
    protocol: TCP
  selector:
    app: guestbook-ui
```

### Redis Deployment
```yaml
# redis-deployment.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: redis
  labels:
    app: redis
spec:
  replicas: 1
  selector:
    matchLabels:
      app: redis
  template:
    metadata:
      labels:
        app: redis
    spec:
      containers:
      - name: redis
        image: redis:6.2-alpine
        ports:
        - containerPort: 6379
          name: redis
        resources:
          requests:
            cpu: 100m
            memory: 128Mi
          limits:
            cpu: 200m
            memory: 256Mi
```

### Redis Service
```yaml
# redis-service.yaml
apiVersion: v1
kind: Service
metadata:
  name: redis-service
  labels:
    app: redis
spec:
  ports:
  - port: 6379
    targetPort: 6379
    protocol: TCP
  selector:
    app: redis
```

## Step 2: Create ArgoCD Application 🚀

Now create the ArgoCD Application that will manage these resources:

```yaml
# ../applications/guestbook-app.yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: guestbook
  namespace: argocd
  labels:
    app: guestbook
  annotations:
    argocd.argoproj.io/sync-wave: "1"
spec:
  project: default
  source:
    repoURL: 'file://./sample-apps/guestbook'  # Local for learning
    path: '.'
    targetRevision: HEAD
  destination:
    server: 'https://kubernetes.default.svc'
    namespace: default
  syncPolicy:
    automated:
      prune: true
      selfHeal: false  # Let's manually sync first
    syncOptions:
    - CreateNamespace=true
    - PrunePropagationPolicy=foreground
    - PruneLast=true
  revisionHistoryLimit: 10
```

## Step 3: Deploy with ArgoCD 🎯

### Method 1: Using kubectl (Declarative)
```bash
# Apply the application manifest
kubectl apply -f applications/guestbook-app.yaml

# Check if application was created
kubectl get applications -n argocd
```

### Method 2: Using ArgoCD CLI (Imperative)
```bash
# Create application via CLI
argocd app create guestbook \
  --repo file://./sample-apps/guestbook \
  --path . \
  --dest-server https://kubernetes.default.svc \
  --dest-namespace default \
  --sync-policy automated \
  --auto-prune
```

### Method 3: Using Web UI (Interactive)
1. Open ArgoCD UI: https://localhost:8080
2. Click "New App" 
3. Fill in:
   - **Application Name**: guestbook
   - **Project**: default
   - **Repository URL**: Local path or Git URL
   - **Path**: .
   - **Cluster**: https://kubernetes.default.svc
   - **Namespace**: default
4. Click "Create"

## Step 4: Monitor the Deployment 📊

### Check Application Status
```bash
# List applications
argocd app list

# Get detailed info
argocd app get guestbook

# Watch sync progress
argocd app sync guestbook --watch
```

### Verify in Kubernetes
```bash
# Check pods
kubectl get pods -l app=guestbook-ui
kubectl get pods -l app=redis

# Check services
kubectl get svc

# Check deployment status
kubectl get deployments
```

## Step 5: Access Your Application 🌐

### Get Service URL
```bash
# If using NodePort
kubectl get svc guestbook-ui-service

# Port forward for local access
kubectl port-forward svc/guestbook-ui-service 8081:80

# Open in browser
open http://localhost:8081
```

You should see the guestbook interface where you can add messages!

## Step 6: Experience GitOps in Action 🔄

Let's see ArgoCD's power by making a change:

### 1. Scale the Application
Edit `frontend-deployment.yaml`:
```yaml
spec:
  replicas: 5  # Changed from 3 to 5
```

### 2. Watch ArgoCD Detect the Change
```bash
# Check sync status (should show OutOfSync)
argocd app get guestbook

# Sync the changes
argocd app sync guestbook

# Verify scaling
kubectl get pods -l app=guestbook-ui
```

### 3. Try Manual Drift Detection
```bash
# Manually scale down (simulate someone changing cluster directly)
kubectl scale deployment guestbook-ui --replicas=2

# Check ArgoCD status
argocd app get guestbook

# If selfHeal was enabled, ArgoCD would automatically fix this
# Let's manually sync to fix it
argocd app sync guestbook
```

## Understanding the UI 🖥️

In the ArgoCD web interface, you'll see:

### **Application Overview**
- **Health**: Healthy/Degraded/Progressing
- **Sync Status**: Synced/OutOfSync/Unknown  
- **Last Sync**: When last synchronized

### **Resource Tree**
- Visual representation of all resources
- Click on resources to see details
- Color coding for health status

### **Sync Options**
- **Sync**: Apply Git changes to cluster
- **Refresh**: Check for Git changes
- **Hard Refresh**: Force refresh from Git

## Common Operations 🛠️

### Manual Sync
```bash
argocd app sync guestbook
```

### Rollback to Previous Version
```bash
# List sync history
argocd app history guestbook

# Rollback to specific revision
argocd app rollback guestbook --revision 1
```

### Delete Application
```bash
# Delete app but keep resources
argocd app delete guestbook

# Delete app and all resources
argocd app delete guestbook --cascade
```

## Troubleshooting 🔍

### Application Won't Sync
```bash
# Check app details for errors
argocd app get guestbook

# Look at events
kubectl describe application guestbook -n argocd

# Check ArgoCD logs
kubectl logs -n argocd deployment/argocd-application-controller
```

### Resources Not Healthy
```bash
# Check pod logs
kubectl logs -l app=guestbook-ui

# Describe pods for events
kubectl describe pods -l app=guestbook-ui

# Check service endpoints
kubectl get endpoints
```

## Exercise: Try These Challenges 🧪

### Challenge 1: Add Resource Limits
Add CPU/memory limits to the Redis deployment and sync the changes.

### Challenge 2: Add an Ingress
Create an Ingress resource to expose the guestbook externally.

### Challenge 3: Environment Variables
Add a new environment variable to the frontend and observe the rolling update.

### Challenge 4: Enable Auto-Sync
Modify the Application to enable auto-sync and test automatic deployment of changes.

## Key Takeaways 💡

✅ **Applications define what to deploy and where**  
✅ **ArgoCD continuously monitors Git vs Cluster state**  
✅ **Sync operations bring cluster to desired state**  
✅ **UI provides visual feedback on application health**  
✅ **GitOps ensures audit trail and repeatability**

## What's Next? 🚀

- **[Application Sources](./app-sources.md)** - Learn different ways to structure your apps
- **[Sync Strategies](./sync-strategies.md)** - Master automatic and manual sync options
- **[Advanced Patterns](../03-advanced/app-of-apps.md)** - Scale to multiple applications

Great job! You've deployed your first GitOps application with ArgoCD! 🎉
