# Lab 6 — Kubernetes Fundamentals with Minikube

CCS3308 – Virtualization and Containers | Week 7 | Container Orchestration & Kubernetes

## Overview

This lab moves from single-container Docker workflows to Kubernetes orchestration using a local
single-node Minikube cluster. A small multi-tier application was deployed, scaled, updated, and
troubleshot entirely using existing public Docker Hub images — no custom application code.

**Architecture:**

```
Frontend (Deployment, 3 replicas, NodePort Service)
   └── nginx:alpine

API (Deployment, 2 replicas, ClusterIP Service)
   └── kennethreitz/httpbin

Cache (Deployment, 1 replica, ClusterIP Service)
   └── redis:7-alpine

Database (StatefulSet, 1 replica, headless Service, PVC)
   └── postgres:16-alpine
```

## Tools Used

- Docker Engine
- kubectl (Kubernetes CLI)
- Minikube (local single-node Kubernetes cluster, Docker driver)
- Ubuntu 24.04

## How to Reproduce

```bash
minikube start --driver=docker
kubectl apply -f k8s/
kubectl get all
minikube service frontend --url
```

To verify persistence:
```bash
kubectl exec -it postgres-0 -- psql -U postgres -c "SELECT * FROM demo;"
```

To clean up:
```bash
kubectl delete -f k8s/
minikube stop
```

## Repository Structure

```
lab6/
├── k8s/                          # All Kubernetes manifests
│   ├── pod-frontend.yaml
│   ├── deployment-frontend.yaml
│   ├── service-frontend.yaml
│   ├── api-deployment.yaml
│   ├── api-service.yaml
│   ├── cache-deployment.yaml
│   ├── cache-service.yaml
│   ├── postgres-statefulset.yaml
│   └── postgres-service.yaml
├── screenshots/                  # Evidence for each numbered Task
├── answers.md                    # Written responses to all Checkpoint Questions
└── README.md                     # This file
```

## Screenshots

| Task | Description | File |
|------|-------------|------|
| 1.1 | `kubectl get pods -n kube-system` output | `screenshots/task1.1.png` |
| 2.1 | nginx welcome page via port-forward | `screenshots/task2.1.png` |
| 3.1 | Pod list before/after self-healing | `screenshots/task3.1-before.png`, `task3.1-after.png` |
| 4.1 | Pod count before/during/after scaling | `screenshots/task4.1.png` |
| 5.1 | Frontend served via NodePort Service | `screenshots/task5.1.png` |
| 6.1 | Rollout status: update and rollback | `screenshots/task6.1.png` |
| 7.1 | `kubectl get all` — full multi-tier app | `screenshots/task7.1.png` |
| 7.2 | Internal connectivity via debug pod | `screenshots/task7.2a.png`, `task7.2b.png` |
| 8.1 | Data persisted after Pod deletion | `screenshots/task8.1.png` |
| 9.1 | Broken pod STATUS and Events | `screenshots/task9.1.png` |
| 10.1 | Cleanup confirmation | `screenshots/task10.1.png` |

## Notes / Issues Encountered

- After a laptop restart, Minikube's cluster network briefly returned `no route to host` errors —
  resolved by re-running `minikube start --driver=docker`, which restarted the stopped cluster
  container and restored all previously created resources.
- One occurrence of `ImagePullBackOff` on the frontend Pod resolved itself on retry, likely a
  transient Docker Hub connectivity issue.
- `kubectl top pods` / `kubectl top nodes` required roughly 1–2 minutes after enabling the
  `metrics-server` addon before metrics became available.

## Author

Sahas Nethsara — CIT-24-01-0389 - CCS3308 Lab 6 Submission
