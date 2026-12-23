---
name: code-review
description: "Code review discipline, review brief authoring, and bounded re-review convergence across harnesses. Use when reviewing a diff/PR, briefing another model to review changes, or deciding whether a review finding blocks merge."
---

# Code Review & Convergence

Keep reviews anchored to real defects, real scope, and a hard stop.

## Scope Lock

- Review only the diff (`base..head`) and regressions it introduces.
- Leave unrelated pre-existing code out of the blocking list; record it separately as a note or follow-up issue.

## Severity & Real-World Plausibility

- **`P0 / P1` (blocks merge)** requires all three:
  1. Real user or system impact: security, auth, billing, data loss, broken core flow, wrong output on realistic input, or a regression against existing behavior.
  2. Plausible trigger inside the product's supported inputs and workflows.
  3. Concrete reproduction: `file:line`, minimal input, observed vs expected result.
- **`P2 / P3` (non-blocking follow-up issue)**: multi-condition synthetic torture inputs with no real-world instance, theoretical spec corners outside supported workflows, speculative hardening, or minor style polish. Never block merge on these.

Examples:
- Blocking (`P1`): a retry path skips the idempotency check after a transient `503` and double-charges or re-uploads the payload (`checkout.js:107`, reproduced with a mocked `503`).
- Non-blocking (`P2`): a hand-crafted payload combining three obscure spec corner cases that no supported client produces — log a follow-up issue instead of expanding the PR.

## Hard Convergence Cap (Max 3 Rounds)

- **Round 1**: Full diff review and complete findings list.
- **Round 2**: Verify Round 1 fixes and direct regressions caused by those fixes only; do not hunt for new tangential edge cases.
- **Round 3 (hard stop)**: Verify Round 2 fixes. Either `APPROVE` (filing any leftover `P2/P3` items as issues) or escalate to the user with a concise trade-off summary.
- Never start Round 4+ without explicit user opt-in.

## Anti-Bloat Guardrail (Author & Coordinator)

- When fixing a finding would add >150 lines or a new subsystem to satisfy a synthetic edge case, stop instead of patching it into the feature PR.
- Push back with the cost vs real-world reach, and confirm with the user whether to track it as a separate issue.

## Review Brief Template

Include all five items when delegating a review:

1. **Range & mode**: exact `base..head`, worktree path, read-only.
2. **Round**: `Round k/3` (for `k >= 2`, list the prior findings being re-checked).
3. **Scope**: what the change is meant to do and which invariants matter most.
4. **Non-goals**: explicitly exclude synthetic torture cases and unrelated pre-existing subsystems.
5. **Discipline**: apply skill `code-review` severity & convergence rules; return `APPROVE` / `REQUEST_CHANGES`, concrete reproductions for any `P0/P1`, and separate `P2/P3` follow-up notes.
