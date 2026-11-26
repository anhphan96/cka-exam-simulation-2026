#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n autoscale get hpa apache-server -o jsonpath='{.spec.scaleTargetRef.name}' 2>/dev/null || true)" "apache-server"
check eq "$(k -n autoscale get hpa apache-server -o jsonpath='{.spec.scaleTargetRef.kind}' 2>/dev/null || true)" "Deployment"
check eq "$(k -n autoscale get hpa apache-server -o jsonpath='{.spec.minReplicas}' 2>/dev/null || true)" "1"
check eq "$(k -n autoscale get hpa apache-server -o jsonpath='{.spec.maxReplicas}' 2>/dev/null || true)" "4"
check eq "$(k -n autoscale get hpa apache-server -o jsonpath='{.spec.metrics[?(@.resource.name=="cpu")].resource.target.averageUtilization}' 2>/dev/null || true)" "50"
check eq "$(k -n autoscale get hpa apache-server -o jsonpath='{.spec.behavior.scaleDown.stabilizationWindowSeconds}' 2>/dev/null || true)" "30"

printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
