#!/usr/bin/env bash
# One-time: turn /opt/laurence into a git checkout and install the 5-minute
# auto-update timer. Needs the deploy key at /root/.ssh/github_laurence to be
# added (read-only) to the GitHub repository first.
set -euo pipefail

if [ ! -d /opt/laurence/.git ]; then
  git clone -q git@github.com:ammaroma123/laurence.git /opt/laurence-git
  cp -a /opt/laurence/deploy/.env /opt/laurence-git/deploy/.env
  [ -d /opt/laurence/deploy/backups ] && cp -a /opt/laurence/deploy/backups /opt/laurence-git/deploy/
  mv /opt/laurence /opt/laurence-old-$(date +%s)
  mv /opt/laurence-git /opt/laurence
fi

cat > /etc/systemd/system/laurence-update.service <<'UNIT'
[Unit]
Description=Pull and deploy new Laurence POS versions
[Service]
Type=oneshot
ExecStart=/bin/bash /opt/laurence/deploy/auto-update.sh
UNIT

cat > /etc/systemd/system/laurence-update.timer <<'UNIT'
[Unit]
Description=Check GitHub for Laurence POS updates every 5 minutes
[Timer]
OnBootSec=2min
OnUnitActiveSec=5min
[Install]
WantedBy=timers.target
UNIT

systemctl daemon-reload
systemctl enable --now laurence-update.timer
cd /opt/laurence && bash deploy/setup.sh
