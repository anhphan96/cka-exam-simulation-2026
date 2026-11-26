#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns wordpress
k apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: wordpress, namespace: wordpress}
spec:
  replicas: 3
  selector: {matchLabels: {app: wordpress}}
  template:
    metadata: {labels: {app: wordpress}}
    spec:
      initContainers:
      - {name: init, image: 'busybox:stable', command: ['sh','-c','true']}
      containers:
      - {name: wordpress, image: 'nginx:alpine'}
EOF
