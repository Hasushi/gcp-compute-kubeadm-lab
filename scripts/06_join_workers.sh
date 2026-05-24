#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env
require_all_env

banner "Fetching join command from control-plane"
JOIN_CMD="$(ssh_node "${CONTROL_PLANE_NAME}" "sudo kubeadm token create --print-join-command")"
JOIN_CMD="${JOIN_CMD} --cri-socket unix:///var/run/containerd/containerd.sock"
echo "${JOIN_CMD}"

banner "Joining workers"
for node in $(workers); do
  echo "Joining ${node}"
  if ssh_node "${node}" "test -f /etc/kubernetes/kubelet.conf"; then
    echo "${node} already joined: /etc/kubernetes/kubelet.conf exists"
  else
    ssh_node "${node}" "sudo ${JOIN_CMD}"
  fi
done

ssh_node "${CONTROL_PLANE_NAME}" "kubectl get nodes -o wide"

cat <<EOF

Next:
  make kubeconfig
  make tunnel

Why this matters:
  worker は kubeadm join によって control plane と相互認証し、kubelet が Node として登録されます。
  Scheduler は登録済み Node の条件、taint、resource を見て Pod 配置を決めます。
EOF
