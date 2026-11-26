#!/usr/bin/env bash
# Install the optimizing-agent-setup skill for Claude Code and/or Codex.
#   curl -fsSL https://raw.githubusercontent.com/atharva-cfo/optimizing-agent-setup/main/install.sh | bash
#   ... | bash -s -- --project     install into ./.claude/skills and ./.agents/skills of the current project only
#   ... | bash -s -- --claude      Claude Code only      ... --codex   Codex only
set -euo pipefail
REPO="atharva-cfo/optimizing-agent-setup"; REF="${REF:-main}"; NAME="optimizing-agent-setup"
want_claude=1; want_codex=1; base="$HOME"
for a in "$@"; do case "$a" in
  --claude) want_codex=0 ;; --codex) want_claude=0 ;; --project) base="$PWD" ;;
  *) echo "unknown option: $a" >&2; exit 2 ;; esac; done
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
curl -fsSL "https://codeload.github.com/$REPO/tar.gz/$REF" | tar -xz -C "$tmp"
src="$(find "$tmp" -type d -path "*/skills/$NAME" | head -1)"
[ -f "$src/SKILL.md" ] || { echo "download failed: SKILL.md not found" >&2; exit 1; }
targets=()
[ $want_claude = 1 ] && targets+=("$base/.claude/skills")
if [ $want_codex = 1 ]; then
  targets+=("$base/.agents/skills")                       # Codex and other agents that read ~/.agents/skills
  [ "$base" = "$HOME" ] && [ -d "$HOME/.codex" ] && targets+=("$HOME/.codex/skills")
fi
for t in "${targets[@]}"; do
  mkdir -p "$t"; rm -rf "${t:?}/$NAME"; cp -R "$src" "$t/$NAME"; echo "installed: $t/$NAME"
done
echo "Done. Start a new session and ask: \"rework how the agent works in this project\" (Claude Code: /$NAME)."
