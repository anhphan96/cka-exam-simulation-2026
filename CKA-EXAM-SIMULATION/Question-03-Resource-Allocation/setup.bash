#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns wordpress
if k -n wordpress get deploy wordpress >/dev/null 2>&1; then echo "BLOCKED: use fresh cluster for Q3"; exit 1; fi
read -r node cpu mem < <(python3 budget.py)
printf "%s %s %s\n" "$node" "$cpu" "$mem" > .budget
export node
k apply -f - <<EOF
apiVersion: apps/v1
kind: Deployment
metadata: {name: wordpress, namespace: wordpress}
spec:
  replicas: 3
  selector: {matchLabels: {app: wordpress}}
  template:
    metadata: {labels: {app: wordpress}}
    spec:
      nodeSelector: {kubernetes.io/hostname: "$node"}
      initContainers:
      - {name: init, image: 'busybox:stable', command: ['sh','-c','true']}
      containers:
      - {name: wordpress, image: 'nginx:alpine'}
EOF

k -n wordpress rollout status deploy/wordpress --timeout=180s
echo "Lab budget after overhead: $((cpu*3))m CPU, $((mem*3))Mi memory"
