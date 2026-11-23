#!/bin/bash
# Keeps `claude remote-control` alive: restarts it if it crashes after having
# run for a while. Quick failures (bad folder, not logged in…) are not retried.
# usage: claude-loop.sh <max_restarts> -- command...
max="${1:-5}"; shift
[ "$1" = "--" ] && shift
stopping=0
trap 'stopping=1' INT TERM HUP
n=0
while :; do
  start=$(date +%s)
  "$@"
  rc=$?
  ran=$(( $(date +%s) - start ))
  [ "$stopping" = 1 ] && exit "$rc"
  [ "$rc" = 0 ] && exit 0
  if [ "$ran" -lt 30 ]; then
    echo "[claude-remote] exited with code $rc after ${ran}s — not restarting (looks like a setup problem)."
    exit "$rc"
  fi
  n=$((n + 1))
  if [ "$n" -gt "$max" ]; then
    echo "[claude-remote] exited with code $rc — gave up after $max restarts."
    exit "$rc"
  fi
  echo "[claude-remote] exited with code $rc — restarting in 15s ($n/$max)…"
  sleep 15
done
