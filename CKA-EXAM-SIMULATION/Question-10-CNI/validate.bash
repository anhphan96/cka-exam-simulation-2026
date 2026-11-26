#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check k get installation default
check k -n calico-system rollout status ds/calico-node --timeout=60s
check k wait --for=condition=Ready nodes --all --timeout=60s
check bash -c 'kubectl get ds -n calico-system calico-node -o jsonpath="{.spec.template.spec.containers[*].image}" | grep -q v3.28.2' 
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
