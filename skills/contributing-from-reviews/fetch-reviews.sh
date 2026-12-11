#!/usr/bin/env bash
# Usage: fetch-reviews.sh OWNER/REPO OUTDIR [MAX_PRS]
# Dumps PR review history to OUTDIR as JSONL and writes a dated maintainer digest to OUTDIR/digest.txt.
# MAX_PRS (default 300) caps the set of most recent PRs; every file is filtered to that same set.
# Needs: gh (authenticated), jq. Read-only.
set -euo pipefail
GH=$(type -P gh) || { echo "gh binary not found" >&2; exit 1; }  # bypass shell-function wrappers
repo=${1:?owner/repo}; out=${2:?outdir}; max=${3:-300}
mkdir -p "$out"; : > "$out/failed.txt"

# PR set: most recent MAX_PRS PRs, with merge state and who merged.
"$GH" pr list -R "$repo" --state all --limit "$max" \
  --json number,title,author,createdAt,mergedAt,mergedBy \
  --jq '.[]|{n:.number,t:.title,u:.author.login,d:.createdAt[0:10],m:.mergedAt,mb:(.mergedBy.login? // null)}' > "$out/prs.jsonl"
jq -r '.n' "$out/prs.jsonl" | sort -n > "$out/prset.txt"
inset() { jq -c --slurpfile s <(jq -R 'tonumber' "$out/prset.txt") 'select(.pr as $p|$s|index($p))'; }

# Inline and thread comments are listed repo-wide by the API, then cut to the PR set.
"$GH" api --paginate "repos/$repo/pulls/comments?per_page=100" \
  --jq '.[]|{pr:(.pull_request_url|split("/")|last|tonumber),u:.user.login,a:.author_association,d:.created_at[0:10],f:.path,b:.body}' \
  | inset > "$out/inline.jsonl" || echo "inline comments" >> "$out/failed.txt"
"$GH" api --paginate "repos/$repo/issues/comments?per_page=100" \
  --jq '.[]|select(.html_url|test("/pull/"))|{pr:(.issue_url|split("/")|last|tonumber),u:.user.login,a:.author_association,d:.created_at[0:10],b:.body}' \
  | inset > "$out/thread.jsonl" || echo "thread comments" >> "$out/failed.txt"

# Review summaries are per-PR calls. Failures are recorded, not hidden.
: > "$out/reviews.jsonl"
while read -r n; do
  "$GH" api --paginate "repos/$repo/pulls/$n/reviews?per_page=100" \
    --jq ".[]|select(.body!=\"\")|{pr:$n,u:.user.login,a:.author_association,d:.submitted_at[0:10],s:.state,b:.body}" \
    >> "$out/reviews.jsonl" 2>/dev/null || echo "reviews #$n" >> "$out/failed.txt"
done < "$out/prset.txt"

# Maintainers = MEMBER/OWNER/COLLABORATOR, plus anyone who merged a PR. Drop bots.
{ jq -r 'select(.a=="MEMBER" or .a=="OWNER" or .a=="COLLABORATOR")|.u' "$out"/{inline,thread,reviews}.jsonl
  jq -r '.mb // empty' "$out/prs.jsonl"; } | { grep -v '\[bot\]$' || true; } | sort -u > "$out/maintainers.txt"

# Digest lines carry the comment date so age is visible: "#PR YYYY-MM-DD user ...".
jq -R . "$out/maintainers.txt" > "$out/maintainers.json"
m=(--slurpfile m "$out/maintainers.json")
{
  echo "# Maintainers: $(paste -sd' ' "$out/maintainers.txt")"
  echo "# PRs: $(wc -l < "$out/prset.txt") (cap $max), oldest #$(head -n1 "$out/prset.txt")"
  echo; echo "## INLINE (pr date user file: comment)"
  jq -r "${m[@]}" 'select(.u as $u|$m|index($u))|"#\(.pr) \(.d) \(.u) \(.f): \(.b|gsub("\n";" ")|.[0:320])"' "$out/inline.jsonl"
  echo; echo "## REVIEWS"
  jq -r "${m[@]}" 'select(.u as $u|$m|index($u))|"#\(.pr) \(.d) \(.u) [\(.s)]: \(.b|gsub("\n";" ")|.[0:320])"' "$out/reviews.jsonl"
  echo; echo "## THREAD (substantive, >120 chars)"
  jq -r "${m[@]}" 'select((.u as $u|$m|index($u)) and (.b|length>120))|"#\(.pr) \(.d) \(.u): \(.b|gsub("\n";" ")|.[0:300])"' "$out/thread.jsonl"
} > "$out/digest.txt"

echo "digest: $out/digest.txt ($(wc -l < "$out/digest.txt") lines); PRs $(wc -l < "$out/prset.txt") (cap $max); fetch failures: $(wc -l < "$out/failed.txt") (see $out/failed.txt)"
