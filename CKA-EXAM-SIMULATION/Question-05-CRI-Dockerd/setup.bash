#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
[[ ${CKA_ALLOW_HOST_CHANGES:-} == yes ]] || { echo 'Set CKA_ALLOW_HOST_CHANGES=yes on disposable Ubuntu VM'; exit 1; }
[[ -f /root/cri-dockerd.deb ]] || { echo 'Place a compatible cri-dockerd Debian package at /root/cri-dockerd.deb first'; exit 1; }
command -v docker
modprobe br_netfilter
modprobe nf_conntrack
