#!/usr/bin/env bash
# orfs_run.sh - run ORFS make inside the openroad/orfs Docker image.
# The host flow/ folder is mounted over the image's flow/, so designs,
# results, logs and reports all live in ~/OpenROAD-flow-scripts/flow.
# Non-interactive (no TTY) -> safe for nohup / background sweeps.
# usage: orfs_run.sh [VAR=value ...] [target]
ORFS="$HOME/OpenROAD-flow-scripts"
IMAGE="${OR_IMAGE:-openroad/orfs:latest}"
args=""; for a in "$@"; do args+=" $(printf '%q' "$a")"; done
exec docker run --rm -u "$(id -u):$(id -g)" \
  -v "$ORFS/flow:/OpenROAD-flow-scripts/flow" \
  -w /OpenROAD-flow-scripts/flow "$IMAGE" \
  bash -c "source ../env.sh >/dev/null 2>&1; make$args"
