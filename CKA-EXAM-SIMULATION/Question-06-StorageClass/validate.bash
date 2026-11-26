#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n default get sc storage-class -o jsonpath='{.provisioner}' 2>/dev/null || true)" "rancher.io/local-path"
check eq "$(k -n default get sc storage-class -o jsonpath='{.volumeBindingMode}' 2>/dev/null || true)" "WaitForFirstConsumer"
check eq "$(k get sc -o json | python3 -c 'import json,sys; print(" ".join(x["metadata"]["name"] for x in json.load(sys.stdin)["items"] if x["metadata"].get("annotations",{}).get("storageclass.kubernetes.io/is-default-class")=="true"))')" storage-class
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
