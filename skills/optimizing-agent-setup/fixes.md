# Fix recipes

Each recipe: steps, then a **Check**. Templates referenced here are in `templates.md`.
Paths are relative to the project root. Never put client data or secrets into anything you write.

## R-SLIM - shrink always-loaded instructions
1. Keep in CLAUDE.md only *rule* sections and a short "where to look" list. Target under ~120 lines.
2. Move each *background* section to `docs/` (an existing doc if one fits) and leave one line:
   `- <topic>: see docs/<file>.md`.
3. Move each *procedure* out with R-SKILL; leave `- <workflow>: use the <skill-name> skill`.
4. Leave each *mechanical* rule as one line and enforce it with R-ENFORCE.
5. Duplicate across projects: keep one file, replace the other's text with `@../<source>/CLAUDE.md`
   plus its project-specific lines. Skip if a publish/mirror script makes the copy on purpose.
6. If a publish script rewrites specific CLAUDE.md lines (`sed`, templates), keep those lines
   word for word or update the script (ask).
**Check:** no rule was dropped - every original rule line is still in CLAUDE.md or named by a pointer.

## R-SKILL - turn a repeated workflow into a project skill
1. Write `.claude/skills/<verb-ing-name>/spec.md` from template 1, using the real steps and
   failures found in the audit.
2. Write `SKILL.md` from template 2. Deterministic steps call scripts (R-SCRIPT).
3. Remove the procedure from CLAUDE.md and leave the pointer line (R-SLIM step 3).
4. Add 2-3 cases for it to the project eval (R-EVAL), taken from real past failures; if there
   are none yet, write them from the spec's "Done when" and "Must not" lines.
**Check:** `wc -l SKILL.md` under 500 (aim for under 150); description starts "Use when" and does
not summarise the steps; every step has a command and a check.

## R-SCRIPT - code over LLM
1. Put the step in `scripts/<name>.sh` or `.py`: takes arguments, prints a short result, exits
   non-zero on failure. No hard-coded home paths.
2. Call it from the skill as `bash scripts/<name>.sh <args>`.
**Check:** run it once on synthetic input; it returns the expected result and exit code.

## R-ENFORCE - make mechanical rules enforce themselves
Pick the cheapest that works:
- **Test**: a pytest/jest test scanning the code (e.g. no `style=` in templates). Best when CI exists.
- **Hook**: `.claude/hooks/<name>.sh` reads the hook JSON on stdin, takes `.tool_input.file_path`,
  checks that file, and on a violation prints the reason to stderr and exits 2 (Claude sees it and
  fixes). Register in `.claude/settings.json`:
  `{"hooks":{"PostToolUse":[{"matcher":"Edit|Write","hooks":[{"type":"command","command":"bash .claude/hooks/<name>.sh"}]}]}}`
  Merge into existing JSON; never overwrite other keys.
- **Permission**: see R-PERMS.
Then shorten the prose rule to one line ending "(enforced by <test/hook>)".
**Check:** trigger it once on purpose (a scratch file breaking the rule) and see it fail; delete the scratch file.

## R-PERMS - protect sensitive folders
1. In `.claude/settings.json` under `permissions.deny` add `Read(<dir>/**)`, `Edit(<dir>/**)`,
   `Write(<dir>/**)` for each sensitive folder. If a script must still read it, the script reads it, not Claude.
2. You may add narrow `allow` rules for the new scripts (e.g. `Bash(bash scripts/check.sh:*)`).
   Never remove or widen existing rules; moving a rule to a stricter list is ask.
**Check:** valid JSON (`python3 -m json.tool .claude/settings.json`); no existing rule removed or widened.

## R-EVAL - turn manual test rounds into an eval
1. Collect past rounds' reports. From each failure or "could not test" note, write one case in
   `.claude/evals/<area>/cases.md` (template 3). Synthetic data only.
2. Move every check a script can decide (PDF text, counts, formats) into `check.sh` (R-SCRIPT).
3. Make the round itself a skill (R-SKILL) that: sets up a clean scratch copy (R-CLEANROOM), runs
   the cases, runs `check.sh`, writes `results.md`.
4. Include cases expected to fail sometimes; the open-ended part should pass ~70-90%.
**Check:** `check.sh` runs and reports pass/fail per case; `cases.md` has at least one case per past failure.

## R-INDEX - progressive disclosure for large docs
1. Write `scripts/index-<doc>.py` that generates the index (one line per entry:
   `E12 - <title>`) at the top of the doc, with `--check` that fails if it is stale. Prefer no line
   numbers (they go stale); if used, the generator must rewrite them. Add `--check` to the tests.
2. In CLAUDE.md: "Find decisions by grepping for their ID (`grep -n 'E12' docs/02-*.md`); do not
   read the whole file."
**Check:** `python3 scripts/index-<doc>.py --check` passes and lists every entry ID found by grep.

## R-RESUME - one place to resume work
1. Create `docs/STATUS.md`: current state, open tasks, how to resume (commands). Take the newest
   facts from the handoff notes.
2. Move old handoff notes to `docs/archive/` (move, not delete); fix links to them.
3. Optional skill `resume`: run tests, start the app, read `docs/STATUS.md`, list open tasks.
**Check:** `grep -rn` finds no links to the old paths outside `docs/archive/`.

## R-TESTS - runnable test subsets
1. Add markers by area (pytest `markers` in config, or folders) and tag every test file.
2. Make the test script select by marker; rename session-named test files to feature names
   only if the user agrees (it changes app files: **ask**).
**Check:** every test file belongs to at least one group; full run count unchanged.

## R-PLUGINS - stop loading unrelated tools (ask)
1. List plugins/MCP servers from `measure.sh`; mark each related or unrelated to this project's stack.
2. In `.claude/settings.local.json` (personal, not shared or published) set
   `"enabledPlugins": {"<plugin@marketplace>": false}` for unrelated ones.
3. Note duplicates (same plugin from two marketplaces) for the user; changing `~/.claude` is ask.
**Check:** valid JSON; the list in the report says what was turned off and how to turn it back on.

## R-BACKGROUND - move polling out of the main session
1. In the skill doing the waiting, replace sleep/poll loops in the main session with one of:
   a one-shot wait as a background Bash until-loop (`run_in_background`, notified on exit);
   `Monitor` for a stream of events (logs, CI status changes); or a subagent on a cheaper model
   that reports only the result.
**Check:** the skill has no loop that re-runs the same status command in the main session.

## R-CLEANROOM - runs that do not depend on this laptop
1. Run test rounds in a scratch dir (`mktemp -d`) or a git worktree; write only the report back
   into the project (e.g. `.claude/evals/<area>/results.md`).
2. Replace absolute home paths in scripts with arguments or paths relative to the project.
3. Old run folders in home: list them for the user to delete (ask).
**Check:** the run succeeds from a fresh scratch dir.

## R-PAPERCUT - let Claude report friction
1. Create `.claude/papercuts.md` with template 5's header; add the one-line instruction from
   template 5 to CLAUDE.md.
**Check:** the CLAUDE.md line and file exist.

## R-ABLATE - prove a skill helps
Quick check (in step 8): give a fresh subagent one real task the skill covers, once with the
skill and once told not to use it; compare steps, errors and result. Full method: template 4.
If the skill needs a live app or browser, run the comparison as planning only (each agent writes
its plan, no execution) and say so in the report.
**Check:** the skill wins or ties with fewer steps; if it loses, shorten or remove it.
