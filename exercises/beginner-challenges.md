# ArgoCD Beginner Challenges 🏋️‍♂️

These hands-on exercises will help you practice ArgoCD concepts. Start with Exercise 1 and work your way up!

## Exercise 1: Deploy Your First App 🎯

**Goal**: Successfully deploy the guestbook application using ArgoCD

### Steps:
1. **Check Prerequisites**:
   ```bash
   cd learn/argocd-practice
   ./scripts/check-prerequisites.sh
   ```

2. **Setup ArgoCD** (if not already done):
   ```bash
   ./scripts/setup-local-env.sh
   ```

3. **Access ArgoCD UI**:
   ```bash
   kubectl port-forward svc/argocd-server -n argocd 8080:443
   ```
   Open: https://localhost:8080

4. **Deploy Guestbook**:
   ```bash
   kubectl apply -f applications/guestbook-app.yaml
   ```

5. **Monitor the Deployment**:
   - Watch the ArgoCD UI
   - Use CLI: `argocd app get guestbook`

### Success Criteria:
- [ ] Application shows as "Synced" and "Healthy"
- [ ] All pods are running: `kubectl get pods`
- [ ] You can access the guestbook UI via port-forward

---

## Exercise 2: Manual Configuration Drift 🔧

**Goal**: Understand how ArgoCD detects and handles configuration drift

### Steps:
1. **Scale deployment manually**:
   ```bash
   kubectl scale deployment guestbook-ui --replicas=5
   ```

2. **Check ArgoCD status**:
   ```bash
   argocd app get guestbook
   # Should show "OutOfSync"
   ```

3. **Sync to fix drift**:
   ```bash
   argocd app sync guestbook
   ```

4. **Verify correction**:
   ```bash
   kubectl get deployment guestbook-ui
   # Should be back to 3 replicas
   ```

### Success Criteria:
- [ ] ArgoCD detected the drift (OutOfSync status)
- [ ] Manual sync corrected the configuration
- [ ] Replicas returned to Git-defined value (3)

---

## Exercise 3: Enable Auto-Sync 🤖

**Goal**: Configure automatic synchronization and self-healing

### Steps:
1. **Edit the application** to enable auto-sync:
   ```yaml
   # Edit applications/guestbook-app.yaml
   spec:
     syncPolicy:
       automated:
         prune: true
         selfHeal: true  # Change this to true
   ```

2. **Apply the change**:
   ```bash
   kubectl apply -f applications/guestbook-app.yaml
   ```

3. **Test auto-healing**:
   ```bash
   # Manually change replicas
   kubectl scale deployment guestbook-ui --replicas=1
   
   # Wait and watch ArgoCD auto-fix it
   watch kubectl get deployment guestbook-ui
   ```

### Success Criteria:
- [ ] Application configuration updated successfully
- [ ] Auto-sync triggers automatically on drift
- [ ] No manual intervention needed for corrections

---

## Exercise 4: Update Application Configuration 🔄

**Goal**: Make changes to the application through Git/manifests

### Steps:
1. **Modify resource limits**:
   ```yaml
   # Edit sample-apps/guestbook/frontend-deployment.yaml
   resources:
     requests:
       cpu: 150m      # Changed from 100m
       memory: 256Mi  # Changed from 128Mi
     limits:
       cpu: 300m      # Changed from 200m  
       memory: 512Mi  # Changed from 256Mi
   ```

2. **For local learning, create a local Git repo**:
   ```bash
   cd sample-apps/guestbook
   git init
   git add .
   git commit -m "Initial guestbook configuration"
   ```

3. **Update the ArgoCD application** to point to your local repo:
   ```yaml
   # Edit applications/guestbook-app.yaml
   spec:
     source:
       repoURL: file:///home/nishant/learn/argocd-practice/sample-apps/guestbook
       path: .
   ```

4. **Apply and sync**:
   ```bash
   kubectl apply -f applications/guestbook-app.yaml
   argocd app sync guestbook
   ```

### Success Criteria:
- [ ] Resource limits updated in running pods
- [ ] ArgoCD shows successful sync
- [ ] Pods restart with new resource configuration

---

## Exercise 5: Rollback to Previous Version 📚

**Goal**: Practice rolling back changes using ArgoCD

### Steps:
1. **View sync history**:
   ```bash
   argocd app history guestbook
   ```

2. **Make a "bad" change** (simulate breaking change):
   ```yaml
   # Edit sample-apps/guestbook/frontend-deployment.yaml
   spec:
     containers:
     - name: guestbook-ui
       image: nginx:broken-tag  # This will fail
   ```

3. **Commit and sync**:
   ```bash
   cd sample-apps/guestbook
   git add -A
   git commit -m "Bad change - broken image"
   argocd app sync guestbook
   ```

4. **Observe the failure** and rollback:
   ```bash
   argocd app rollback guestbook --revision 1
   ```

### Success Criteria:
- [ ] "Bad" change caused deployment issues
- [ ] Rollback restored previous working state
- [ ] Application returned to healthy status

---

## Exercise 6: Add Environment Variables 🌍

**Goal**: Practice updating application configuration

### Steps:
1. **Add new environment variables**:
   ```yaml
   # Edit sample-apps/guestbook/frontend-deployment.yaml
   env:
   - name: REDIS_HOST
     value: "redis-service"
   - name: APP_ENV
     value: "development"
   - name: DEBUG
     value: "true"
   ```

2. **Commit and observe auto-sync**:
   ```bash
   cd sample-apps/guestbook
   git add -A
   git commit -m "Add environment variables"
   # Auto-sync should trigger automatically
   ```

3. **Verify the update**:
   ```bash
   kubectl describe pod -l app=guestbook-ui
   # Check environment variables in pod spec
   ```

### Success Criteria:
- [ ] New environment variables appear in pods
- [ ] Rolling update completed successfully
- [ ] Application remains healthy throughout update

---

## Troubleshooting Tips 🔍

### Common Issues:

**Application Stuck in "Progressing"**:
```bash
# Check pod events
kubectl describe pods -l app=guestbook-ui

# Check ArgoCD application events  
kubectl describe application guestbook -n argocd
```

**Sync Fails**:
```bash
# Check sync status details
argocd app get guestbook --show-operation

# Check ArgoCD server logs
kubectl logs -n argocd deployment/argocd-server
```

**Can't Access UI**:
```bash
# Restart port-forward
pkill -f "port-forward"
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

---

## Advanced Challenges 🚀

Ready for more? Try these:

1. **Multi-Environment**: Create dev/staging/prod variants
2. **Custom Health Checks**: Add custom health check logic  
3. **Sync Hooks**: Implement pre/post sync operations
4. **RBAC**: Set up role-based access control
5. **ApplicationSet**: Use ApplicationSets for dynamic app creation

---

## Completion Checklist ✅

After completing these exercises, you should be able to:

- [ ] Deploy applications using ArgoCD
- [ ] Handle configuration drift
- [ ] Configure auto-sync and self-healing
- [ ] Make application updates through GitOps
- [ ] Rollback to previous versions
- [ ] Troubleshoot common issues
- [ ] Use both UI and CLI effectively

**🎉 Congratulations!** You're now ready to move on to more advanced ArgoCD patterns and real-world scenarios!

## Next Steps 📚

- [Application Sources](../02-basic-apps/app-sources.md) - Learn different source types
- [App of Apps Pattern](../03-advanced/app-of-apps.md) - Scale to multiple applications
- [Real-World Examples](../04-examples/microservices/README.md) - See production patterns
