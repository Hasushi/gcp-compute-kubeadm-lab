#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env
require_all_env

banner "Installing Calico CNI"
ssh_node "${CONTROL_PLANE_NAME}" "
set -euo pipefail
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/${CALICO_VERSION}/manifests/tigera-operator.yaml || true
curl -fsSL -o /tmp/calico-custom-resources.yaml https://raw.githubusercontent.com/projectcalico/calico/${CALICO_VERSION}/manifests/custom-resources.yaml
# The default Calico custom-resources.yaml normally uses 192.168.0.0/16.
# Keep this explicit so the lesson makes the Pod CIDR visible.
sed -i 's#cidr: .*#cidr: ${POD_CIDR}#' /tmp/calico-custom-resources.yaml
kubectl apply -f /tmp/calico-custom-resources.yaml
kubectl get pods -n calico-system -o wide || true
kubectl get pods -n kube-system -o wide || true
"

cat <<EOF

Next:
  Wait until Calico and CoreDNS are Running, then run:
  make join

Observe:
  gcloud compute ssh ${CONTROL_PLANE_NAME} --zone ${ZONE} --command 'watch kubectl get pods -A -o wide'

Why this matters:
  Kubernetes は Pod IP を割り当てますが、ノードをまたいだ Pod 間通信は CNI plugin が担当します。
  CNI が無いと CoreDNS も安定して起動できません。
EOF
