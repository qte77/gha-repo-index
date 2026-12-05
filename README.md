# gha-repo-index

> You're paying exploration tokens repeatedly for context that changes infrequently.

Analyze GitHub repos and generate a structured registry for agent context and GHA consumption.

![Version](https://img.shields.io/badge/version-0.1.1-8A2BE2)

## Usage

```yaml
name: Repo Index

on:
  workflow_dispatch:
  schedule:
    - cron: "0 6 * * 1"

permissions:
  contents: write

jobs:
  index:
    runs-on: ubuntu-latest
    steps:
      - uses: qte77/gha-repo-index@v0
        with:
          OUTPUT_DIR: registry
      - name: Commit registry
        run: |
          git config user.name "RepoIndex-GHA"
          git config user.email "repo-index@gha"
          git add registry/
          git diff --cached --quiet || git commit -m "chore: update repo registry"
          git push
```

The action checks out the calling repo and writes the registry into `OUTPUT_DIR`. Committing the
result is left to the caller, as in the second step above.

## Inputs

| Input | Default | Description |
| --- | --- | --- |
| `OWNER` | `${{ github.repository_owner }}` | Owner or org to discover repos from (`gh repo list --limit 200`). |
| `REPOS` | _(empty)_ | Declared, not yet used: the action always discovers repos from `OWNER`. |
| `AI_ENABLED` | `false` | Add 2-3 sentence AI summaries per repo (needs a provider below). |
| `AI_MODEL` | _(empty)_ | Model ID. Required with `API_BASE`; defaults to `claude-haiku-5-5` with `ANTHROPIC_API_KEY`. |
| `API_BASE` | _(empty)_ | Base URL of an OpenAI-compatible API. Takes precedence over `ANTHROPIC_API_KEY`. |
| `AI_TOKEN` | _(empty)_ | Bearer token for `API_BASE`. |
| `ANTHROPIC_API_KEY` | _(empty)_ | Anthropic API key, used when `API_BASE` is empty. |
| `OUTPUT_DIR` | `registry` | Directory the registry files are written to. |
| `INCLUDE_ARCHIVED` | `false` | Include archived repos. |
| `INCLUDE_FORKS` | `false` | Include forked repos. |
| `TOKEN` | `${{ github.token }}` | GitHub token with read access to the indexed repos. |
| `COMMITTER_NAME`, `COMMITTER_EMAIL`, `CREATE_PR` | see `action.yaml` | Declared, not yet used by the action. |

With `AI_ENABLED: true` and no usable provider, the registry is still built and the run logs one warning.

## Outputs

Files written to `OUTPUT_DIR`:

| File | Content |
| --- | --- |
| `index.json` | Machine-readable registry: `generated_at`, `owner`, `repo_count`, and `repos[]` with metadata, languages, topics, key files, project type and README excerpt per repo. |
| `REPO_REGISTRY.md` | Agent-facing overview: a table sorted by last push, then one card per repo. |

Consumers can list the repos with `jq -r '.repos[].nameWithOwner' index.json`.

## Ecosystem

`gha-repo-index` sits in the OBSERVE layer of the qte77 GHA family: the index records what repos
_are_, `gha-arbitrary-repo-timeline` records what they _do_ over time.

```text
OBSERVE      gha-repo-index, gha-arbitrary-repo-timeline
TRANSFORM    gha-ai-changelog, gha-dirtree-to-readme
ORCHESTRATE  gha-cross-repo-issue-sync
DISTRIBUTE   gha-github-mirror-action, gha-contribution-ascii
```

Data flow and the full hierarchy: [docs/ecosystem.md](docs/ecosystem.md).

## Development

```bash
make setup_dev   # install bats, shellcheck, actionlint, zizmor
make test_all    # bats tests + shellcheck, actionlint, zizmor
```
