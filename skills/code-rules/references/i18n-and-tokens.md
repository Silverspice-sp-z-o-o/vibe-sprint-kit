# i18n and style tokens — zero texts and "magic" values in code

Both rules protect against the same thing: content and appearance scattered across components. Text pasted into code cannot be
translated or fixed in one place; a color typed forty times turns a theme change into a search through components.
The solution is the same — **one source of truth**: a dictionary for texts, a set of design tokens for appearance.

## i18n — every user-facing text through resources
- Every text the user will see (word, sentence, label, `placeholder`, tooltip, `contentDescription`, error message) goes
  through i18n resources — e.g. `strings.xml` + `stringResource`, `i18n.t(...)`, dictionaries — depending on the stack. It is
  never typed into code.
- Exception: pure glyphs and symbols (`›`, `✓`, `∅`, `·`), emoji and numeric templates (`"${rows}×${cols}"`, `"$d"`) — these
  are not content to translate.
- New text → immediately a key in resources. In multilingual projects a complete set of languages is a gate before production
  (e.g. Android: PL `values/` + EN `values-en/`).
- Gate before typing a literal (`Text("…")`, `placeholder="…"`): ask "will the user see this?". If yes, key first, then code.
  The gate is not a suggestion — a literal that slipped into code later costs a search through the whole app.

## Style tokens — every appearance value from one set
- Every color, spacing, font size, radius, shadow and animation duration comes from **one central set of design tokens** and
  is never hard-coded in a component.
- The implementation depends on the stack, the rule does not: web → CSS variables in `:root` (or a Tailwind / SCSS theme);
  Compose → `MaterialTheme` or your own `Theme.kt`; SwiftUI → asset catalog + `Color.name`.
- **Control test:** "I want to change the color scheme of the whole app" must mean editing one token file. If it requires
  searching through components, the tokens are in the wrong place. The same test for dark mode and changing UI density.
- **Semantic, not literal** names: `--color-warning`, not `--yellow`; `--section-spacing`, not `--16px`. A literal name blocks
  a theme change (what do you do when the warning should be orange and `--yellow` sits in 30 places?).
- One global stylesheet is not tokens yet. A file with 40 pasted `#c00020` breaks the rule just like styles scattered across
  components — it just hurts less when searching.
- Exception: values with no semantic meaning and no chance of repeating (`flex: 1`, `z-index: 1` in an isolated context,
  `border: 0`).
- Gate before typing a color or spacing in a component: add a token, then use it. This also applies to a one-off style fix.
- Tokens are subject to the length zones too: when the set grows past 100 lines, split it by domain (colors, spacing,
  typography) — "one source of truth" is one folder, and changing the color scheme still touches one file.
