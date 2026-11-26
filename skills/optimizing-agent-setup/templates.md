# Templates (load only when applying a fix)

## 1. spec.md - write before a new skill
```markdown
# Spec: <skill-name>
Goal: <one sentence: what the user gets>
Trigger: <when should Claude pick this skill; becomes the description>
Outputs: <files, messages, state changes>
Must do: <required commands/tools, in order>
Must not: <forbidden actions, e.g. push, touch reference/>
Done when: <observable check>
Known failures: <from past sessions, test reports, papercuts>
```

## 2. SKILL.md - compiled from the spec
```markdown
---
name: <verb-ing-noun>
description: Use when <trigger conditions only; no summary of the steps>
---
# <Title>
1. <Objective>. Run `<exact command>`. Check: <what output means success>.
2. ...
## Error recovery
| Failure | Fix |   <- concrete fixes only; "try again" is not a fix
```
Rules: under 500 lines (aim much lower); one objective per step; deterministic steps call a
script in `scripts/` via `bash scripts/x.sh` or `python3 scripts/x.py`; long reference goes in a
separate file the step names. Description about 100 tokens.

## 3. Eval suite - `.claude/evals/<skill>/`
```
cases.md     # one case per heading
  ## <case-id>  (golden | trajectory | judged)
  Prompt: <real request, synthetic data>
  Expect: <for golden: exact output/check; for trajectory: tools/skills in order; for judged: what the user looks for>
  From: <the failure or report this came from>
check.sh     # runs every golden check that a script can decide
results.md   # date, model, pass/fail per case, notes
```
Mix: a few golden cases (exact, scripted), most cases real prompts graded on trajectory,
some judged by the user. Run in a clean scratch dir or worktree. Every new real failure adds a
case before the fix.

## 4. Ablation - does the skill help?
Pick 5+ real prompts. Run each with the skill and with it disabled, fresh session each, same
model. A judge (another agent, blind to which is which) picks the better answer. Also record
tool calls, errors, time. Run identical pairs twice to see the noise. Keep the skill only if
it wins beyond the noise; also try a shorter version.

## 5. Papercut log - `.claude/papercuts.md`
Add to CLAUDE.md: "When a tool, script or skill in this project behaves unexpectedly, append
an entry to `.claude/papercuts.md` and continue."
```markdown
## <date> <skill or script>
Tried: ... | Expected: ... | Actual: ... | Suggested fix: ...
```
Triage: group by skill, fix the root cause, add an eval case, then delete the entry.

## 6. Cost check
Before/after a change, compare on the same task: `/cost` (or session usage), number of turns,
number of tool calls. Report the numbers; one run is an anecdote, three is a trend.
