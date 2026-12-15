#!/usr/bin/env bash
# Runs every 5 minutes on the server (systemd timer). If main has new commits
# on GitHub, pull them and rebuild. Uses the read-only deploy key in /root/.ssh.
set -euo pipefail
cd /opt/laurence
git fetch -q origin main
if [ "$(git rev-parse HEAD)" != "$(git rev-parse origin/main)" ]; then
  git reset -q --hard origin/main
  echo "$(date -Is) updating to $(git rev-parse --short HEAD)" >> /var/log/laurence-deploy.log
  bash deploy/setup.sh >> /var/log/laurence-deploy.log 2>&1
fi
