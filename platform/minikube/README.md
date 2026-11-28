# minikube

`make up` starts a single-node minikube cluster called `dome`, with the Docker driver, 4 CPUs and 8 GB of memory.
Change `CPUS` and `MEMORY` at the top of the root `Makefile` if your machine needs different values.

The Kafka cluster runs six pods: three controllers and three brokers. That is why the cluster needs 8 GB.

The cluster is single-node on purpose. The default storage provisioner of minikube does not support multi-node clusters,
and the Kafka labs need persistent volumes.
