#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
read -r node cpu mem < .budget
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.spec.replicas}' 2>/dev/null || true)" "3"
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.spec.template.spec.containers[0].resources.requests.cpu}' 2>/dev/null || true)" "${cpu}m"
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.spec.template.spec.containers[0].resources.requests.memory}' 2>/dev/null || true)" "${mem}Mi"
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.spec.template.spec.containers[0].resources.limits.cpu}' 2>/dev/null || true)" "${cpu}m"
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.spec.template.spec.containers[0].resources.limits.memory}' 2>/dev/null || true)" "${mem}Mi"
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.spec.template.spec.initContainers[0].resources.requests.cpu}' 2>/dev/null || true)" "${cpu}m"
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.spec.template.spec.initContainers[0].resources.requests.memory}' 2>/dev/null || true)" "${mem}Mi"
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.spec.template.spec.initContainers[0].resources.limits.cpu}' 2>/dev/null || true)" "${cpu}m"
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.spec.template.spec.initContainers[0].resources.limits.memory}' 2>/dev/null || true)" "${mem}Mi"

check k -n wordpress rollout status deploy/wordpress --timeout=120s
check eq "$(k -n wordpress get deploy wordpress -o jsonpath='{.status.readyReplicas}' 2>/dev/null || true)" 3
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
