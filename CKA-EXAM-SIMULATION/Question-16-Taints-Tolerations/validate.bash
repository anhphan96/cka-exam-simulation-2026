#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check k -n scheduling wait --for=condition=Ready pod/pending --timeout=30s
check bash -c 'kubectl get nodes -l cka-lab=taint -o json | python3 -c "import json,sys; assert any(t.get(\"key\")==\"dedicated\" and t.get(\"value\")==\"cka\" for n in json.load(sys.stdin)[\"items\"] for t in n[\"spec\"].get(\"taints\",[]))"' 
check bash -c 'kubectl -n scheduling get pod pending -o json | python3 -c "import json,sys; s=json.load(sys.stdin)[\"spec\"]; assert any(t.get(\"key\")==\"dedicated\" and (t.get(\"operator\")==\"Exists\" or t.get(\"value\")==\"cka\") and t.get(\"effect\",\"\") in (\"\",\"NoSchedule\") for t in s.get(\"tolerations\",[]))"'
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
