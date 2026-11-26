#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n mariadb get pvc mariadb -o jsonpath='{.spec.resources.requests.storage}' 2>/dev/null || true)" "250Mi"
check eq "$(k -n mariadb get pvc mariadb -o jsonpath='{.spec.accessModes[0]}' 2>/dev/null || true)" "ReadWriteOnce"
check eq "$(k -n mariadb get pvc mariadb -o jsonpath='{.spec.volumeName}' 2>/dev/null || true)" "mariadb-pv"
check eq "$(k -n mariadb get deploy mariadb -o jsonpath='{.spec.template.spec.volumes[?(@.name=="data")].persistentVolumeClaim.claimName}' 2>/dev/null || true)" "mariadb"
check eq "$(k -n mariadb get pvc mariadb -o jsonpath='{.status.phase}')" Bound
check k -n mariadb rollout status deploy/mariadb --timeout=30s
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
