# Backlog table — format (sprint-start step 5, end-session wrap-up)

Columns and priority labels are given by `SPRINT.md` (section **Wrap-up** / **Reports**). Defaults, when the contract
says nothing:

| Sev. | Prio | Code | Description | Type | Recommendation |
|---|---|---|---|---|---|

- **Sev.** — 💣 C (critical) / ⚪ N (non-critical) — 💣, not 🔴, so it is not confused with weight.
- **Prio** — weight: 🔴 heavy / 🟠 medium / 🟢 light.
- **Type** — B bug / F feature / I improvement.
- **Recommendation** — one-sentence justification (blocks others, quick fix, waiting for a decision, regression risk…).

Sorting: critical first, then non-critical; within a block weight heavy → medium → light; within a weight bugs →
features → improvements. "Before production" items (if the contract distinguishes them) — separately at the bottom.

Always **the whole list** from the backlog, no "TOP 10" shortcut. Backlog without codes and weights (e.g. descriptive
entries) → columns per the contract, and mark missing assessments "?" instead of guessing.

Header above the table:
```
## Project status — [date]
Version: [from the contract or "no versioning"] · Sprint goal: [one sentence, if set]
New from triage: [codes accepted in this session]
```
