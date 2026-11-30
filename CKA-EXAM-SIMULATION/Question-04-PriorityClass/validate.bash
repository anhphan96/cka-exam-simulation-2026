#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n default get priorityclass high-priority -o jsonpath='{.value}' 2>/dev/null || true)" "$(k get priorityclass critical-priority -o jsonpath='{.value}' | awk '{print $1-1}' 2>/dev/null || true)"
check eq "$(k -n priority get deploy busybox-logger -o jsonpath='{.spec.template.spec.priorityClassName}' 2>/dev/null || true)" "high-priority"
check k -n priority rollout status deploy/busybox-logger --timeout=20s
check eq "$(k -n priority get deploy other-workload -o jsonpath='{.spec.template.spec.priorityClassName}' 2>/dev/null || true)" ""
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
