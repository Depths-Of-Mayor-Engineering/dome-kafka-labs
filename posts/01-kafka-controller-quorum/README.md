# 01 · Who runs a Kafka cluster? The KRaft controller quorum

**Post:** [[link to the DOME post](https://depthsofmayorengineering.substack.com/p/whats-inside-a-kafka-cluster-meet?r=2cbpel&utm_campaign=post&utm_medium=web&showWelcomeOnShare=true)]

**Tested with:** Kafka 4.3.2, Strimzi 1.3.1, minikube v1.39.0 (see [setup/versions.md](../../setup/versions.md))

## What to note in this lab

- A Kafka cluster has two roles. Controllers manage the cluster metadata. Brokers store and serve your data.
- The three controllers form a quorum: one active controller (the leader) and two followers.

| To do | Expected behaviour|
|--------|--------------|
| Stop a follower | Nothing visible changes, no election will be triggered, because the leader exist. |
| Stop the leader controller | The quorum stops answering for a few seconds. Then the other two elect a new leader, and `LeaderEpoch` goes up by one. |


## Before you start

- __Complete the [setup](../../README.md#lab-setup-requirements) and run the 2 `make` commands from the repo root:__

Run `make check` to check all required tools installation.
  ```bash
  make check
  ```

Run `make up` to bring up the whole cluster
  ```bash
  make up
  ```
To verify that all processes are up, run `kubectl get pods -n kafka` on your terminal, you will see something like below, please ensure all is in `running` and `ready 1/1` state, this can take quite sometime depending on your network speed.

<br>

```
mayowaakinyele@Mac dome-kafka-labs % kubectl get pods -n kafka
NAME                                        READY   STATUS    RESTARTS   AGE
dome-brokers-100                            1/1     Running   0          4m34s
dome-brokers-101                            1/1     Running   0          4m34s
dome-brokers-102                            1/1     Running   0          4m34s
dome-controllers-0                          1/1     Running   0          4m34s
dome-controllers-1                          1/1     Running   0          4m34s
dome-controllers-2                          1/1     Running   0          4m34s
dome-entity-operator-7bd4bd4f8d-gc2hn       1/1     Running   0          3m42s
strimzi-cluster-operator-854bb5fcbf-lnrwz   1/1     Running   0          5m29s
```
<br>

_Upon startup, the cluster has three controller pods (`dome-controllers-0`, `-1`, `-2`) and three broker pods (`dome-brokers-100`, `-101`, `-102`).
The node IDs tell you the role: 0, 1,  2 are controllers while 100, 101, 102 are brokers._

<br>

## Run the lab

__Ensure you are in the lab's folder as all bash scripts commands run from the lab folder:__

```bash
cd posts/01-kafka-controller-quorum
```
<br>

---
## 1. See the quorum status

```bash
./scripts/observe_quorum_status.sh
```

_A similar ouput as below is what you are expected to observe when run the command above._

<br>

      ```
      == Quorum status
      ClusterId:              _f8J2Vn7Q1S3VPh092izbQ
      LeaderId:               0
      LeaderEpoch:            1
      HighWatermark:          1971
      MaxFollowerLag:         0
      MaxFollowerLagTimeMs:   0
      CurrentVoters:          [{"id": 0, "endpoints": ["CONTROLPLANE-9090://dome-controllers-0.dome-kafka-brokers.kafka.svc:9090"]}, {"id": 1, "endpoints": ["CONTROLPLANE-9090://dome-controllers-1.dome-kafka-brokers.kafka.svc:9090"]}, {"id": 2, "endpoints": ["CONTROLPLANE-9090://dome-controllers-2.dome-kafka-brokers.kafka.svc:9090"]}]
      CurrentObservers:       [{"id": 102, "directoryId": "gtIOnwbQ9n4YbXXjip_ihA"}, {"id": 101, "directoryId": "6Y3pbj9phY1XvKpY1LZ3tw"}, {"id": 100, "directoryId": "Np2smAu7cl_2f1P1mHlgbA"}]

      == Replication of the metadata log
      NodeId	DirectoryId           	LogEndOffset	Lag	LastFetchTimestamp	LastCaughtUpTimestamp	Status
      0     	AAAAAAAAAAAAAAAAAAAAAA	1975        	0  	1796638688014     	1796638688014        	Leader
      1     	AAAAAAAAAAAAAAAAAAAAAA	1975        	0  	1796638687959     	1796638687959        	Follower
      2     	AAAAAAAAAAAAAAAAAAAAAA	1975        	0  	1796638687958     	1796638687958        	Follower
      102   	gtIOnwbQ9n4YbXXjip_ihA	1975        	0  	1796638687958     	1796638687958        	Observer
      101   	6Y3pbj9phY1XvKpY1LZ3tw	1975        	0  	1796638687958     	1796638687958        	Observer
      100   	Np2smAu7cl_2f1P1mHlgbA	1975        	0  	1796638687958     	1796638687958        	Observer

      == Controllers
      NAME                 READY   STATUS    RESTARTS   AGE
      dome-controllers-0   1/1     Running   0          16m
      dome-controllers-1   1/1     Running   0          16m
      dome-controllers-2   1/1     Running   0          16m

      == Brokers
      NAME               READY   STATUS    RESTARTS   AGE
      dome-brokers-100   1/1     Running   0          16m
      dome-brokers-101   1/1     Running   0          16m
      dome-brokers-102   1/1     Running   0          16m
      ```
<br>

  ### What to note while observing `the quorom` and during `the watch`:

  - **`LeaderId`** is the node ID of the active/leader controller.

  - **`LeaderEpoch`** goes up by one each time the controllers elect a new leader.

  - **`CurrentVoters`** lists the three controllers that are in the controller quorum, they are eligible to vote during leader election. 
  - **`CurrentObservers`** lists the three brokers, they are not part of the quorum, but part of the cluster.

  - **`Status`** is `Leader`, `Follower` or `Observer`. Brokers are observers: they read the metadata log but do not vote.
  - **`LastFetchTimestamp` and `Lag`:** This pretty much shows when last a fetch was made from the leader, and lag shows whats left to fetch from the leader.


<br>

---
## 2. Stop a follower controller

In another terminal, go to the lab folder, and start the watch with the below command. The watch brings up the quorum status every few seconds, so that you are able to see the status if anything changes.

```bash
./scripts/observe_quorum_status.sh --watch
```

- __In the first terminal, stop a follower with the below command:__

```bash
./scripts/break_controller.sh follower
```
<br>

In the watch terminal, `LeaderId` and `LeaderEpoch` stay the same. The stopped controller's `LastFetchTimestamp` freezes and its `Lag` grows. Yours should look similar to this below. It's fine if `WSL` users LeaderEpoch is way high.

<br>

> ![image reference to stopping follower controller](screenshots/shot1.png)

<br>

- __Bring the controller back with the below command:__

```bash
./scripts/heal_controller.sh
```

_Wait until the watch shows it fetching again before moving on, this can take a bit of time depending on some factors outside of the scope of the lab_

<br>

---
## 3. Stop the leader controller

- __Keep the watch open. In the first terminal:__

```bash
./scripts/break_controller.sh leader
```

_For a few seconds, the quorum stays inactive. Then a different `LeaderId` appears and `LeaderEpoch` is one higher.
Yours should look something like below where the Leader changes and the old leader starts to accumulate lag._

<br>
<br>
  
> ![image reference to breaking leader controller](screenshots/shot2.png)

<br>
<br>

- __Bring the controller back, this can take some time:__

```bash
./scripts/heal_controller.sh
```

This time, it rejoins as a follower while the new leader stays the leader.

---
## 4. Clean up

__This lab creates no resources.__

- If a controller is still down, run `./scripts/heal_controller.sh` first. Without the strimzi operator, the cluster does not repair itself.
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
