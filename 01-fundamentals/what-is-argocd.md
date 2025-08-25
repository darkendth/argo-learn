# What is ArgoCD? 🤖

## Overview
ArgoCD is a **declarative, GitOps continuous delivery tool** for Kubernetes. It follows the GitOps pattern of using Git repositories as the source of truth for defining the desired application state.

## Key Benefits

### 🔄 **GitOps Workflow**
- Git repository contains your desired application state
- ArgoCD automatically syncs your cluster to match Git
- Changes are tracked and auditable

### 🎯 **Declarative Configuration**
```yaml
# Instead of: kubectl apply -f deployment.yaml
# You define: What should exist, not how to create it
apiVersion: argoproj.io/v1alpha1
kind: Application
spec:
  source:
    repoURL: https://github.com/user/app-config
    path: k8s-manifests
  destination:
    server: https://kubernetes.default.svc
```

### 🔒 **Security & Compliance**
- All changes go through Git (PR reviews, approval workflows)
- Full audit trail of who changed what and when
- No direct kubectl access needed for deployments

## How ArgoCD Works

```
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│   Git Repo  │───▶│   ArgoCD    │───▶│  Kubernetes │
│ (Source of  │    │ (Controller)│    │  (Target)   │
│   Truth)    │    │             │    │             │
└─────────────┘    └─────────────┘    └─────────────┘
```

## Core Architecture

### **Application Controller**
- Monitors Git repositories for changes
- Compares desired state (Git) vs actual state (cluster)
- Performs sync operations when drift is detected

### **API Server**
- Provides REST API and gRPC interface
- Manages application definitions and sync policies
- Handles authentication and authorization

### **Repository Server**
- Clones Git repositories
- Generates Kubernetes manifests
- Supports Helm, Kustomize, and raw YAML

### **Web UI**
- Visual dashboard for applications
- Real-time sync status and health monitoring
- Manual sync triggers and rollback capabilities

## Real-World Example

Imagine you have a web application:

```bash
my-app/
├── src/                    # Application source code
├── Dockerfile             # Container build instructions  
└── k8s-manifests/         # Kubernetes deployment configs
    ├── deployment.yaml
    ├── service.yaml
    └── ingress.yaml
```

**Traditional CI/CD:**
1. Code changes → CI builds image → CI deploys to cluster
2. No visibility into what's actually running
3. Deployment scripts can drift from reality

**With ArgoCD:**
1. Code changes → CI builds image → Updates k8s-manifests/
2. ArgoCD sees Git changes → Syncs cluster automatically
3. Always know exactly what's deployed (Git = Truth)

## When to Use ArgoCD

### ✅ **Perfect For:**
- Teams adopting GitOps practices
- Multi-environment deployments (dev, staging, prod)
- Organizations requiring audit trails
- Managing multiple applications across clusters

### ⚠️ **Consider Alternatives When:**
- Simple single-app deployments
- Existing CI/CD pipeline works well
- Team not ready for GitOps mindset shift

## Next Steps
- [Core Concepts](./core-concepts.md) - Learn ArgoCD terminology
- [Installation](./installation.md) - Set up ArgoCD locally

## Quick Quiz 🧠
1. What does "GitOps" mean?
2. What are the three main states ArgoCD cares about?
3. Why is Git the "source of truth" better than direct kubectl commands?

*(Answers in core-concepts.md)*
