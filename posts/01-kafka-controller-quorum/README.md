<!-- # 01 · Who runs a Kafka cluster? The KRaft controller quorum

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
./scripts/observe_quorum_status.sh
```

Write down the `LeaderId` and the `LeaderEpoch`.

### 2. Stop a follower controller

Open a second terminal, go to the lab folder, and start the watch:

```bash
./scripts/observe_quorum_status.sh --watch
```

In the first terminal:

```bash
./scripts/break_controller.sh follower
```

Then bring the controller back:

```bash
./scripts/heal_controller.sh
```

### 3. Stop the active controller

Keep the watch open. In the first terminal:

```bash
./scripts/break_controller.sh leader
```

Then bring the controller back:

```bash
./scripts/heal_controller.sh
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
`break_controller.sh` scales the operator to zero before it deletes a controller, so the controller stays down.
`heal_controller.sh` always starts the operator again, and the operator recreates the controller.

If you stop the lab halfway, run `./scripts/heal_controller.sh`. Without the operator, the cluster does not repair itself.

### 4. Clean up

This lab creates no resources. If a controller is still down, run `./scripts/heal_controller.sh` first.

To delete the whole cluster, run `make down` from the repo root

```bash
cd ../..
```

```bash
make down
``` -->


# 01 · Who runs a Kafka cluster? The KRaft controller quorum

**Post:** [link to the DOME post]
**Tested with:** Kafka 4.3.2, Strimzi 1.3.1, minikube v1.39.0 (see [setup/versions.md](../../setup/versions.md))
**Time:** about 20 minutes, after `make up`

## What to note in this lab

- A Kafka cluster has two roles. Controllers manage the cluster metadata. Brokers store and serve your data.
- The three controllers form a quorum: one active controller (the leader) and two followers.

| To do | Expected behaviour|
|--------|--------------|
| Stop a follower | Nothing visible changes. Two of three controllers are still a majority. |
| Stop the active controller | The quorum stops answering for a few seconds. Then the other two elect a new leader, and `LeaderEpoch` goes up by one. |


## Before you start

- __Complete the [setup](../../README.md#lab-setup-requirements) and start the platform from the repo root:__

    ```bash
    make check
    make up
    ```

- __Upon startup, the cluster has three controller pods (`dome-controllers-0`, `-1`, `-2`) and three broker pods (`dome-brokers-100`, `-101`, `-102`).
The node IDs tell you the role: 0 to 2 are controllers, 100 to 102 are brokers.__

## Run the lab

__Ensure you are in the lab's folder as all commands run from the lab folder:__

```bash
cd posts/01-kafka-controller-quorum
```
---
## 1. See the starting quorum

```bash
    ./scripts/observe_quorum_status.sh
```

### What to note while observing `the quorom` and during `the watch`:

- **`LeaderId`** is the node ID of the active controller.

- **`LeaderEpoch`** goes up by one each time the controllers elect a new leader.

- **`CurrentVoters`** lists the three controllers. 
- **`CurrentObservers`** lists the three brokers.

- **`Status`** is `Leader`, `Follower` or `Observer`. Brokers are observers: they read the metadata log but do not vote.
- **`LastFetchTimestamp` and `Lag`:** for a node that is not running, the timestamp stops and the lag grows.


---
## 2. Stop a follower controller

In another terminal, go to the lab folder, and start the watch. The watch allows you to monitor the behaviour of the controllers' pods as they are being removed and recreated.

```bash
./scripts/observe_quorum_status.sh --watch
```

- __In the first terminal, stop a follower:__

```bash
./scripts/break_controller.sh follower
```

In the watch terminal, `LeaderId` and `LeaderEpoch` stay the same. The stopped controller's `LastFetchTimestamp` freezes and its `Lag` grows.

- __Bring the controller back:__

```bash
./scripts/heal_controller.sh
```

__Wait until the watch shows it fetching again before moving on.__

---
## 3. Stop the leader controller

- __Keep the watch open. In the first terminal:__

```bash
./scripts/break_controller.sh leader
```

___For a few seconds, the quorum stays inactive. Then a different `LeaderId` appears and `LeaderEpoch` is one higher.___


- __Bring the controller back:__

```bash
./scripts/heal_controller.sh
```

This time, it rejoins as a follower while the new leader stays the leader.

---
## 4. Clean up

__This lab creates no resources.__

- If a controller is still down, run `./scripts/heal_controller.sh` first. Without the operator, the cluster does not repair itself.
- To delete the whole cluster, go back to the repo root and run `make down`:

```bash
cd ../..
```

```bash
make down
```

## Why the scripts stop the Strimzi operator

The Strimzi operator recreates a deleted pod within seconds.
That is correct in production, but it hides the failure in a lab.

- `break_controller.sh` scales the operator to zero before it deletes a controller, so the controller stays down.
- `heal_controller.sh` starts the operator again, and the operator recreates the controller.
