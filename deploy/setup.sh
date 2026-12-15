#!/usr/bin/env bash
# First-time setup on a fresh Ubuntu 24.04 server, and also used for updates.
# Run as root from the deploy folder: bash setup.sh
set -euo pipefail
cd "$(dirname "$0")"

if ! command -v docker >/dev/null; then
  curl -fsSL https://get.docker.com | sh
fi

if command -v ufw >/dev/null; then
  ufw allow OpenSSH >/dev/null
  ufw allow 80/tcp >/dev/null
  ufw allow 443/tcp >/dev/null
  ufw --force enable >/dev/null
fi

if [ ! -f .env ]; then
  IP=$(curl -4 -fsS https://api.ipify.org)
  {
    echo "POSTGRES_PASSWORD=$(openssl rand -hex 24)"
    echo "SECRET_KEY_BASE=$(openssl rand -hex 64)"
    echo "SITE_ADDRESS=${SITE_ADDRESS:-${IP//./-}.sslip.io}"
    echo "OWNER_EMAIL=${OWNER_EMAIL:-owner@laurence.local}"
    echo "OWNER_PASSWORD=${OWNER_PASSWORD:-$(openssl rand -hex 6)}"
  } > .env
  chmod 600 .env
fi

mkdir -p backups
docker compose up -d --build
sleep 5
docker compose exec -T app ./bin/rails db:seed
docker image prune -f >/dev/null
grep -E "SITE_ADDRESS|OWNER_EMAIL|OWNER_PASSWORD" .env
