# kubectl

Install kubectl by following the official guide:
https://kubernetes.io/docs/tasks/tools/

## DOME-specific notes

- `make up` switches your kubectl context to `dome`.
- Check with `kubectl config current-context` before you run a lab, so you never run a break script against the wrong cluster.
