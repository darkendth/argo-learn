#!/bin/bash

echo "🔍 ArgoCD Prerequisites Check"
echo "============================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

check_passed=true

# Function to check if command exists
check_command() {
    if command -v "$1" &> /dev/null; then
        echo -e "✅ $1 is installed"
        if [ "$1" = "kubectl" ]; then
            kubectl version --client --short 2>/dev/null || echo "   (version check failed)"
        fi
    else
        echo -e "❌ $1 is NOT installed"
        echo -e "${YELLOW}   Install: $2${NC}"
        check_passed=false
    fi
}

# Function to check Kubernetes cluster
check_k8s_cluster() {
    echo ""
    echo "🔗 Checking Kubernetes Cluster Access..."
    
    if kubectl cluster-info &> /dev/null; then
        echo -e "✅ Kubernetes cluster is accessible"
        
        # Check cluster version
        k8s_version=$(kubectl version --short 2>/dev/null | grep "Server Version" | cut -d' ' -f3 || echo "unknown")
        echo -e "   Server version: $k8s_version"
        
        # Check if we can create namespaces (admin permissions)
        if kubectl auth can-i create namespaces &> /dev/null; then
            echo -e "✅ You have admin permissions"
        else
            echo -e "⚠️  Limited permissions (you may not be able to install ArgoCD)"
            check_passed=false
        fi
        
        # Show current context
        current_context=$(kubectl config current-context 2>/dev/null || echo "none")
        echo -e "   Current context: $current_context"
        
    else
        echo -e "❌ Cannot access Kubernetes cluster"
        echo -e "${YELLOW}   Try one of these:${NC}"
        echo -e "${YELLOW}   - kind create cluster --name argocd-learning${NC}"
        echo -e "${YELLOW}   - minikube start${NC}"
        echo -e "${YELLOW}   - Check your kubeconfig: kubectl config view${NC}"
        check_passed=false
    fi
}

# Check required tools
echo "🛠️  Checking Required Tools..."
check_command "kubectl" "curl -LO 'https://dl.k8s.io/release/\$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl'"
check_command "curl" "sudo apt-get install curl (or equivalent for your OS)"

# Check optional but recommended tools
echo ""
echo "🔧 Checking Optional Tools..."
check_command "kind" "https://kind.sigs.k8s.io/docs/user/quick-start/#installation"
check_command "docker" "https://docs.docker.com/get-docker/"
check_command "helm" "curl https://get.helm.sh/helm-v3.12.0-linux-amd64.tar.gz | tar xz && sudo mv linux-amd64/helm /usr/local/bin/"
check_command "argocd" "./setup-local-env.sh (will provide instructions)"

# Check Kubernetes cluster
check_k8s_cluster

# Check system resources
echo ""
echo "💻 Checking System Resources..."
if command -v free &> /dev/null; then
    available_ram=$(free -h | awk '/^Mem:/ {print $7}')
    echo -e "   Available RAM: $available_ram"
    
    # Basic check (very rough)
    available_ram_mb=$(free -m | awk '/^Mem:/ {print $7}')
    if [ "$available_ram_mb" -lt 2048 ]; then
        echo -e "⚠️  You might need at least 2GB RAM for ArgoCD"
    fi
fi

if command -v df &> /dev/null; then
    available_disk=$(df -h . | awk 'NR==2 {print $4}')
    echo -e "   Available disk space: $available_disk"
fi

# Summary
echo ""
echo "📊 Summary"
echo "=========="

if [ "$check_passed" = true ]; then
    echo -e "${GREEN}🎉 All prerequisites met! You're ready to start learning ArgoCD.${NC}"
    echo ""
    echo -e "Next steps:"
    echo -e "1. Run: ${YELLOW}./scripts/setup-local-env.sh${NC}"
    echo -e "2. Follow the learning guide: ${YELLOW}README.md${NC}"
else
    echo -e "${RED}❌ Some prerequisites are missing. Please install the required tools first.${NC}"
    echo ""
    echo -e "After installing missing prerequisites, run this check again:"
    echo -e "${YELLOW}./scripts/check-prerequisites.sh${NC}"
fi

echo ""
echo "📚 Useful Resources:"
echo "- ArgoCD Documentation: https://argo-cd.readthedocs.io/"
echo "- Kubernetes Documentation: https://kubernetes.io/docs/"
echo "- This Learning Guide: $(pwd)/README.md"
