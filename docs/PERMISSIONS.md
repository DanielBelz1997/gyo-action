# Permissions Gyo needs

Put this block in the workflow that runs Gyo:

```yaml
permissions:
  contents: read
  pull-requests: write
  checks: write
```

Nothing else. Do not give it `write-all`.

## Why each one

| Permission | Why | Without it |
|---|---|---|
| `contents: read` | `actions/checkout` and Gyo read your code on the runner, and Gyo checks out the PR base. | On a private repo the checkout fails, so Gyo never runs. |
| `pull-requests: write` | Post and update the one card comment, and read PR reviews when `.gyo/policy.json` needs an approval. | GitHub refuses the comment; Gyo puts the card in the step summary instead and says why. |
| `checks: write` | Create the `gyo` check run. | The comment is posted, then GitHub refuses the check run; Gyo puts the card in the step summary and names the refused call in the log. |

GitHub always gives every job read access to repo metadata. Gyo uses it only to read a collaborator's permission when a PR changes `.gyo/policy.json` and the base has no approvers.

## Team approvers

The default `GITHUB_TOKEN` cannot read who is in an org team. If `.gyo/policy.json` names a `@team` approver, pass a token that can read org members (for example a GitHub App token) as the Action's `token` input. Without it, the card says `can't read team @<team> with this token` and the rule waits. Nothing else changes.

## PRs from forks

On `pull_request` from a fork, GitHub gives the job a read-only token and no secrets, whatever the `permissions:` block says. Gyo sees that the PR comes from a fork and writes the card only to the step summary. It posts no comment and no check run.

Gyo refuses to run on `pull_request_target`, which would run with a write token on code from the fork. It runs only on `pull_request` and `pull_request_review`.

## Bots

Dependabot PRs also get a read-only token. GitHub refuses Gyo's write, and Gyo falls back to the step summary.
