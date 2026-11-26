#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns priority
k -n priority create deployment busybox-logger --image=nginx:alpine --dry-run=client -o yaml | k apply -f -
k create priorityclass critical-priority --value=100000 --dry-run=client -o yaml | k apply -f -
ns priority
k -n priority create deployment other-workload --image=nginx:alpine --dry-run=client -o yaml | k apply -f -
