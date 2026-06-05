# wiki-agent — keep this wiki in sync with the code

A small local tool that looks at what changed in the source repos
(`ufal/clarin-dspace` backend, `ufal/dspace-angular` frontend) and **proposes**
wiki updates: records releases, surfaces new features, fixes broken links, flags
stale pages.

It **never publishes**. Every run that changes anything lands the edits on a
throwaway git branch plus a local report. You review the diff and push what you
accept — the published wiki only ever changes when *you* push.

## What's here

| File | Purpose |
|------|---------|
| `wiki-agent` | the CLI you run |
| `PLAYBOOK.md` | the instructions the AI follows (wiki conventions + procedure) |
| `check-links.sh` | deterministic link checker (no AI, no network unless `--external`) |
| `state.json` | last point the wiki was reconciled to (per repo: release + commit) |
| `reports/` | local run reports (git-ignored; double as GitHub Issue bodies) |

## One-time setup

```bash
gh auth login            # GitHub CLI, with access to the ufal repos
claude  # logged in (or export ANTHROPIC_API_KEY=...). Install: https://claude.com/claude-code
# jq is used by the wrapper; install via your package manager if missing.
chmod +x .wiki-agent/wiki-agent .wiki-agent/check-links.sh
```

## Usage

Run from the wiki repo root:

```bash
# "Hey, check if there's anything worth recording since the last update"
.wiki-agent/wiki-agent check

# A new release was cut — record it end to end
.wiki-agent/wiki-agent release 2026.1.2

# Just hunt for broken links (fast, no AI/tokens). Add --external to check URLs too.
.wiki-agent/wiki-agent links
.wiki-agent/wiki-agent links --external --anchors

# Turn the latest report into a GitHub Issue for discussion (optional)
.wiki-agent/wiki-agent issue              # or: issue --dry-run
```

`check` and `release` create a branch `wiki-agent/<timestamp>`, run the AI against
the source repos, commit its edits there, and print a diff summary plus the commands
to:

```
Review:  git diff master..<branch>
Accept:  git switch master && git merge --ff-only <branch> && git push
Discard: git switch master && git branch -D <branch>
```

## How "since the last update" works

`state.json` records, per repo, the last release tag and commit SHA the wiki already
reflects. The agent writes the *advanced* values into `state.json` **on the review
branch**, next to the wiki edits — so the sync point only moves forward when you
**merge** the branch. Discard the branch and the next run reconsiders the same range.
Nothing is missed or double-counted.

## Triggering it from the source repos (optional)

You said you might want to kick this off "when merging new features / on a new
release". This tool is local-only by design, but a maintainer can wire a thin trigger:

- a git alias / Makefile target in your checkout, or
- a CI job in `ufal/clarin-dspace` / `ufal/dspace-angular` that opens an issue on
  release (a human then runs `wiki-agent release <tag>` locally), or
- run `wiki-agent check` from a cron on your machine.

The agent itself stays review-gated regardless of what triggers it.

## Tunables

| Env var | Default | Meaning |
|---------|---------|---------|
| `WIKI_AGENT_CLAUDE_ARGS` | `--permission-mode acceptEdits` | extra args to `claude`. If you hit permission prompts in headless runs, set to `--dangerously-skip-permissions` (safe here: edits are branch-only and review-gated). |
| `WIKI_AGENT_MODEL` | (claude default) | passed as `--model` |

Edit `state.json` to change which PR labels count as "wiki-worthy" (`pr_labels`) or
where `issue` files issues (`issue_repo`).

## Note on the `.wiki-agent/` directory

GitHub publishes wiki `.md` files as pages. This tooling lives in a **dot-directory**,
which GitHub's wiki does not serve as pages, so it won't clutter the wiki. (Reports
are git-ignored and never committed.) If you ever find a stray `PLAYBOOK`/`README`
page appearing on the wiki, rename those two files to drop the `.md` extension.
