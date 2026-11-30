#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n nginx-static get cm nginx-config -o jsonpath='{.immutable}' 2>/dev/null || true)" "true"
check k -n nginx-static rollout status deploy/nginx-static --timeout=30s
log=$(mktemp)
k -n nginx-static port-forward --address 127.0.0.1 deploy/nginx-static  :443 >"$log" 2>&1 &
pid=$!; trap 'kill "$pid" 2>/dev/null || true; rm -f "$log"' EXIT
for i in {1..20}; do grep -q "Forwarding from" "$log" && break; kill -0 "$pid" 2>/dev/null || break; sleep 1; done
port=$(sed -nE 's/.*127\.0\.0\.1:([0-9]+) ->.*/\1/p' "$log" | head -1)
[[ -n "$port" ]] || { cat "$log"; exit 1; }
check curl -kf --connect-timeout 5 --max-time 10 --tlsv1.3 --resolve web.k8s.local:${port}:127.0.0.1 https://web.k8s.local:${port}
reject(){ local rc=0; curl -ksS --connect-timeout 5 --max-time 10 --tlsv1.2 --tls-max 1.2 --resolve web.k8s.local:${port}:127.0.0.1 https://web.k8s.local:${port} || rc=$?; [[ $rc == 35 ]]; }
check reject
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
