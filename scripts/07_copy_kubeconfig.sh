#!/usr/bin/env bash
set -euo pipefail
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "${ROOT_DIR}/scripts/lib.sh"
load_env
require_all_env

banner "Copying kubeconfig for local SSH tunnel usage"
ssh_node "${CONTROL_PLANE_NAME}" "sudo cp -f /etc/kubernetes/admin.conf \$HOME/admin.conf && sudo chown \$(id -u):\$(id -g) \$HOME/admin.conf"
scp_from_node "${CONTROL_PLANE_NAME}" "admin.conf" "${ROOT_DIR}/kubeconfig"

# Use SSH tunnel endpoint. The API server certificate includes 127.0.0.1 via --apiserver-cert-extra-sans.
sed -i.bak 's#server: https://.*:6443#server: https://127.0.0.1:6443#' "${ROOT_DIR}/kubeconfig"
rm -f "${ROOT_DIR}/kubeconfig.bak"
chmod 0600 "${ROOT_DIR}/kubeconfig"

cat <<EOF

Next:
  make tunnel

Then in another terminal:
  kubectl --kubeconfig ./kubeconfig get nodes

Why this matters:
  kubeconfig は API server への接続先と認証情報を持ちます。
  admin.conf は cluster-admin 権限なので、共有してはいけません。
EOF
