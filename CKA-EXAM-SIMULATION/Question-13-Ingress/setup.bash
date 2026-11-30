#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
if [[ -z $(k get ingressclass --no-headers) ]]; then
  command -v helm >/dev/null || { echo 'BLOCKED: Helm required to bootstrap Traefik'; exit 1; }
  helm repo add cka-traefik https://traefik.github.io/charts --force-update
  helm repo update cka-traefik
  helm upgrade --install cka-traefik cka-traefik/traefik -n cka-ingress --create-namespace --set service.type=ClusterIP --wait --timeout 5m
fi
k get ingressclass
ns echo-sound
k -n echo-sound create deployment echo --image=registry.k8s.io/echoserver:1.10 --dry-run=client -o yaml | k apply -f -
k -n echo-sound expose deploy echo --name=echoserver-service --port=8080 --target-port=8080 --dry-run=client -o yaml | k apply -f -
k get ingressclass

k -n echo-sound rollout status deploy/echo --timeout=180s
