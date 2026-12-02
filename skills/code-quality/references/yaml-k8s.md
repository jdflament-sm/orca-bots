# YAML and Kubernetes

## Diff against production

- Diff every manifest field against an existing production app in the same repo: ingress class, annotations, service account, secrets, resource requests and limits, probes, tags. Do not copy from a staging-only app.
- A green CI plan is not proof. In the PR, list what CI cannot prove: cloud-side validation (resource tags, IAM), DNS, admission webhooks, cluster-specific ingress. Two go-live failures in the field came from skipping this step.
- Infra repos owned by another team: merging follows the rule in `work`, for that one PR only.

## Kubernetes

Sources: [Configuration Good Practices](https://kubernetes.io/docs/concepts/configuration/overview/), [Resource management for containers](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/), [Liveness, readiness and startup probes](https://kubernetes.io/docs/tasks/configure-pod-container/configure-liveness-readiness-startup-probes/).

- Use a current API version: "Older APIs eventually get deprecated and stop working."
- Keep manifests in version control; "Never apply manifest files directly from your desktop."
- No naked Pods: they do not reschedule themselves. Use a Deployment.
- Create a Service before the backend workloads it selects.
- Use labels that say what each object is.
- Avoid `hostPort` and `hostNetwork` unless debugging or building a network plugin.
- Set resource requests and limits knowingly: a container may use more than its request when the node has room, so requests are not a cap.
- Readiness probe decides traffic: a Pod that is not ready receives none through a Service. A failing liveness probe restarts the container, so do not point it at a dependency.

## YAML

- One concern per file; names follow the neighbours.
- No secrets, tokens or private URLs with credentials in any manifest or workflow.
