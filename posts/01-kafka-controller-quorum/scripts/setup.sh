#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
source lib.sh

start_operator
wait_for_controllers
echo

show_pods_by_role
echo
echo "== Starting quorum"
quorum_status
