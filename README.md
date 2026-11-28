# DOME Labs

Hands-on labs for [DOME – Depths Of Mayor Engineering](https://depthsofmayorengineering.substack.com/).

Every DOME post explains how a distributed data system works, and how it fails.
Every lab lets you run the same setup and break it yourself: same logs, same metrics, same failure.

## How to use this repo

1. Do the one-time setup in [`setup/`](setup/README.md).
2. Start the shared platform:

   ```bash
   make check
   make up
   ```

3. Go to the lab folder for the post you are reading, and follow its README:

   ```bash
   cd posts/01-kafka-controller-quorum
   ```
4. When you are done:

   ```bash
   make down
   ```

## Labs

| # | Post | Lab |
|---|------|-----|
| 01 | Who runs a Kafka cluster? The KRaft controller quorum | [posts/01-kafka-controller-quorum](posts/01-kafka-controller-quorum/) |

## What runs where

Everything runs locally on a [minikube](https://minikube.sigs.k8s.io/) cluster on your laptop, unless a lab says otherwise.
The few labs that need real AWS behaviour say so at the top, and tell you how to tear everything down.

Pinned versions for every tool are in [`setup/versions.md`](setup/versions.md).
