#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n echo-sound get ingress echo -o jsonpath='{.spec.rules[0].host}' 2>/dev/null || true)" "example.org"
check eq "$(k -n echo-sound get ingress echo -o jsonpath='{.spec.rules[0].http.paths[0].path}' 2>/dev/null || true)" "/echo"
check eq "$(k -n echo-sound get ingress echo -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.name}' 2>/dev/null || true)" "echoserver-service"
check eq "$(k -n echo-sound get ingress echo -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.port.number}' 2>/dev/null || true)" "8080"

check bash -c 'c=$(kubectl -n echo-sound get ingress echo -o jsonpath="{.spec.ingressClassName}"); test -n "$c" && kubectl get ingressclass "$c"'
if k -n cka-ingress get svc cka-traefik >/dev/null 2>&1; then
  route_test(){
    local log pid port rc=0
    log=$(mktemp)
    k -n cka-ingress port-forward --address 127.0.0.1 svc/cka-traefik :80 >"$log" 2>&1 & pid=$!
    for i in {1..20}; do grep -q 'Forwarding from' "$log" && break; sleep 1; done
    port=$(sed -nE 's/.*127\.0\.0\.1:([0-9]+) ->.*/\1/p' "$log" | head -1)
    if [[ -n "$port" ]]; then curl -fsS --retry 3 --retry-delay 2 --max-time 10 -H 'Host: example.org' "http://127.0.0.1:$port/echo" || rc=$?; else rc=1; fi
    kill "$pid" 2>/dev/null || true; rm -f "$log"; return "$rc"
  }
  check route_test
else
  echo 'NOTE: existing controller; test routing manually using its entrypoint.'
fi
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
