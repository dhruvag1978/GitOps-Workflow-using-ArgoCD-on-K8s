# GitOps Workflow Explanation

## What is GitOps?

GitOps is a modern approach to continuous deployment where Git serves as the single source of truth for declarative infrastructure and applications. All changes are made through Git commits, and automated tools ensure the actual state matches the desired state defined in Git.

## Project Architecture

```
┌─────────────┐         ┌──────────────┐         ┌─────────────────┐
│             │         │              │         │                 │
│  Developer  │────────▶│  Git Repo    │────────▶│    ArgoCD       │
│             │  commit │  (GitHub)    │  watch  │                 │
└─────────────┘         └──────────────┘         └────────┬────────┘
                                                           │
                                                           │ sync
                                                           │
                                                           ▼
                                                  ┌─────────────────┐
                                                  │   Kubernetes    │
                                                  │    Cluster      │
                                                  └─────────────────┘
```

## Workflow Steps

### 1. Initial Setup
- Install ArgoCD on Kubernetes cluster
- Create application manifests (deployment, service, namespace)
- Push manifests to Git repository
- Configure ArgoCD to watch the repository

### 2. Application Deployment
- ArgoCD reads manifests from Git repository
- Compares desired state (Git) with actual state (Kubernetes)
- Automatically applies changes to Kubernetes
- Reports sync status and health

### 3. Update Workflow (GitOps in Action)
```
Developer makes change → Commit to Git → Push to GitHub
                                              ↓
                                    ArgoCD detects change
                                              ↓
                                    ArgoCD syncs cluster
                                              ↓
                                    Kubernetes updates pods
                                              ↓
                                    Application updated!
```

### 4. Key Benefits Demonstrated

#### Declarative Configuration
- All infrastructure defined in YAML files
- Version controlled in Git
- Easy to review and audit

#### Automated Synchronization
- ArgoCD continuously monitors Git repository
- Automatically applies changes when detected
- Self-healing: reverts manual changes to match Git

#### Rollback Capability
- Git history provides complete audit trail
- Easy rollback using Git revert
- No manual kubectl commands needed

#### Visibility
- ArgoCD UI shows sync status
- Visual representation of resources
- Health monitoring of applications

## ArgoCD Application Configuration

```yaml
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: demo-nginx-app
  namespace: argocd
spec:
  project: default
  source:
    repoURL: <your-github-repo>
    targetRevision: main
    path: app-manifests
  destination:
    server: https://kubernetes.default.svc
    namespace: demo-app
  syncPolicy:
    automated:
      prune: true        # Remove resources not in Git
      selfHeal: true     # Revert manual changes
      allowEmpty: false  # Prevent empty syncs
```

## Sync Policies Explained

### Automated Sync
- **prune**: Removes Kubernetes resources that are no longer in Git
- **selfHeal**: Automatically reverts manual changes to match Git state
- **allowEmpty**: Prevents syncing when no resources are found

### Manual Sync
- Requires explicit approval in ArgoCD UI
- Useful for production environments
- Provides additional control over deployments

## Testing the GitOps Workflow

### Scenario: Update Nginx Version

1. **Initial State**: Nginx 1.21 running
2. **Change**: Update deployment.yaml to Nginx 1.23
3. **Commit**: `git commit -m "Update to Nginx 1.23"`
4. **Push**: `git push origin main`
5. **ArgoCD**: Detects change within 3 minutes (default polling)
6. **Sync**: ArgoCD applies new manifest to Kubernetes
7. **Result**: Pods rolling update to Nginx 1.23

### Observing the Sync

In ArgoCD UI, you'll see:
- **Out of Sync**: Git has changes not yet applied
- **Syncing**: ArgoCD is applying changes
- **Synced**: Cluster matches Git state
- **Healthy**: All resources are running correctly

## Screenshots to Capture

1. **ArgoCD Dashboard**
   - Shows all applications
   - Sync status indicators
   - Health status

2. **Application Details**
   - Resource tree view
   - Deployment, Service, Pods
   - Sync status and history

3. **Sync in Progress**
   - Shows syncing state
   - Resource updates
   - Progress indicators

4. **Successful Sync**
   - Green checkmarks
   - Healthy status
   - Updated version

5. **Git Commit History**
   - Shows version updates
   - Commit messages
   - Timestamps

## Real-World Applications

### Use Cases
- **Microservices Deployment**: Manage multiple services from one repo
- **Multi-Environment**: Separate branches for dev/staging/prod
- **Infrastructure as Code**: Manage cluster resources declaratively
- **Disaster Recovery**: Quickly rebuild cluster from Git

### Best Practices
- Keep manifests simple and readable
- Use meaningful commit messages
- Implement branch protection rules
- Regular sync status monitoring
- Automated testing before merge

## Troubleshooting

### Common Issues

**ArgoCD not syncing:**
- Check repository URL is correct
- Verify Git credentials
- Check ArgoCD has network access to GitHub

**Application unhealthy:**
- Check pod logs: `kubectl logs -n demo-app <pod-name>`
- Verify resource limits
- Check image availability

**Sync failed:**
- Review ArgoCD application events
- Check manifest syntax
- Verify namespace exists

## Cleanup Commands

```powershell
# Delete ArgoCD application
kubectl delete application demo-nginx-app -n argocd

# Delete application namespace
kubectl delete namespace demo-app

# Delete ArgoCD
kubectl delete namespace argocd

# Remove local files
Remove-Item argocd-app.yaml
Remove-Item argocd-credentials.txt
```

## Resume Talking Points

When discussing this project in interviews:

1. **GitOps Principles**: Explain declarative infrastructure and Git as source of truth
2. **Automation**: Highlight automated sync and self-healing capabilities
3. **CI/CD Integration**: Discuss how this fits into larger DevOps pipeline
4. **Scalability**: Mention managing multiple applications and environments
5. **Security**: Talk about RBAC, audit trails, and controlled deployments
6. **Observability**: Explain monitoring sync status and application health

## Next Steps for Enhancement

- Add Helm charts for complex applications
- Implement multi-environment setup (dev/staging/prod)
- Add Prometheus monitoring
- Configure webhooks for instant sync
- Implement progressive delivery with Argo Rollouts
- Add automated testing in CI pipeline
