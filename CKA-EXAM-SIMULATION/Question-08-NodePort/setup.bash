#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns relative
k -n relative create deployment node-port-deployment --image=nginx:alpine --dry-run=client -o yaml | k apply -f -
