# DeFlatter — architecture

*Moved out of `CLAUDE.md` on 2026-12-23 so it isn't loaded into every agent session. It describes the code as of that date; when this file and the code disagree, the code wins.*

## Files

- `app/page.tsx` — single SPA with 3 screen states: `input`, `loading`, `results`
- `app/api/analyze/route.ts` — POST endpoint, 3 Haiku calls (A‖B→C)
- `lib/prompts.ts` — 3 system prompts + evaluator message builder
- `lib/parseResponse.ts` — 5-level JSON fallback parser + stripMarkdown
- `lib/rateLimit.ts` — IP + global rate limiting (in-memory)
- `app/opengraph-image.tsx` — auto-generated 1200×630 OG image
