#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source lib.sh

usage() {
  echo "Usage: $0 follower|leader"
  echo "  follower  stop one controller that is not the active controller"
  echo "  leader    stop the active controller"
  exit 1
}

case "${1:-}" in
  follower) target=$(follower_controller_pod) ;;
  leader)   target=$(controller_pod_for_id "$(leader_id)") ;;
  *)        usage ;;
esac

if [[ -z "$target" ]]; then
  echo "No running controller found for '$1'. Run ./scripts/teardown.sh, then try again."
  exit 1
fi

echo "== Quorum before"
quorum_status
echo

echo "Stopping the Strimzi operator, so it does not recreate the pod..."
stop_operator

echo "Stopping $target ($1) at $(date '+%H:%M:%S')..."
kubectl delete pod "$target" -n "$NAMESPACE" --wait=false
echo
echo "Now run ./scripts/observe.sh --watch"
echo "When you are done, run ./scripts/teardown.sh to bring the controller back."
