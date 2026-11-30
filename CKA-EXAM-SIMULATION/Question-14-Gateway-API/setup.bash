#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
if ! k get gatewayclass nginx-class >/dev/null 2>&1; then
  command -v helm >/dev/null || { echo 'BLOCKED: Helm required for Gateway bootstrap'; exit 1; }
  helm upgrade --install cka-ngf oci://ghcr.io/nginx/charts/nginx-gateway-fabric -n nginx-gateway --create-namespace --set nginxGateway.gatewayClassName=nginx-class --wait --timeout 5m
fi
k wait --for=condition=Accepted gatewayclass/nginx-class --timeout=180s
ns web
k -n web create deployment web --image=nginx:alpine --dry-run=client -o yaml | k apply -f -
k get gatewayclass nginx-class
k -n web expose deploy web --port=80 --dry-run=client -o yaml | k apply -f -
umask 077
openssl req -x509 -nodes -newkey rsa:2048 -days 7 -subj /CN=gateway.web.k8s.local -keyout /tmp/cka-web.key -out /tmp/cka-web.crt
k -n web create secret tls web-tls --key=/tmp/cka-web.key --cert=/tmp/cka-web.crt --dry-run=client -o yaml | k apply -f -
k apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: web, namespace: web}
spec:
  tls: [{hosts: [gateway.web.k8s.local], secretName: web-tls}]
  rules:
  - host: gateway.web.k8s.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend: {service: {name: web, port: {number: 80}}}
EOF

k -n web rollout status deploy/web --timeout=180s
