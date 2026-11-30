# CKA Exam Simulation V3 — 17 labs
Based on the supplied V2 archive, not the live GitHub checkout. Independent practice, not official exam questions. Use a fresh disposable Ubuntu kubeadm cluster for each lab; never production. Internet, kubectl, Python 3, curl, openssl and image pulls required; Helm for Q2/Q13/Q14; PyYAML for Q2. Do not run all setups together. Setup is not a reset operation.

```bash
bash scripts/run-question.sh 13
bash scripts/validate-question.sh 13
```

Q13 bootstraps Traefik via Helm if no IngressClass exists, using a ClusterIP controller service. Q14 attempts to bootstrap NGINX Gateway Fabric via its OCI Helm chart when nginx-class is absent. These chart installs are not pinned or integration-tested; chart settings, network and Kubernetes compatibility may require adjustment. Existing classes are not proof of a working controller. Q13 uses a real HTTP check for the bootstrapped Traefik service; existing controllers need manual testing. Q14 checks Accepted/Programmed, not end-to-end TLS. Q3 estimates a conservative budget from allocatable minus existing requests and reserve (100m/128Mi), pins the lab workload to one eligible node; does not account for every scheduling constraint. Q9 seeds a database and releases its retained hostPath PV on a worker. Do not rerun Q9 on existing data. Q5 needs Docker and a compatible package at /root/cri-dockerd.deb; Q10 needs a CNI-free cluster; Q17 needs local stacked etcd. All three require CKA_ALLOW_HOST_CHANGES=yes. Q10 validator supports manifest and operator layouts but does not prove NetworkPolicy enforcement. Q15 requires policy-capable CNI. Q16 cleanup is available only for a disposable lab cluster. Q17 recovery backup is /root/cka-recovery/kube-apiserver.yaml. Q11 uses random local port. Q8 interprets https as port name. Q5 checks live sysctl values only. Q4 does not force preemption. Validators are partial checks, not official scoring.

## Validation status
Bash syntax checked; Python budget script compiled. No Kubernetes integration test, no chart fetch, no GitHub push. Q8/Q12/Q15/Q17 retain limitations of V2; no claim of complete cleanup or full functional validation.

## Index
- Question-01-HPA
- Question-02-ArgoCD
- Question-03-Resource-Allocation
- Question-04-PriorityClass
- Question-05-CRI-Dockerd
- Question-06-StorageClass
- Question-07-CRDs
- Question-08-NodePort
- Question-09-MariaDB-PVC
- Question-10-CNI
- Question-11-TLS-ConfigMap
- Question-12-Sidecar
- Question-13-Ingress
- Question-14-Gateway-API
- Question-15-NetworkPolicy
- Question-16-Taints-Tolerations
- Question-17-Troubleshooting
