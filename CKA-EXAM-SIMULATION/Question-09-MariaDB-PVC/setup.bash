#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns mariadb
node=$(k get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
[[ -n "$node" ]] || { echo "BLOCKED: worker required"; exit 1; }
k apply -f - <<EOF
apiVersion: v1
kind: PersistentVolume
metadata: {name: mariadb-pv}
spec:
  capacity: {storage: 500Mi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ''
  nodeAffinity:
    required:
      nodeSelectorTerms:
      - matchExpressions:
        - {key: kubernetes.io/hostname, operator: In, values: ["$node"]}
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

k apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: mariadb, namespace: mariadb}
spec:
  storageClassName: ''
  volumeName: mariadb-pv
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 250Mi}}
EOF
k -n mariadb wait --for=jsonpath='{.status.phase}'=Bound pvc/mariadb --timeout=90s
sed 's/emptyDir: {}/persistentVolumeClaim: {claimName: mariadb}/' "$HOME/mariadb-deploy.yaml" | k apply -f -
k -n mariadb rollout status deploy/mariadb --timeout=240s
for i in {1..60}; do
  if k -n mariadb exec deploy/mariadb -- mariadb -uroot -plab-only-password -e 'CREATE DATABASE IF NOT EXISTS cka_retained;' ; then break; fi
  sleep 2
done
k -n mariadb exec deploy/mariadb -- mariadb -uroot -plab-only-password -e 'SHOW DATABASES LIKE "cka_retained";' | grep -q cka_retained
k -n mariadb delete deploy mariadb --wait=true
k -n mariadb delete pvc mariadb --wait=true
k wait --for=jsonpath='{.status.phase}'=Released pv/mariadb-pv --timeout=90s
