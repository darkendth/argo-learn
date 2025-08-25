#!/bin/bash
set -e

echo "🚀 Setting up ArgoCD Learning Environment"
echo "========================================="

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "❌ kubectl is not installed. Please install kubectl first."
    exit 1
fi

# Check if cluster is accessible
if ! kubectl cluster-info &> /dev/null; then
    echo "❌ No Kubernetes cluster accessible. Please set up a cluster first."
    echo "💡 Try: kind create cluster --name argocd-learning"
    echo "💡 Or: minikube start"
    exit 1
fi

echo "✅ Kubernetes cluster is accessible"

# Create ArgoCD namespace
echo "📦 Creating ArgoCD namespace..."
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -

# Install ArgoCD
echo "🔽 Installing ArgoCD..."
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# Wait for ArgoCD to be ready
echo "⏳ Waiting for ArgoCD to be ready (this may take a few minutes)..."
kubectl wait --for=condition=available --timeout=300s deployment/argocd-server -n argocd

echo "✅ ArgoCD is installed and ready!"

# Get admin password
echo "🔑 Getting ArgoCD admin password..."
ADMIN_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d)

echo ""
echo "🎉 Setup Complete!"
echo "=================="
echo "ArgoCD UI: https://localhost:8080"
echo "Username: admin"
echo "Password: $ADMIN_PASSWORD"
echo ""
echo "To access ArgoCD UI, run:"
echo "kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo ""
echo "To install ArgoCD CLI:"
echo "curl -sSL -o argocd https://github.com/argoproj/argo-cd/releases/latest/download/argocd-linux-amd64"
echo "chmod +x argocd"
echo "sudo mv argocd /usr/local/bin/argocd"
echo ""
echo "Happy learning! 🚀"
