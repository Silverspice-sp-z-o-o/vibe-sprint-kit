# Standardization — registry of reusable mechanisms

The app must look and work the same everywhere: **one mechanism per function**. When an agent builds a table filter, row
drag and drop or a tooltip from scratch (especially a simplified copy), the user gets two versions with different behavior,
styles and bugs that later have to be merged. Example: dragging contacts worked differently from dragging processes (no
highlight, text getting selected), because a simplified copy was made instead of using the existing mechanism.
The registry is a list of what already exists, so that further places use the same thing.

## Where the registry lives
By default `docs/mechanisms.md`. If the project's CLAUDE.md points to another path (look for the words "mechanism",
"registry", "component catalog"), that one wins. No registry: create it with the first reusable element (template below)
and add one line with a pointer to it in the project's CLAUDE.md — so that later sessions find it.

## What goes into the registry
Everything that has its own behavior and may be needed in a second place in the app:
- **UI mechanisms:** table filter or search, row drag and drop, object picker, confirmation, tooltip, field errors,
  pagination, sorting;
- **objects and entities:** domain model with canonical operations (factories, validation, codes);
- **systems:** change history, undo and redo, formatting, i18n, export;
- **style patterns:** component CSS classes and the tokens the mechanism uses.

A one-off screen or markup without behavior does not go in. When in doubt: add it — an entry costs one line, a duplicate means
two behaviors to merge.

## Format
Tables grouped by topic. An entry must be enough to use the mechanism without reading its code.

| Mechanism | Where (file + entry point) | Usage (API / example) | Styles / tokens | Used by |
|---|---|---|---|---|

## Before building (checklist step 1)
1. Open the registry and search by function, not only by name ("filter", "search", "drag", "tooltip").
2. Grep the code — the registry may be incomplete: names, CSS classes, event patterns.
3. Found and fits → use it, do not copy and do not "simplify". Almost fits → extend the mechanism (parameter, option) so that
   existing places work unchanged. Works only locally in one place and you need it in a second → move it to a shared place
   (atom or component) and wire up both.
4. Not found → build it as an atom or component in a shared place, if the mechanism is generic.
5. The user says "like in X" → first find and read the implementation in X; that is the model.

## After building (checklist step 6)
In the same turn: new mechanism → new entry; new place of use → add it to "Used by"; API change → fix "Usage".
In the summary, one sentence: what was added to the registry.

## Moving a feature to another place
When a feature disappears from one place and moves to another (e.g. a field from sign-up to Settings), you move its UI
mechanism (look, validation, preview, messages) together with it. If it is not in the registry, you extract it to a shared
place and add it to the registry in the same step, before removing the old usage. Without that the new place gets a
simplified copy (a plain field instead of the ready one), and the old mechanism's code stays dead.

## Duplicates
Two implementations of the same thing: the model is the one the user pointed to or accepted. Merge the other (re-wire usages,
delete the copy) as a separate plan step; if it touches more than 3 files, wait for approval.

## The registry is subject to zones too
Above 100 lines: an index at the top and files per domain (e.g. `docs/mechanisms/tables.md`, `modals.md`, `data.md`); one
line per file in the index. This way the agent reads only the relevant domain.

## Template for a new registry
```markdown
# Mechanisms — registry (one mechanism per function)
Before you build something that resembles an item on this list, use the existing mechanism or move it from the page where it
works — do not write it from scratch. Add a new mechanism or a new place of use in the same turn.

## <Group, e.g. Tables>
| Mechanism | Where | Usage | Styles / tokens | Used by |
|---|---|---|---|---|
```
