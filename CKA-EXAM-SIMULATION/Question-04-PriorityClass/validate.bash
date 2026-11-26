#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n default get priorityclass high-priority -o jsonpath='.value' 2>/dev/null || true)" "99999"
check eq "$(k -n priority get deploy busybox-logger -o jsonpath='.spec.template.spec.priorityClassName' 2>/dev/null || true)" "high-priority"
check k -n priority rollout status deploy/busybox-logger --timeout=20s
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
