#!/usr/bin/env bash
# verify_orfs.sh - check docker group + ORFS docker_shell + tool versions
LOG=${MAC_WORK:-$HOME/mac_openroad}/verify.log
{
echo "== groups: $(id -nG)"
docker run --rm hello-world >/dev/null 2>&1 && echo "== docker without sudo: OK" || echo "== docker without sudo: FAILED"
cd ~/OpenROAD-flow-scripts/flow || exit 1
echo "== docker_shell test:"
util/docker_shell 'openroad -version; yosys -V; klayout -v; which sta openroad yosys' 2>&1
echo "== iverilog: $(iverilog -V 2>/dev/null | head -1)"
echo "== disk: $(df -h / | tail -1)"
echo "== VERIFY_DONE"
} 2>&1 | tee "$LOG"
