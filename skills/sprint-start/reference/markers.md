# Go/nogo markers — mechanism (sprint-start, sprint-checkpoint, end-session)

Goal: only what the user has given the green light reaches production, and test shows readiness at a glance.
Rolled out once per project (first sprint task or a backlog entry), described in the **Markers** section of `SPRINT.md`.

## Statuses
| Status | Who sets it | Test | Production |
|---|---|---|---|
| `prod-nogo` | default for a new entry; checkpoint | works, red 1px outline | off (and if it was there → withdrawn at end of session) |
| `prod-go` | checkpoint (user's decision) | works, green 1px outline | still off, end of session turns it on |
| `prod` | only `end-session` | works, no outline | works |

`prod-nogo` never disappears from test: it carries over to following sessions and sprints with a red outline until a
checkpoint gives `prod-go`.

## Registry — `markers.json` (path in the contract)
```json
{ "items": [
  { "code": "#41", "name": "Date filter", "view": "order-list", "kind": "ui",
    "status": "prod-go", "inProduction": false, "since": "2026-11-18" },
  { "code": "#42", "name": "Discount computed from net", "view": "cart", "kind": "hidden",
    "description": "Discount from net instead of gross; rounded to the cent", "status": "prod-nogo",
    "inProduction": false, "since": "2026-11-18" }
] }
```
- `code` — number from the backlog (several entries per code: `#42a`, `#42b`). `view` — identifier of the view or
  dialog.
- `kind`: `ui` (visible in the interface → outline) | `hidden` (mechanics, formula, logic, API, validation → panel
  below).
- `inProduction` — whether the element works in production today (set only by `end-session`).
- `comingSoon` (strict) — `true` on an element that announces something that does not work yet. Applies to
  **everything**: tiles, views, tabs, cards, buttons and "Coming soon" sections (teasers for integrations, features,
  panels). Such an element **never goes to production**: end of session does not release it even with `prod-go`; it
  stays on test (`prod-go` status only means "look approved"). The code shows it only with the feature switch on, so
  production has no trace of it. When the feature starts working, the working element gets its own entry without
  `comingSoon`, and the teaser is removed from the code. A teaser does not replace a feature: users in production see
  only what works.
- The entry is created **at the moment the change is written**, with status `prod-nogo`. A change without an entry is
  not part of the sprint.
- **Granularity:** a separate entry and a separate outline for every element that can be accepted or rejected on its
  own: card, section, tile, button, descriptive paragraph, list item with its own content. Never one outline on a
  container with several such elements. A container (e.g. a new view replacing the old one) gets an entry only for the
  fact of replacement and for what is its own content (header); the elements inside have their own codes (`#42a`,
  `#42b`…) and their own feature switches. "To check" list: one item per element, with its code, so that "ok" hits one
  entry.

## Production: real changes only (strict)
The whole marking mechanism exists **only on test**. Production does not get: outlines, the "Changes" panel, their
styles and texts, marker attributes in HTML, change names and descriptions, or go/nogo statuses. Production gets the
working changes and only the list of codes of enabled elements (status `prod`), because the feature switches read it.
- Build: the full registry only in the test build (and in automated tests); the production build inserts the list
  `{code, status: prod}`. Code for the panel and outlines, their styles and texts in a separate chunk loaded
  conditionally on a build-time constant (e.g. Vite: `import.meta.env.VITE_X` with dot notation — bracket notation is
  not replaced), so the bundler strips it from the production bundle.
- Element markers (`data-…`) are set in code by a helper that does nothing in production — not in HTML templates.
- Server: production receives a filtered registry (only the codes of enabled elements).
- Verification at end of session: the production artifact has no panel classes or texts, no change names and no
  `prod-go` / `prod-nogo` statuses (grep the bundle).

## Feature switch in code
`enabled(code)` = test environment → always `true`, except in production preview (below); production →
`status == "prod"`.
- New element: entirely behind the switch. Change to an existing one: old and new path side by side, chosen by the
  switch.
- The switch stays in the code after `prod` too, because it allows later withdrawal. Remove switches only on the
  user's explicit command ("clean up markers"); an element without a switch can only be withdrawn by reverting code.
  The end-of-session wrap-up lists switches older than three releases as cleanup candidates.
- Production reads its own copy of the registry from the last end of session; test has its own, refreshed at every
  checkpoint.
- Cannot be switched off: schema migrations, data changes, external effects. Such an entry has the note "without
  switch" in `description`; withdrawing it requires consent and a separate reverting change.

## Production preview (test only)
Test normally switches everything on, so nobody sees the exact combination that will ship. Preview mode on test
(e.g. `?as-production` in the address, remembered for the browser tab) makes `enabled(code)` return `true` only for
`prod` and for `prod-go` without `comingSoon`, everything else off. The "Changes" panel stays and shows a "Production
preview" badge so the mode cannot be mistaken for normal test. End of session links to it before asking for the
release "yes". Server-side switches read the same flag from a request header or cookie set by the preview.

## Outlines (test only)
A `kind: ui` element is tagged in code with its entry code. Color from the registry: `prod-go` green, `prod-nogo` red,
`prod` none. 1px and **no layout change**. Colors as theme tokens (`code-rules`: zero hard-coded colors).
- Web: attribute `data-marker="#41"` + `outline: 1px solid var(--marker-go|nogo)`; `outline-offset: -1px`.
- Android Compose: `Modifier.marker("#41")` drawing via `drawWithContent` (not `border`, because it changes size).
- Production: the helper returns the element unchanged; the outline code does not run at all.

## "Changes" panel (test only)
One collapsible panel (by default a "Changes · N" bar), visible in every view and above every dialog (dialog, modal,
sheet, full-screen wizard) of the test version. It is the single place that shows everything that happened in the
sprint and the status of each change.
- List: **all unreleased entries** of the registry (`prod-go` / `prod-nogo`), visible ones first (`kind: ui`) as bare
  items (status badge, code as a label, name, no description), then below a divider and a small "Hidden" caption the
  `kind: hidden` entries with `description`. Status badge in color (go green / nogo red). Empty part → "No visible
  changes" / "No hidden changes".
- **Code as a label:** the backlog number (`#42`, `#42a`) is a clickable label; clicking copies it to the clipboard and
  briefly shows "✓", so the user can quickly refer to the item in chat.
- Panel outline color: nothing red on the list (also when empty) → green, some green and some red → yellow, only
  `prod-nogo` → red. The panel is not in the registry and never reaches production (disabled by the test environment
  condition, not by status).
- Rolled out once, as a shared component of the app frame (`code-rules` mechanism registry), not copied into every
  screen. Texts through the project's translation system.

## Section in `SPRINT.md`
```markdown
## Markers
- Registry: `<path>/markers.json` · feature switch: `<file / function>` · outline: `<helper>` · panel: `<component>`
- Deploy registry to test (exact): `<command>` → verification: `<command / result>`
- Production reads the registry from: `<path in artifact>` (packaged at end of session)
- Production preview on test: `<address with ?as-production>` | not yet (backlog entry)
```
Or `none (reason)`, e.g. a project without an interface and production. Then statuses live only in the registry, and
end of session releases everything or nothing (asks the user).

## Rollout in a project (one question at a time)
1. Project type and registry location (read from the repo). 2. How the code tells test from production (variable,
build variant, path). 3. Feature switch (with production preview), outline helper, panel in the view and dialog frame. 4. Command to deploy the
registry to test. 5. Draft section → save after approval. Elements already in production without a switch: a `prod`
entry only when the user wants to be able to withdraw them (then we add the switch during the sprint).
