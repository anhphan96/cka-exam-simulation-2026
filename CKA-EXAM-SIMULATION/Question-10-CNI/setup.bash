#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
[[ ${CKA_ALLOW_HOST_CHANGES:-} == yes ]] || exit 1
k get nodes
k get ds -A
if k get ds -A --no-headers | grep -Ei 'calico|flannel|cilium|weave|antrea'; then echo 'Use a fresh cluster without CNI; this script will not remove existing CNI'; exit 1; fi
