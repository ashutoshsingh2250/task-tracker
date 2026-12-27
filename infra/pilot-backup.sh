#!/usr/bin/env bash
# Run as root under a scheduler lock. Only the public age recipient lives here.
set -euo pipefail
umask 077
cd /opt/task-tracker
export TZ=Asia/Kolkata
export COMPOSE_FILE="$PWD/infra/docker-compose.prod.yml:$PWD/infra/docker-compose.pilot.yml"
export COMPOSE_ENV_FILES=/etc/task-tracker/prod.env
export RCLONE_CONFIG=/etc/task-tracker/archive.conf BUCKET=pilot:tasktracker
export AGE_RECIPIENT
AGE_RECIPIENT=$(cat /etc/task-tracker/recipient)
out=/var/lib/task-tracker-transfer
day=$(date +%F)
[[ ! -e "$out/$day.tar.age" ]] || exit 0
work=$(mktemp -d /var/lib/task-tracker-transfer/.pending.XXXXXXXX)
trap 'rm -rf -- "$work"' EXIT
export ARCHIVE=":local:$work/archive"
mkdir "$work/archive"
bash infra/backup.sh
test -s "$work/archive/$day/complete"
cp /etc/task-tracker/app/mfa "$work/mfa"
tar -C "$work" -cf - archive mfa | age -r "$AGE_RECIPIENT" -o "$work/$day.tar.age"
cd "$out"
chown ttadmin:ttadmin "$work/$day.tar.age"
mv "$work/$day.tar.age" .
printf '%s\n' ????-??-??.tar.age | sed 's|\.tar\.age$|/complete|' |
  python3 /opt/task-tracker/infra/retention.py > "$work/expired"
while read -r expired; do
  [[ "$expired" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ && "$expired" < "$day" ]] || exit 1
  rm -- "$expired.tar.age"
done < "$work/expired"
