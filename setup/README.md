# Setup

Do this once. Every lab in this repo assumes it is done.

## What you need

| Tool | Why | Installation Guide |
|------|-----|-------|
| make | runs `make check`, `make up` and `make down` | [make.md](make.md) |
| Docker | runs the minikube node | [docker.md](docker.md) |
| minikube | the local Kubernetes cluster | [minikube.md](minikube.md) |
| kubectl | talks to the cluster | [kubectl.md](kubectl.md) |
| Helm | installs the Strimzi operator | [helm.md](helm.md) |

Exact versions are in [versions.md](versions.md).

## Machine

- At least 10 GB of memory available to Docker. The minikube cluster uses 8 GB, and the Kafka labs run three controllers and three brokers.
- About 20 GB of free disk.
- macOS, Linux, or Windows with WSL2.

## Check it

From the repo root:

```bash
make check
```

It tells you what is missing before you start a lab.

If `make` is not installed yet, run the check directly:

```bash
./setup/check.sh
```
