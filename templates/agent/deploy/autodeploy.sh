#!/usr/bin/env bash
# Run by <agent>-autodeploy.timer every 2 minutes: if origin/main moved, pull and rebuild.
# Compares against the last *successful* deploy, not HEAD, so a failed build is retried.
# Runs on the LXC host, so rebuilding the agent container doesn't kill it.
set -euo pipefail
APP="$(dirname "$(dirname "$(readlink -f "$0")")")"
STATE="/var/lib/$(basename "$APP")-deployed"

main() {
  cd "$APP"
  git fetch -q origin main
  target=$(git rev-parse origin/main)
  [ "$(cat "$STATE" 2>/dev/null || true)" = "$target" ] && return
  git merge -q --ff-only "$target"
  # Pass GIT_SHA through as a build arg if /api/health should report the commit.
  GIT_SHA=$(git rev-parse --short HEAD) docker compose up -d --build
  # Record the deploy before housekeeping: a failed prune (older Docker
  # rejects --max-used-space) still fails the unit, but can't make every
  # tick rebuild the same commit.
  echo "$target" > "$STATE"
  # Every deploy builds a new image; drop the dangling old ones.
  docker image prune -f >/dev/null
  # Build cache isn't dangling, so image prune leaves it. Cap its size.
  docker builder prune -f --max-used-space 2gb >/dev/null
  echo "deployed ${target:0:7}"
}
# A function, so the pull can replace this file while it runs.
main; exit
