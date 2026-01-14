# Script 1: Setup Kubernetes Cluster
# This script verifies Docker Desktop and Kubernetes are running

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Step 1: Kubernetes Cluster Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is running
Write-Host "Checking Docker Desktop status..." -ForegroundColor Yellow
$dockerRunning = docker info 2>$null
if (-not $dockerRunning) {
    Write-Host "ERROR: Docker Desktop is not running!" -ForegroundColor Red
    Write-Host "Please start Docker Desktop and enable Kubernetes, then run this script again." -ForegroundColor Red
    exit 1
}
Write-Host "✓ Docker Desktop is running" -ForegroundColor Green

# Check if kubectl is available
Write-Host "Checking kubectl installation..." -ForegroundColor Yellow
$kubectlVersion = kubectl version --client --short 2>$null
if (-not $kubectlVersion) {
    Write-Host "ERROR: kubectl is not installed!" -ForegroundColor Red
    Write-Host "Please install kubectl from: https://kubernetes.io/docs/tasks/tools/install-kubectl-windows/" -ForegroundColor Red
    exit 1
}
Write-Host "✓ kubectl is installed" -ForegroundColor Green

# Check if Kubernetes is running
Write-Host "Checking Kubernetes cluster..." -ForegroundColor Yellow
$clusterInfo = kubectl cluster-info 2>$null
if (-not $clusterInfo) {
    Write-Host "ERROR: Kubernetes cluster is not accessible!" -ForegroundColor Red
    Write-Host "Please enable Kubernetes in Docker Desktop settings." -ForegroundColor Red
    exit 1
}
Write-Host "✓ Kubernetes cluster is accessible" -ForegroundColor Green

# Display cluster info
Write-Host ""
Write-Host "Cluster Information:" -ForegroundColor Cyan
kubectl cluster-info
Write-Host ""

# Check nodes
Write-Host "Cluster Nodes:" -ForegroundColor Cyan
kubectl get nodes
Write-Host ""

Write-Host "========================================" -ForegroundColor Green
Write-Host "✓ Cluster setup verification complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Next step: Run .\scripts\02-install-argocd.ps1" -ForegroundColor Yellow
