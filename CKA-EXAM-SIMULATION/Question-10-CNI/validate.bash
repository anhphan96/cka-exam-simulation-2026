#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
calico_ns=$(k get ds -A -o custom-columns=NS:.metadata.namespace,NAME:.metadata.name --no-headers | awk '$2=="calico-node" {print $1;exit}')
check test -n "$calico_ns"
if [[ -n "$calico_ns" ]]; then
 check k -n "$calico_ns" rollout status ds/calico-node --timeout=120s
 check bash -c 'kubectl -n "$1" get ds calico-node -o jsonpath="{.spec.template.spec.containers[*].image}" | grep -q v3.28.2' _ "$calico_ns"
fi
check k wait --for=condition=Ready nodes --all --timeout=120s
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
