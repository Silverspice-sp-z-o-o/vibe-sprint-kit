# Report triage — procedure (sprint-start, step 3)

Sources, filters, severity and weight definitions, code format, rewards and marking handled reports are given by
`SPRINT.md` (section **Reports**). Here — the flow shared by all projects.

## 1. Collect
Run the contract's source commands. From each report extract: identifier (for marking handled), author, date,
version / device, content, attachment.

## 2. Filter out (they do not go to question dialogs)
- **Already in backlog** (same issue). New details (another device, path, screenshot, confirmation) → add to the
  existing entry, no new code; consider a reward for a valuable confirmation (if the contract provides rewards).
- **Fixed or outdated** (changelog, live code, older version) → straight to marking as handled.
  Unsure — check in the code, do not guess.

## 3. Merge related ones
Same issue (same feature / screen / mechanism) = one triage entry; keep **all** identifiers and **all** authors. Only
topically adjacent = separate entries.

## 4. Question dialogs — one report at a time
Each `AskUserQuestion` call concerns exactly one report; move to the next only after saving.
- **Dialog 1 — do we take it on?** First your own precise explanation: what it concerns, what it means, what impact
  it has (check in the code). Options: YES · NO · OTHER. NO → entry removed, no reward. OTHER → talk it through first: a
  `brainstorming` skill if one is installed (e.g. from the superpowers plugin), otherwise a short dialog — 2–3 questions
  about the goal and scope, then a proposal in one sentence for the user to accept — then Dialog 2.
- **Dialog 2 — classification** (two questions at once, about the same report): severity per the contract's
  definition (with my assessment and justification) and weight (with my assessment).

## 5. Save
Assign a code per the contract's format, add to the backlog in the right section. A bug in a finished feature = **new
entry with a new code**, not reactivation of the old one — the backlog holds only what is ahead of us; done items go to
the changelog. Rewards (if the contract provides them) — with the contract's command, with the contract's exceptions.

## 6. Cleanup
When the whole list is processed: mark **all** reports as handled (accepted, rejected, filtered out) with the
contract's command and clear the temporary triage file. The source must end up empty.
