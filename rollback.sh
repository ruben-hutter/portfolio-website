#!/usr/bin/env bash

set -euo pipefail

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

if ! podman image exists localhost/portfolio:previous; then
  echo "No previous image found (localhost/portfolio:previous); cannot roll back." >&2
  exit 1
fi

podman tag localhost/portfolio:previous localhost/portfolio:latest
systemctl --user restart portfolio.service

status="$(curl -sS -o /dev/null -w '%{http_code}' \
  --retry 10 --retry-delay 2 --retry-all-errors \
  http://127.0.0.1:8081/ || true)"

if [[ "$status" != "200" ]]; then
  echo "Rollback health check failed (HTTP ${status:-none})." >&2
  exit 1
fi

echo "Rolled back to previous image successfully!"
