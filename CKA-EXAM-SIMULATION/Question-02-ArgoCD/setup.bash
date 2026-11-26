#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns argocd
command -v helm
python3 -c "import yaml"
helm repo add cka-bootstrap https://argoproj.github.io/argo-helm --force-update
helm repo update cka-bootstrap
helm template bootstrap cka-bootstrap/argo-cd --version 7.7.3 --namespace argocd | python3 -c 'import sys,yaml; print(yaml.safe_dump_all([d for d in yaml.safe_load_all(sys.stdin) if d and d.get("kind")=="CustomResourceDefinition"]))' | k apply -f -
helm repo remove cka-bootstrap
