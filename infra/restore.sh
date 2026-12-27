#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${ARCHIVE:?}" "${BUCKET:?empty recovery bucket}" "${AGE_IDENTITY:?private key file}" "${COMPOSE_PROJECT_NAME:?isolated recovery project}"
[[ "$COMPOSE_PROJECT_NAME" == *-restore && "${1:-}" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]] || exit 2
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
source="$ARCHIVE/$1"
psql=(docker compose exec -T db psql -X -v ON_ERROR_STOP=1 -U postgres -d tasktracker)
[[ "$("${psql[@]}" -Atc "SELECT count(*) FROM pg_class WHERE relnamespace='public'::regnamespace")" == 0 ]] || exit 1
rclone lsf "$BUCKET" > "$work/list"
[[ ! -s "$work/list" ]] || exit 1
rclone copyto "$source/complete" "$work/complete"
rclone copyto "$source/db.age" "$work/db.age"
sha256sum < "$work/db.age" | cut -d' ' -f1 | cmp - "$work/complete"
# Authenticate the entire encrypted stream before changing the destination.
age -d -i "$AGE_IDENTITY" "$work/db.age" > "$work/db.dump"
rclone copy "$source/objects" "$BUCKET"
rclone check --download "$source/objects" "$BUCKET"
docker compose exec -T db pg_restore -U postgres --single-transaction --exit-on-error -d tasktracker < "$work/db.dump"
"${psql[@]}" -Atc "SELECT count(*) AS restored_tables FROM pg_tables WHERE schemaname='public'"
