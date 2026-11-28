#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source lib.sh

echo "Starting the Strimzi operator, so it recreates any stopped controller..."
start_operator
kubectl wait "kafka/$CLUSTER" -n "$NAMESPACE" --for=condition=Ready --timeout=600s
wait_for_controllers
echo

show_pods_by_role
echo
echo "== Quorum after"
quorum_status
echo
echo "The cluster is whole again. Run make down from the repo root to delete it."
