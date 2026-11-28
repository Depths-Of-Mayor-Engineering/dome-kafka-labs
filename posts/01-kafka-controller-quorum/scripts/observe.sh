#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source lib.sh

snapshot() {
  date '+%H:%M:%S'
  echo
  echo "== Quorum status"
  quorum_status
  echo
  echo "== Replication of the metadata log"
  quorum_replication
  echo
  show_pods_by_role
}

if [[ "${1:-}" == "--watch" ]]; then
  while true; do
    clear
    snapshot || echo "The quorum did not answer. Try again in a few seconds."
    sleep 2
  done
else
  snapshot
fi
