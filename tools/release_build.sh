#!/usr/bin/env bash
set -euo pipefail
sessions=$(grep -v '^[[:space:]]*#' tools/required_sessions.txt | grep -v '^[[:space:]]*$')
"$ISABELLE" build -b -d tests $sessions
