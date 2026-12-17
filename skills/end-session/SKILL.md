---
name: end-session
description: >
  End of a sprint session in ANY repo: release to production. Use when the user writes "/end-session", "end session",
  "close the session", "release to production", also Polish "koniec sesji", "kończymy sesję", "zamykamy sesję",
  "wydaj na produkcję". Not on "build" or "make a build" alone: building is not releasing. Following the SPRINT.md contract: turns prod-go items on
  in production (status prod, marker and outline disappear), turns prod-nogo items off and rolls them back from
  production if they were there (on test they stay with red markers for future sessions); bumps the version, runs
  quality gates in a loop, builds, delivers the artifact with notes, freezes code, updates backlog, changelog, session
  log and documentation, commits with tag and push, deploys and verifies, wraps up with a summary and the full backlog
  table. The only place for a production release. Only on the user's explicit command — never on its own, also not
  when everything has "ok" (then sprint-checkpoint) or when the user asks about production.
---

# Sprint — end of session (release)

Flow: `sprint-start` → work on test → checkpoints (`sprint-checkpoint`: go/nogo statuses + commit) → **end of
session** (this skill). Marker mechanism: `../sprint-start/reference/markers.md`. Project details in `SPRINT.md`.
Commands from the contract (build, deploy, push, version) are low freedom: run them exactly. Descriptions — your own
words.

## References
- `../sprint-checkpoint/reference/release-notes.md` — release notes (step 6).
- `../sprint-checkpoint/scripts/length-audit.sh` — length audit (step 4; run it, do not read it).
- `../sprint-start/reference/backlog-table.md` — backlog table (step 11).

## Checklist — copy into your reply and tick off
```
- [ ] 1. Contract read; last checkpoint covers everything (or: checkpoint first)
- [ ] 2. Release plan: goes in (go) / rolled back (nogo in production) / waits (nogo); production preview; user's "yes"
- [ ] 3. Registry: go → prod, inProduction set; version bumped
- [ ] 4. Quality gates green (blocking) / debt registered (non-blocking)
- [ ] 5. Build + artifact verification (or: no build)
- [ ] 6. Artifact + release notes RIGHT AWAY; code freeze
- [ ] 7. Backlog: released removed, new added
- [ ] 8. Documentation matches code and decisions + changelog + session log / memory
- [ ] 8a. Mockup (pure HTML, no JS) generated from the release code on the seed state and added to the commit (or: no Mockup section → skipped)
- [ ] 9. Commit + tag + push / deploy per contract and production verification (mockup in the commit; failed → rollback plan)
- [ ] 9b. Post-deploy actions from the contract (e.g. reports of released entries → "Deployed"; or: none)
- [ ] 10. Registry deployed to test (green outlines disappear, red ones stay)
- [ ] 11. Wrap-up: summary + switches to clean up + full backlog table
```

**1.** Read `SPRINT.md` in full; determine the base (previous release per the **Version** section). Uncommitted session
changes or changes without a registry entry → run a checkpoint first (`sprint-checkpoint`), then come back. Someone
else's changes → do not pull them in, report them.

**2. Release plan** from the registry, three lists: **goes in** (`prod-go` without `comingSoon: true`; "coming soon"
teasers never go to production, `../sprint-start/reference/markers.md`), **rolled back** (`prod-nogo` with
`inProduction: true`), **waits** (`prod-nogo`, never released). Add the **production preview** link (test with only
`prod` and the planned `prod-go` switched on, `../sprint-start/reference/markers.md` → Production preview) so the user
can click through exactly what will ship; project without preview → say so and add a backlog entry to build it.
Then ask **one** question and wait: "Release this: N in, M rolled back? (yes / no)". Put into the same question:
"without switch" entries (migration, data), rolling back an item without switch (revert needed), changes deferred by
the test data rules. No **Markers** section (no mechanism) → a partial release is impossible: the question is "release
everything or nothing?", with a warning if there is `nogo` in the plan. No "yes" → stop; nothing has changed yet.

**3.** Registry: `prod-go` (without `comingSoon`) → `prod` + `inProduction: true` + `released: <date>`; rolled back →
`inProduction: false` (status `prod-nogo` stays). **Do not remove** `prod-nogo` from the registry or from test. Do not
remove feature switches (only on explicit command). Then bump the version with the command from the contract (if any).

**4. Gates — loop.** Run every gate from the contract; blocking gate red → fix → rerun until it passes. A non-blocking
gate only measures: threshold exceeded → backlog entry in step 7 (file from 150 lines, `code-rules` BLOCK zone, always).
Do not refactor now.

**5.** Project without a build → skip steps 5–6. Build and verify with the commands from the contract (> 10 min → in the
background). Failed → fix and rebuild; do not touch documentation before success. Check that the artifact has all items
from step 3 turned on. **The marking mechanism does not go to production** (hard rule): the production artifact must not
contain outlines, the "Changes" panel, their styles and texts, change names and descriptions, or go/nogo statuses — only
real changes and the list of enabled numbers (feature switches). Check with grep over the bundle; any trace of the
mechanism = build error, fix before release (`../sprint-start/reference/markers.md` → Production).

**6.** Once the artifact is verified, **right away** give its path and the release notes (only "goes in" items; rolled
back — only when visible to users). **Freeze** from the successful build to the end: zero code changes and rebuilds;
fixes reported meanwhile → "after end of session" list. Exception: failed build.

**7.** Backlog per the **Documents** section: released (`prod`) removed → changelog (entries completed by a checkpoint
are already in the changelog's `## To release` section: turn it into the release entry); `prod-nogo` stay in the
backlog.

**8. Documentation: unconditional.** The spec and the rest of the documentation must match the code **in production**
and the session's decisions; a decisions file does not replace the spec.
1. `git log` and `git diff --stat` since the base + the user's decisions from the conversation, including ones without
   code.
2. Read every document from the Documents section in the parts concerning the changes; grep for names of removed /
   changed things.
3. Fix discrepancies. Describe `prod-nogo` items as "on test, unreleased" with the backlog code; rolled back ones — as
   rolled back.
4. Changelog (goes in / rolled back), session log, memory. Everything into the release commit, before the tag. No spec
   designated → create one or ask where it should be.

**8a. Mockup: blocking gate when the contract has a Mockup section.** Mockup = **pure HTML without JavaScript**: every screen and dialog of the
app as a static snapshot with styles. A file that draws screens with a script only in the browser is not a mockup: an
agent or pandoc cannot read text from it. The step comes after the session's last code change (after the build; it does
not break the freeze, because the mockup is not code). With a Mockup section you never skip it, even when the session
"didn't touch UI".

**Mockup exists** (the contract has a **Mockup** section with a command) → run the command exactly. The generator uses
the saved **seed state** (filled sample-data state + list of screens in the repo), so it takes minutes, not hours.
1. Exit code ≠ 0 or screens without a snapshot → fix the screen list or the generator and rerun (like a gate in step
   4). No current mockup, no release.
2. `grep -c '<script' <mockup file>` must give 0; otherwise it is not pure HTML → fix the generator.
3. `git status --short` on the mockup and seed state files: changed → `git add` in step 9 (seed state refreshed by the
   generator too). Mockup unchanged → acceptable only when `git diff --stat <base>..HEAD` shows no frontend code
   changes; otherwise an old version was generated, find the cause and fix it.
4. The session added a screen, tab or dialog, and the generator's screen list lacks it → add the entry and regenerate.

**No Mockup section** in the contract → skip step 8a and note "no mockup (not in the contract)" in the wrap-up. Build
one only when the user asks for it ("set up the mockup"); then it stays as the seed state:
1. Generator in the repo (e.g. `bin/mockup.sh` + a script in the frontend tooling): the app on sample data in a
   headless browser (Playwright), a path to every screen and dialog, a snapshot of the visible DOM without scripts,
   hidden elements and `on*` attributes, with field values filled in; styles from the page's stylesheets; graphics (SVG,
   images) moved to CSS as backgrounds, so the content keeps only text. Output: one HTML file with a table of screens.
2. **Seed state**: filled sample-data state (e.g. localStorage after a wizard or login) saved in the repo; subsequent
   runs start from it. The generator detects an outdated seed state and rebuilds it on its own. The screen list (path
   to each) in a separate file.
3. Add a **Mockup** section to `SPRINT.md`: command, output files, seed state, the rule "new screen = new entry in the
   screen list".

**9.** Commit (format and footer from the contract), `git add` specific files, not `-A`; fill placeholders with values
from this release. Tag, push and deploy — with the commands from the contract. **Push follows the contract**
("push: yes" is the default): "push: no" or a repo without a remote → no push, and the wrap-up warns that production
code lives only in local git and proposes a contract fix. After committing, check that it went
in (pitfalls from the **Git** section); the mockup file changed in 8a must be in `git show --stat HEAD`. Missing → add
it (`git commit --amend`) **before** tag and push. After deploying — verification from the contract and presence of the
registry from step 3 in production.
**Verification failed → stop** (skip 9b–10) and report what failed. Propose a way back and do it only after the user's
"yes": (a) the failing element has a feature switch → `prod-nogo`, `inProduction: false`, deploy the registry to
production; (b) no switch, or the cause is unclear → deploy the previous release with the **Rollback** command from the
contract (no such command → say so and propose one). Verify again, then note what happened in the session log and the
wrap-up.

**9b. Post-deploy actions from the contract.** The **Release** (or **Reports**) section of the contract may describe
steps after a successful deploy, e.g. status "Deployed" for reports from the `Reports:` field of released backlog
entries. Go through every entry moved to the changelog in step 7; it has such a field → run the command from the
contract for each id and check the result. In the wrap-up list which reports got the status (or "no reports in
released entries"). A partially released entry (some items `prod-nogo`) does not close a report. Contract without such
steps → skip.

**10. Clean slate on test.** Deploy the registry to test (command from the **Markers** section): released (`prod`) lose
the go status and outline and disappear from the "Changes" panel; only `prod-nogo` (red) remain. Check: with no `nogo`
the panel shows "Changes · 0" in green, and there are no frames on the screens — the new session starts from a clean
slate.

**11. Wrap-up:** **went to production** (by item, with code) · **rolled back from production** · **waiting on test
(nogo)** · reports marked "Deployed" (step 9b) · updated documents (file: what changed) · mockup (file, number of
screens, commit; or "not in the contract") · **switches to clean up**: entries in `prod` whose `released`
date is older than the third most recent release, as a list with codes and one proposal ("clean up markers" removes
their switches and entries; the user decides) · full backlog table. No "To check" list (checked on test);
exception: `none` in the **Test environment** section → a "what to test" list after release. Do not ask "what next".

## Self-improvement
A step failed for a reason the contract does not describe → propose a concrete rule for `SPRINT.md`; add it after
approval. The next release already follows it.
