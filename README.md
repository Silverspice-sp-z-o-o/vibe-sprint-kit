# Vibe Sprint Kit

A sprint workflow, coding rules and a session orchestrator for [Claude Code](https://claude.com/claude-code),
packaged as one plugin.
Built for vibe coding: you describe what you want, Claude writes the code, and the kit keeps the work in a predictable
loop with a test environment, small reviewable changes and controlled releases.

Claude talks to you in your language. The skills are written in English, but you can work in Polish, German, Spanish or
anything else. Polish trigger phrases ("zaczynamy sesję", "checkpoint", "koniec sesji") work out of the box.

## Who it is for

**Good fit:** one person building their own app with a user interface in Claude Code, with a test environment
(or willing to set one up) next to production. The kit adds ceremony on purpose: every change is checked on test
before it ships.

**Poor fit:** teams with their own review and release process, libraries, and small scripts. One marker registry per
project and a "To check" list after every change are more overhead than help there. `code-rules` still works on its
own in any project.

## What's inside

| Skill | What it does | Say |
|---|---|---|
| `code-rules` | Golden coding rules for any language and stack: file length zones (alarm above 100 lines, hard limit 150), splitting by atomic levels, a registry of existing mechanisms to reuse, zero hardcoded texts and colors (i18n keys and design tokens). Applies to every code change, even when you don't mention it. | *(automatic)* |
| `sprint-start` | Starts a work session: reads the project contract `SPRINT.md` (creates it with you if missing), sets up the test environment and go/no-go markers, triages new reports, shows the full backlog and agrees on one sprint goal and a written plan. | "let's start a session", "start sprint" |
| `sprint-checkpoint` | Marks each finished change as `prod-go` or `prod-nogo` in the marker registry, uploads the registry to the test environment and makes a local commit. Use it as often as you like. | "checkpoint", "save state" |
| `end-session` | The only production release: ships `prod-go` changes, pulls `prod-nogo` ones back, bumps the version, runs quality gates, builds, updates docs and changelog, commits, tags, pushes and deploys. | "end session", "/end-session" |
| `orchestrator` | One coordinator session that runs all the others: starts a session per project with a brief, routes your commands, relays their reports, keeps a registry and your standing rules. Works with typed commands or by voice from your phone through an optional file bridge. Never does the work itself. | "you are the coordinator", "hand this to the shop session" |

The skills reference each other: `sprint-start` makes `code-rules` mandatory for every code change, and the
checkpoint and release steps reuse its length audit. `code-rules` also works on its own. `orchestrator` starts work
sessions that use the sprint skills.

## How a session works

```
sprint-start ──► work on TEST ──► checkpoint ──► … ──► end-session ──► PRODUCTION
                 │                    │                    │
                 │ every finished     │ status per change: │ prod-go ships,
                 │ change goes to     │ prod-go / prod-nogo│ prod-nogo stays on test,
                 │ test at once, with │ + local commit     │ commit + tag + push
                 │ a numbered         │                    │
                 │ "To check" list    │                    │
```

1. **Start.** Claude reads `SPRINT.md` in the repo root. On the first run it interviews you (one question at a time)
   and writes the contract: where the backlog lives, how to deploy to test and production, which quality gates to run.
2. **Plan.** You pick one goal for the sprint. Claude writes a plan to `docs/plans/<date>-<topic>.md` and waits for
   your approval before touching code.
3. **Work on test.** Each finished change is deployed to the test environment right away, outlined with a 1px
   marker, and listed in a numbered "To check" list (action → expected result). You answer "ok" or give feedback.
4. **Checkpoint.** Everything "ok" becomes `prod-go`, including hidden changes (logic, formulas, APIs): each has its
   own "To check" item with a way to verify it. Claude commits locally and keeps going with the plan.
5. **End of session.** Only when you say so. Claude shows the release plan and a production preview link (test with
   only the approved changes switched on), then waits for your "yes". `prod-go` changes go to production, markers
   disappear for them, `prod-nogo` changes stay on test (red outline) for the next session. Anything deployed to
   production is committed and pushed (unless your contract says "push: no"). If the post-deploy check fails, Claude
   stops and proposes a way back: switching the element off, or redeploying the previous release.

### Example session

```
you     let's start a session
Claude  (reads SPRINT.md, shows the backlog table) What is the goal of this sprint?
you     #12 date filter on the order list
Claude  (plan in docs/plans/, you approve, Claude codes and deploys to test)
        **1.** Orders → pick a date range → only orders from that range are listed
        **2.** #12b hidden: range end is inclusive → an order from the last day is listed
you     1 ok, 2 ok
Claude  checkpoint: #12 go, #12b go (local commit)
you     end session
Claude  Release plan: 2 in, 0 rolled back. Preview: https://test.example.com/?as-production
        Release this? (yes / no)
you     yes
Claude  (gates, build, commit, tag, push, deploy, verification, summary and backlog table)
```

### Markers (go / no-go)

Every change gets an entry in a marker registry (`markers.json`) and sits behind a feature switch. On the test
environment you see a green (go) or red (no-go) outline around each changed element and a collapsible "Changes · N"
panel listing all unreleased changes. Production never gets the outlines, the panel or the change names: only the
working features you approved. If your project has no UI, statuses live only in the registry.

## Orchestrator: many sessions, one place, also by voice

<p align="center"><img src="skills/orchestrator/assets/orchestrator-flow.svg" alt="Orchestrator flow" width="100%"></p>

You talk to one coordinator session. It starts a Claude Code session for each project, gives it a brief (your words,
the skills to use, hard limits), and relays every report back to you without being asked. With a small file bridge you
can do it by voice from the Claude app on your phone, even though Claude Code itself has no voice mode. Who it is for,
how it works and the voice contract: [skills/orchestrator/README.md](skills/orchestrator/README.md).

### code-rules in one minute

| Lines in a file | Zone | What happens |
|---|---|---|
| up to 100 | OK | work normally |
| 101–149 | ALARM | plan a split before adding more |
| 150+ | BLOCK | the file may not grow; split first |

**Why the limit.** Long files are the main source of code drift: in a long file the model loses context, repeats
mistakes and makes edits you cannot predict. 100 lines is where you start planning a split; 150 is a hard line. The
numbers are fixed on purpose: a limit you can raise whenever it gets in the way stops preventing drift.

Plus: one responsibility per file, logic separate from presentation, reuse what already exists (filter, drag and drop,
tooltip…) instead of writing a second version, every user-facing text as an i18n key, every color, spacing, font size,
radius, shadow and animation time as a semantic design token. Check zones any time:
`bash <code-rules skill dir>/scripts/zones.sh <files>`.

## Install

You need Claude Code, `git`, `bash` and `awk` (macOS, Linux or WSL).

**As a plugin (recommended).** In Claude Code:

```
/plugin marketplace add silverspice-sp-z-o-o/vibe-sprint-kit
/plugin install vibe-sprint-kit@vibe-sprint-kit
```

Restart Claude Code. Skills show up as `vibe-sprint-kit:sprint-start` and so on, but you don't need to type names:
just say "let's start a session" in your project.

**As plain skills.** Copy the five folders into your skills directory (keep them side by side, they link to each other):

```bash
git clone https://github.com/silverspice-sp-z-o-o/vibe-sprint-kit.git
cp -r vibe-sprint-kit/skills/* ~/.claude/skills/
```

## First session

```bash
cd your-project        # any git repo, new or existing
claude
> let's start a session
```

Claude creates `SPRINT.md` with you, then the backlog table, then asks for the sprint goal. If you don't have a test
environment yet, it walks you through setting one up (a subfolder on your server, a separate app build, a separate
service), or you can consciously skip it.

## Tips

- One goal per sprint. Small, checkable steps beat big ones.
- Say "ok" only after you clicked through the test environment. "ok" means ship it at the next release.
- Releases happen only on your explicit command, and Claude asks once more before shipping. Asking "is it on
  production?" or "make a build" is not a release command.
- Mockups (optional): add a **Mockup** section to `SPRINT.md` and the release step keeps a pure-HTML mockup of every
  screen in the repo (generated with Playwright), useful for design tools and reviews. Say "set up the mockup" and
  Claude builds the generator for you.

## License

MIT © 2026 Andrzej Górecki, Silverspice sp. z o.o. · [silverspice.pl](https://silverspice.pl)
