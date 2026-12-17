---
name: sprint-start
description: >
  Sprint start in ANY repo — universal, global. Use when the user writes "let's start a session", "start a new session",
  "session starts", "start sprint", "new sprint", or Polish "zaczynamy sesję", "zaczynamy nową sesję", "sesja startuje",
  "startujemy sesję", "start sprintu", "nowy sprint", or any variant of starting a work session on an app.
  Reads the project contract SPRINT.md (repo root), shows the state (backlog, version, recent changes), triages new
  reports one by one, shows the full backlog table (always, before asking for the goal) and sets the sprint goal. No
  SPRINT.md — creates it from the template. Checks the test environment and the go/nogo marker mechanism (contract
  sections), guides the user through setting them up when missing; shows prod-nogo items waiting from previous sessions;
  lists the sprint working rules: every finished change goes straight to test with a "To check" list and an entry in the
  marker registry.
---

# Sprint — start

Session = **start** (this skill) → work on the **test environment** → **checkpoints** (skill `sprint-checkpoint`:
prod-go / prod-nogo statuses + local commit, as often as needed) → **end of session** (skill `end-session`,
`/end-session`: release to production of `prod-go` items only, withdrawal of `prod-nogo`). Everything project-specific
(paths, report sources, triage rules, backlog format) lives in **`SPRINT.md` in the repo root** — this skill is shared
by all projects and assumes nothing project-specific.

Models: written and tested on Opus / Sonnet; for Haiku the steps are in the checklist, and risky commands are in
`SPRINT.md` as exact commands.

## References (read only when a step needs them)
- `reference/sprint-template.md` — template of the `SPRINT.md` contract (step 1, when it is missing).
- `reference/test-environment.md` — guide to setting up the test environment (step 1b, when the section is missing).
- `reference/markers.md` — go/nogo mechanism: registry, feature switch, outlines, "Changes" panel (step 1c, work).
- `reference/triage.md` — report triage procedure (step 3).
- `reference/backlog-table.md` — backlog table format and sorting (step 5; also used by sprint-checkpoint and end-session).

## Checklist — copy into your reply and tick off

```
- [ ] 1. Contract: SPRINT.md found (or created and approved)
- [ ] 1b. Test environment: section complete (or set up with the user / deliberate "none")
- [ ] 1c. Markers: section complete (or rollout automatically as the first task of the session / deliberate "none")
- [ ] 2. State: backlog, version, recent changes, git, prod-go / prod-nogo items from the registry
- [ ] 3. Reports: collected, filtered, triaged one at a time (or: no sources)
- [ ] 4. Full backlog table + sprint working rules (in THE SAME reply as the goal question, table first)
- [ ] 5. Sprint goal: one-sentence question below the table (verbal, not into the backlog)
- [ ] 6. Goal plan: once the goal is set, plan in `docs/plans/<date>-<topic>.md` for approval, before code
```

**1. Contract.** Find the repo root (`git rev-parse --show-toplevel`) and read `SPRINT.md` in full (it has a table of
contents). No file → propose creating it: read `reference/sprint-template.md`, collect answers in a short interview (one
question at a time; whatever can be read from the repo — read it yourself), show the draft file, save after approval.

**1b. Test environment.** The contract's **Test environment** section must state: where to check (address /
installation method), the exact deploy command with verification, and data rules — or `none (reason)` after a
deliberate decision by the user. Complete → continue. Missing or incomplete → guide the user through setup per
`reference/test-environment.md` (one question at a time), show the draft section, save after approval. Technical work
(deploy script, configuration) becomes the first sprint goal or a backlog entry — the user decides.

**1c. Markers.** The contract's **Markers** section (format: `reference/markers.md`) states the registry, feature
switch, outline, "Changes" panel and the command to deploy the registry to test — or `none (reason)`. **Missing →
rollout is automatically the first task of the session**, without asking "whether" and before the goal the user will
pick: say in one sentence that the mechanism goes in first and you will pursue the sprint goal after it. Show the
mechanism design for this project (per "Rollout in a project" in `reference/markers.md`; whatever can be read from the
repo — read it yourself) for approval before code. By design the mechanism lives only on test: production gets no
outlines, panel, statuses or change names (`reference/markers.md` → Production). `none (reason)` only when the project
has neither an interface nor production and the user has confirmed it.

**2. State.** Run the commands from the contract's **Documents** and **Version** sections (in parallel): backlog, latest
changelog entries, current version, `git log --oneline -5`, current branch and uncommitted changes. Someone else's
uncommitted changes in the repo — report them to the user, do not touch them. Marker registry: list `prod-go` (waiting
for end of session) and `prod-nogo` (waiting on test, from previous sessions) — code, name, view; flag those with
`inProduction: true` (to be withdrawn).

**3. Reports.** The contract's **Reports** section gives the sources (e.g. error panel, issues) and rules. No sources →
step skipped, say so. Sources exist → procedure from `reference/triage.md`: collect, filter out (already in backlog /
fixed), merge related ones, **each report separately** through question dialogs, write to backlog, rewards and marking
handled ones — using the contract's commands (these are low-freedom steps: run them exactly, without changing the
commands).

**4+5. Table and goal — in one reply, table ALWAYS first.** The order is strict: first the full backlog table, below
it the **Sprint working rules** block (3 lines), and at the very end the goal question. **The table never waits for the
goal answer** — the user picks the goal precisely by looking at the table; a goal question without the table in the
same reply is a skill error. If the user already gave the goal in the command, the table is shown anyway (with the goal
in the header).
- **Table:** full backlog per `reference/backlog-table.md` and the contract's columns. The whole list, no shortcuts,
  no "TOP 10", no "I'll show it after you pick a goal"; do not ask "what next".
- **Goal:** one sentence. You may add a short goal recommendation, but below the table, not instead of it. The choice of
  tasks is verbal — do not record it in the backlog.

## Sprint working rules (apply from start to end of session)
0. **Code always per the `code-rules` skill** (part of this kit): before every code change go through its checklist
   (mechanism registry, length zone measurement, atomic level, i18n and design tokens). The sprint guards the workflow,
   `code-rules` guards code quality; the plan from step 6 takes both into account.
1. A change is finished when it works and the contract's fast gates pass (tests, types). It immediately gets an entry in
   the marker registry (`prod-nogo`; `kind` `ui`, or `hidden` with `description`) and sits behind a feature switch
   (`reference/markers.md`). One entry per separately acceptable element (card, section, tile, paragraph), not one for
   the whole container (`reference/markers.md` → Granularity).
   A change of mechanics, formula or logic with no trace in the interface → `hidden` entry with the view it concerns
   (panel).
2. Then **immediately, without asking**, deploy it to test with the command from the **Test environment** section and
   verify the deploy.
3. Right after that, a numbered **"To check"** list with the test address: action → expected result, one item per
   change. In chat, the number in bold at the start of a paragraph (`**18.** action → result`), not a Markdown list:
   chat renumbers a list from 1 sequentially (18, 24 → 18, 19) and the numbers stop matching earlier replies.
   Save the same list in `docs/to-check.md` (overwrite on every deploy) so it survives a break in work.
   **Hidden changes too:** every `hidden` change has its own item: what changed, how to check it, and when it cannot be
   checked, the engine rule sentence to confirm ("NN works as intended"). Not just what is visible in the UI.
4. User feedback → fixes → redeploy → new list (only the items the fix concerned).
   **Unchecked always in full:** in every reply that contains a "To check" list, list ALL items the user has not yet
   confirmed (including from previous deploys), not just the new ones. Remove ticked items only after the user
   confirms; number them so the numbers do not change between replies.
5. Commit only at a checkpoint (local), production only at end of session. "Checkpoint" → `sprint-checkpoint`
   (go/nogo statuses + commit); "end of session" / `/end-session` → `end-session` (release, tag, push).
   **Production = commit + push immediately:** every deployment to production, in `end-session`
   and outside it (e.g. an urgent fix on the user's explicit command), ends in the same turn with a commit and, when
   the contract says "push: yes" (the default), a push, before you report "done". The contract decides: "push: no"
   → no push, and the report warns that production code lives only in local git and proposes a contract fix; a repo
   without a remote → the same warning. Test is not
   production: deploying to test does not require a push.
6. The contract's test data rules (e.g. shared database → additive changes only) are strict; a change the test
   environment cannot safely accept waits for end of session and the user's consent.
7. **"ok" = GO:** "ok" on a "To check" list item means `prod-go` for the element it concerns. An element gets
   `prod-go` when all its items have "ok"; feedback or "ok, but…" → it stays `prod-nogo` and returns to the list after
   the fix. Write the status to the registry immediately and deploy it with the next deploy to test.
   Hidden changes (`hidden`) too: `prod-go` only after "ok" on their own item. Logic that reaches production
   unchecked is the costliest kind of mistake.
8. `prod-nogo` does not disappear from test: it carries over to following sessions with a red outline until a
   checkpoint gives `prod-go`.
   **"Coming soon" teasers only on test:** anything that announces a non-working feature (tile, view, tab, card,
   button) has `comingSoon: true` in the registry, is shown only with the feature switch on, and never goes to
   production (`reference/markers.md`).
9. **Everything ok and no feedback ⇒ checkpoint.** When every item of the current "To check" list has "ok"
   (or "works as intended") and there is no feedback at all — neither on items nor in a separate message — immediately,
   without asking, run `sprint-checkpoint`, and right after it the next step of the approved plan (a checkpoint saves
   progress, it is not a break in the sprint). **End of session (`end-session`) never on your own initiative**: only on
   the user's explicit command ("end of session", `/end-session`). A question about production is not a release
   command. Feedback outside the list goes to the backlog in the same turn, like any feedback from testing.
Contract with `none` in the test section: items 2–4 do not apply; the "what to test" list comes after the release at
end of session.

## When something does not fit the contract
A step failed for a reason `SPRINT.md` does not describe (e.g. changed path, new report source) → at the end propose a
concrete contract fix; save it only after the user approves.

**6. Goal plan (after the goal is set, before code).** Save the plan in `docs/plans/<date>-<topic>.md`: goal and "done"
criterion, files to create or change (with atomic level and zone measurement per `code-rules`), steps, how to check on
test, risks and open questions. In chat give a short summary and the file path (or present the plan in Claude Code plan
mode, if it is on). Code only after the plan is approved; apply plan fixes in the same file.
