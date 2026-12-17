# SPRINT.md contract template

File in the repo root, read by `sprint-start`, `sprint-checkpoint` (go/nogo statuses + commit) and `end-session`
(release). It holds EVERYTHING project-specific; the skills are shared. Write risky commands (build, deployment, push,
rewards, payments) as **exact commands** — the skill runs them unchanged (low freedom). Goal descriptions (e.g. "what to
test") can be loose (high freedom).
File > 100 lines → start with a table of contents. Write skill script paths (e.g. `<sprint-checkpoint skill dir>`) as
full paths: Claude Code gives the skill's base directory when it loads the skill.

```markdown
# SPRINT — <project name>

Contents: Documents · Version · Reports · Test environment · Markers · Quality gates · Build and artifact · Mockup ·
Release · Git · Wrap-up · Rules

## Documents
- Backlog: `<path>` — format: <codes/sections or descriptive entries> · done: <removed from backlog → changelog>
- Changelog: `<path>` — entry at end of session: `<header template>`
- Spec: `<path/directory>` — updated at every end of session (end-session, step 8)
- Session log: `<path>` (optional) · Release memory: `<path>` (optional)

## Version
- No versioning | file `<path>` + bump command (exact) + scheme (e.g. versionCode = 5000 + index)
- Previous release (audit baseline): <last commit changing the version file | tag `release-*`>

## Reports
- Sources: none | exact commands (panel, issues…) · secrets: `source <file>` — never print the values
- Severity: definition of C (critical) / N (non-critical) for the project · Weights: H / M / L (heavy / medium / light)
  · Code: `<format>`
- Rewards: none | command + exceptions · Marking handled: command · Temporary triage file: `<path>`

## Test environment
(format and guide: `reference/test-environment.md`)
- Where to check: <address / installation method> · labeling: <how to tell it from production>
- Deploy (exact): `<command>` → verification: `<command / result>` · Data: <separate | shared> + rules
- or: none (<reason>, <date>)

## Markers
(format and rollout: `reference/markers.md`)
- Registry: `<path>/markers.json` · feature switch: `<file / function>` · outline: `<helper>` · panel: `<component>`
- Deploy registry to test (exact): `<command>` → verification: `<command / result>`
- Production reads the registry from: `<path in artifact>`
- Production preview on test: `<address with ?as-production>` | not yet
- or: none (<reason>, <date>)

## Quality gates
| Gate | Command (exact) | Blocking? |
|---|---|---|
| Tests | `<command>` | yes |
| Zero hard-coded texts (i18n) | `<grep for the stack>` | yes |
| File length (code-rules) | `bash <sprint-checkpoint skill dir>/scripts/length-audit.sh <baseline> '<globs, space-separated, e.g. *.js *.css>' 100 150` | no — any file of 150+ lines (BLOCK) or ≥ 20% in the alarm zone (101–149) → backlog entry |

## Build and artifact
- No build | command (exact), requirements (e.g. free RAM), verification, where to copy the artifact

## Mockup
- [Optional. Command generating the current HTML mockup and the output path (input for design tools); with this section the mockup is regenerated at every end of session. Without it: no mockup.]

## Release
- Release notes: none | where, character limit, style · Deployment at end of session: none | command (exact)
- Rollback (exact): `<command deploying the previous release, e.g. by tag>` | none (reason)
- Code freeze after a successful build: yes | not applicable

## Git
- Branch: `<main | feature branches>` · Commit: language, format, footer · Checkpoint: local commit without tag or push · End of session: commit + push: yes (default; every deployment to production, also outside end of session, pushed immediately) | no (production code stays only in local git — not recommended), tag yes | no
- Pitfalls: (e.g. network or synced drive — `git diff --cached --stat` before committing)

## Wrap-up
- What to show at end of session: released / withdrawn / waiting (nogo) + backlog table (columns, if other than
  default). "To check" lists come during the sprint after every deploy to test; with test `none` — the list after
  release.

## Project rules
- Links to CLAUDE.md / standards (without copying content)
```
