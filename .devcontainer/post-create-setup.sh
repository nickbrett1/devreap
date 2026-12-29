#!/usr/bin/env bash
# One-time container setup: install what the container needs to be reachable on
# the tailnet (tailscale) and over ssh/mosh (openssh-server, mosh), and make
# the checkout importable for tests.
#
# Mirrors devdash's .devcontainer scripts, kept to just the connectivity half:
# devreap has no node/doppler/goose requirements of its own.
set -u

if ! command -v tailscale >/dev/null 2>&1; then
    echo "INFO: Installing Tailscale..."
    curl -fsSL https://tailscale.com/install.sh | sh
fi

if ! command -v sshd >/dev/null 2>&1; then
    echo "INFO: Installing openssh-server and mosh..."
    sudo apt-get update
    sudo DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        openssh-server mosh socat
fi

# SSH host keys are backed up here by devopen and restored on rebuilds; the
# volume outlives the container.
sudo mkdir -p /var/lib/tailscale/ssh

python3 -m pip install --user -e . pytest || echo "WARN: editable install failed — run it by hand"
