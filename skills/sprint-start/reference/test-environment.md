# Guide: the project's test environment (sprint-start step 1b)

Goal: every finished sprint change goes straight to where the user can check it, before end of session (`end-session`)
releases it to production. The guide ends with a **Test environment** section in `SPRINT.md` (format at the bottom) and
a list of technical work.

## Flow — one question at a time
1. **Project type** — read it from the repo (build, deploy, manifests), confirm in one sentence. Variants below.
2. **Where to check** — propose the typical variant for the type (with a recommendation) and ask for the address / name.
3. **Data** — separate from or shared with production. Name the risks of shared data (below) and propose rules.
4. **Permissions** — does the deploy write to places already approved (e.g. paths from CLAUDE.md). New places →
   approval.
5. **Labeling** — how the user tells test from production at a glance (caption, app name, icon).
6. **Command** — exact deploy and verification command; usually the same script as production with a parameter.
7. **Draft section** — show it, save after approval; technical work: first sprint goal or a backlog entry.
The user does not want it or it is not possible → write `none (reason)`; come back to it when the reason goes away.

## Variants by project type
| Type | Test (recommendation) | Notes |
|---|---|---|
| Website / PWA on hosting | subdirectory `…/<app>/test/` or subdomain | subdirectory: no DNS; subdomain: full separation by host |
| Cloud service (Railway, Fly, Render…) | separate environment / service with its own address | secrets separate; scheduled jobs only in production |
| Mobile app | `test`/`debug` variant with a different app id (installs side by side) | delivery: APK file, internal testing track, test distribution; test backend or shared one with rules |
| Library / CLI / scripts | install from a branch or local path in the user's environment | `none` + list after release is often enough |
| Documents, content | preview (preview page, file to review) | "deploy" = generating the preview |

## Shared data risks (test and production on one database / one service account)
- **Schema changes** from unfinished work take effect in production immediately. Rule: only additive changes on test
  (new table, new column with a default value); removing / renaming or changing type — only at a checkpoint, with
  consent. Best: a guard in the deploy script that stops on such a change.
- **Code working on the whole dataset** (scheduled jobs, billing, mass mailings) — only from production.
- **External effects**: e-mails, payments, notifications to real people. Test does not make real payments.
- **Accounts**: an account created on test is a production account; test on an account that is safe to touch.

## Pitfalls: test on the same domain as production (subdirectory)
- A production deploy with `rsync --delete` (or similar) will delete the test directory → exclusion in the production
  script.
- The production service worker covers the test subdirectory → make it skip it; separate cache names.
- `localStorage` / IndexedDB are shared per domain → prefix the test keys (production unchanged).
- Production cookies with a broader path also reach test → different cookie name on test.
- PWA manifest: relative `start_url` / `scope`, so test installs as a separate app.
- Search engines: `X-Robots-Tag: noindex` header on test.

## Section format in `SPRINT.md`
```markdown
## Test environment
- Where to check: <address / installation method> · labeling: <how to tell it from production>
- Deploy (exact): `<command>` → verification: `<command / expected result>`
- Data: <separate | shared with production> · rules: <e.g. additive changes only; scheduled jobs production only>
- Test account: <e.g. the owner's company account> · write permissions: <paths / "same as production">
```
Or: `## Test environment` + `none (<reason>, <date>)`.
