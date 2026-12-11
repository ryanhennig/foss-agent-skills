# foss-agent-skills

Agent skills (Claude Code format) for working with open source projects.

## Skills

| Skill | What it does |
|---|---|
| [contributing-from-reviews](skills/contributing-from-reviews) | Mines a repo's PR review history for maintainer feedback and drafts a CONTRIBUTING.md, with a separate evidence file for the PR body. |

## Install

Requires [`gh`](https://cli.github.com/) (authenticated) and `jq`.

```bash
git clone https://github.com/ryanhennig/foss-agent-skills ~/src/foss-agent-skills
ln -s ~/src/foss-agent-skills/skills/contributing-from-reviews ~/.claude/skills/contributing-from-reviews
```

Or copy `skills/<name>` into `~/.claude/skills/`. Note that SKILL.md calls the script at `~/.claude/skills/contributing-from-reviews/fetch-reviews.sh`, so keep that directory name.

## Lessons behind contributing-from-reviews

- **Evidence bar.** A rule needs 2+ distinct PRs and a supporting comment from the last 3 years. Thin or stale rules become "candidates" for maintainers to confirm, not file content.
- **No cites in the file.** CONTRIBUTING.md should read like the maintainer wrote it. No PR numbers, no "generated from" text.
- **Sidecar evidence.** Evidence (PRs, dates, maintainers, omitted items) lives in a separate file and feeds the PR description.
- **Verification.** Every command, CI claim and PR reference is checked against the default branch before finishing. Failing rules are deleted, not softened.
- **Independent review.** A fresh-context reviewer, ideally a different model, gets one pass at the draft.
- **Ask first.** The skill checks whether maintainers want a guide at all, and defaults to a local draft; opening a PR needs your say-so.

## Contributing

Issues and PRs welcome, especially for failure cases you hit on real repos. Keep SKILL.md terse and say what evidence motivated a change.

## License

MIT
