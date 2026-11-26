#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n echo-sound get ingress echo -o jsonpath='{.spec.rules[0].host}' 2>/dev/null || true)" "example.org"
check eq "$(k -n echo-sound get ingress echo -o jsonpath='{.spec.rules[0].http.paths[0].path}' 2>/dev/null || true)" "/echo"
check eq "$(k -n echo-sound get ingress echo -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.name}' 2>/dev/null || true)" "echoserver-service"
check eq "$(k -n echo-sound get ingress echo -o jsonpath='{.spec.rules[0].http.paths[0].backend.service.port.number}' 2>/dev/null || true)" "8080"

printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
