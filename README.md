# DOME Labs

Hands-on labs for [DOME – Depths Of Mayor Engineering](https://depthsofmayorengineering.substack.com/).

Every DOME post explains how a distributed data system works, and how it fails.
Every lab lets you run the same setup and break it yourself: same logs, same metrics, same failure.

## How to use this repo

1. Prerequisite: Do the one-time setup in [`setup/`](setup/README.md) if you have haven't.
2. Start the platform:

   ```bash
   make check
   make up
   ```

3. Go to the `posts` folder, click on the lab you are interested in based on the `substack post` (e.g 01-kafka-controller-quorum) and follow its README:


## Labs

| # | Post | Lab |
|---|------|-----|
| 01 | Who runs a Kafka cluster? The KRaft controller quorum | [posts/01-kafka-controller-quorum](posts/01-kafka-controller-quorum/) |

## What runs where

Everything runs locally on a [minikube](https://minikube.sigs.k8s.io/) cluster on your laptop, unless a lab says otherwise.
The few labs that need real AWS behaviour say so at the top, and tell you how to tear everything down.

Pinned versions for every tool are in [`setup/versions.md`](setup/versions.md).
