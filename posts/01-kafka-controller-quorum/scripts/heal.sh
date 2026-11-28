#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source lib.sh

start_operator
echo
echo "The operator now recreates any controller that break.sh stopped."
wait_for_controllers
echo

show_pods_by_role
echo
echo "== Quorum after"
quorum_status
echo
echo "The cluster is whole again."
