# 03 · Zero-downtime rolling update

**Goal:** ship a new version while traffic keeps flowing, then roll it back.

## Run it

```bash
kubectl apply -f deployment.yaml
kubectl rollout status deployment/web
```

Start a client that hits the Service in a loop, and leave it running:

```bash
kubectl run client --rm -it --image=busybox:1.36 --restart=Never -- \
  sh -c 'while true; do wget -qO- http://web; sleep 0.3; done'
```

In another terminal, roll out v2:

```bash
kubectl patch deployment web --type=json -p='[
  {"op":"replace","path":"/spec/template/spec/containers/0/args/1","value":"-text=web v2"},
  {"op":"replace","path":"/metadata/annotations/kubernetes.io~1change-cause","value":"v2"}
]'
kubectl get pods -w
```

## What to look for

- The client output switches from `web v1` to `web v2` with **no errors in between**.
- Pod count goes 3 → 4 → 3 → 4 → 3…: `maxSurge: 1` adds one new pod, and an old one is removed only after the new one is ready (`maxUnavailable: 0`).
- `kubectl rollout history deployment/web` shows both revisions with their change cause.

## Roll back

```bash
kubectl rollout undo deployment/web
kubectl rollout status deployment/web
```

The client goes back to `web v1`, again without errors.

## Try next

- Set `maxUnavailable: 1, maxSurge: 0`. The rollout uses no extra capacity, but you run at 2/3 for a while.
- Break the readiness probe in v2 (change `port` to `9999`). The rollout stalls, but v1 keeps serving. That’s the probe protecting you.

## Clean up

```bash
kubectl delete -f deployment.yaml
```
