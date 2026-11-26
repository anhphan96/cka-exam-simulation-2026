#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source ../scripts/common.sh
ns nginx-static
k -n nginx-static delete cm nginx-config --ignore-not-found
umask 077
openssl req -x509 -nodes -newkey rsa:2048 -days 7 -subj /CN=web.k8s.local -keyout /tmp/cka-tls.key -out /tmp/cka-tls.crt
k -n nginx-static create secret tls web-tls --key=/tmp/cka-tls.key --cert=/tmp/cka-tls.crt --dry-run=client -o yaml | k apply -f -
cat > /tmp/cka-nginx.conf <<'EOF'
server { listen 443 ssl; server_name web.k8s.local; ssl_certificate /tls/tls.crt; ssl_certificate_key /tls/tls.key; ssl_protocols TLSv1.2 TLSv1.3; location / { return 200 'ok'; } }
EOF
k -n nginx-static create cm nginx-config --from-file=default.conf=/tmp/cka-nginx.conf --dry-run=client -o yaml | k apply -f -
k apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata: {name: nginx-static, namespace: nginx-static}
spec:
  selector: {matchLabels: {app: nginx-static}}
  template:
    metadata: {labels: {app: nginx-static}}
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports: [{containerPort: 443}]
        volumeMounts: [{name: config, mountPath: /etc/nginx/conf.d}, {name: tls, mountPath: /tls}]
      volumes:
      - {name: config, configMap: {name: nginx-config}}
      - {name: tls, secret: {secretName: web-tls}}
EOF
