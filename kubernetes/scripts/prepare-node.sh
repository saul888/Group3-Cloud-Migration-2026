#!/usr/bin/env bash
# Repeatable preparation for a fresh Ubuntu 24.04 Kubernetes VM.
# Consolidated from the successful manual setup; not executed on the live cluster.
set -euo pipefail
if [[ $EUID -ne 0 ]]; then
  echo "Run with sudo bash kubernetes/scripts/prepare-node.sh" >&2
  exit 1
fi
case "$(hostname -s)" in
  john|denzel|keza) ;;
  *) echo "Stop: run only inside john, denzel or keza, not the DevStack host." >&2; exit 1 ;;
esac
if [[ -f /etc/kubernetes/kubelet.conf || -f /etc/kubernetes/admin.conf ]]; then
  echo "Stop: this VM already has Kubernetes configuration. No changes made." >&2
  exit 1
fi
K8S_PACKAGE_VERSION=1.36.6-1.1
apt-get update --error-on=any
apt-get install -y containerd curl ca-certificates gpg
swapoff -a
cp -n /etc/fstab /etc/fstab.before-kubernetes
sed -i '/^[^#].*[[:space:]]swap[[:space:]]/s/^/#/' /etc/fstab
cat > /etc/modules-load.d/kubernetes.conf <<'EOF'
overlay
br_netfilter
EOF
modprobe overlay
modprobe br_netfilter
cat > /etc/sysctl.d/99-kubernetes.conf <<'EOF'
net.bridge.bridge-nf-call-iptables = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward = 1
EOF
sysctl --system
mkdir -p /etc/containerd
if [[ -f /etc/containerd/config.toml ]]; then
  cp -n /etc/containerd/config.toml /etc/containerd/config.toml.before-kubernetes
fi
containerd config default > /etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
systemctl enable --now containerd
systemctl restart containerd
mkdir -p /etc/apt/keyrings
release_key=$(mktemp)
trap 'rm -f "$release_key"' EXIT
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.36/deb/Release.key -o "$release_key"
gpg --batch --yes --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg "$release_key"
echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.36/deb/ /' > /etc/apt/sources.list.d/kubernetes.list
chmod 644 /etc/apt/keyrings/kubernetes-apt-keyring.gpg /etc/apt/sources.list.d/kubernetes.list
apt-get update --error-on=any
apt-get install -y "kubelet=$K8S_PACKAGE_VERSION" "kubeadm=$K8S_PACKAGE_VERSION" "kubectl=$K8S_PACKAGE_VERSION"
apt-mark hold kubelet kubeadm kubectl
systemctl enable kubelet
containerd --version
systemctl is-active containerd
kubeadm version -o short
kubelet --version
kubectl version --client
swapon --show
ctr plugins ls
printf '\nPreparation complete. This script does not initialize or join the cluster.\n'
