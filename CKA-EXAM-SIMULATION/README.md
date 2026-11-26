# CKA Exam Simulation — 17 labs
Independent practice scenarios based on the supplied slide topics. Not verified live exam questions.

Use a fresh disposable Ubuntu kubeadm cluster per question; never production. Questions 5, 10, 17 require explicit CKA_ALLOW_HOST_CHANGES=yes. Run as root on controlplane with kubectl, Python 3, PyYAML, curl, openssl; Helm for Q2. Q5 needs Docker and a compatible /root/cri-dockerd.deb supplied by you. Q10 needs a fresh CNI-free cluster; Q13 needs a working ingress controller; Q14 needs nginx-class GatewayClass and controller; Q15 needs a policy-capable CNI. Q16 needs a worker. Internet/image pulls required. Q3 uses a fixed lab budget rather than real node capacity. Q4 does not force preemption. Q17 simulates stale etcd endpoint on stacked etcd; recovery backup is outside manifest directory. Q11 uses port-forward instead of DNS. Q8 interprets relative as namespace and https as port name. Q2 uses argo lowercase. Q9 uses an available retained-policy PV, not an actual Released PV. Validators are partial checks, not official scoring; Q13/Q14 check resource configuration, not live routing. Q5 checks live sysctl values, not persistence. Setup scripts are not reset scripts. Do not run all setups on one cluster. No cluster execution performed by author.

```bash
bash scripts/run-question.sh 1
bash scripts/validate-question.sh 1
```

## Index
1. Question-01-HPA
2. Question-02-ArgoCD
3. Question-03-Resource-Allocation
4. Question-04-PriorityClass
5. Question-05-CRI-Dockerd
6. Question-06-StorageClass
7. Question-07-CRDs
8. Question-08-NodePort
9. Question-09-MariaDB-PVC
10. Question-10-CNI
11. Question-11-TLS-ConfigMap
12. Question-12-Sidecar
13. Question-13-Ingress
14. Question-14-Gateway-API
15. Question-15-NetworkPolicy
16. Question-16-Taints-Tolerations
17. Question-17-Troubleshooting
## v2 audit
Fixed unbraced JSONPath expressions in validators; added checks for NodePort backend readiness, PVC binding, Gateway route/TLS, tolerations, and TLS handshake failure. Bash syntax and mocked HPA validator tested; no real cluster test. Fresh cluster required per question. Q5/Q10/Q13/Q14 still require the prerequisites above. Q14 expects an explicit PathPrefix / and TLS Terminate in this exercise. Q7 expects default kubectl CRD table header. Q11 reset deletes the lab ConfigMap.
