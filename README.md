# Kubernetes Lab

Hands-on exercises for understanding how a Kubernetes cluster **behaves** when things change or fail, not just how to deploy to it.

Each exercise runs on a local three-worker [kind](https://kind.sigs.k8s.io/) cluster, takes about ten minutes, and ends with “try next” experiments. Interactive versions of all four run on [abdiarale.com/lab](https://abdiarale.com/lab).

| # | Exercise | You’ll learn |
| --- | --- | --- |
| 01 | [Scaling and scheduling](exercises/01-scaling) | Pending → Scheduled → Running → Ready, and how topology spread constraints place pods |
| 02 | [Draining a node safely](exercises/02-drain-node) | Cordon vs drain, and how PodDisruptionBudgets throttle evictions |
| 03 | [Zero-downtime rolling update](exercises/03-rolling-update) | `maxSurge`, `maxUnavailable`, readiness gates, and `rollout undo` |
| 04 | [Debugging a CrashLoopBackOff](exercises/04-crashloop) | `describe`, `logs --previous`, rollout history, and recover first, fix second |

## Prerequisites

- Docker
- [kind](https://kind.sigs.k8s.io/docs/user/quick-start/#installation) v0.20+
- kubectl v1.28+

## Quick start

```bash
git clone https://github.com/abdiarale86/kubernetes-lab.git
cd kubernetes-lab
make up                 # 1 control plane + 3 workers, namespace "lab"
kubectl get nodes

cd exercises/01-scaling # follow the README in each folder
```

Done for the day:

```bash
make down
```

## Layout

```
kind-cluster.yaml        cluster definition (lab-worker, lab-worker2, lab-worker3)
Makefile                 up / down / reset / validate
exercises/
  01-scaling/            deployment with topology spread
  02-drain-node/         deployment + PodDisruptionBudget
  03-rolling-update/     surge-only rollout + Service
  04-crashloop/          good and bad releases
.github/workflows/       schema validation + end-to-end run on kind
```

## CI

Every push runs [`lab.yml`](.github/workflows/lab.yml), which:

1. Validates every manifest against the Kubernetes schema with kubeconform.
2. Creates the same three-worker kind cluster and runs each exercise end to end: scale to 6, drain a node under a PDB, roll out v2 and roll back, then ship the crashing release and check it is caught and undone.

So if an exercise’s instructions stop matching reality, the build goes red.

---

Built by [Abdi Arale](https://abdiarale.com) · DevOps & Cloud Engineer
