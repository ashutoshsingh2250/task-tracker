#!/usr/bin/env bash
# Disposable Postgres volumes and local rclone endpoints. No host configuration needed.
set -euo pipefail
umask 077
cd "$(dirname "$0")"
work=$(mktemp -d)
export COMPOSE_FILE="$PWD/docker-compose.prod.yml"
export COMPOSE_PROJECT_NAME="drill-$(basename "$work" | tr -dc 'a-z0-9')-$$"
original=$COMPOSE_PROJECT_NAME
export CONFIG_DIR="$work" APP_HOST=app.example.com FILES_HOST=files.example.com
export POSTGRES_PASSWORD=fixture OWNER_DB_PASSWORD=fixture APP_DB_PASSWORD=fixture REDIS_PASSWORD=fixture
export SMTP_HOST=example.com SMTP_PORT=587 SMTP_FROM=test@example.com VAPID_PUBLIC=fixture VAPID_SUBJECT=fixture
export RCLONE_CONFIG=/dev/null ARCHIVE=":local:$work/archive" BUCKET=":local:$work/source"
unset COMPOSE_ENV_FILES
cleanup() {
  docker compose -p "$original" down -v
  docker compose -p "$original-restore" down -v
  rm -rf -- "$work"
}
trap cleanup EXIT
mkdir "$work"/{archive,source,target}
echo sample > "$work/source/object"
# Old complete snapshots are eligible for pruning. Failed uploads must survive.
for month in 01 02 03 04 05 06 07; do
  mkdir -p "$work/archive/2000-$month-01"
  touch "$work/archive/2000-$month-01/complete"
done
mkdir "$work/archive/1999-12-31"
touch "$work/archive/1999-12-31/db.age"
age-keygen -o "$work/key" 2>/dev/null
export AGE_IDENTITY="$work/key"
AGE_RECIPIENT=$(age-keygen -y "$AGE_IDENTITY")
export AGE_RECIPIENT
docker compose --profile operations config --quiet
docker compose -f docker-compose.prod.yml -f docker-compose.pilot.yml --profile operations config --quiet
bash -n pilot-backup.sh
python3 -c "import ast, pathlib; ast.parse(pathlib.Path('pilot-smtp.py').read_text())"
docker compose up -d --wait db
sql=(docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U postgres -d tasktracker)
"${sql[@]}" -c 'SET ROLE tasktracker_owner; CREATE TABLE drill(id int); INSERT INTO drill VALUES (42); ALTER TABLE drill ENABLE ROW LEVEL SECURITY; ALTER TABLE drill FORCE ROW LEVEL SECURITY; GRANT SELECT ON drill TO app_user;'
bash backup.sh
[[ ! -e "$work/archive/2000-01-01" && -e "$work/archive/1999-12-31/db.age" ]]
export COMPOSE_PROJECT_NAME="$original-restore" BUCKET=":local:$work/target"
docker compose up -d --wait db
bash restore.sh "$(date +%F)"
cmp "$work/source/object" "$work/target/object"
[[ $("${sql[@]}" -Atc 'select id from drill') == 42 ]]
[[ $("${sql[@]}" -Atc "select relforcerowsecurity and relowner='tasktracker_owner'::regrole and has_table_privilege('app_user','drill','select') from pg_class where oid='drill'::regclass") == t ]]
if bash restore.sh "$(date +%F)"; then exit 1; fi
python3 -B - <<'PY'
from datetime import date, timedelta
from retention import expired
days = [date(2026, 1, 5) - timedelta(days=i) for i in range(110)]
kept = set(days) - set(expired([f'{day}/complete' for day in days] + ['junk', '2026-01-06/db.age']))
assert kept == set(days[:7] + [days[8], days[15], date(2025, 11, 30)])
PY
