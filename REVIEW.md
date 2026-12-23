# Review instructions

Read by the fresh-context reviewer on every PR. You did not write this change. Report findings on the PR; don't edit the branch — the author's session applies them. Background: the handbook's [guardrails over prompts](https://github.com/rajivjc/engineering-handbook/blob/main/process/guardrails-over-prompts.md).

## What failure means here

Failure in DeFlatter means **someone can make the public app spend API money without limit, get a user's text or PII echoed back or logged, or inject instructions that change what the evaluator scores**. A merge to `main` deploys straight to production, so any finding that could lead there is a **BLOCKER**, however small the diff.

## How to report

- Every claim about behaviour needs a file and line as evidence. "This might break X" without a line is not a finding.
- Classify each finding: **BLOCKER** (must be fixed before merge), **NIT** (worth fixing, doesn't block), **ACCEPTED** (known, deferred, with a reason). At most five NITs; style and naming are always NITs.
- If a bug is one instance of a pattern, say so and list the other places.
- There are no automated tests: say what you checked by hand, and what the author should check on an iPhone-sized viewport.

## Where to look hardest

- When `app/api/analyze/route.ts` changes, check every layer still runs, in today's order: origin check → JSON Content-Type check → 10 KB limit on the declared `Content-Length` → prompt length → injection detection → rate limit → input wrapping → the model calls → PII redaction on the replies. Redaction does not yet cover the evaluator's `indicators` (route.ts returns them as parsed) — a known gap, so a change that widens what `indicators` can echo is a BLOCKER. A layer moved after the model calls protects nothing.
- When `next.config.ts` changes, check the CSP and security headers didn't loosen.
- When `lib/rateLimit.ts` changes, check both the per-IP and the global daily limit still apply. They are in-memory and reset on a cold start; that's a known limit, so a change that makes it worse is a BLOCKER, not a change that leaves it alone.
- When `lib/prompts.ts` or the parser changes, check the A/B word and token budgets, the evaluator's temperature, and that a malformed model reply still falls back safely.
- When `package.json` changes, check versions are pinned exactly (no `^` or `~`).

## Skip

- `package-lock.json`.
- Anything CI already checks: lint, types, the build.
