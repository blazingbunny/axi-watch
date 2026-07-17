#!/bin/bash
# axi-watch.sh — universal watcher for any AXI-convention CLI (axi.dev design
# spec: TOON-ish output, gate:/outcome:/error: markers, structured exit codes).
# Works for no-mistakes ("no-mistakes axi status"), gh-axi, chrome-devtools-axi,
# or any future <tool>-axi / <tool> axi build following the same convention.
#
# Polls a given status command on an interval, emits its output whenever it
# changes, and stops when the output matches a completion pattern (default:
# a line starting with gate:/outcome:/error:) or the command itself exits
# non-zero (AXI principle #6: structured errors & exit codes).
#
# Meant to be run via the Monitor tool so each emitted block becomes a push
# notification instead of being polled for manually.
#
# Usage:
#   axi-watch.sh [--interval N] [--until REGEX] -- <status-command...>
#
# Examples:
#   axi-watch.sh -- no-mistakes axi status
#   axi-watch.sh --interval 10 -- no-mistakes axi status
#   axi-watch.sh --until '^(gate|outcome|error|result):' -- gh-axi pr status 42

set -u

interval=15
until_pattern='^(gate|outcome|error):'

while [ $# -gt 0 ]; do
  case "$1" in
    --interval) interval="$2"; shift 2 ;;
    --until) until_pattern="$2"; shift 2 ;;
    --) shift; break ;;
    *) break ;;
  esac
done

if [ $# -eq 0 ]; then
  echo "usage: axi-watch.sh [--interval N] [--until REGEX] -- <status-command...>" >&2
  exit 2
fi

last_out=""
while true; do
  out=$("$@" 2>&1)
  code=$?

  if [ "$out" != "$last_out" ]; then
    echo "$out"
    last_out="$out"
  fi

  if [ "$code" -ne 0 ]; then
    echo "[axi-watch] command exited non-zero ($code) - stopping"
    break
  fi
  if echo "$out" | grep -qE "$until_pattern"; then
    break
  fi

  sleep "$interval"
done
