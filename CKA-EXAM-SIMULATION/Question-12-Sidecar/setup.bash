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
  selector: {matchLabels: {app: wordpress}}
  template:
    metadata: {labels: {app: wordpress}}
    spec:
      containers:
      - name: wordpress
        image: busybox:stable
        command: [sh, -c, 'touch /var/log/wordpress.log; while true; do date >> /var/log/wordpress.log; sleep 2; done']
        volumeMounts: [{name: logs, mountPath: /var/log}]
      volumes: [{name: logs, emptyDir: {}}]
EOF

k -n wordpress rollout status deploy/wordpress --timeout=120s
k -n wordpress exec deploy/wordpress -- test -f /var/log/wordpress.log
