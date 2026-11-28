NAMESPACE=kafka
CLUSTER=dome
BOOTSTRAP=dome-kafka-bootstrap:9092
OPERATOR=strimzi-cluster-operator
QUORUM_TOOL=/opt/kafka/bin/kafka-metadata-quorum.sh

broker_pod() {
  kubectl get pods -n "$NAMESPACE" \
    -l "strimzi.io/cluster=$CLUSTER,strimzi.io/broker-role=true" \
    --field-selector=status.phase=Running \
    -o jsonpath='{.items[0].metadata.name}'
}

in_broker() {
  kubectl exec -n "$NAMESPACE" "$(broker_pod)" -c kafka -- bash -c "$1"
}

show_pods_by_role() {
  echo "== Controllers"
  kubectl get pods -n "$NAMESPACE" -l "strimzi.io/cluster=$CLUSTER,strimzi.io/controller-role=true"
  echo
  echo "== Brokers"
  kubectl get pods -n "$NAMESPACE" -l "strimzi.io/cluster=$CLUSTER,strimzi.io/broker-role=true"
}

quorum_status() {
  in_broker "$QUORUM_TOOL --bootstrap-server $BOOTSTRAP describe --status"
}

quorum_replication() {
  in_broker "$QUORUM_TOOL --bootstrap-server $BOOTSTRAP describe --replication"
}

leader_id() {
  quorum_status | awk -F': *' '/^LeaderId/ {print $2}'
}

controller_pod_for_id() {
  kubectl get pods -n "$NAMESPACE" \
    -l "strimzi.io/cluster=$CLUSTER,strimzi.io/controller-role=true" \
    -o name | sed 's|^pod/||' | grep -E -- "-$1\$"
}

follower_controller_pod() {
  local leader
  leader=$(leader_id)
  kubectl get pods -n "$NAMESPACE" \
    -l "strimzi.io/cluster=$CLUSTER,strimzi.io/controller-role=true" \
    --field-selector=status.phase=Running \
    -o name | sed 's|^pod/||' | grep -v -E -- "-$leader\$" | head -1
}

# The operator recreates deleted pods within seconds. Stopping it keeps a deleted controller down.
stop_operator() {
  kubectl scale deploy "$OPERATOR" -n "$NAMESPACE" --replicas=0
  kubectl wait pods -n "$NAMESPACE" -l name="$OPERATOR" --for=delete --timeout=60s 2>/dev/null || true
}

start_operator() {
  echo "Starting the Strimzi operator. This takes 30 to 60 seconds."
  kubectl scale deploy "$OPERATOR" -n "$NAMESPACE" --replicas=1
  kubectl rollout status deploy "$OPERATOR" -n "$NAMESPACE" --timeout=120s
}

wait_for_controllers() {
  local started=$SECONDS pods ready summary
  echo "Waiting for 3 controllers to be ready. This usually takes 1 to 3 minutes."
  for _ in $(seq 1 60); do
    pods=$(kubectl get pods -n "$NAMESPACE" \
      -l "strimzi.io/cluster=$CLUSTER,strimzi.io/controller-role=true" \
      -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.phase}{" "}{.status.containerStatuses[0].ready}{"\n"}{end}')
    ready=$(awk '$3 == "true"' <<<"$pods" | wc -l | tr -d ' ')
    summary=$(awk '{ sub(/^.*-/, "", $1); state = ($3 == "true") ? "ready" : $2; printf "%s=%s  ", $1, state }' <<<"$pods")
    printf '  [%3ss] %s of 3 ready   %s\n' "$((SECONDS - started))" "$ready" "$summary"
    if [[ "$ready" -eq 3 ]]; then
      return 0
    fi
    sleep 5
  done
  echo "The controllers are not all ready after 5 minutes. Run: kubectl get pods -n $NAMESPACE"
  return 1
}
