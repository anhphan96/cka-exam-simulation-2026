#!/usr/bin/env bash
set -euo pipefail
for c in kubectl python3; do command -v "$c" >/dev/null || { echo "BLOCKED: missing $c"; exit 1; }; done
kubectl get --raw=/readyz >/dev/null
case ${1:-} in 5|10|17) [[ ${CKA_ALLOW_HOST_CHANGES:-} == yes ]] || { echo 'BLOCKED: disposable cluster and CKA_ALLOW_HOST_CHANGES=yes required'; exit 1; };; esac
