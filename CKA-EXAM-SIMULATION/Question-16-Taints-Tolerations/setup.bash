#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns scheduling
node=$(k get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
[[ -n "$node" ]]
k label node "$node" cka-lab=taint --overwrite
k taint node "$node" dedicated=cka:NoSchedule --overwrite
k -n scheduling run pending --image=nginx:alpine --overrides='{"spec":{"nodeSelector":{"cka-lab":"taint"}}}'
