#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check k -n frontend rollout status deploy/frontend --timeout=30s
check k -n backend rollout status deploy/backend --timeout=30s
check k -n outsider wait --for=condition=Ready pod/probe --timeout=30s
check k -n frontend exec deploy/frontend -- curl -fsS --connect-timeout 4 http://backend.backend.svc.cluster.local
blocked(){ local rc=0; k -n outsider exec probe -- curl -fsS --connect-timeout 4 http://backend.backend.svc.cluster.local >/dev/null 2>&1 || rc=$?; [[ $rc == 28 || $rc == 7 ]]; }
check blocked
check bash -c 'kubectl -n backend get netpol --no-headers | grep -q .' 
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
