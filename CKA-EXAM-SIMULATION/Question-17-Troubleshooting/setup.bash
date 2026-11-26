#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
[[ ${CKA_ALLOW_HOST_CHANGES:-} == yes ]] || exit 1
f=/etc/kubernetes/manifests/kube-apiserver.yaml
[[ -f "$f" && -f /etc/kubernetes/manifests/etcd.yaml ]]
k get nodes
grep -q -- "--etcd-servers=https://127.0.0.1:2379" "$f" || { echo "Expected healthy local stacked etcd endpoint; refusing to modify"; exit 1; }
mkdir -p /root/cka-recovery
cp "$f" /root/cka-recovery/kube-apiserver.yaml
sed -i -E 's@(--etcd-servers=).*@\1https://127.0.0.1:2380@' "$f"
echo 'Wait for kubelet to restart API server (about 30 seconds).'
