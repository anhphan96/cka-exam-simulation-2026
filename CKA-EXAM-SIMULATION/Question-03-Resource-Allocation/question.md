# Question 3: Resource-Allocation

Scale wordpress to zero before editing. Allocate equal CPU and memory requests and limits to main and init containers across three replicas. For reproducibility use a lab budget of 1800m CPU and 1800Mi memory after overhead; each container gets 600m and 600Mi (ordinary init container, not concurrent). Restore three replicas.
