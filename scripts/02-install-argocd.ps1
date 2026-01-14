# Script 2: Install ArgoCD
# This script installs ArgoCD on the Kubernetes cluster

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 2: Installing ArgoCD" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Create ArgoCD namespace
Write-Host "Creating ArgoCD namespace..." -ForegroundColor Yellow
kubectl create namespace argocd 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ ArgoCD namespace created" -ForegroundColor Green
} else {
    Write-Host "! ArgoCD namespace already exists" -ForegroundColor Yellow
}

# Install ArgoCD
Write-Host "Installing ArgoCD components..." -ForegroundColor Yellow
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
Write-Host "✓ ArgoCD installation initiated" -ForegroundColor Green
Write-Host ""

# Wait for ArgoCD pods to be ready
Write-Host "Waiting for ArgoCD pods to be ready (this may take 2-3 minutes)..." -ForegroundColor Yellow
$timeout = 300
$elapsed = 0
$interval = 10

while ($elapsed -lt $timeout) {
    $notReady = kubectl get pods -n argocd --no-headers 2>$null | Where-Object { $_ -notmatch "Running|Completed" }
    if (-not $notReady) {
        Write-Host "✓ All ArgoCD pods are ready!" -ForegroundColor Green
        break
    }
    Write-Host "  Waiting... ($elapsed seconds elapsed)" -ForegroundColor Gray
    Start-Sleep -Seconds $interval
    $elapsed += $interval
}

if ($elapsed -ge $timeout) {
    Write-Host "! Timeout waiting for pods. Check status manually with: kubectl get pods -n argocd" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "ArgoCD Pods Status:" -ForegroundColor Cyan
kubectl get pods -n argocd
Write-Host ""

# Get ArgoCD admin password
Write-Host "Retrieving ArgoCD admin password..." -ForegroundColor Yellow
$password = kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" 2>$null
if ($password) {
    $decodedPassword = [System.Text.Encoding]::UTF8.GetString([System.Convert]::FromBase64String($password))
    Write-Host "✓ ArgoCD admin password retrieved" -ForegroundColor Green
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "ArgoCD Login Credentials:" -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "Username: admin" -ForegroundColor White
    Write-Host "Password: $decodedPassword" -ForegroundColor White
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    # Save credentials to file
    $credentials = @"
ArgoCD Login Credentials
========================
URL: https://localhost:8080
Username: admin
Password: $decodedPassword

Note: Access ArgoCD UI after running port-forward in the next script.
"@
    $credentials | Out-File -FilePath "argocd-credentials.txt" -Encoding UTF8
    Write-Host "✓ Credentials saved to argocd-credentials.txt" -ForegroundColor Green
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "✓ ArgoCD installation complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next step: Run .\scripts\03-configure-app.ps1" -ForegroundColor Yellow
