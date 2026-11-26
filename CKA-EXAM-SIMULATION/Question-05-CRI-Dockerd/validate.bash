#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check systemctl is-enabled cri-docker.service
check systemctl is-active cri-docker.service
check bash -c 'dpkg-query -W -f="${Status}" cri-dockerd | grep -qx "install ok installed"'
check eq "$(sysctl -n net.bridge.bridge-nf-call-iptables 2>/dev/null || true)" 1
check eq "$(sysctl -n net.ipv6.conf.all.forwarding 2>/dev/null || true)" 1
check eq "$(sysctl -n net.ipv4.ip_forward 2>/dev/null || true)" 1
check eq "$(sysctl -n net.netfilter.nf_conntrack_max 2>/dev/null || true)" 131072

printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
