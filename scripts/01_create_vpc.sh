#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env
require_all_env

banner "Creating custom VPC and subnet"
if ! gcloud_compute networks describe "${NETWORK_NAME}" >/dev/null 2>&1; then
  gcloud_compute networks create "${NETWORK_NAME}" \
    --subnet-mode=custom \
    --bgp-routing-mode=regional
else
  echo "VPC already exists: ${NETWORK_NAME}"
fi

if ! gcloud_compute networks subnets describe "${SUBNET_NAME}" --region "${REGION}" >/dev/null 2>&1; then
  gcloud_compute networks subnets create "${SUBNET_NAME}" \
    --network "${NETWORK_NAME}" \
    --range "${SUBNET_CIDR}" \
    --region "${REGION}"
else
  echo "Subnet already exists: ${SUBNET_NAME}"
fi

banner "Creating firewall rules"
# SSH from your current IP only.
if ! gcloud_compute firewall-rules describe "${NETWORK_NAME}-allow-ssh-from-me" >/dev/null 2>&1; then
  gcloud_compute firewall-rules create "${NETWORK_NAME}-allow-ssh-from-me" \
    --network "${NETWORK_NAME}" \
    --direction INGRESS \
    --priority 1000 \
    --action ALLOW \
    --rules tcp:22 \
    --source-ranges "${MY_IP_CIDR}" \
    --target-tags "${NODE_TAG}"
else
  echo "Firewall already exists: ${NETWORK_NAME}-allow-ssh-from-me"
fi

# Kubernetes nodes must talk to each other on many ports.
if ! gcloud_compute firewall-rules describe "${NETWORK_NAME}-allow-internal" >/dev/null 2>&1; then
  gcloud_compute firewall-rules create "${NETWORK_NAME}-allow-internal" \
    --network "${NETWORK_NAME}" \
    --direction INGRESS \
    --priority 1000 \
    --action ALLOW \
    --rules all \
    --source-ranges "${SUBNET_CIDR}" \
    --target-tags "${NODE_TAG}"
else
  echo "Firewall already exists: ${NETWORK_NAME}-allow-internal"
fi

# NodePort exercise. Restricted to your IP.
if ! gcloud_compute firewall-rules describe "${NETWORK_NAME}-allow-nodeport-from-me" >/dev/null 2>&1; then
  gcloud_compute firewall-rules create "${NETWORK_NAME}-allow-nodeport-from-me" \
    --network "${NETWORK_NAME}" \
    --direction INGRESS \
    --priority 1000 \
    --action ALLOW \
    --rules "tcp:${NODE_PORT}" \
    --source-ranges "${MY_IP_CIDR}" \
    --target-tags "${NODE_TAG}"
else
  echo "Firewall already exists: ${NETWORK_NAME}-allow-nodeport-from-me"
fi

cat <<EOF

Next:
  make vms

Observe:
  gcloud compute firewall-rules list --filter="network:${NETWORK_NAME}"

Why this matters:
  Kubernetes の Service はクラスタ内部の抽象化です。
  インターネットや自分の PC から VM に入る通信は、GCP Firewall が許可しない限り届きません。
EOF
