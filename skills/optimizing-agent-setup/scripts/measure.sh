#!/usr/bin/env bash
# Deterministic facts for an agent-setup audit. Read-only; prints names and counts, never file contents.
# Usage: bash measure.sh <project-dir>
set -u
dir="${1:-.}"
cd "$dir" 2>/dev/null || { echo "error: cannot open $dir" >&2; exit 1; }
prune='-path ./node_modules -prune -o -path ./.git -prune -o -path ./.venv -prune -o -path ./venv -prune -o -path ./reference -prune -o -path ./legacy -prune -o -path ./.claude/setup-backup -prune -o -path ./docs/archive -prune -o'

echo "== instruction files (lines / words / approx tokens) =="
found=0
while IFS= read -r f; do
  found=1
  l=$(wc -l <"$f" | tr -d ' '); w=$(wc -w <"$f" | tr -d ' ')
  echo "$f: $l lines, $w words, ~$((w * 4 / 3)) tokens"
  grep -n '^#' "$f" | sed 's/^/    /' | head -40
done < <(eval "find . $prune \( -name CLAUDE.md -o -name AGENTS.md -o -name CLAUDE.local.md \) -print")
[ $found -eq 0 ] && echo "none"

echo; echo "== docs (size; large linked docs cost tokens when read) =="
for d in docs doc documentation; do
  [ -d "$d" ] || continue
  kb=$(du -sk --exclude=archive "$d" 2>/dev/null | cut -f1) || kb=""
  [ -n "$kb" ] || kb=$(( $(du -sk "$d" | cut -f1) - $(du -sk "$d/archive" 2>/dev/null | cut -f1 || echo 0) ))
  echo "$d/ (excluding archive): ${kb} KB, ~$((kb * 1024 / 4 / 1000))k tokens"
  find "$d" -path "$d/archive" -prune -o -type f -name '*.md' -size +20k -exec ls -lh {} \; | awk '{print "    large: "$NF" "$5}'
done

echo; echo "== publish/mirror scripts (if present, audit the source folder) =="
grep -lE 'rsync|git clone|cp -R|cp -r' scripts/* bin/* Makefile 2>/dev/null | head -5

echo; echo "== project skills, agents, commands =="
for d in .claude/skills .claude/agents .claude/commands; do
  [ -d "$d" ] && { echo "$d:"; ls "$d" | sed 's/^/    /'; }
done
find .claude/skills -name SKILL.md 2>/dev/null | while read -r s; do
  echo "    $s: $(wc -l <"$s" | tr -d ' ') lines"; done

echo; echo "== MCP and settings =="
for f in .mcp.json .claude/settings.json .claude/settings.local.json; do
  [ -f "$f" ] && echo "$f present ($(wc -c <"$f" | tr -d ' ') bytes)"
done
[ -f .claude/settings.json ] && { echo "deny rules:"; grep -A20 '"deny"' .claude/settings.json | grep -oE '"[A-Za-z]+\([^"]*\)"' | sed 's/^/    /'; }
[ -f .mcp.json ] && grep -o '"[A-Za-z0-9_-]*": *{' .mcp.json | head -20

echo; echo "== user-level skills and plugins (loaded in every session) =="
echo "user skills: $(ls ~/.claude/skills 2>/dev/null | wc -l | tr -d ' ')"
for f in ~/.claude/settings.json .claude/settings.json; do
  [ -f "$f" ] && python3 -I -c 'import json,sys
d=json.load(open(sys.argv[1])).get("enabledPlugins",{})
on=[k for k,v in d.items() if v]
print(sys.argv[1]+": "+str(len(on))+" plugins enabled")
[print("    "+k) for k in on]' "$f" 2>/dev/null
done
[ -f ~/.codex/config.toml ] && echo "codex MCP servers: $(grep -c '^\[mcp_servers\.' ~/.codex/config.toml)"
for d in ~/.agents/skills ~/.codex/skills; do [ -d "$d" ] && echo "$d: $(ls "$d" | wc -l | tr -d ' ') skills"; done
echo "(claude.ai connectors are not listed here; check /mcp)"

echo; echo "== scripts and test suites =="
for d in scripts bin tests test e2e; do
  [ -d "$d" ] && echo "$d/: $(ls "$d" | wc -l | tr -d ' ') entries"
done
[ -f Makefile ] && echo "Makefile targets: $(grep -cE '^[A-Za-z0-9_.-]+:' Makefile)"

echo; echo "== signs of repeated manual runs (folder names only; includes ~ and sibling folders) =="
name=$(basename "$PWD")
ls -d "../$name"-* ~/"$name"-* ~/*-test* 2>/dev/null | head -5
echo "sibling/home test-run folders: $(ls -d "../$name"-* ~/*-test* 2>/dev/null | wc -l | tr -d ' ')"
eval "find . $prune \( -iname '*report*.md' -o -iname '*round*.md' -o -iname '*test-run*' \) -print" | head -10

echo; echo "== duplicate instruction files across sibling projects =="
if [ -f CLAUDE.md ]; then
  me=$(shasum CLAUDE.md | cut -c1-40)
  for o in ../*/CLAUDE.md; do
    [ "$o" -ef CLAUDE.md ] && continue
    [ -f "$o" ] || continue
    same=$(comm -12 <(sort -u CLAUDE.md) <(sort -u "$o") | wc -l | tr -d ' ')
    total=$(sort -u CLAUDE.md | wc -l | tr -d ' ')
    [ "$total" -gt 0 ] && [ $((same * 100 / total)) -ge 50 ] && echo "$o shares $same/$total lines (intentional if a publish script copies it)"
  done
fi

echo; echo "== loaded at session start (approx) =="
w=0; for f in CLAUDE.md CLAUDE.local.md .claude/CLAUDE.md; do [ -f "$f" ] && w=$((w + $(wc -w <"$f"))); done
for f in $(grep -ohE '^@[^ ]+' CLAUDE.md 2>/dev/null | cut -c2-); do [ -f "$f" ] && w=$((w + $(wc -w <"$f"))); done
sk=0; for s in .claude/skills/*/SKILL.md; do [ -f "$s" ] && sk=$((sk + 1)); done
echo "instructions + @imports: ~$((w * 4 / 3)) tokens; project skills: $sk (~100 tokens each for the description)"
echo "(docs are read on demand; a smaller CLAUDE.md and fewer must-read docs are the gain)"

echo; echo "== summary =="
echo "done: $PWD"
