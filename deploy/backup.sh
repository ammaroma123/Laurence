#!/usr/bin/env bash
# Nightly database backup inside the backup container. Keeps the last 14 days.
while true; do
  pg_dump -h db -U laurence laurence | gzip > "/backups/laurence-$(date +%F).sql.gz"
  find /backups -name "laurence-*.sql.gz" -mtime +14 -delete
  sleep 86400
done
