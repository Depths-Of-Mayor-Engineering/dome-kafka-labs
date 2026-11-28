#!/usr/bin/env bash
set -uo pipefail

missing=0

require() {
  if command -v "$1" >/dev/null 2>&1; then
    printf '  ✓ %-9s %s\n' "$1" "$($2 2>/dev/null | head -1)"
  else
    printf '  ✗ %-9s not found, see setup/%s.md\n' "$1" "$1"
    missing=1
  fi
}

echo "Tools:"
require make     "make --version"
require docker  "docker --version"
require minikube "minikube version --short"
require kubectl "kubectl version --client"
require helm    "helm version --short"

echo "Docker:"
if docker info >/dev/null 2>&1; then
  mem_bytes=$(docker info --format '{{.MemTotal}}')
  mem_gb=$(( mem_bytes / 1024 / 1024 / 1024 ))
  if (( mem_gb >= 9 )); then
    echo "  ✓ daemon running, ${mem_gb} GB memory"
  else
    echo "  ✗ only ${mem_gb} GB memory, give Docker at least 10 GB"
    missing=1
  fi
else
  echo "  ✗ daemon not running"
  missing=1
fi

if (( missing )); then
  echo "Fix the items above, then run make check again."
  exit 1
fi
echo "All good. Run make up."
