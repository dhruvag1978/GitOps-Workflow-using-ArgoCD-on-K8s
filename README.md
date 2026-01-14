# GitOps Workflow with ArgoCD on Kubernetes

## Project Overview
This project demonstrates a complete GitOps implementation using ArgoCD to automatically sync and deploy applications to Kubernetes from a Git repository.

## Prerequisites
- Docker Desktop (with Kubernetes enabled)
- kubectl CLI
- Git
- Windows PowerShell

## Architecture
- **Kubernetes Cluster**: Local K8s via Docker Desktop
- **GitOps Tool**: ArgoCD
- **Sample Application**: Nginx web server
- **Git Repository**: This repo contains all Kubernetes manifests

## Project Structure
```
.
├── app-manifests/          # Application deployment manifests
│   ├── deployment.yaml     # Nginx deployment
│   ├── service.yaml        # Nginx service
│   └── namespace.yaml      # Application namespace
├── argocd-setup/           # ArgoCD installation files
│   └── install.yaml        # ArgoCD installation manifest
├── scripts/                # PowerShell automation scripts
│   ├── 01-setup-cluster.ps1
│   ├── 02-install-argocd.ps1
│   ├── 03-configure-app.ps1
│   └── 04-update-version.ps1
├── docs/                   # Documentation and screenshots
│   └── gitops-flow.md
└── README.md
```

## Quick Start

### Step 1: Start Docker Desktop
Ensure Docker Desktop is running with Kubernetes enabled.

### Step 2: Setup Kubernetes Cluster
```powershell
.\scripts\01-setup-cluster.ps1
```

### Step 3: Install ArgoCD
```powershell
.\scripts\02-install-argocd.ps1
```

### Step 4: Configure Application in ArgoCD
```powershell
.\scripts\03-configure-app.ps1
```

### Step 5: Update Application Version
```powershell
.\scripts\04-update-version.ps1
```

## Accessing ArgoCD UI
- URL: https://localhost:8080
- Username: admin
- Password: (Retrieved by script)

## GitOps Workflow
1. Developer commits changes to Git repository
2. ArgoCD detects changes in the repository
3. ArgoCD automatically syncs the desired state
4. Kubernetes cluster is updated to match Git state
5. Application is deployed/updated automatically

## Resume Line
"Implemented GitOps pipeline using ArgoCD and Kubernetes to automate application deployments with Git-based version control, achieving zero-downtime updates and declarative infrastructure management"

## Cleanup
```powershell
kubectl delete namespace argocd
kubectl delete namespace demo-app
```
