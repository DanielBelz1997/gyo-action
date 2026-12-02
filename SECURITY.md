# Security

## Report a problem

Please do not open a public issue for a security problem.

Report it privately with GitHub's **Report a vulnerability** button, in this repo's **Security** tab. Only the maintainer sees it.

Please include:

- what you found and where (file, command or Action step),
- how to repeat it,
- the Gyo version (`gyo version`, or the Action commit).

## What we answer, and when

- **Within 3 working days:** we confirm we got your report.
- **Within 10 working days:** we tell you whether we see it as a real problem, how bad it is, and our plan.
- **Fixes:** we fix it in a new release and tell you before we publish it. We name you in the release notes if you want.

## What counts

Anything that would let Gyo:

- send your code or your token anywhere other than your own GitHub API,
- write more than [the one comment, one check run and step summary](docs/PRIVACY.md#what-gyo-writes),
- run code from the repo it reads,
- show a card that hides a real change (a missed or wrong line on a security-relevant change).

What Gyo reads, writes and sends, and how we prove it: [docs/PRIVACY.md](docs/PRIVACY.md). The permissions it needs: [docs/PERMISSIONS.md](docs/PERMISSIONS.md).
