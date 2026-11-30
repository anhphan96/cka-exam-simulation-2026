#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
k get sc

k get sc -o custom-columns=PROVISIONER:.provisioner --no-headers | grep -qx rancher.io/local-path || echo 'WARNING: local-path provisioner not detected; configuration-only exercise'
