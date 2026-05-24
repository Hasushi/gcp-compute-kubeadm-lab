#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env
require_all_env

cat <<EOF
Opening SSH tunnel:
  local 127.0.0.1:6443 -> ${CONTROL_PLANE_NAME}:127.0.0.1:6443

Keep this command running while using local kubectl.
Press Ctrl-C to close the tunnel.
EOF

gcloud_compute ssh "${CONTROL_PLANE_NAME}" --zone "${ZONE}" --quiet -- -N -L 6443:127.0.0.1:6443
