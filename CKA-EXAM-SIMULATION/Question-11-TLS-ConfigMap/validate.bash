#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n nginx-static get cm nginx-config -o jsonpath='.immutable' 2>/dev/null || true)" "true"
check k -n nginx-static rollout status deploy/nginx-static --timeout=30s
k -n nginx-static port-forward deploy/nginx-static 18443:443 >/tmp/cka-pf.log 2>&1 &
pid=$!; trap 'kill "$pid" 2>/dev/null || true' EXIT
sleep 3
check curl -kf --connect-timeout 5 --tlsv1.3 --resolve web.k8s.local:18443:127.0.0.1 https://web.k8s.local:18443
reject(){ ! curl -kf --connect-timeout 5 --tls-max 1.2 --resolve web.k8s.local:18443:127.0.0.1 https://web.k8s.local:18443; }
check reject
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
