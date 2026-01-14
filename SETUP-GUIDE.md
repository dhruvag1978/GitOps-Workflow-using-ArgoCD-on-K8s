# Complete Setup Guide - GitOps with ArgoCD

## Prerequisites Checklist
- [ ] Docker Desktop installed and running
- [ ] Kubernetes enabled in Docker Desktop
- [ ] kubectl CLI installed
- [ ] Git installed
- [ ] GitHub account created

## Step-by-Step Setup Instructions

### Phase 1: Environment Preparation

#### 1. Start Docker Desktop
**IMPORTANT: You MUST start Docker Desktop before proceeding!**

1. Open Docker Desktop application
2. Wait for it to fully start (whale icon in system tray should be steady)
3. Go to Settings → Kubernetes
4. Check "Enable Kubernetes"
5. Click "Apply & Restart"
6. Wait for Kubernetes to start (green indicator)

#### 2. Verify Installation
Open PowerShell and run:
```powershell
docker --version
kubectl version --client
git --version
```

All commands should return version information.

### Phase 2: Project Setup

#### 3. Navigate to Project Directory
```powershell
cd path\to\gitops-argocd-project
```

#### 4. Run Setup Script
```powershell
.\scripts\01-setup-cluster.ps1
```

This script will:
- Verify Docker Desktop is running
- Check kubectl installation
- Verify Kubernetes cluster accessibility
- Display cluster information

**Expected Output:**
- ✓ Docker Desktop is running
- ✓ kubectl is installed
- ✓ Kubernetes cluster is accessible

### Phase 3: ArgoCD Installation

#### 5. Install ArgoCD
```powershell
.\scripts\02-install-argocd.ps1
```

This script will:
- Create ArgoCD namespace
- Install ArgoCD components
- Wait for pods to be ready (2-3 minutes)
- Retrieve admin password
- Save credentials to file

**Expected Output:**
- ArgoCD credentials displayed
- Credentials saved to `argocd-credentials.txt`

**Wait Time:** 2-3 minutes for all pods to be ready

### Phase 4: Git Repository Setup

#### 6. Create GitHub Repository
1. Go to https://github.com
2. Click "New repository"
3. Name: `gitops-argocd-demo` (or your choice)
4. Keep it Public
5. Do NOT initialize with README
6. Click "Create repository"

#### 7. Initialize Local Git Repository
```powershell
git init
git add .
git commit -m "Initial commit: GitOps project setup"
```

#### 8. Push to GitHub
Replace `YOUR_USERNAME` and `YOUR_REPO` with your values:
```powershell
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
git branch -M main
git push -u origin main
```

### Phase 5: ArgoCD Configuration

#### 9. Configure Application in ArgoCD
```powershell
.\scripts\03-configure-app.ps1
```

This script will:
- Check Git repository status
- Prompt for GitHub repository URL
- Create ArgoCD Application manifest
- Deploy application to ArgoCD
- Start port-forward to ArgoCD UI

**You will be prompted for:**
- Confirmation that code is pushed to GitHub
- Your GitHub repository URL

**Expected Output:**
- ArgoCD Application created
- Port-forward started in new window
- Access URL displayed

#### 10. Access ArgoCD UI
1. Open browser
2. Navigate to: https://localhost:8080
3. Accept security warning (self-signed certificate)
4. Login with credentials from `argocd-credentials.txt`
   - Username: `admin`
   - Password: (from file)

**What You Should See:**
- Application: `demo-nginx-app`
- Status: Synced (green checkmark)
- Health: Healthy (green heart)

### Phase 6: Testing GitOps Workflow

#### 11. Update Application Version
```powershell
.\scripts\04-update-version.ps1
```

This script will:
- Update Nginx version from 1.21 to 1.23
- Commit changes to Git
- Push changes to GitHub
- Display monitoring commands

**Expected Output:**
- Version updated in deployment.yaml
- Changes committed and pushed
- Instructions for monitoring sync

#### 12. Observe GitOps in Action

**In ArgoCD UI:**
1. Watch application status change to "OutOfSync"
2. See ArgoCD automatically sync (within 3 minutes)
3. Watch status change to "Syncing"
4. Finally see "Synced" and "Healthy"

**In PowerShell:**
```powershell
# Watch rollout progress
kubectl rollout status deployment/nginx-app -n demo-app

# Check pod versions
kubectl get pods -n demo-app -o wide

# View ArgoCD application status
kubectl get application demo-nginx-app -n argocd
```

## Screenshots to Capture

### 1. ArgoCD Dashboard
- Shows all applications
- Sync and health status

### 2. Application Details (Before Update)
- Resource tree
- Nginx version 1.21

### 3. Git Commit
- Show commit updating version

### 4. ArgoCD Syncing
- OutOfSync status
- Syncing in progress

### 5. Application Details (After Update)
- Updated resource tree
- Nginx version 1.23
- Synced and Healthy status

### 6. Kubernetes Pods
```powershell
kubectl get pods -n demo-app -o wide
```

## Troubleshooting

### Docker Desktop Not Running
**Error:** "Docker Desktop is not running"
**Solution:** Start Docker Desktop and wait for it to fully initialize

### Kubernetes Not Enabled
**Error:** "Kubernetes cluster is not accessible"
**Solution:** Enable Kubernetes in Docker Desktop settings

### ArgoCD Pods Not Ready
**Error:** Pods stuck in Pending or CrashLoopBackOff
**Solution:**
```powershell
kubectl get pods -n argocd
kubectl describe pod <pod-name> -n argocd
```
Check for resource constraints or image pull issues

### Port-Forward Not Working
**Error:** Cannot access https://localhost:8080
**Solution:**
```powershell
# Stop existing port-forward
Get-Process | Where-Object {$_.ProcessName -eq "kubectl"} | Stop-Process

# Restart port-forward
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

### Git Push Failed
**Error:** "Failed to push"
**Solution:**
```powershell
# Check remote
git remote -v

# Re-add remote if needed
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
git push -u origin main
```

### Application Not Syncing
**Error:** Application stays OutOfSync
**Solution:**
1. Check repository URL in ArgoCD UI
2. Verify manifests are in correct path
3. Manually sync in ArgoCD UI

## Verification Checklist

- [ ] Docker Desktop running
- [ ] Kubernetes cluster accessible
- [ ] ArgoCD installed and running
- [ ] ArgoCD UI accessible
- [ ] Git repository created and pushed
- [ ] ArgoCD application created
- [ ] Application synced and healthy
- [ ] Version update tested
- [ ] GitOps workflow observed

## Next Steps

1. Take screenshots of each phase
2. Document the GitOps flow
3. Create a video walkthrough
4. Add to your portfolio/resume

## Cleanup (When Done)

```powershell
# Delete ArgoCD application
kubectl delete application demo-nginx-app -n argocd

# Delete namespaces
kubectl delete namespace demo-app
kubectl delete namespace argocd

# Remove generated files
Remove-Item argocd-app.yaml -ErrorAction SilentlyContinue
Remove-Item argocd-credentials.txt -ErrorAction SilentlyContinue
```

## Additional Resources

- ArgoCD Documentation: https://argo-cd.readthedocs.io/
- Kubernetes Documentation: https://kubernetes.io/docs/
- GitOps Principles: https://www.gitops.tech/
