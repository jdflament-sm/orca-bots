# YAML and Kubernetes

## Diff against production

- Diff every manifest field against an existing production app in the same repo: ingress class, annotations, service account, secrets, resources, tags. Do not copy from a staging-only app.
- A green CI plan is not proof. In the PR, list what CI cannot prove: cloud-side validation (resource tags, IAM), DNS, admission webhooks, cluster-specific ingress. Two go-live failures in the field came from skipping this step.
- Infra repos owned by another team: do not merge unless the owner asks for that specific PR.

## Kubernetes configuration

Source for the rules below: [Kubernetes Configuration Good Practices](https://kubernetes.io/docs/concepts/configuration/overview/).

- Use a current API version; older APIs are deprecated and stop working.
- Keep manifests in version control; never apply manifest files directly from a desktop.
- No naked Pods: a Pod does not reschedule itself. Use a Deployment.
- Create a Service before the backend workloads it selects.
- Use clear labels that say what each object is.
- Avoid `hostPort` and `hostNetwork` unless debugging or building a network plugin.

## YAML

- One concern per file; names follow the neighbours.
- No secrets, tokens or private URLs with credentials in any manifest or workflow.
