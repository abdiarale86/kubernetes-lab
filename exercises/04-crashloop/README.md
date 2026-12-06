# 04 · Debugging a CrashLoopBackOff

**Goal:** a release goes out and its pods won’t stay up. Find out why from the cluster alone, recover fast, then fix it properly.

## Run it

```bash
kubectl apply -f deployment-good.yaml
kubectl rollout status deployment/web           # 3/3 ready
kubectl apply -f deployment-bad.yaml            # ship the bad release
kubectl get pods -w
```

## Debug it

**1. What state is it in?**

```bash
kubectl get pods
# web-xxxx   0/1   CrashLoopBackOff   4 (30s ago)
```

`CrashLoopBackOff` means the container keeps exiting, and Kubernetes waits longer between each restart (10s, 20s, 40s… up to 5 minutes).

**2. Why did it exit?**

```bash
kubectl describe pod <pod>      # Last State: Terminated, Reason: Error, Exit Code: 1
kubectl logs <pod> --previous   # logs from the container that crashed
# Error: DATABASE_URL is not set
```

`--previous` matters: the *current* container may have just restarted and logged nothing yet.

**3. What changed?**

```bash
kubectl rollout history deployment/web
kubectl diff -f deployment-good.yaml
```

The env var was renamed to `DB_URL`, but the app reads `DATABASE_URL`.

## Recover

Stop the damage first, then fix it in code:

```bash
kubectl rollout undo deployment/web
kubectl rollout status deployment/web
```

Notice that **users were never affected**: with `maxUnavailable: 0`, the old pods kept serving because the new pods never became ready.

## Try next

- Change the bad release to `maxUnavailable: 3`. What happens to availability now?
- Add `progressDeadlineSeconds: 60` and watch `kubectl rollout status` fail on its own.

## Clean up

```bash
kubectl delete -f deployment-good.yaml
```
