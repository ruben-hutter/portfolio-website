#!/usr/bin/env bash

set -euo pipefail

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

cd "$HOME/portfolio"

# Bash reads scripts incrementally by byte offset, so a `git pull` that rewrites
# deploy.sh mid-run would resume at a stale offset in the new file. Pull first,
# then re-exec from the freshly pulled copy so the whole script runs from it.
if [[ "${1:-}" != "--from-pull" ]]; then
  old_head="$(git rev-parse HEAD)"
  git pull --ff-only
  if ! git diff --quiet "$old_head" HEAD -- deploy.sh; then
    exec bash "$PWD/deploy.sh" --from-pull
  fi
fi

# Keep the currently deployed image around so rollback.sh can restore it.
if podman image exists localhost/portfolio:latest; then
  podman tag localhost/portfolio:latest localhost/portfolio:previous
fi

podman build --pull-always -t localhost/portfolio:latest .

systemctl --user daemon-reload
systemctl --user restart portfolio.service

status="$(curl -sS -o /dev/null -w '%{http_code}' \
  --retry 10 --retry-delay 2 --retry-all-errors \
  http://127.0.0.1:8081/ || true)"

if [[ "$status" != "200" ]]; then
  echo "Deploy health check failed (HTTP ${status:-none})." >&2
  echo "Roll back with: ~/portfolio/rollback.sh" >&2
  exit 1
fi

echo "Deployed successfully!"
