#!/usr/bin/env bash
# Copy files about to be edited or moved into .claude/setup-backup/<timestamp>/ and start the change log.
# Usage: bash backup.sh <project-dir> <file> [file...]   (paths relative to the project)
set -eu
proj="$1"; shift
cd "$proj"
ts=$(date +%Y%m%d-%H%M%S)
dest=".claude/setup-backup/$ts"
mkdir -p "$dest"
for f in "$@"; do
  if [ -e "$f" ]; then
    mkdir -p "$dest/$(dirname "$f")"
    cp -Rp "$f" "$dest/$f"
    echo "backed up: $f"
  else
    echo "new file (nothing to back up): $f"
  fi
done
log=".claude/setup-changes.md"
[ -f "$log" ] || printf '# Agent setup changes\n\nEach line: change - why - how to undo. Backups in .claude/setup-backup/.\n' >"$log"
printf '\n## %s\n' "$ts" >>"$log"
# Keep backups out of git if this is a repo.
if [ -d .git ] && ! grep -qs 'setup-backup' .gitignore; then [ -f .gitignore ] && cp -p .gitignore "$dest/.gitignore"; echo '.claude/setup-backup/' >>.gitignore; echo "added .claude/setup-backup/ to .gitignore"; fi
echo "backup folder: $proj/$dest"
