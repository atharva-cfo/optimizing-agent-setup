# optimizing-agent-setup

A skill for Claude Code and Codex that finds where your coding agent wastes context, tokens or
your time in a project, then reworks the setup to remove it: a slimmer CLAUDE.md / AGENTS.md,
project skills for repeated workflows, scripts and hooks for rules that can be checked mechanically,
evals built from real failures, and before/after numbers to prove the change.

Based on the practices in Uber's [Optimizing Uber's agent skills](https://www.uber.com/in/en/blog/optimizing-ubers-agent-skills/).

## Install

**One command (Claude Code and Codex):**
```bash
curl -fsSL https://raw.githubusercontent.com/atharva-cfo/optimizing-agent-setup/main/install.sh | bash
```
Options: `bash -s -- --claude`, `--codex`, or `--project` (installs into the current project only).

**Skills CLI:**
```bash
npx skills add atharva-cfo/optimizing-agent-setup
```

**Claude Code plugin:**
```
/plugin marketplace add atharva-cfo/optimizing-agent-setup
/plugin install optimizing-agent-setup@optimizing-agent-setup
```

**Or just tell your agent:**
> Install the skill from https://github.com/atharva-cfo/optimizing-agent-setup

### For agents installing this skill
Run the one-command install above. If you cannot run `curl | bash`, copy the folder
`skills/optimizing-agent-setup/` from this repository to `~/.claude/skills/` (Claude Code) and/or
`~/.agents/skills/` (Codex). Then tell the user to start a new session.

## Use

In any project, ask: *"Audit and rework how Claude works in this project"*. In Claude Code you can also
type `/optimizing-agent-setup`. Say *"audit only"* to get the report without changes.

It will:
1. Find the source folder and the project's own limits (publish scripts, protected folders, no-commit rules).
2. Measure the setup (`scripts/measure.sh`: instruction size, docs size, plugins, permissions, test groups).
3. Rank bottlenecks by how often they recur x what each costs.
4. Show a plan: **auto** fixes (reversible, inside the project) and **ask** fixes (anything outside the
   project, deletions, app code, publishing changes, commits).
5. Back up every file it touches (`.claude/setup-backup/`) and log each change with how to undo it
   (`.claude/setup-changes.md`).
6. Apply the recipes in `fixes.md`, run your tests, and report before/after numbers.

## What it looks for

| Bottleneck | Fix |
|---|---|
| Long instruction file full of background | Keep rules; move background to docs |
| Multi-step procedures re-explained every session | Project skill with a command and a check per step |
| Rules that a test, hook or permission could enforce | Enforce them; keep prose for judgment |
| Repeated manual test rounds | Eval suite; every past failure becomes a case |
| Large docs the agent is told to read | Index + grep by ID |
| Several handoff notes | One status file |
| Unrelated plugins / MCP tools | Turn off per project |
| Polling in the main session | Background job or cheaper subagent |
| Deterministic steps done by the model | Scripts ("code over LLM") |

## Files
- `skills/optimizing-agent-setup/SKILL.md` - workflow and the bottleneck table
- `skills/optimizing-agent-setup/fixes.md` - one recipe per fix, each with a check
- `skills/optimizing-agent-setup/templates.md` - spec, skill, eval, ablation and papercut templates
- `skills/optimizing-agent-setup/scripts/` - `measure.sh` (read-only, names and counts only) and `backup.sh`

## Safety
The skill never opens folders that look like client data or secrets, never commits or pushes without a
yes, and keeps a backup of every file it changes.

## License
MIT
