# Question 11: TLS-ConfigMap

Update nginx-config in nginx-static to allow only TLS 1.3. Restart/recreate as necessary. Make ConfigMap immutable. curl --tls-max 1.2 https://web.k8s.local must fail. For lab use port-forward and --resolve.
