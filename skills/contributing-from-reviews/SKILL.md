---
name: contributing-from-reviews
description: Mine an open source repo's pull request history for maintainer review comments, infer the conventions and recurring review feedback, and draft a CONTRIBUTING.md (or additions to one) backed by a separate evidence file. Use when the user says "/contributing-from-reviews", asks to improve or generate a CONTRIBUTING.md from PR history, or wants to know what maintainers of a repo keep asking for.
---

# Contributing guide from review history

Turn maintainer review comments into CONTRIBUTING.md rules. The file reads like the maintainer wrote it; the evidence lives in a separate file used for the PR body.

Input: `OWNER/REPO` (or a URL). If absent, infer from `git remote` (prefer `upstream` over `origin`).

## 0. Should this exist?

Read the README (search "contribut"), any existing CONTRIBUTING / `.github/CONTRIBUTING*`, the org-level `.github` repo, and sibling repos in the org or monorepo (they may carry stub files). Search issues and PRs for "contributing", "community", "PRs welcome", and check open PRs touching CONTRIBUTING.md.

Stop and report if a maintainer has said they don't want a guide or community process, or if guidance already exists elsewhere (README section, a parent project's guide). In the second case, propose at most a short pointer or additions to that file, never a parallel guide.

## 1. Orient (don't contradict the repo)

Read CI workflows (`.github/workflows`), formatter/linter config, release tooling (release-please, changesets, a CHANGELOG convention), and the PR template. These decide what is already enforced and which old review requests are stale (e.g. "bump the version" is obsolete once release automation exists).

## 2. Fetch

```bash
~/.claude/skills/contributing-from-reviews/fetch-reviews.sh OWNER/REPO "$SCRATCHPAD/reviews" [MAX_PRS]
```

Writes `prs.jsonl`, `inline.jsonl`, `reviews.jsonl`, `thread.jsonl`, `maintainers.txt`, `failed.txt` and a dated `digest.txt` (maintainer comments only, truncated, lines `#PR date user ...`). MAX_PRS (default 300) caps one PR set that every file is filtered to; the digest header states the cap. Read `failed.txt`: a non-empty file means partial data, so say so. Check `maintainers.txt` against who actually merges.

## 3. Analyze

- Cluster comments into themes (style, idioms, config/architecture, tests, docs, PR hygiene, breaking changes, security).
- **Evidence bar:** a rule needs 2 or more distinct PRs, with at least one supporting comment from the last 3 years. Rules with single-source or only older support stay out of the file and are listed as "candidates" in the PR body. Never add style or commit-format rules without that support.
- Drop stale requests: superseded by CI/tooling, tied to a long-gone dependency, or contradicted by newer comments (grep the digest for the topic before keeping a rule).
- Skip tone-only comments ("thanks", one-off typo nits).
- Write rules as actionable, checkable, imperative instructions. Add sections to an existing file; don't rewrite what's there.

## 3b. Write the file

- No PR numbers, no "generated from"/"mined" text, no "Thanks for helping" opener. Plain, imperative, no hedging.
- Length: 30-60 lines for a single-maintainer repo, up to 120 for several maintainers. Defer to existing guidance found in step 0 instead of restating it.
- Write evidence to `$SCRATCHPAD/<repo>-evidence.md`: one row per rule with its PRs, the date of the newest supporting comment, and the maintainer. Include the candidates list and omitted items with reasons. The PR body is built from this file.

## 3c. Verify before finishing

Check every item against the checked-out default branch. Delete any rule that fails; don't soften it.

- Every command appears verbatim in a workflow, Makefile, mix.exs alias, or package.json.
- Every CI, matrix or version claim matches the workflow file.
- Every PR cite in the evidence file: `gh pr view N --json state,mergedAt` matches how you described it.
- No rule contradicts a newer maintainer comment.
- No claim about a third-party tool's behavior unless the repo or that tool's docs show it.

## 3d. Independent review

Give a fresh-context reviewer (a different model if available) only the draft, the evidence file and repo access, and ask it to reject anything unverified, stale, duplicated from existing guidance, or unwelcome in tone. Fix its findings once, then stop.

## 4. Edit safely

Detect the default branch (`gh repo view -R OWNER/REPO --json defaultBranchRef`), then create the branch from the upstream default **first**, then edit:

```bash
git fetch upstream && git checkout -b docs/add-contributing upstream/<default>
```

Never run `git checkout <other-branch> -- CONTRIBUTING.md` after editing: it silently overwrites uncommitted work. Work in a clone or worktree, not the user's main checkout.

## 5. Deliver

Default: local branch with one commit, the evidence file, and a drafted PR body. Stop and report. Open a PR only if the user asked for it this session; pushing upstream is outward-facing, so confirm first otherwise.

- Title: Conventional Commits if the repo uses them (`docs: ...`), otherwise match recent titles.
- Commit message follows repo convention plus the attribution trailer from the session reminder.
- To open: push to the user's fork (`origin`), then `gh pr create -R OWNER/REPO --head USER:branch`.

PR description template (built from the evidence file):

```
## Summary
What was added and the evidence base: mined N PRs (#a–#b), maintainer comments from @x, @y.

## Maintainers: please review
Rules with thinner support, each with the PR it rests on, and candidate rules left out of the file. Ask them to confirm or cut.

## Omitted
Recurring requests deliberately left out, and why (e.g. superseded by release automation).

Docs only, no code changes.

---
Drafted with the [contributing-from-reviews](https://github.com/ryanhennig/foss-agent-skills/tree/main/skills/contributing-from-reviews) skill from [foss-agent-skills](https://github.com/ryanhennig/foss-agent-skills). Suggestions to improve the skill are welcome there.
```

The skill footer line (after the `---`) is required whenever a PR is opened against a third-party repo; keep it visible, not in an HTML comment. Never put it in CONTRIBUTING.md itself. Then end the description with the PR-description footer from the session's attribution reminder, placed below the skill footer.

## Final report to the user

Follow the user's brief format: file path and line count, number of rules, the judgment calls, then STATUS / DECISION NEEDED / NEXT.
