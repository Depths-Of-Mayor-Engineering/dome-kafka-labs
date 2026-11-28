# minikube

Install minikube by following the official guide:
https://minikube.sigs.k8s.io/docs/start/

## DOME-specific notes

- Use the version in [versions.md](versions.md).
- You do not need to start a cluster yourself. `make up` creates a profile called `dome`, so it never touches other minikube clusters you have.
- If you already run minikube with its default profile, both can exist side by side. `make down` deletes only `dome`.
