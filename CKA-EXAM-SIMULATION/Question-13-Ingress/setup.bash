#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
k get ingressclass
[[ -n $(k get ingressclass --no-headers) ]] || { echo "Install a working Ingress controller first"; exit 1; }
ns echo-sound
k -n echo-sound create deployment echo --image=registry.k8s.io/echoserver:1.10 --dry-run=client -o yaml | k apply -f -
k -n echo-sound expose deploy echo --name=echoserver-service --port=8080 --target-port=8080 --dry-run=client -o yaml | k apply -f -
k get ingressclass
