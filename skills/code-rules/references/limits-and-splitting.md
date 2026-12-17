# Length limits and splitting files

Zones: **OK** up to 100 lines · **ALARM** 101–149 · **BLOCK** 150 and more. They apply to every language and every kind of code
file (code, CSS, HTML, tests, scripts, seed data, translation dictionaries). Skipped: generated files, vendor, lockfiles,
minified, binary, and Markdown documents (`.md`) — those you split by role (section "Documents and skills" below).

## Why zones instead of a single wall
A long file is the main source of code drifting: the model loses context, multiplies errors and wastes tokens, and edits are
unpredictable. A hard wall at 100 leads to cramming code or to ignoring the "rule of thumb". The alarm at 100 gives a moment
for a thought-out split, and the ceiling at 150 makes sure the alarm does not become a permanent state.

## Measuring
`bash scripts/zones.sh file1 file2 …` — before work for the files you intend to change; after work for changed and new files
(without arguments, in a git repo, it does this itself). Counts all lines, including blank lines and comments. Returns
OK / ALARM / BLOCK per file.

## A file you are writing has passed 100 lines
Stop before you write the next chunk. Plan a split into at least two files by responsibility (not "part 1 / part 2"): what
goes into the new file and what atomic level each of them has. Only then continue writing. The split is cheapest now, while
the file is one coherent whole and nothing depends on it yet.

## An existing file in the 100–149 zone in which you are to grow code
The split is step 1 of your plan — new code only after it:
1. List the responsibilities in the file (e.g. data → logic → view → events).
2. Extract them without changing behavior: move whole functions, do not rewrite; keep export names, fix imports.
3. Check before and after (project tests or running the app). If there are no tests, say so in one sentence in the plan.
4. Add the new feature in whichever of the new files it belongs to.

Separate approval of the split only when it touches more than 3 other files (imports) or requires a design decision
(e.g. it is unclear where shared logic should live). Then show the concrete structure: file → responsibility → atomic level,
not just the line count.

## An existing file of 150 lines or more
It is not created and does not grow. Small fix (a few lines, no new features): fix it locally and report the debt in one
sentence (file, line count). Growing it (new feature, new block) starts with a split, as above. Do not fix a file you are not
touching — you do not refactor things the task does not concern.

## How to split
By responsibility and atomic levels (`atomic-design.md`), not by line count.
- Good split: the file name says what it does, without "and"; the file changes for one reason; imports go downward.
- Bad split: `part2.js`, a catch-all `utils.js`, cutting in the middle of a function, a copy of code in both files.
- Do not cram: removing blank lines, cutting comments and merging statements into one line bypasses the limit but does not
  remove the cause (the file still does too much).

## Documents and skills (outside the zones)
A document is read by a human or a model as a whole; zones protect code edits, not reading. Line count in Markdown says nothing
(the same content in shorter lines gives a different zone), so you do not measure `.md` and do not trim it to a threshold.
- **SKILL.md** is an instruction loaded in full every time the skill runs. Whatever you move out of it, the model will read
  only when it decides it has to: a mandatory rule moved out "because the file is long" stops working. Limit: approx. 500 lines
  of content.
- **Split by purpose or role**: SKILL.md = what and when (fixed rules, order of stages, decisions, where to find details);
  `references/<topic>.md` = how (commands, flags, file formats, variants), one topic per file. A rule that must not be skipped
  stays in SKILL.md, even as one sentence with a pointer.
- Split when a fragment serves one stage or one topic and clutters the decisions; do not split when the only reason is length.
- When splitting: no duplicates (the same rule in two places will diverge), a pointer from SKILL.md to every new file.

## Split examples
- Web, modal: `supplier-modal.js` (frame, list of sections) → `contacts-section.js` (section content) → `atoms/contact-row.js`
  (row) + `save.js` (logic without DOM) + `events.js` (event wiring).
- Compose: `TasksScreen.kt` (screen, state binding) → `TaskList.kt` (component) → `TaskRow.kt`, `SearchField.kt` (atoms)
  + `TasksFilter.kt` (logic without UI).
- CSS: `app.css` → `base.css`, `layout.css`, `tables.css`, `forms.css`; tokens: `colors.css`, `spacing.css`, `typography.css`.
- Data and translations: `data.js` → `seed/products.js`, `seed/suppliers.js`; dictionaries per domain.
