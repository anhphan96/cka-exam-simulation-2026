#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns frontend
k -n frontend create deployment frontend --image=curlimages/curl:8.12.1 --dry-run=client -o yaml | k apply -f -
k -n frontend patch deploy frontend --type=json -p='[{"op":"add","path":"/spec/template/spec/containers/0/command","value":["sleep","3600"]}]'
ns backend
k -n backend create deployment backend --image=nginx:alpine --dry-run=client -o yaml | k apply -f -
k -n backend expose deploy backend --port=80 --dry-run=client -o yaml | k apply -f -
ns outsider
k -n outsider run probe --image=curlimages/curl:8.12.1 --dry-run=client -o yaml --command -- sleep 3600 | k apply -f -
