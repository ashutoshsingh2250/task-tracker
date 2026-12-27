#!/usr/bin/env bash
set -euo pipefail
umask 077
: "${ARCHIVE:?dedicated rclone path}" "${BUCKET:?rclone bucket path}" "${AGE_RECIPIENT:?public age recipient}"
[[ "$ARCHIVE" == *:* && "$ARCHIVE" != "$BUCKET" ]] || exit 2
day=$(date +%F)
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
dest="$ARCHIVE/$day"
rclone lsf "$ARCHIVE" --dirs-only > "$work/dates"
if grep -Fxq "$day/" "$work/dates"; then
  echo 'Snapshot directory already exists. Inspect it before retrying.' >&2
  exit 1
fi

docker compose exec -T db pg_dump -U postgres -Fc tasktracker |
  age -r "$AGE_RECIPIENT" -o "$work/db.age"
rclone copyto "$work/db.age" "$dest/db.age"
rclone cat "$dest/db.age" | cmp - "$work/db.age"
rclone mkdir "$dest/objects"
rclone copy "$BUCKET" "$dest/objects"
rclone check --download "$BUCKET" "$dest/objects"
sha256sum < "$work/db.age" | cut -d' ' -f1 > "$work/complete"
rclone copyto "$work/complete" "$dest/complete"

# Incomplete uploads never count against the recovery window.
rclone lsf -R --files-only --max-depth 2 --include '/*/complete' "$ARCHIVE" > "$work/markers"
python3 "$(dirname "$0")/retention.py" < "$work/markers" > "$work/expired"
while read -r expired; do
  [[ "$expired" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ && "$expired" < "$day" ]] || exit 1
  rclone purge "$ARCHIVE/$expired"
done < "$work/expired"
