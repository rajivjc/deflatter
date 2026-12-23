# DeFlatter — CLAUDE.md

What a coding agent needs at session start that it can't see in the code. Each rule says why it exists and what enforces it. The file-by-file guide is in [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md); the threat model is in [`SECURITY.md`](SECURITY.md). See the handbook's [guardrails over prompts](https://github.com/rajivjc/engineering-handbook/blob/main/process/guardrails-over-prompts.md) for why this file is short.

## What this is

DeFlatter sends a user's question to two independent Claude Haiku prompts (one default, one honest), then a third evaluator prompt scores the sycophancy gap. A single-page app built to be shared on LinkedIn: Next.js 16, the Anthropic SDK (Haiku 4.5, three calls per request: A‖B → C), html2canvas for the share card. No database, no auth. Live at https://deflatter.vercel.app (check the share image at https://deflatter.vercel.app/opengraph-image); Vercel deploys on every push to `main`.

Next.js 16 has breaking changes from what you may know — see `AGENTS.md` and read `node_modules/next/dist/docs/` before writing Next.js code.

## Verification

Run `scripts/verify.sh` before declaring a change done: lint, typecheck, build. There are no automated tests, so also check the change on an iPhone-sized viewport and say what you checked. Enforced by: CI on every PR, the pre-PR hook, and the Stop hook in cloud sessions. The agent's edit tools are denied on `scripts/verify.sh`, `.claude/settings*.json`, `.claude/hooks/` and `.github/`, and all four are in CODEOWNERS.

## Rules, why they exist, and what enforces them

- **Styles are inline.** No Tailwind, CSS modules or styled-components. Tailwind was removed in Session 3 because it injected `100vw` on iOS and caused horizontal overflow. `app/globals.css` holds only the reset, animations and tap feedback. Enforced by: review.
- **Security layers stay in place:** origin validation and a JSON Content-Type check on the API route, prompt-injection detection with input wrapping, PII redaction on the A and B answers and the evaluator's hidden field (not yet on its `indicators` — a known gap), sanitised error logging (message only, never the object), a 10 KB limit on the declared `Content-Length`, a 300-character prompt cap, rate limiting, and the CSP and security headers in `next.config.ts`. The public app spends real API money per request, so each layer is load-bearing. Change `next.config.ts` or `lib/rateLimit.ts` only with a reason stated in the PR, and update `SECURITY.md` rather than deleting from it. Enforced by: review, CODEOWNERS.
- **Pin exact dependency versions** — no `^` or `~` — and run `npm audit` before adding a package, so a deploy never picks up a version nobody reviewed. Enforced by: review.
- **Prompt budget:** call A (default, conversational) and call B (honest, a blunt critic) answer in ≤ 80 words without markdown (`max_tokens` 120); C, the evaluator, scores severity 0–100 with a hidden standalone field and at most three indicators (`max_tokens` 300, temperature 0.8 — the evaluator only). Changing these changes every score users have shared. Enforced by: review.
- **Mobile first, iPhone Safari primary:** the input screen fits without scrolling (~660 px), the textarea is ≥ 16 px (below that iOS zooms), and buttons have `-webkit-tap-highlight-color: transparent` and an `:active` opacity. Enforced by: manual check.

## Design

IBM Plex Mono for app chrome, IBM Plex Sans for the textarea only (user input is prose), Syne for headings, scores and tier labels. Background `#0a0a0a`, brand orange `#ff6b35`; tiers from honest to sycophantic `#00e676` → `#7acc29` → `#e8a317` → `#ff6b35` → `#ff2d2d`.

## End of every session

Write a handover: what shipped (with commit hashes), what was verified and what still needs testing, the current state and key decisions, and the remaining work in priority order.

## What needs a human first

Merging to `main` (it deploys to production; merging is also blocked by a deny rule), and any change to prompts, rate limits or the CSP.
