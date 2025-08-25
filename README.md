# ArgoCD Learning Guide 🚀

This guide will help you master ArgoCD through hands-on practice with real examples.

## 📚 Learning Path

### 1. **Fundamentals** (Start Here)
- [What is ArgoCD?](./01-fundamentals/what-is-argocd.md)
- [Core Concepts](./01-fundamentals/core-concepts.md)
- [Installation & Setup](./01-fundamentals/installation.md)

### 2. **Basic Application Management**
- [Your First Application](./02-basic-apps/first-application.md)
- [Application Sources](./02-basic-apps/app-sources.md)
- [Sync Strategies](./02-basic-apps/sync-strategies.md)

### 3. **Advanced Configurations**
- [App of Apps Pattern](./03-advanced/app-of-apps.md)
- [ApplicationSets](./03-advanced/applicationsets.md)
- [Multi-cluster Management](./03-advanced/multi-cluster.md)

### 4. **Real-World Examples**
- [Microservices Deployment](./04-examples/microservices/README.md)
- [Helm Charts with ArgoCD](./04-examples/helm-apps/README.md)
- [Kustomize Applications](./04-examples/kustomize-apps/README.md)

### 5. **Best Practices & Troubleshooting**
- [GitOps Best Practices](./05-best-practices/gitops-practices.md)
- [Common Issues & Solutions](./05-best-practices/troubleshooting.md)
- [Security Considerations](./05-best-practices/security.md)

## 🛠️ Practice Environment

This repository contains:
- **Sample Applications**: Ready-to-deploy examples
- **ArgoCD Configurations**: Application manifests and settings
- **Exercises**: Hands-on challenges to test your knowledge
- **Troubleshooting Scenarios**: Common problems and solutions

## 🚀 Quick Start

1. **Prerequisites Check**:
   ```bash
   ./scripts/check-prerequisites.sh
   ```

2. **Setup Local Environment**:
   ```bash
   ./scripts/setup-local-env.sh
   ```

3. **Deploy Your First App**:
   ```bash
   kubectl apply -f applications/guestbook-simple.yaml
   ```

## 📖 Learning Objectives

By the end of this guide, you'll be able to:
- ✅ Set up and configure ArgoCD
- ✅ Deploy applications using GitOps principles
- ✅ Manage multi-environment deployments
- ✅ Troubleshoot common ArgoCD issues
- ✅ Implement advanced patterns like App of Apps
- ✅ Use ApplicationSets for dynamic application management
- ✅ Follow GitOps best practices

## 🎯 Progress Tracking

- [ ] Complete Fundamentals
- [ ] Deploy First Application  
- [ ] Practice Sync Strategies
- [ ] Implement App of Apps
- [ ] Use ApplicationSets
- [ ] Complete All Exercises

---

**Pro Tip**: Each section builds on the previous one, so follow the learning path in order for the best experience!
