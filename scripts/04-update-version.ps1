# Script 4: Update Application Version
# This script demonstrates GitOps by updating the application version

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 4: Update Application Version" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

Write-Host "This script will update the Nginx version to demonstrate GitOps workflow." -ForegroundColor Yellow
Write-Host ""

# Show current version
Write-Host "Current deployment:" -ForegroundColor Cyan
Get-Content app-manifests/deployment.yaml | Select-String "image:|version:"
Write-Host ""

# Update the deployment
Write-Host "Updating Nginx version from 1.21 to 1.23..." -ForegroundColor Yellow

$deploymentContent = Get-Content app-manifests/deployment.yaml -Raw
$deploymentContent = $deploymentContent -replace "nginx:1.21", "nginx:1.23"
$deploymentContent = $deploymentContent -replace "version: v1.0.0", "version: v2.0.0"
$deploymentContent | Out-File -FilePath app-manifests/deployment.yaml -Encoding UTF8 -NoNewline

Write-Host "✓ Deployment manifest updated" -ForegroundColor Green

# Show new version
Write-Host ""
Write-Host "Updated deployment:" -ForegroundColor Cyan
Get-Content app-manifests/deployment.yaml | Select-String "image:|version:"
Write-Host ""

# Commit and push changes
Write-Host "Committing changes to Git..." -ForegroundColor Yellow
git add app-manifests/deployment.yaml
git commit -m "Update Nginx version to 1.23 (v2.0.0)"
Write-Host "✓ Changes committed" -ForegroundColor Green

Write-Host ""
Write-Host "Pushing changes to GitHub..." -ForegroundColor Yellow
git push
if ($LASTEXITCODE -eq 0) {
    Write-Host "✓ Changes pushed to GitHub" -ForegroundColor Green
} else {
    Write-Host "! Failed to push. Please check your Git configuration." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "✓ Version update complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "GitOps Workflow in Action:" -ForegroundColor Cyan
Write-Host "1. ✓ Code committed to Git repository" -ForegroundColor Green
Write-Host "2. ⏳ ArgoCD detecting changes..." -ForegroundColor Yellow
Write-Host "3. ⏳ ArgoCD syncing application..." -ForegroundColor Yellow
Write-Host "4. ⏳ Kubernetes updating deployment..." -ForegroundColor Yellow
Write-Host ""
Write-Host "Watch the sync in ArgoCD UI: https://localhost:8080" -ForegroundColor Cyan
Write-Host ""
Write-Host "Monitor the rollout with:" -ForegroundColor Yellow
Write-Host "  kubectl rollout status deployment/nginx-app -n demo-app" -ForegroundColor White
Write-Host ""
Write-Host "Check pod versions:" -ForegroundColor Yellow
Write-Host "  kubectl get pods -n demo-app -o wide" -ForegroundColor White
Write-Host ""

# Wait a moment and check status
Write-Host "Waiting 10 seconds for ArgoCD to detect changes..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

Write-Host ""
Write-Host "Current pod status:" -ForegroundColor Cyan
kubectl get pods -n demo-app
Write-Host ""

Write-Host "Application sync status:" -ForegroundColor Cyan
kubectl get application demo-nginx-app -n argocd
