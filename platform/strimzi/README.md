# Strimzi

The Strimzi operator is installed from its official Helm chart by `make strimzi`.
The version is pinned in the root `Makefile` and listed in [`setup/versions.md`](../../setup/versions.md).

The operator watches the `kafka` namespace. Every lab deploys its resources there.
