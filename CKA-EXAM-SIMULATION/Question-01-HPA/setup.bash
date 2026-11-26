#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns autoscale
k -n autoscale create deployment apache-server --image=httpd:alpine --dry-run=client -o yaml | k apply -f -
k -n autoscale set resources deploy/apache-server --requests=cpu=100m
