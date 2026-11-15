# Kubernetes cluster — Keza

Owner: **Keza**, branch: `feature/kubernetes-cluster`.

Add repeatable kubeadm installation scripts, join procedure, Calico/Cilium version and CNI configuration, and a pod CIDR that does not overlap the OpenStack networks.

**Required evidence:** `kubectl get nodes -o wide` with all 3 nodes Ready, `kubectl get pods -A`, NetworkPolicy-capable CNI status, and sanitized setup instructions.

**Status:** Cluster installation is not yet verified.
