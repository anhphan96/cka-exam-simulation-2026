#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns mariadb
k apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolume
metadata: {name: mariadb-pv}
spec:
  capacity: {storage: 500Mi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ''
  hostPath: {path: /mnt/data/cka-mariadb, type: DirectoryOrCreate}
EOF
cat > "$HOME/mariadb-deploy.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: mariadb, namespace: mariadb}
spec:
  selector: {matchLabels: {app: mariadb}}
  template:
    metadata: {labels: {app: mariadb}}
    spec:
      containers:
      - name: mariadb
        image: mariadb:11
        env:
        - {name: MARIADB_ROOT_PASSWORD, value: lab-only-password}
        volumeMounts:
        - {name: data, mountPath: /var/lib/mysql}
      volumes:
      - name: data
        emptyDir: {}
EOF
