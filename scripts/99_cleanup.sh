#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env

banner "Deleting instances"
for node in ${CONTROL_PLANE_NAME:-} ${WORKER_1_NAME:-} ${WORKER_2_NAME:-}; do
  if [[ -n "${node}" ]] && gcloud_compute instances describe "${node}" --zone "${ZONE}" >/dev/null 2>&1; then
    gcloud_compute instances delete "${node}" --zone "${ZONE}" --quiet
  fi
done

banner "Deleting firewall rules"
for rule in \
  "${NETWORK_NAME}-allow-ssh-from-me" \
  "${NETWORK_NAME}-allow-internal" \
  "${NETWORK_NAME}-allow-nodeport-from-me"; do
  if gcloud_compute firewall-rules describe "${rule}" >/dev/null 2>&1; then
    gcloud_compute firewall-rules delete "${rule}" --quiet
  fi
done

banner "Deleting subnet and VPC"
if gcloud_compute networks subnets describe "${SUBNET_NAME}" --region "${REGION}" >/dev/null 2>&1; then
  gcloud_compute networks subnets delete "${SUBNET_NAME}" --region "${REGION}" --quiet
fi

if gcloud_compute networks describe "${NETWORK_NAME}" >/dev/null 2>&1; then
  gcloud_compute networks delete "${NETWORK_NAME}" --quiet
fi

rm -f "${ROOT_DIR}/kubeconfig"

echo "Cleanup done."
