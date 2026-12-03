#!/usr/bin/env bash
# usage: scripts/log_step.sh <step-id> "<goal>" "<result>" "<evidence path>"
# Run it AFTER committing, so the recorded hash is the step's commit.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p docs
printf '### Step %s (%s)\n- Goal: %s\n- Result: %s\n- Evidence: %s\n- Commit: %s\n\n' \
  "$1" "$(date +%F)" "$2" "$3" "$4" "$(git rev-parse --short HEAD)" >> docs/project_log.md
