PROFILE          := dome-kafka
NAMESPACE        := kafka
CPUS             := 4
MEMORY           := 8g
STRIMZI_VERSION  := 1.3.1
STRIMZI_CHART    := oci://quay.io/strimzi-helm/strimzi-kafka-operator

.PHONY: check up down cluster-up strimzi kafka status

check:
	@./setup/check.sh

up: cluster-up strimzi kafka

cluster-up:
	@minikube status -p $(PROFILE) >/dev/null 2>&1 || \
		minikube start -p $(PROFILE) --driver=docker --cpus=$(CPUS) --memory=$(MEMORY)
	minikube addons enable metrics-server -p $(PROFILE)
	kubectl config use-context $(PROFILE)

strimzi:
	helm upgrade --install strimzi-cluster-operator $(STRIMZI_CHART) \
		--version $(STRIMZI_VERSION) \
		--namespace $(NAMESPACE) --create-namespace \
		--wait --timeout 10m

kafka:
	kubectl apply -n $(NAMESPACE) -f platform/kafka/
	kubectl wait kafka/dome -n $(NAMESPACE) --for=condition=Ready --timeout=600s

status:
	kubectl get kafka,kafkanodepool,kafkatopic,pods -n $(NAMESPACE)

down:
	minikube delete -p $(PROFILE)
