#!/usr/bin/env bash
# Runs on every container start (devcontainer up, docker start via devopen, or
# the Dev Containers extension): bring up the daemons that `docker start` does
# not start by itself, so the container is reachable on the tailnet and over
# ssh/mosh.
#
# Mirrors devdash's .devcontainer/post-start-setup.sh.

echo "INFO: Checking SSH service status..."
if ! pgrep -x sshd >/dev/null; then
    echo "INFO: SSH service not running. Starting it..."
    sudo service ssh restart
fi

echo "INFO: Checking Tailscale status..."
if ! pgrep -x tailscaled >/dev/null; then
    echo "INFO: Tailscale daemon not running. Starting it..."
    sudo mkdir -p /var/lib/tailscale
    sudo start-stop-daemon --start --background --oknodo \
        --pidfile /var/run/tailscaled.pid --make-pidfile \
        --exec /usr/sbin/tailscaled -- --state=/var/lib/tailscale/tailscaled.state
fi

echo "INFO: Services check/startup complete."
