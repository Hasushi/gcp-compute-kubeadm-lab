#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

load_env() {
  if [[ ! -f "${ROOT_DIR}/.env" ]]; then
    echo "ERROR: .env not found. Run: cp .env.example .env and edit it." >&2
    exit 1
  fi
  # shellcheck disable=SC1091
  set -a
  source "${ROOT_DIR}/.env"
  set +a
}

require_env() {
  local name="$1"
  if [[ -z "${!name:-}" ]]; then
    echo "ERROR: required env ${name} is empty" >&2
    exit 1
  fi
}

require_all_env() {
  local vars=(
    PROJECT_ID REGION ZONE MY_IP_CIDR
    NETWORK_NAME SUBNET_NAME SUBNET_CIDR NODE_TAG
    CONTROL_PLANE_NAME WORKER_1_NAME WORKER_2_NAME
    CONTROL_PLANE_INTERNAL_IP WORKER_1_INTERNAL_IP WORKER_2_INTERNAL_IP
    MACHINE_TYPE BOOT_DISK_SIZE IMAGE_PROJECT IMAGE_FAMILY
    K8S_MINOR POD_CIDR SERVICE_CIDR CALICO_VERSION NODE_PORT
  )
  for v in "${vars[@]}"; do
    require_env "$v"
  done
}

nodes() {
  echo "${CONTROL_PLANE_NAME}" "${WORKER_1_NAME}" "${WORKER_2_NAME}"
}

workers() {
  echo "${WORKER_1_NAME}" "${WORKER_2_NAME}"
}

gcloud_base() {
  gcloud --project "${PROJECT_ID}" "$@"
}

gcloud_compute() {
  gcloud_base compute "$@"
}

ssh_node() {
  local node="$1"
  shift
  gcloud_compute ssh "${node}" --zone "${ZONE}" --quiet --command "$*"
}

scp_to_node() {
  local src="$1"
  local node="$2"
  local dst="$3"
  gcloud_compute scp "${src}" "${node}:${dst}" --zone "${ZONE}" --quiet
}

scp_from_node() {
  local node="$1"
  local src="$2"
  local dst="$3"
  gcloud_compute scp "${node}:${src}" "${dst}" --zone "${ZONE}" --quiet
}

banner() {
  echo
  echo "================================================================================"
  echo "$*"
  echo "================================================================================"
}
