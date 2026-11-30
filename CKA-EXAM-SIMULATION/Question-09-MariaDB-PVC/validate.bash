#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check eq "$(k -n mariadb get pvc mariadb -o jsonpath='{.spec.resources.requests.storage}' 2>/dev/null || true)" "250Mi"
check eq "$(k -n mariadb get pvc mariadb -o jsonpath='{.spec.accessModes[0]}' 2>/dev/null || true)" "ReadWriteOnce"
check eq "$(k -n mariadb get pvc mariadb -o jsonpath='{.spec.volumeName}' 2>/dev/null || true)" "mariadb-pv"
check eq "$(k -n mariadb get deploy mariadb -o jsonpath='{.spec.template.spec.volumes[?(@.name=="data")].persistentVolumeClaim.claimName}' 2>/dev/null || true)" "mariadb"
check eq "$(k -n mariadb get pvc mariadb -o jsonpath='{.status.phase}' 2>/dev/null || true)" Bound
check k -n mariadb rollout status deploy/mariadb --timeout=30s
retained(){ for i in {1..30}; do if k -n mariadb exec deploy/mariadb -- mariadb -uroot -plab-only-password -e 'SHOW DATABASES LIKE "cka_retained";' | grep -q cka_retained; then return 0; fi; sleep 2; done; return 1; }
check retained
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
