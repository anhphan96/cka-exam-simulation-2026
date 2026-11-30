#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
k delete ns scheduling --ignore-not-found
for node in $(k get nodes -l cka-lab=taint -o name); do
 k taint "$node" dedicated=cka:NoSchedule- || true
 k label "$node" cka-lab-
done
