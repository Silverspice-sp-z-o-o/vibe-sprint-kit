---
name: sprint-checkpoint
description: >
  Sprint checkpoint in ANY repo: universal, global, lightweight. Use when the user writes "checkpoint", "mark",
  "save state", also Polish "zrób checkpoint", "oznacz", "zapisz stan" (a mid-session signal, can repeat any number of
  times), AND automatically when every item on the "To check" list has "ok" and there are no remarks (sprint-start
  rule 9). Following the SPRINT.md contract (repo root), it marks sprint items with status prod-go / prod-nogo in the
  marker registry (green / red 1px outlines and the "Changes" panel on test), deploys the registry to test and commits
  the changes locally. NOTHING more: no version, gates, build, documentation, push or production. Releasing to
  production is done only by the end-session skill ("/end-session", "end session", "koniec sesji").
---

# Sprint — checkpoint (markers + commit)

Session flow: `sprint-start` → work on test → **checkpoints** (this skill, as many times as you like) → `end-session`
(release). A checkpoint only assesses readiness and saves progress. Marker mechanism:
`../sprint-start/reference/markers.md`. Project paths and commands: `SPRINT.md` (sections **Markers**, **Test
environment**, **Git**). Run commands from the contract exactly.

## Checklist — copy into your reply and tick off
```
- [ ] 1. Contract read; everything from the session is already on test
- [ ] 2. List of items with proposed status (hidden too: GO only with "ok") → user decision
- [ ] 3. Registry saved and deployed to test; backlog entries fully prod-go moved to "To release"
- [ ] 4. Local commit (no tag, no push)
- [ ] 5. Short summary + full backlog table
```

**1.** Read `SPRINT.md`: sections Markers, Test environment, Git. A code change the user has not seen on test → deploy
it first and give a "To check" list (rules in `../sprint-start/SKILL.md`). Someone else's uncommitted changes → do not
pull them in, report them. No **Markers** section → save the statuses in the registry anyway (`markers.json` in the
root), say in one sentence that outlines and the panel do not exist yet, and propose implementing the mechanism as a
sprint task.

**2. List for decision.** A table of all registry entries with status `prod-go` / `prod-nogo` plus session changes
without an entry (add them: `kind` `ui` or `hidden`, `description` for hidden ones):

| Code | Item | View | Kind | Now | Proposed |
|---|---|---|---|---|---|

Proposal: item confirmed by the user from the "To check" list → `prod-go` (the "ok" = GO rule from
`../sprint-start/SKILL.md`, rule 7: such items already have `prod-go` in the registry and need no repeat approval);
unconfirmed, with remarks, or new → `prod-nogo`. **Invisible changes (`kind: hidden`) follow the same rule:** `prod-go`
only when their own "To check" item (how to check it, or the rule sentence to confirm) has "ok". A hidden change
without "ok" → `prod-nogo`, and the summary names it with one question ("#42 discount from net: ok to release?"); the
same applies to `hidden` from earlier sessions. Other `prod-nogo` entries from earlier sessions
stay `nogo`, unless the user confirmed them in this one.
A change "without switch" (migration, data) → separate row with a warning. Below the table, one question: "Confirm or
change?" The user can also mark as `prod-nogo` an item already released (`prod`) — then `inProduction: true`, and end of
session will roll it back. Item released without switch → say that rolling it back requires a revert, and add a task to
the backlog.

**3.** Save the statuses in the registry (`status`; do not change `inProduction`). Deploy the registry to test with the
command from the **Markers** section and check the verification result.
**Backlog: the checkpoint closes the sprint for approved changes.** A backlog entry whose registry items all have
`prod-go` leaves the backlog in the same checkpoint; its description (code, what went in, the reports field) goes to the
`## To release` section at the top of the changelog (end of session turns it into the release entry). An entry with at
least one `prod-nogo` stays in the backlog with a note saying which items are already GO. The backlog table in step 5
does not show completed ones.

**4. Local commit**: `git add` specific files (session code + registry), not `-A`; format and footer from the **Git**
section, subject `checkpoint: <go codes> go, <nogo codes> nogo`. **No** version bump, tag, push, production build,
changelog release entry or documentation (the "To release" section from step 3 is not a release). Pitfalls from the Git
section (e.g. staged verification) apply.
Exception: a commit with code that is already running in production (deployed outside `end-session`) — push it right
away, rule 5 of `../sprint-start/SKILL.md`. The checkpoint itself deploys nothing to production.

**5. Summary** (short): `go:` codes and names · `nogo:` codes and names · to roll back from production at end of session
· commit hash · **sprint goal status**: plan fully done, or "checkpoint mid-sprint" with the list of plan steps and codes
still remaining.
**A checkpoint does not stop the sprint.** The approved plan still has steps → in the same turn, right after the
summary, take the next plan step (work, test, "To check" list), without asking "shall we continue" and without waiting
for a signal. Stop only when the plan is finished, the user explicitly says to wait, or the next step needs their
decision. Do not delete a "To check" list with unconfirmed items — it stays for the next deploys.
Below the summary **always the full backlog table** per `../sprint-start/reference/backlog-table.md` and the columns
from the contract: the whole list, no abbreviations. No "what next" question.

## Self-improvement
A step failed for a reason the contract does not describe → propose a concrete rule for `SPRINT.md`; add it after
approval.
