#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env
require_all_env

banner "Preparing all nodes"
for node in $(nodes); do
  echo "Preparing ${node}"
  scp_to_node "${ROOT_DIR}/scripts/node-provision.sh" "${node}" "/tmp/node-provision.sh"
  ssh_node "${node}" "chmod +x /tmp/node-provision.sh && sudo K8S_MINOR='${K8S_MINOR}' /tmp/node-provision.sh"
done

cat <<EOF

Next:
  make init

Observe on a node:
  gcloud compute ssh ${CONTROL_PLANE_NAME} --zone ${ZONE} --command 'systemctl status kubelet --no-pager || true'

Why this matters:
  kubelet は Kubernetes の Node agent ですが、OS のネットワーク設定、swap、container runtime が整っていないと動けません。
EOF
