#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env
require_all_env

create_instance() {
  local name="$1"
  local ip="$2"

  if gcloud_compute instances describe "${name}" --zone "${ZONE}" >/dev/null 2>&1; then
    echo "Instance already exists: ${name}"
    return
  fi

  gcloud_compute instances create "${name}" \
    --zone "${ZONE}" \
    --machine-type "${MACHINE_TYPE}" \
    --boot-disk-size "${BOOT_DISK_SIZE}" \
    --image-project "${IMAGE_PROJECT}" \
    --image-family "${IMAGE_FAMILY}" \
    --network "${NETWORK_NAME}" \
    --subnet "${SUBNET_NAME}" \
    --private-network-ip "${ip}" \
    --tags "${NODE_TAG}" \
    --scopes cloud-platform
}

banner "Creating Compute Engine instances"
create_instance "${CONTROL_PLANE_NAME}" "${CONTROL_PLANE_INTERNAL_IP}"
create_instance "${WORKER_1_NAME}" "${WORKER_1_INTERNAL_IP}"
create_instance "${WORKER_2_NAME}" "${WORKER_2_INTERNAL_IP}"

cat <<EOF

Next:
  make prepare

Observe:
  gcloud compute instances list --filter="name~'k8s-'"

Why this matters:
  GKE では Node pool を作るだけですが、ここでは VM そのものを Kubernetes Node に育てます。
EOF
