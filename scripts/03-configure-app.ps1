# Script 3: Configure Application in ArgoCD
# This script sets up port forwarding and creates an ArgoCD application

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 3: Configure Application in ArgoCD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Git repo is initialized
Write-Host "Checking Git repository status..." -ForegroundColor Yellow
$gitStatus = git status 2>$null
if (-not $gitStatus) {
    Write-Host "! Git repository not initialized. Initializing..." -ForegroundColor Yellow
    git init
    git add .
    git commit -m "Initial commit: GitOps project setup"
    Write-Host "✓ Git repository initialized" -ForegroundColor Green
} else {
    Write-Host "✓ Git repository exists" -ForegroundColor Green
}

Write-Host ""
Write-Host "IMPORTANT: Before proceeding, you need to:" -ForegroundColor Yellow
Write-Host "1. Create a GitHub repository" -ForegroundColor Yellow
Write-Host "2. Push this code to GitHub" -ForegroundColor Yellow
Write-Host ""
Write-Host "Commands to push to GitHub:" -ForegroundColor Cyan
Write-Host "  git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git" -ForegroundColor White
Write-Host "  git branch -M main" -ForegroundColor White
Write-Host "  git push -u origin main" -ForegroundColor White
Write-Host ""

$continue = Read-Host "Have you pushed the code to GitHub? (yes/no)"
if ($continue -ne "yes") {
    Write-Host "Please push the code to GitHub first, then run this script again." -ForegroundColor Yellow
    exit 0
}

$repoUrl = Read-Host "Enter your GitHub repository URL (e.g., https://github.com/username/repo)"

# Create ArgoCD Application manifest
Write-Host ""
Write-Host "Creating ArgoCD Application manifest..." -ForegroundColor Yellow

$appManifest = @"
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: demo-nginx-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: $repoUrl
    targetRevision: main
    path: app-manifests
  destination:
    server: https://kubernetes.default.svc
    namespace: demo-app
  syncPolicy:
    automated:
      prune: true
      selfHeal: true
      allowEmpty: false
    syncOptions:
    - CreateNamespace=true
"@

$appManifest | Out-File -FilePath "argocd-app.yaml" -Encoding UTF8
Write-Host "✓ ArgoCD Application manifest created" -ForegroundColor Green

# Apply the application
Write-Host "Deploying application to ArgoCD..." -ForegroundColor Yellow
kubectl apply -f argocd-app.yaml
Write-Host "✓ Application deployed to ArgoCD" -ForegroundColor Green

Write-Host ""
Write-Host "Starting ArgoCD UI port-forward..." -ForegroundColor Yellow
Write-Host "This will run in the background. Press Ctrl+C to stop it later." -ForegroundColor Yellow
Write-Host ""

# Start port-forward in a new window
Start-Process powershell -ArgumentList "-NoExit", "-Command", "kubectl port-forward svc/argocd-server -n argocd 8080:443"

Start-Sleep -Seconds 3

Write-Host "========================================" -ForegroundColor Green
Write-Host "✓ Configuration complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Access ArgoCD UI at: https://localhost:8080" -ForegroundColor Cyan
Write-Host "Login credentials are in: argocd-credentials.txt" -ForegroundColor Cyan
Write-Host ""
Write-Host "In the ArgoCD UI, you should see:" -ForegroundColor Yellow
Write-Host "- Application: demo-nginx-app" -ForegroundColor Yellow
Write-Host "- Status: Synced and Healthy" -ForegroundColor Yellow
Write-Host ""
Write-Host "Next step: Run .\scripts\04-update-version.ps1 to test GitOps workflow" -ForegroundColor Yellow
