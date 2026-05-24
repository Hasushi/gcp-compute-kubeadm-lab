#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env
require_all_env

banner "Initializing Kubernetes control plane with kubeadm"
ssh_node "${CONTROL_PLANE_NAME}" "
set -euo pipefail
if [[ -f /etc/kubernetes/admin.conf ]]; then
  echo 'Control plane already initialized: /etc/kubernetes/admin.conf exists'
else
  sudo kubeadm init \
    --apiserver-advertise-address='${CONTROL_PLANE_INTERNAL_IP}' \
    --apiserver-cert-extra-sans='127.0.0.1,${CONTROL_PLANE_INTERNAL_IP}' \
    --pod-network-cidr='${POD_CIDR}' \
    --service-cidr='${SERVICE_CIDR}' \
    --cri-socket='unix:///var/run/containerd/containerd.sock' \
    | tee /tmp/kubeadm-init.log
fi
mkdir -p \$HOME/.kube
sudo cp -f /etc/kubernetes/admin.conf \$HOME/.kube/config
sudo chown \$(id -u):\$(id -g) \$HOME/.kube/config
sudo kubeadm token create --print-join-command | sudo tee /tmp/kubeadm-join-command.sh >/dev/null
sudo chmod 0644 /tmp/kubeadm-join-command.sh
kubectl get nodes -o wide || true
kubectl get pods -A -o wide || true
"

cat <<EOF

Next:
  make cni

Observe:
  gcloud compute ssh ${CONTROL_PLANE_NAME} --zone ${ZONE} --command 'kubectl get pods -A -o wide'

Expected before CNI:
  CoreDNS may be Pending.

Why this matters:
  kubeadm init は API server, scheduler, controller-manager, etcd を static Pod として起動します。
  ただし Pod network はまだ無いため、クラスタは完全には動きません。
EOF
