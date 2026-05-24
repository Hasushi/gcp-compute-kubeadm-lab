#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env
require_all_env

banner "Checking local tools"
for cmd in gcloud kubectl make ssh sed awk; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "ERROR: ${cmd} is not installed or not in PATH" >&2
    exit 1
  fi
  echo "OK: ${cmd}"
done

banner "Checking gcloud project and auth"
gcloud config set project "${PROJECT_ID}" >/dev/null
gcloud auth list

echo
cat <<EOF
Next:
  make vpc

Why this matters:
  Kubernetes の前に、GCP 上で VM 同士が通信できるネットワークと、必要な入口だけを開ける Firewall が必要です。
EOF
