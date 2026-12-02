# Gyo

See what a pull request really changes before you merge it.

Gyo posts one card on every pull request: routes that opened or lost a guard, new outside services, packages, database migrations, API fields the frontend still reads, CI and Docker changes, personal data leaving the app, and code no test reaches. Every line points to a file and line.

- **No AI.** Gyo reads the code with fixed rules. The same PR always gets the same card.
- **Your code stays in your CI.** Gyo runs inside your own GitHub Actions job. It sends nothing anywhere except the card to your own repo's GitHub API. See [docs/PRIVACY.md](docs/PRIVACY.md).
- **Unknown is not safe.** What Gyo cannot read shows as `NOT ANALYZED`, never dropped.

Example: [a real card on a demo pull request](https://github.com/DanielBelz1997/gyo-demo/pull/4).

## Install

Add this file to your repo as `.github/workflows/gyo.yml`:

```yaml
name: Gyo card

on:
  pull_request:
  pull_request_review:
    types: [submitted, dismissed]

permissions:
  contents: read
  pull-requests: write
  checks: write

jobs:
  card:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@34e114876b0b11c390a56381ad16ebd13914f8d5
        with:
          ref: ${{ github.event.pull_request.head.sha }}
          fetch-depth: 0
          persist-credentials: false
      - uses: DanielBelz1997/gyo-action@COMMIT_SHA
        with:
          mode: warn
```

Replace `COMMIT_SHA` with the full commit SHA of the [latest release](https://github.com/DanielBelz1997/gyo-action/releases) of this repo. Pin a SHA, not a branch: Gyo itself flags actions that are not pinned.

Open a pull request. The card appears as a comment and as a check named `gyo`.

## What you need

- GitHub Actions on Linux runners (`ubuntu-latest`, x64 or arm64).
- `fetch-depth: 0` on checkout, so Gyo can compare with the PR's base.
- The three permissions above, nothing more. Why each one: [docs/PERMISSIONS.md](docs/PERMISSIONS.md).

## Stacks

Today: Python with FastAPI, Alembic, SQLAlchemy and Pydantic; Go with Gin and net/http; Node with Express; React with React Query; Vue and Nuxt; GitHub Actions workflows, Dockerfiles, compose and `.env.example` files.

Not yet: NestJS, Next.js API routes (partial), Django, Rails, Prisma and TypeORM migrations, GitLab and Bitbucket. Files Gyo cannot read show as `NOT ANALYZED` on the card.

## Modes

- `warn` (default): the `gyo` check is neutral, unless a team policy blocks.
- `block-red`: the `gyo` check fails when the card has a 🔴 line.

## Team settings (optional)

All in a `.gyo/` folder in your repo. Gyo reads them from the PR's **base**, so a PR cannot change its own rules.

- `.gyo/policy.json`: turn card lines into rules that block the merge or need an approval.

  ```json
  {
    "version": 1,
    "rules": [
      {"id": "no-unguarded-doors", "when": {"verb": "OPENED", "severity": "review-required"}, "action": "block"},
      {"id": "migrations-need-dba", "when": {"paths": ["migrations/**"]}, "action": "require-approval", "approvers": ["@db-owners"]}
    ]
  }
  ```

- `.gyo/accept.json`: mute a line your team already knows about, with a reason.

  ```json
  {
    "version": 1,
    "accept": [
      {"kind": "new-destination", "subject": "api.stripe.com", "reason": "our payment provider"}
    ]
  }
  ```

- `.gyo/config.json`: folders Gyo should skip, for example `{"ignore": ["vendor/**"]}`.

## Security

How to report a security problem: [SECURITY.md](SECURITY.md).
