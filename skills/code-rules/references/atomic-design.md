# Atomic design — where new code should go

Levels are **roles in assembling the app**, not technical layers. This way a small element can be composed into a bigger one
and reused, and a change at one level does not spill into the others.

## Levels (from smallest)
| Level | What it is | Examples | Knows |
|---|---|---|---|
| Atom | smallest element with one role, unaware of its surroundings | field, button, amount formatting, "+ add", tooltip | only tokens and i18n |
| Component | a few atoms and one behavior | table search (field + filter + highlight), editable row with "×" | atoms |
| Section | a screen block composing components for one purpose | CONTACTS section in a modal, table with a filter bar | components and atoms; gets data from above |
| Screen / modal | frame, composition of sections, wiring of state and events | Supplier modal, Products view | sections and below |
| Logic | rules, calculations, saving, API — no UI | margin calculation, validation, saving | only other logic |

**Dependencies only downward:** screen → section → component → atom. UI may call logic, logic does not know the UI. An atom
does not import a component, a component does not know the screen, sections do not import each other (what is shared moves
one level down).

## Three questions before writing a file (in this order)
1. **Does it already exist?** Registry and grep (`standardization.md`). It does — use it. Almost — extend the existing one, do
   not copy.
2. **What level is it?** Name it in the plan ("file X — atom", "file Y — section"). If a file does two levels at once, those
   are two files. Calculations, filtering and validation do not live in view code.
3. **Will it be useful in a second place?** Generic mechanism (filter, picker, drag and drop, tooltip) → atom or component in
   a shared place and a registry entry. Specific to one screen → stays in the section, still separated from logic.

## Mapping to the stack
If the project already has a convention (CLAUDE.md, existing folders), stick to it. By default:
- **Web (JS/TS/React):** `atoms/` (shared), a folder per screen or modal (`modals/<modal>/`: screen file, `section-*.js`,
  events), `model/` (logic without DOM).
- **Android Compose:** atom and component are small `@Composable`s without domain state; section and `Screen` compose them;
  state and logic in a ViewModel or a separate file, not in the composable.
- **SwiftUI:** small `View`s; ViewModel or Store outside the view.
- **Backend (Python, PHP, Go):** thin handler → service (logic) → repository or client (I/O); "atoms" are pure helper
  functions.

Example of a project convention (web app without a framework): modal = folder `js/modals/<modal>/` — modal file (frame, list of
sections, event wiring), `section-*.js` (section content), atom and row files, logic without DOM separately (saving,
validation); shared building blocks in `js/atoms/`, described in `docs/mechanisms.md`.

## Check after the change (checklist step 6)
For every new or changed file: does the level match the role? Do imports go downward? Is logic outside view code? Is what was
built as reusable in a shared place and does it have a registry entry?

## Common mistakes
- An atom that knows its parent (import from a modal, reference to a specific screen).
- A quick simplified copy of an atom instead of using the existing one.
- A filter, counter or validation inside a view or `@Composable`.
- A catch-all `utils.js` or splitting by technical layer (`handlers.js`, `render.js` for all screens at once). Keep files that
  change together together — a folder per screen.
