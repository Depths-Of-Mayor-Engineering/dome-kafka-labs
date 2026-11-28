# 01 · Who runs a Kafka cluster? The KRaft controller quorum

**Post:** _link to the DOME post_
**Tested with:** Kafka 4.3.2, Strimzi 1.3.1, minikube v1.39.0 (see [setup/versions.md](../../setup/versions.md))
**Time:** about 20 minutes, after `make up`

## What you will see

- A Kafka cluster has two roles. Controllers manage the cluster metadata. Brokers store and serve your data.
- The three controllers form a quorum. One controller is the active controller (the leader). The other two are followers.
- If you stop a follower controller, nothing visible changes. Two of three controllers are still a majority.
- If you stop the active controller, the other two controllers elect a new leader, and the leader epoch goes up by one.

## Before you start

The shared platform must be running:

```bash
make check
make up
```

The cluster has three controller pods (`dome-controllers-0`, `-1`, `-2`) and three broker pods (`dome-brokers-100`, `-101`, `-102`).
The node IDs tell you the role: 0 to 2 are controllers, 100 to 102 are brokers.

## Run the lab

Go to the lab folder from the repo root. All commands below run from this folder:

```bash
cd posts/01-kafka-controller-quorum
```

### 1. See the starting quorum

```bash
./scripts/setup.sh
./scripts/observe.sh
```

Write down the `LeaderId` and the `LeaderEpoch`.

### 2. Stop a follower controller

Open a second terminal, go to the lab folder, and start the watch:

```bash
cd <path-to>/dome-labs/posts/01-kafka-controller-quorum
./scripts/observe.sh --watch
```

In the first terminal:

```bash
./scripts/break.sh follower
```

Then bring the controller back:

```bash
./scripts/heal.sh
```

### 3. Stop the active controller

Keep the watch open. In the first terminal:

```bash
./scripts/break.sh leader
```

Then bring the controller back:

```bash
./scripts/heal.sh
```

## What to look for

**In the quorum status:**

- `LeaderId` is the node ID of the active controller.
- `LeaderEpoch` goes up by one each time the controllers elect a new leader.
- `CurrentVoters` lists the three controllers. `CurrentObservers` lists the three brokers.

**In the replication of the metadata log:**

- Each node has a `Status`: `Leader`, `Follower` or `Observer`. Brokers are observers. They read the metadata log, but they do not vote.
- `LastFetchTimestamp` stops for a node that does not run. `Lag` grows for that node.

**After you stop a follower:** `LeaderId` and `LeaderEpoch` do not change. The stopped controller stops fetching.

**After you stop the active controller:** for a few seconds, the quorum does not answer. Then a different `LeaderId` appears, and `LeaderEpoch` is one higher.

## Why the scripts stop the Strimzi operator

The Strimzi operator recreates a deleted pod in a few seconds.
That is correct in production, but it hides the failure in a lab.
`break.sh` scales the operator to zero before it deletes a controller, so the controller stays down.
`heal.sh` always starts the operator again, and the operator recreates the controller.

If you stop the lab halfway, run `./scripts/heal.sh`. Without the operator, the cluster does not repair itself.

## Clean up

This lab creates no resources. If a controller is still down, run `./scripts/heal.sh` first.

To delete the whole cluster, run `make down` from the repo root

## Findings

Logs and screenshots from the run that the post is based on are in [findings/](findings/).
