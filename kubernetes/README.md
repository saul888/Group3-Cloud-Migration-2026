# Kubernetes Cluster - Group 3

**Owner:** Uwimbabazi Keza | **Branch:** `feature/kubernetes-cluster`

The cluster was validated with all three nodes `Ready`, all system pods running,
and Calico available. 

## Configuration

| Setting | Value |
| --- | --- |
| Control plane | john - `10.30.0.137` |
| Workers | denzel - `10.30.0.45`; keza - `10.30.0.238` |
| Guest OS | Ubuntu 24.04 |
| Kubernetes | v1.36.6 |
| Container runtime observed | containerd 2.2.1 |
| CNI | Calico v3.33.0, VXLAN, BGP disabled |
| Pod CIDR | `10.244.0.0/16` |
| Service CIDR | `10.96.0.0/12` |
| Calico MTU | 1392, allowing VXLAN overhead on the 1442 MTU interface |

The pod and service ranges do not overlap the documented Azure/OpenStack
networks or the host's `192.168.122.0/24` network. Recheck subnets before rebuilding.

## 1. Prepare the three VMs

These steps are for rebuilding a fresh cluster. 

Each VM needs SSH access, sudo, working DNS and outbound package/image downloads.
Have this repository available on each VM. Run commands from its root unless
stated otherwise. Run inside the guest VMs, not the outer DevStack host.

On **each fresh VM**:

```bash
sudo apt-get update --error-on=any
sudo bash kubernetes/scripts/prepare-node.sh
```

The script configures containerd, disables swap, enables Linux networking and
installs Kubernetes v1.36.6 tools. It was consolidated from the successful
manual steps and syntax-checked, but not tested end to end on fresh VMs.
The Ubuntu repository supplies containerd, so record its version on a rebuild.

## 2. Initialize john only

The command below uses the original observed control-plane address. Replace `10.30.0.137` with the actual private IP assigned to john on a clean rebuild. Do not run kubeadm init against the existing cluster.

```bash
sudo kubeadm init \
  --kubernetes-version=v1.36.6 \
  --apiserver-advertise-address=10.30.0.137 \
  --pod-network-cidr=10.244.0.0/16 \
  --service-cidr=10.96.0.0/12 \
  --cri-socket=unix:///run/containerd/containerd.sock

mkdir -p "$HOME/.kube"
sudo cp /etc/kubernetes/admin.conf "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"
chmod 600 "$HOME/.kube/config"
```

## 3. Install Calico from john

```bash
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/v3_projectcalico_org.yaml
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.33.0/manifests/tigera-operator.yaml
kubectl wait --for=condition=Established crd/installations.operator.tigera.io --timeout=120s
kubectl apply -f kubernetes/calico-installation.yaml
```

Calico provides pod networking and NetworkPolicy support. Allow time for its
images to download and pods to start.

## 4. Join denzel and keza

Generate the join command **on john**:

```bash
sudo kubeadm token create --print-join-command
```

Run the generated command with `sudo` **on each worker**, using its real token
and hash in place of these placeholders:

```bash
sudo kubeadm join 10.30.0.137:6443 \
  --token <GENERATED_TOKEN> \
  --discovery-token-ca-cert-hash sha256:<GENERATED_HASH>
```

## 5. Validate and save evidence

Run **on john**, where kubectl is configured:

```bash
kubectl get nodes -o wide
kubectl get pods -A
kubectl get tigerastatus
```

Expected: all three nodes `Ready`, system containers ready, and Calico
`AVAILABLE=True`, `PROGRESSING=False`, `DEGRADED=False`.
Worker roles may display `<none>`; this is normal.


## Network rules

| Source -> destination | Destination port | Purpose |
| --- | --- | --- |
| Cluster nodes -> john | TCP 6443 | Kubernetes API |
| john -> all nodes | TCP 10250 | Kubelet API |
| Between cluster nodes | UDP 4789 | Calico VXLAN |
| Nodes -> Typha hosts | TCP 5473 | Calico Typha |
| Authorized administration paths -> nodes | TCP 22 | SSH |

Preserve required outbound DNS and package/image access. Ingress is now configured
on TCP NodePorts `30080` and `30443`, accessible only from the DevStack host.

