Pod name (yours)	              | Component it represents
coredns-7d764666f9-vsf7r          |   	CoreDNS — DNS add-on for Service name resolution
etcd-minikube	                  |      etcd (control plane) — stores all cluster state
kube-apiserver-minikube	          |      API Server (control plane) — front door for all kubectl commands
kube-controller-manager-minikube  |	    Controller Manager (control plane) — runs reconciliation loops (e.g. ReplicaSet controller)
kube-proxy-fhnf5                  |   	kube-proxy (worker node) — manages networking rules so Services can route traffic
kube-scheduler-minikube           |      Scheduler (control plane) — decides which node a new Pod runs on
storage-provisioner	              |      Minikube-specific add-on — dynamically creates PersistentVolumes for PVCs

Checkpoint Q1: 
Control plane = the "brain" (API Server, etcd, Scheduler, Controller Manager) that makes global decisions and stores cluster state. 
Worker node = where the actual application Pods run, managed locally by kubelet (talks to API Server, starts/stops containers) and kube-proxy (handles networking rules for Services).
In Minikube both roles live on the same VM/container, but conceptually they're separate.

Checkpoint Q2: It will change, because Pods are ephemeral — each time a Pod is created it's a brand-new object with a freshly assigned IP from the cluster's pod network; Kubernetes doesn't preserve identity/IP across delete-and-recreate.

Checkpoint Q3:
Desired state: Deployment spec says replicas: 3.
Controller watches: the ReplicaSet controller continuously watches actual vs desired count via the API Server.
Actual state changes: deleted a pod, so actual count drops to 2.
Gap detected: controller notices 2 ≠ 3.
Reconcile: controller creates a new Pod object; Scheduler assigns it to the node; kubelet pulls the image and starts the container until actual state = 3 again.

Checkpoint Q4: Because each tier (frontend, API, cache, database) is its own independent Deployment/StatefulSet with its own selector and its own scale setting. Scaling frontend only changes the frontend Deployment's ReplicaSet — it has no selector or dependency relationship to the api, cache, or postgres objects, so they're completely unaffected.

Checkpoint Q5: port-forward creates a temporary tunnel from your machine straight to one specific Pod — if that Pod dies, the tunnel breaks. A Service is a stable, permanent virtual IP/DNS name backed by a label selector; kube-proxy keeps its endpoint list updated as Pods come and go, so traffic always reaches a healthy Pod regardless of individual Pod IP churn. Services matter precisely because Pods are ephemeral — they give clients a fixed address to talk to.

Checkpoint Q6:Docker Compose has no built-in rolling update or rollback mechanism — updating an image typically means stopping and recreating containers directly, with downtime and no automatic health checks, & reverting to a previous version means manually tracking & redeploying the old image tag yourself. In this lab, kubectl set image rolled out the new nginx version pod-by-pod with zero downtime, & kubectl rollout undo reverted it with a single command using Kubernetes' built-in revision history — something Compose simply doesn't track.

Checkpoint Q7: Frontend and API are stateless — any replica is interchangeable, so a Deployment is sufficient. The database is stateful: it needs a stable, predictable identity (postgres-0), stable per-Pod storage that survives Pod restarts (via volumeClaimTemplates, one PVC per Pod), & ordered, sequential creation/scaling/deletion — all things only a StatefulSet provides.

Checkpoint Q8: No — a plain Deployment has no volumeClaimTemplates, so by default any data lives only in the container's writable layer. When the Pod is deleted and Kubernetes creates a replacement container, it starts from a fresh image layer with no memory of prior data — the row would be gone. The PVC is what decouples the data from the Pod's lifecycle.

Checkpoint Q9: typically see status ErrImagePull followed by ImagePullBackOff. This isn't identical to any of the lecture's four states (Running/Pending/CrashLoopBackOff/OOMKilled) — it's a related-but-distinct failure mode: the container never even starts because the image tag doesn't exist, so Kubernetes can't pull it, and (like CrashLoopBackOff) it backs off and retries with increasing delay rather than failing immediately.
