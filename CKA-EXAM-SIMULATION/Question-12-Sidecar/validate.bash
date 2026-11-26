#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check python3 -c 'import json,subprocess; s=json.loads(subprocess.check_output("kubectl -n wordpress get deploy wordpress -o json".split()))["spec"]["template"]["spec"]; assert any(c["image"]=="busybox:stable" and "tail -f /var/log/wordpress.log" in " ".join(c.get("command",[])+c.get("args",[])) and any(m["name"]=="logs" and m["mountPath"]=="/var/log" for m in c.get("volumeMounts",[])) for c in s["containers"]+[c for c in s.get("initContainers",[]) if c.get("restartPolicy")=="Always"])'
check k -n wordpress rollout status deploy/wordpress --timeout=30s
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
