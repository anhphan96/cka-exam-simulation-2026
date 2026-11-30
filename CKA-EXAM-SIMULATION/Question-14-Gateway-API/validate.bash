#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n web get gateway web-gateway -o jsonpath='{.spec.gatewayClassName}' 2>/dev/null || true)" "nginx-class"
check eq "$(k -n web get gateway web-gateway -o jsonpath='{.spec.listeners[0].protocol}' 2>/dev/null || true)" "HTTPS"
check eq "$(k -n web get gateway web-gateway -o jsonpath='{.spec.listeners[0].port}' 2>/dev/null || true)" "443"
check eq "$(k -n web get gateway web-gateway -o jsonpath='{.spec.listeners[0].hostname}' 2>/dev/null || true)" "gateway.web.k8s.local"
check eq "$(k -n web get gateway web-gateway -o jsonpath='{.spec.listeners[0].tls.certificateRefs[0].name}' 2>/dev/null || true)" "web-tls"
check eq "$(k -n web get httproute web-route -o jsonpath='{.spec.parentRefs[0].name}' 2>/dev/null || true)" "web-gateway"
check eq "$(k -n web get httproute web-route -o jsonpath='{.spec.hostnames[0]}' 2>/dev/null || true)" "gateway.web.k8s.local"
check eq "$(k -n web get httproute web-route -o jsonpath='{.spec.rules[0].backendRefs[0].name}' 2>/dev/null || true)" "web"
check eq "$(k -n web get httproute web-route -o jsonpath='{.spec.rules[0].backendRefs[0].port}' 2>/dev/null || true)" "80"

check eq "$(k -n web get httproute web-route -o jsonpath='{.spec.rules[0].matches[0].path.value}' 2>/dev/null || true)" /
check eq "$(k -n web get gateway web-gateway -o jsonpath='{.spec.listeners[0].tls.mode}' 2>/dev/null || true)" Terminate
check k -n web wait --for=condition=Accepted gateway/web-gateway --timeout=120s
check k -n web wait --for=condition=Programmed gateway/web-gateway --timeout=120s
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
