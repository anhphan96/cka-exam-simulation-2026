#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n relative get deploy node-port-deployment -o jsonpath='{.spec.template.spec.containers[0].ports[0].containerPort}' 2>/dev/null || true)" "80"
check eq "$(k -n relative get deploy node-port-deployment -o jsonpath='{.spec.template.spec.containers[0].ports[0].name}' 2>/dev/null || true)" "https"
check eq "$(k -n relative get svc nodeport-service -o jsonpath='{.spec.type}' 2>/dev/null || true)" "NodePort"
check eq "$(k -n relative get svc nodeport-service -o jsonpath='{.spec.ports[0].port}' 2>/dev/null || true)" "80"
check eq "$(k -n relative get svc nodeport-service -o jsonpath='{.spec.ports[0].protocol}' 2>/dev/null || true)" "TCP"
check eq "$(k -n relative get deploy node-port-deployment -o jsonpath='{.spec.template.spec.containers[0].ports[0].protocol}' 2>/dev/null || true)" TCP
check bash -c 'kubectl -n relative get svc nodeport-service -o json | python3 -c "import json,sys; p=json.load(sys.stdin)[\"spec\"][\"ports\"][0]; assert str(p[\"targetPort\"]) in (\"80\",\"https\") and p[\"nodePort\"]>0"'
check bash -c 'kubectl -n relative get endpointslice -l kubernetes.io/service-name=nodeport-service -o json | python3 -c "import json,sys; assert any(e.get(\"conditions\",{}).get(\"ready\") and e.get(\"targetRef\",{}).get(\"kind\")==\"Pod\" for x in json.load(sys.stdin)[\"items\"] for e in x.get(\"endpoints\",[]))"' 
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
