---
name: optimizing-agent-setup
description: Use when the user asks to audit, optimize, rework or clean up how Claude works in a project, or when sessions feel slow, costly or repetitive - long CLAUDE.md files, the same multi-step procedure explained again each session, repeated manual test rounds, many installed plugins or MCP tools, rules that keep getting broken, polling loops, or a project getting its first CLAUDE.md, skills, hooks or evals.
---

# Optimizing a project's agent setup

## Overview
Find where Claude wastes context, tokens or user effort in one project, then rework the setup
so the waste is gone: small always-loaded context, skills for repeated workflows, scripts and
hooks for deterministic checks, evals from real failures, and before/after numbers as proof.
Default is **audit, then apply**. If the user said "audit only", stop after step 5.

`S` below means the folder that contains this SKILL.md (wherever it was installed).
Works in Claude Code and Codex: on Codex read `AGENTS.md` where this says CLAUDE.md, and treat the
hook, permission and plugin recipes as Claude Code-only (skip them, or mark them ask).

## Steps

0. **Find the source folder.** If a publish, sync or copy script mirrors this folder from another,
   work on the source, not the copy. Read the project's own rules (CLAUDE.md, decision registers)
   for anything that limits changes: no commits, protected folders, required tests.
   If a publish/mirror script exists, read what it copies, excludes, deletes and rewrites (`sed`):
   moving docs or adding `.claude/` files changes what gets published.
   Check which code the environment really imports (editable installs, symlinked venvs:
   `python -c 'import <pkg>; print(<pkg>.__file__)'`) before running any script that writes.
   Check: state the source folder, the publish effects, and the limits in one line each.
1. **Measure (before).** Run `bash S/scripts/measure.sh <project> > <scratchpad>/before.txt`.
   Check: the file ends with a `== summary ==` block.
2. **Read the instructions.** Read CLAUDE.md/AGENTS.md in full. For linked docs, read headings and
   sizes only; open a doc fully only to confirm a finding. Tag each CLAUDE.md section *rule*,
   *procedure*, *background*, or *mechanical* (a test, grep, hook or permission could enforce it).
   Check: every section has a tag.
3. **Read recent work.** Plans, handoff/status notes, test reports, `scripts/`, the test runner,
   `git log` - whatever exists - to find workflows the user repeats. Check: each repeated
   workflow is listed with its evidence.
4. **Score.** Match findings to the table below. Rank by cost = how often it recurs x tokens or
   user effort each time. Effort: S under an hour, M half a day, L more. Check: every finding has
   a path or number as evidence.
5. **Plan.** Show the user the report (format below), with each fix marked **auto** or **ask**:
   - **auto**: reversible edits inside the project folder (new skills, scripts, hooks, tests,
     permission deny rules, slimming CLAUDE.md, adding indexes, moving notes into `docs/archive/`).
   - **ask**: anything in `~/.claude`, `~/.codex` or other projects, plugin changes, deleting files, changing
     app code or behaviour, changes that alter what a publish script ships, anything the project's
     rules restrict, and every commit or push.
   Then continue with the auto fixes unless the user stops you; wait for a yes on each ask fix.
   No user to answer (subagent, non-interactive run): treat every ask fix as declined and list it.
6. **Back up.** Run `bash S/scripts/backup.sh <project> <every file you will edit or move>`.
   Check: it prints the backup folder; the change log `.claude/setup-changes.md` exists.
7. **Apply.** Load `S/fixes.md` and follow the recipe named in the table for each fix, most
   costly first. After each recipe, run its own check and append one line to
   `.claude/setup-changes.md` (what changed, why, how to undo). Check: the line is there.
8. **Verify.** Run the project's tests. Re-run `measure.sh` to `after.txt` and diff with
   `before.txt`. For each new skill, run recipe R-ABLATE's quick check. Check: tests pass as
   before; any failure is fixed or the change is reverted from the backup.
9. **Report.** List applied changes with before/after numbers, the ask fixes still waiting, and
   what to watch over the next week (papercut log, eval results).

## Bottlenecks, best practice, recipe

| Signal | Best practice | Recipe |
|---|---|---|
| CLAUDE.md over ~120 lines, or *background* in it | Always-loaded text is only what changes behaviour every session | R-SLIM |
| A *procedure* in CLAUDE.md or re-explained in chats | One project skill per workflow: numbered steps, a command and a check each, error table | R-SKILL |
| A *mechanical* rule written only as prose | Enforce with a test, hook or permission; prose is for judgment | R-ENFORCE |
| Sensitive folders protected only by a sentence, or only `Edit`/`Write` denied | Deny `Read`, `Edit`, `Write` for them | R-PERMS |
| A step whose result is always the same (scans, counts, PDF checks, file moves) | Code over LLM: a script the skill calls | R-SCRIPT |
| Repeated manual test rounds (`*-test1..N`, "round N" reports) | Evals: golden cases + trajectory + judged; every failure becomes a case | R-EVAL |
| Linked docs over ~50k tokens, or one doc over ~20 KB Claude is told to read | Progressive disclosure: an index, grep by ID | R-INDEX |
| Several handoff/status notes, each with resume steps | One status file and a `resume` skill | R-RESUME |
| Test groups cover only some files; files named after a session | Run the right subset by area | R-TESTS |
| Plugins/MCP servers unrelated to this project | Disable per project; every description costs tokens | R-PLUGINS |
| Many fine-grained API/MCP calls for one task | Code mode: one script returns only needed rows | R-SCRIPT |
| Polling or watching in the main session | Background agent or `Monitor`, cheaper model | R-BACKGROUND |
| Runs only work on this laptop; test folders piling up in home | Clean room: scratch dir or worktree | R-CLEANROOM |
| Same rough edge hit again and again | Papercut log, triaged into fixes and eval cases | R-PAPERCUT |
| Same CLAUDE.md in two projects (not a deliberate mirror) | One source, the other imports it | R-SLIM |
| A skill no one can show helps; evals always 100% | Ablate; add harder cases | R-ABLATE |

## Report format
1. One-line verdict: the biggest cost in this project.
2. Findings, most costly first: **signal** - evidence - fix (recipe) - effort - auto/ask.
3. "Already good" - a short list.

## Error recovery

| Failure | Fix |
|---|---|
| `measure.sh` reports no CLAUDE.md | Run `/init`, then apply R-SLIM to its output. |
| Folders that may hold client data or secrets (`reference/`, `legacy/`, `.env`, real exports) | Never open them; work from names and sizes. Never copy their content into skills or evals; use synthetic data. |
| Tests fail after a change | Restore the changed files from the backup folder, note it in the change log, report it. |
| A fix duplicates an existing skill, script or hook | Extend the existing one. |
| A recipe needs a fact you do not have (test command, model access) | Skip that recipe, mark it **ask**, and say what is missing. |
| No before/after numbers | Say so; do not claim savings. |
