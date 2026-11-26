#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
pass=0; fail=0
check bash -c 'helm repo list -o json | python3 -c "import json,sys; assert any(x[\"name\"]==\"argo\" and x[\"url\"].rstrip(\"/\")==\"https://argoproj.github.io/argo-helm\" for x in json.load(sys.stdin))"'
check test -s /home/argocd.yaml
check python3 -c 'import yaml; d=list(yaml.safe_load_all(open("/home/argocd.yaml"))); assert not any(x and x.get("kind")=="CustomResourceDefinition" for x in d); assert any(x and x.get("metadata",{}).get("labels",{}).get("helm.sh/chart")=="argo-cd-7.7.3" for x in d)'
check k -n argocd get deploy argocd-server
check k -n argocd rollout status deploy/argocd-server --timeout=20s
printf "Results: %s/%s passed, %s failed\n" "$pass" "$((pass+fail))" "$fail"
[[ $fail == 0 ]]
