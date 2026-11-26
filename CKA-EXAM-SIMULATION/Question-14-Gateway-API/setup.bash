#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns web
k -n web create deployment web --image=nginx:alpine --dry-run=client -o yaml | k apply -f -
k get gatewayclass nginx-class
k -n web expose deploy web --port=80
openssl req -x509 -nodes -newkey rsa:2048 -days 7 -subj /CN=gateway.web.k8s.local -keyout /tmp/cka-web.key -out /tmp/cka-web.crt
k -n web create secret tls web-tls --key=/tmp/cka-web.key --cert=/tmp/cka-web.crt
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
