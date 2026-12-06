# 02 · Draining a node safely

**Goal:** take a worker out for maintenance (patching, a kernel upgrade, replacement) without dropping below the capacity you promised.

## Run it

```bash
kubectl apply -f deployment.yaml -f pdb.yaml
kubectl get pods -o wide
kubectl get pdb web            # ALLOWED DISRUPTIONS: 1
```

Drain the second worker:

```bash
kubectl drain lab-worker2 --ignore-daemonsets --delete-emptydir-data
```

Watch from another terminal:

```bash
kubectl get pods -o wide -w
```

## What to look for

1. **Cordon first.** `kubectl get nodes` shows `lab-worker2  Ready,SchedulingDisabled`. Nothing new can land there.
2. **Evictions respect the PDB.** With `minAvailable: 4` and 5 replicas, only one pod can be disrupted at a time. If two pods live on the node, the second eviction waits (`Cannot evict pod as it would violate the pod's disruption budget`) until the replacement for the first is `Ready`.
3. **Replacements land elsewhere.** The ReplicaSet creates new pods, and the scheduler skips the cordoned node.

Bring the node back:

```bash
kubectl uncordon lab-worker2
```

Existing pods do **not** move back on their own. New pods will be scheduled there again.

## Try next

- Set `minAvailable: 5` and drain again. The drain hangs forever. Why? (A PDB that allows zero disruptions blocks every voluntary eviction. Press Ctrl-C, then fix it.)
- Scale to 1 replica and drain. What does that mean for real downtime?

## Clean up

```bash
kubectl uncordon lab-worker2
kubectl delete -f deployment.yaml -f pdb.yaml
```
