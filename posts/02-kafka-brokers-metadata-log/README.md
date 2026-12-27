#

## Quickstart:
Refer to [setup](https://github.com/Depths-Of-Mayor-Engineering/dome-kafka-labs/blob/main/README.md) for dome-kafka cluster setup guide

## Confirm cluster resources are ready

In the same terminal, (we will call this __`terminal 1`__) run this to confirm cluster resources are ready:

```bash
kubectl get pods -n kafka
```
Ensure all the pods are in running and ready state like below

```bash
kubectl get pods -n kafka

NAME                                        READY   STATUS    RESTARTS   AGE
dome-brokers-100                            1/1     Running   0          3m17s
dome-brokers-101                            1/1     Running   0          3m17s
dome-brokers-102                            1/1     Running   0          3m17s
dome-controllers-0                          1/1     Running   0          3m17s
dome-controllers-1                          1/1     Running   0          3m17s
dome-controllers-2                          1/1     Running   0          3m17s
dome-entity-operator-76bb648858-sbhxj       1/1     Running   0          2m22s
strimzi-cluster-operator-854bb5fcbf-wjl2l   1/1     Running   0          3m48s
```

## Create Topic and Inspect Partition's Directory
- In a second terminal ( __`terminal 2`__), exec into a broker pod's container

    ```bash
    kubectl exec -it dome-brokers-101 -n kafka -- bash
    ```

- Inspect the `kafka-log` directory of that broker

    ```bash
    ls /var/lib/kafka/data-0/kafka-log101/
    ```

   _You should see the `cluster_metadata` partition as shown below:_

    <br>

    ![image showing cluster-metatdata-log partition](screenshots/img1.png)
    
    <br>

- Using the `kafka-topic` utility tool, create topic `dome-subscribers` with 1 partition and inspect the log directory again as shown below:

    ```bash
    bin/kafka-topics.sh --create \
    --topic dome-subscribers \
    --partitions 1 \
    --replication-factor 3 \
    --bootstrap-server localhost:9092
    ```
    <br>

    ```bash
    ls -1 /var/lib/kafka/data-0/kafka-log101/
    ```

  ![image showing topic partition](screenshots/img2.png)
    
    <br>

- As mentioned in the post, creating the topic creates a directory for each partition for the topic. Next, you will inspect the partition's directory

    ```bash
    cd /var/lib/kafka/data-0/kafka-log101/dome-subscribers-0/
    ls
    ```
    <br>

    ![image showing topic partition](screenshots/img3.png)

    <br>


## Describe Topic and Delete the Leader of the Partition 
- Firstly, you will describe the `dome-subscribers` topic and inspect the metadata log

    ```bash
    /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --describe --topic dome-subscribers
    ```

    <br>

    ![topic description](screenshots/img4.png)

    <br>

- Then inspect the metadata log

    ```bash
    /opt/kafka/bin/kafka-dump-log.sh --cluster-metadata-decoder --files /var/lib/kafka/data-0/kafka-log101/__cluster_metadata-0/00000000000000000000.log | grep <your_topic_id>
    ```

    <br>

    ![alt text](screenshots/img5.png)

    <br>

    - __`Leader`__: ID of the broker leading the partition.
    - __`Replicas`__: The list of brokers defined to have a copy of the partition on their disk.
    - __`isr`__: The list of servers that currently have the topic recorded on disk

    <br>

- In the same terminal (__`terminal 2`__), check the `quorum` status by running this: 

    <!-- ```bash
    kubectl exec -it dome-brokers-102 -n kafka -- bash
    ``` -->

    ```bash
    bin/kafka-metadata-quorum.sh --bootstrap-server localhost:9092 describe --replication
    ```

    _You will see something like this:_


    ```bash
            NodeId	DirectoryId           	LogEndOffset	Lag	LastFetchTimestamp	LastCaughtUpTimestamp	Status
            1     	AAAAAAAAAAAAAAAAAAAAAA	7816        	0  	1798226377136     	1798226377136        	Leader
            0     	AAAAAAAAAAAAAAAAAAAAAA	7816        	0  	1798226377061     	1798226377061        	Follower
            2     	AAAAAAAAAAAAAAAAAAAAAA	7816        	0  	1798226377061     	1798226377061        	Follower
            101   	9jFkAsbdeG0Ghi419rG_9Q	7816        	0  	1798226377060     	1798226377060        	Observer
            102   	HZ6O9BQm8oQDvcx46XSGtQ	7816        	0  	1798226377061     	1798226377061        	Observer
            100   	_HxcG1n7nsnlBGyInLVldg	7816        	0  	1798226377061     	1798226377061        	Observer
    ```

- In the first terminal (__`terminal 1`__), delete the broker hosting the __`partition leader`__ (_replace `pod-name` with the name of the broker, for example: `dome-brokers-100` as highlighted from the `kubectl get pods -n kafka` outputs below_)

    ```bash
    kubectl delete pod <pod-name> -n kafka
    ```

    <br>

    ![alt text](screenshots/img9.png)

    <br>

- Open a third terminal (__`terminal 3`__) inspect the metadata log again

    ```bash
    kubectl exec -it dome-brokers-101 -n kafka -- bash
    ```

    _Before running the command below, replace `data-0/<your-broker-log-id>` with your broker ID like: `data-0/kafka-log101/__cluster_metadata-0/00000000000000000000.log`_

    ```bash
    /opt/kafka/bin/kafka-dump-log.sh --cluster-metadata-decoder --files /var/lib/kafka/data-0/<your-broker-log-id>/__cluster_metadata-0/00000000000000000000.log | grep <your_topic_id>
    ```

    <br>

    ![alt text](screenshots/img6.png)
    
    <br>

    Notice how the __`leader_id`__ changed from __`100`__ to __`101`__


## Broker Registration with the controller leader

- In the same __`terminal 3`__, run:

    ```bash
    /opt/kafka/bin/kafka-dump-log.sh --cluster-metadata-decoder --files /var/lib/kafka/data-0/kafka-log101/__cluster_metadata-0/00000000000000000000.log | grep "REGISTER_BROKER_RECORD"
    ```

    ![alt text](screenshots/img7.png)

    <br>

    - _Notice how the highlights show the order of brokers' registration immediately after starting.
    After the registration of all brokers, susbsequent registrations are based on whether their respective servers restarted or not._
    <!-- - _Notice how the __`host_endpoint`__ was persisted even after `broker_100` restarted._ -->


## Observe brokers' behaviours for more than 1 partition
- In any pod terminal, create another topic:

    ```bash
    /opt/kafka/bin/kafka-topics.sh --create \
    --topic dome-subscribers-three-partitions \
    --partitions 3 \
    --replication-factor 3 \
    --bootstrap-server localhost:9092
    ```
    <br>

    ![alt text](screenshots/img8.png)

    <br>

- Describe the topic:

    ```bash
    /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --describe --topic dome-subscribers-three-partitions
    ```


   _Notice the leader of one partition being a follower of another partition as listed in `Replicas`._
   - Partition 0 with leader ID 100
   - Partition 1 with leader ID 101
   - Partition 2 with leader ID 102

---
## Clean up

__This lab creates no resources.__

- To delete the whole cluster, go back to the repo root from __`terminal 1`__ and run:

```bash
make down
```
