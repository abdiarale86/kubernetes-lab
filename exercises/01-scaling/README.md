# 01 · Scaling and scheduling

**Goal:** see what actually happens between `kubectl scale` and “6/6 ready”, and how the scheduler decides where pods go.

## Run it

```bash
kubectl apply -f deployment.yaml
kubectl get pods -o wide            # 3 pods, one per worker
```

In a second terminal, watch events as they happen:

```bash
kubectl get events -w --field-selector involvedObject.kind=Pod
```

Scale up:

```bash
kubectl scale deployment/web --replicas=6
kubectl get pods -o wide -w
```

## What to look for

| You see | What it means |
| --- | --- |
| `Pending` | The ReplicaSet created the pod, but the scheduler hasn’t picked a node yet |
| `Scheduled` event | The scheduler chose a node, based on resource requests and the spread constraint |
| `ContainerCreating` | The kubelet on that node is pulling the image and starting the container |
| `Running` with `READY 0/1` | The container started but the readiness probe hasn’t passed, so it gets no traffic |
| `READY 1/1` | The readiness probe passed and the pod is added to Service endpoints |

With `topologySpreadConstraints`, you should end with **two pods per worker**:

```bash
kubectl get pods -o custom-columns=POD:.metadata.name,NODE:.spec.nodeName
```

## Try next

- Set `replicas: 30`. Do any pods stay `Pending`? Run `kubectl describe pod` on one and read the `Events`.
- Remove the spread constraint and scale again. Is the placement still even?

## Clean up

```bash
kubectl delete -f deployment.yaml
```
