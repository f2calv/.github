# Kubernetes with Actions Runner Controller

Scale sets that start from zero. ARC creates a pod for each job and deletes it afterwards.

On a personal account every repository needs its own scale set. Generate them from one definition, such
as an Argo CD ApplicationSet with a list of repositories. The chart names its Kubernetes resources after
`runnerScaleSetName`, so make that unique per repository; put the common label in `scaleSetLabels`
(chart 0.14.0 or later) so every workflow uses the same `runs-on`.

## Prerequisites

- The `gha-runner-scale-set-controller` chart in its own namespace, such as `arc-systems`. Install it
  through the cluster's existing owner; the [GitOps structure](../../gitops-repository-structure/SKILL.md)
  skill covers placement.
- A separate `arc-runners` namespace that enforces the restricted Pod Security Standard.
- A Kubernetes Secret with a GitHub App (preferred) or a fine-grained token limited to the repository
  with Administration write access. Create it through the cluster's secret store, never in Git.
- A network plugin that enforces NetworkPolicy.

## Add

1. Copy the [scale set values](../templates/arc-scale-set-values.yaml) into the deployment for the
   `gha-runner-scale-set` chart. Pin the chart to the controller's version.
2. Replace the repository, label, image digest and node architecture. Resolve the digest with
   `docker buildx imagetools inspect ghcr.io/actions/actions-runner:<version>`.
3. Apply the [network policy](../templates/arc-network-policy.yaml). It allows DNS and public HTTPS
   only. Add a rule for each private service the job needs, not for the whole private range, and select
   only that repository's pods with the `actions.github.com/scale-set-name` label.
4. Render and review the diff, then deploy after approval.

Set the memory request to what the job uses and the limit no higher than half a small node. An
oversized job is then killed inside its own container instead of hanging the node.

## Check

```shell
kubectl get autoscalingrunnersets.actions.github.com --namespace arc-runners
kubectl get pods --namespace arc-systems
kubectl get pods --namespace arc-runners --watch
```

An idle scale set has a listener pod in the controller namespace and no runner pods.

## Update

Upgrade the controller and every scale set to the same chart version together, using the
[Helm upgrade](../../gitops-helm-upgrade/SKILL.md) skill. Update the runner image separately.

## Remove

Set `maxRunners: 0` to drain, wait for running pods to finish, then delete the scale set through its
owner. Remove the controller only when no scale set remains, because it clears their finalizers.
