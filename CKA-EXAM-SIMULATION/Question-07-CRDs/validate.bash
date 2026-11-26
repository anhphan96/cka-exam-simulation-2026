#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check test -s "$HOME/resources.yaml"
check test -s "$HOME/subject.yaml"
check bash -c 'diff <(kubectl get crd -o custom-columns=NAME:.metadata.name --no-headers | grep cert-manager.io | sort) <(awk "{print \$1}" "$HOME/resources.yaml" | grep cert-manager.io | sort)'
check grep -qi subject "$HOME/subject.yaml"
check bash -c 'head -n1 "$HOME/resources.yaml" | grep -Eq "^NAME[[:space:]]+CREATED AT"'
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
