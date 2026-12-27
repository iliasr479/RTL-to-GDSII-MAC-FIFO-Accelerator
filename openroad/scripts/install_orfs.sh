#!/usr/bin/env bash
# =====================================================================
# install_orfs.sh  -  one-shot setup for the MAC-unit OpenROAD work
# Target : Ubuntu on WSL2 (Windows 11)
# Installs: Docker + official ORFS image (OpenROAD, Yosys, KLayout,
#           OpenSTA all inside), OpenROAD-flow-scripts (IHP SG13G2
#           platform included), iverilog + GTKWave for RTL simulation.
# Run once:  bash ~/install_orfs.sh
# You type your Ubuntu password ONCE at the start.
# =====================================================================
set -e
log() { echo -e "\n\033[1;36m===== [$(date +%H:%M:%S)] $* =====\033[0m"; }
ok()  { echo -e "\033[1;32m[OK]\033[0m $*"; }
die() { echo -e "\033[1;31m[ERROR]\033[0m $*"; exit 1; }

ORFS_DIR="$HOME/OpenROAD-flow-scripts"
IMAGE="openroad/orfs:latest"

# ---- ask for sudo password once, keep it alive for the whole script
sudo -v || die "sudo password wrong"
( while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done ) 2>/dev/null &

log "1/6  System update + packages  (~5-10 min)"
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get -y upgrade
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
    git make wget curl time xauth python3-pip python3-venv \
    iverilog gtkwave docker.io
ok "packages installed"

log "2/6  Docker service"
sudo usermod -aG docker "$USER"
sudo systemctl enable --now docker 2>/dev/null || sudo service docker start
sleep 3
sudo docker info >/dev/null 2>&1 || die "Docker not running. Send a screenshot."
ok "docker running"

log "3/6  Pull ORFS image $IMAGE  (several GB, ~10-30 min depending on internet)"
sudo docker pull "$IMAGE"
ok "image pulled"

log "4/6  Clone OpenROAD-flow-scripts  (~2-5 min)"
if [ -d "$ORFS_DIR/.git" ]; then
    ok "already cloned, skipping"
else
    git clone --depth 1 https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts.git "$ORFS_DIR"
fi
[ -d "$ORFS_DIR/flow/platforms/ihp-sg13g2" ] && ok "IHP SG13G2 platform present" \
    || die "ihp-sg13g2 platform missing"

log "5/6  Shortcut  'orfs'"
if ! grep -q "alias orfs=" "$HOME/.bashrc"; then
    echo "alias orfs='cd $ORFS_DIR/flow && util/docker_shell'" >> "$HOME/.bashrc"
fi
ok "after reopening Ubuntu:  orfs make DESIGN_CONFIG=..."

log "6/6  Test run: IHP SG13G2 gcd, full RTL->GDS flow  (~5-15 min)"
cd "$ORFS_DIR/flow"
CFG=./designs/ihp-sg13g2/gcd/config.mk
[ -f "$CFG" ] || { ls designs/ihp-sg13g2; die "gcd config not found"; }
if ! sg docker -c "util/docker_shell make DESIGN_CONFIG=$CFG" ; then
    echo "docker_shell failed, trying plain docker run ..."
    sudo docker run --rm -u "$(id -u):$(id -g)" \
        -v "$ORFS_DIR/flow:/OpenROAD-flow-scripts/flow" \
        -w /OpenROAD-flow-scripts/flow "$IMAGE" \
        bash -c "source ../env.sh && make DESIGN_CONFIG=$CFG" \
        || die "test run failed. Send the last ~30 lines."
fi

GDS=$(ls results/ihp-sg13g2/gcd/base/6_final.gds 2>/dev/null || true)
echo
echo "------------------------------------------------------------"
[ -n "$GDS" ] && ok "TEST PASSED: $GDS created" || die "6_final.gds not found"
echo "Tools in image:"
sg docker -c "docker run --rm $IMAGE bash -c 'source /OpenROAD-flow-scripts/env.sh >/dev/null 2>&1; openroad -version; yosys -V; klayout -v'" || true
iverilog -V 2>/dev/null | head -1
df -h / | tail -1
echo "------------------------------------------------------------"
echo "ALL DONE. Close and reopen Ubuntu once (for docker group)."
