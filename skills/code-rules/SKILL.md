---
name: code-rules
description: >-
  Golden coding rules independent of language and stack: file length zones (alarm above 100 lines, ceiling 150, split
  before growing the code), splitting by atomic levels, a registry of existing mechanisms to reuse (standardization)
  and zero hard-coded texts and colors. Applies before any work on code: writing or editing a file, a new feature,
  component, screen, modal, filter, table, bug fix, refactor, splitting a large file, planning architecture — even
  when the user does not mention the rules. Also covers questions whether something already exists in the app and
  requests to make a new element work and look like an existing one.
compatibility: "bash and awk (no install; git only for scripts/zones.sh run without arguments). The rules are language-independent."
---

# code-rules — golden coding rules

The rules apply in every language and framework (Kotlin/Compose, TypeScript, Python, Swift, Go, CSS…). Translate an example
written in a specific syntax to the current stack — do not reject a rule with the argument "that describes another stack".

## Three goals
1. **Small, single-responsibility files.** A long file makes the model lose context, multiplies errors and wastes tokens, and
   edits become unpredictable (code drifting). Hence the length zones and atomic splitting.
2. **Zero texts and "magic" values in code.** User-facing text goes through i18n resources, appearance through design tokens —
   one source of truth for each.
3. **Standardization: one mechanism per function.** What already works (table filter, drag and drop, tooltip…) you reuse —
   you do not write it from scratch or make a simplified copy. The app must behave and look consistent.

## Checklist — copy into your answer and tick off
Small fix (1–2 lines): skip steps 1 and 3, steps 2 and 6 remain.
```
- [ ] 1. Registry: does this already exist? (docs/mechanisms.md or the path from CLAUDE.md) → references/standardization.md
- [ ] 2. Measure: bash scripts/zones.sh <files you will touch> → references/limits-and-splitting.md
- [ ] 3. Atomic level of every new or changed file → references/atomic-design.md
- [ ] 4. Plan: what, in which files, why; split (on ALARM or BLOCK) as step 1
- [ ] 5. Code: one change at a time; texts through i18n, styles through tokens → references/i18n-and-tokens.md
- [ ] 6. Check: bash scripts/zones.sh (changed and new files); registry updated
- [ ] 7. Commit: propose
```
Step 6 is a loop: ALARM or BLOCK on a file you wrote goes back to step 2 (split); a reusable mechanism without a registry
entry goes back to step 1 (entry). Do not tick step 6 until both conditions pass. The `references/…` and `scripts/…` paths
are relative to this skill's directory.

## File length zones
| Lines | Zone | What you do |
|---|---|---|
| up to 100 | OK | work normally |
| 101–149 | ALARM | a file you are writing: stop and plan a split into at least two files by responsibility before writing more. An existing file in which you are growing code: the split is step 1 of the plan, new code only after it |
| 150 and more | BLOCK | the file is not created and does not grow; growing such a file starts with a split |

**Documents (`.md`: SKILL.md, `references/`, README, specs) are outside the zones.** You split them by purpose or role, not by
line count (a skill's SKILL.md = what and when, `references/` = how; SKILL.md limit approx. 500 lines) → references/limits-and-splitting.md, "Documents and skills".

- A split in the alarm zone does not need separate approval: put it as step 1 of the plan (no change in behavior). Show a
  concrete list of files (file → responsibility → level) and wait for approval only when the split touches more than 3 other
  files or requires a design decision.
- A small fix in an existing file, without adding features: do not split, report the debt in one sentence. Do not fix code the
  task does not concern.
- Do not cram code under the limit (removing blank lines, merging statements) — it bypasses the limit while the file still does
  too much.

## Rules in brief
- **Modularity:** business logic separate from presentation; one responsibility per file; keep files that change together
  together.
- **Plan before code:** what, in which files, why. For a non-trivial change (usually more than 1 file) wait for approval.
- **Short iterations:** one change at a time; after a working change, propose a commit.
- **No drift:** read the whole file before editing; do not overwrite working code without need; do not refactor things you
  are not touching; do not add features nobody asked for.
- **Security:** type strictly (no `any`, `!!`, `# type: ignore` without justification); secrets outside code and repo;
  validation at system boundaries.
- **i18n and tokens:** every user-facing text is a key in resources (exceptions: glyphs, emoji, numeric templates); every color,
  spacing, font size, radius, shadow and animation duration is a token with a semantic name (`--color-warning`, not
  `--yellow`). This is a gate before typing a literal, not a suggestion. Control test: changing the color scheme of the whole
  app = editing one file.

## Self-improvement
When the user points out a broken rule (or a rule the skill does not cover), end your answer with one proposal: a new or
corrected rule in 1–2 sentences and why. After acceptance, add it to the right file of the skill.
