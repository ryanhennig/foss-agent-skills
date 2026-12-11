# Initial design of contributing-from-reviews

Date: 2026-12-10

## Decisions

1. **Evidence goes to a sidecar file, not CONTRIBUTING.md.** The guide should read as the maintainers' voice; PR numbers and "mined from" text read as noise or automation. The evidence is used in the PR description so maintainers can still check and cut rules.
2. **Local-only by default.** The skill commits locally and drafts a PR body. Opening a PR or pushing upstream is outward-facing, so it needs an explicit request in the session.
3. **Evidence bar: 2+ distinct PRs and at least one supporting comment in the last 3 years.** Single-source or old rules are listed as candidates in the PR body, not written into the file. This keeps out one-off nits and rules made stale by tooling.
4. **Pre-flight check (step 0) for whether maintainers want a guide.** Some projects have declined community process, or already have guidance in a README or parent org. Producing a parallel or unwelcome guide wastes maintainers' time.
5. **Verification and independent review before finishing.** Commands and CI claims are checked against the default branch; a fresh-context reviewer gets one pass.
6. **PR footer.** PRs opened by the skill carry a visible link back to this repo, above the session attribution footer. It is not placed in CONTRIBUTING.md.

## Rejected

- Inline citations in the guide: noisy, and maintainers didn't ask for them.
- Lower evidence bar (single comment): produced stale or idiosyncratic rules in testing.
- Auto-opening PRs: unwelcome-contribution risk lands on the user's reputation.
