# Welcome to DOME Kafka Labs

The hands-on labs for [DOME – Depths Of Mayor Engineering](https://depthsofmayorengineering.substack.com/).

Every DOME post explains how a distributed data system works, and how it fails.
Every lab lets you run the same setup and break it yourself: same logs, same metrics, same failure.

## Lab Setup Requirements
Before working on any lab, you need to confirm the availability of these tools and resources in your work environment.

### Machine

- macOS, Linux, or Windows with WSL2
- At least __`10 GB`__ of memory available to Docker (minikube uses **`8 GB`**, and the Kafka labs run three controllers and three brokers)
   - Machines with __`8 GB`__ of RAM total cannot run these labs. Use a cloud VM
- About __`20 GB`__ of free disk


### Tools

| Tool | Why | Installation guide |
|------|-----|--------------------|
| make | runs `make check`, `make up` and `make down` | [make.md](setup/make.md) |
| Docker Desktop or Docker Engine directly on Linux  | runs the minikube node | [docker.md](setup/docker.md) |
| minikube | the local Kubernetes cluster | [minikube.md](setup/minikube.md) |
| kubectl | talks to the cluster | [kubectl.md](setup/kubectl.md) |
| Helm | installs the Strimzi operator | [helm.md](setup/helm.md) |

> __Pinned versions for every tool are in [`setup/versions.md`](setup/versions.md).__

## Quick start
1. **Clone the repo and cd into `dome-kafka-labs`**

2. **Install the [Tools listed above](#tools)**

3. **Check your machine for availability of required resources** from the repo root.
      
      ```bash
      make check
      ```

      It tells you what is missing before you start any lab.
      If all requirements are met, you should get an output like below:

      ```
         Tools:
         ✓ make      GNU Make 4.4.1
         ✓ docker    Docker version 29.7.2, build a7dcaa6
         ✓ minikube  v1.39.0
         ✓ kubectl   Client Version: v1.37.3
         ✓ helm      v3.22.1+gd6c1a0e
         Docker:
         ✓ daemon running, 10 GB memory
         All good. Run make up.
      ```

4. **In another terminal tab, Start the platform:**

   ```bash
   make up
   ```

5. **Pick a lab** from the [table below](#labs) and follow its README.

6. At the end of every lab, run `make down` to stop the lab's running processes.

## Labs
> __Each lab lives in [posts/](posts) and is named after its Substack post.__

| # | Post | Lab |
|---|------|-----|
| 01 | Who runs a Kafka cluster? The KRaft controller quorum | [posts/01-kafka-controller-quorum](posts/01-kafka-controller-quorum/) |
| 02 | What's Inside a Kafka Cluster? Brokers, Heartbeats and the Metadata Log | [posts/02-kafka-brokers-metadata-log](posts/02-kafka-brokers-metadata-log/) |



## What runs where

Everything runs locally on a [minikube](https://minikube.sigs.k8s.io/) cluster on your laptop, unless a lab says otherwise.
The few labs that need real AWS behaviour say so at the top, and tell you how to tear everything down.
