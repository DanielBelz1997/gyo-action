# Privacy: what Gyo reads, writes and sends

Short version: Gyo runs inside your own CI job. Your code is read there and never sent anywhere. The only network calls go to the GitHub API of your own repo, with the job's own token, to post the card.

Every claim below is checked by a test or by reading the code. The last section says what we could not prove.

## What Gyo reads

- **The two copies of your repo** on the CI runner: the PR's base and its head. Gyo skips the `.git` folder and does not follow symlinks.
- **`.gyo/` settings** from those copies (`config.json`, `descriptors/`, `policy.json`, `accept.json`).
- **Five runner variables:** `GITHUB_EVENT_NAME`, `GITHUB_EVENT_PATH`, `GITHUB_API_URL`, `GITHUB_TOKEN`, `GITHUB_STEP_SUMMARY`. Gyo's own code also reads `NO_COLOR` (when set, the terminal card has no colors) and no other variable or secret. Go's HTTP client also reads the standard proxy variables (`HTTP_PROXY`, `HTTPS_PROXY`, `NO_PROXY`); see "Proxy settings" below.
- **The event file** GitHub writes for the job (PR number, base and head commit, repo names).

## What Gyo writes

On each run, at most:

1. **One PR comment**, the card. A later push edits the same comment, it does not add a new one.
2. **One check run** named `gyo`, with the card as its summary.
3. **The job's step summary**, with the card.
4. Log lines in the job output.

On a PR from a fork, Gyo writes only the step summary. If GitHub refuses the write (for example a Dependabot PR with a read-only token), Gyo also falls back to the step summary.

## What Gyo sends over the network

Only these GitHub API calls, all to `GITHUB_API_URL` (the GitHub your job runs on), all with the job's token:

| Call | Why |
|---|---|
| `GET /repos/{repo}/issues/{pr}/comments` | find the card comment from an earlier run |
| `POST /repos/{repo}/issues/{pr}/comments` | post the card the first time |
| `PATCH /repos/{repo}/issues/comments/{id}` | update the card on a later push |
| `POST /repos/{repo}/check-runs` | the `gyo` check |
| `GET /repos/{repo}/pulls/{pr}/reviews` | only when `.gyo/policy.json` needs an approval |
| `GET /orgs/{org}/teams/{team}/members` | only when a policy approver is a `@team` |
| `GET /repos/{repo}/collaborators/{login}/permission` | only when a PR changes `.gyo/policy.json` and the base has no approvers |

What these calls carry: the card text, the check result, and the names in the paths. The card text is exactly the card you see on the PR, nothing more.

Gyo sends **nothing else**: no telemetry, no usage stats, no crash reports, no calls home to us, no AI or cloud service.

Only `gyo action` makes network calls. `gyo analyze`, `gyo graph`, `gyo parse` and `gyo version` make none.

## How the Action gets Gyo

The Action step itself makes one more download before Gyo runs:

- It downloads the `gyo` release binary pinned in `action.yml` from this repo's GitHub releases (`github.com`, which redirects to GitHub's file host) with `curl`, and checks its SHA-256 against the value pinned in `action.yml`. A wrong hash stops the job.

The Action also runs `git worktree add` to check out the PR base. That is local; it fetches nothing.

## How we prove it

Gyo's source code is not public yet. These tests run in its CI on every change:

- `internal/network_test.go`: fails if any Go file in `internal/` or `cmd/`, other than the GitHub client (`internal/action`) and the `gyo` command (`cmd/gyo`), imports a network or process package (`net`, `net/http`, `crypto/tls`, `os/exec`, `syscall`, `plugin` and others). The client and the command may import only `net/http`.
- The same file fails if any code calls `go/build` `Import` or `ImportDir`, the only `go/build` calls that run the `go` program.
- `internal/network_integration_test.go`: asks `go list` for every package's full dependency list, our own and third-party code included, and fails if any package other than the two above depends on `net`, `net/http` or `crypto/tls`.
- `internal/action/hosts_test.go`: calls every GitHub endpoint Gyo has and fails unless the requests are exactly the calls in the table above, each to `GITHUB_API_URL` with the job's token.

## What we could not prove

- **The C code in the parsers.** Gyo reads code with tree-sitter parsers, which are C. The Go tests above cannot see inside C. We searched the C source of every parser Gyo links (on 2026-12-02, at the versions in `go.sum`) for socket, connect, DNS and run-a-program calls and found none. No test repeats that search, so a parser update needs the same check by hand.
- **`os/exec` is linked into the binary.** Go's `go/build` package, which Gyo uses to read Go build tags, includes `os/exec`. Gyo only calls `MatchFile`, which never runs anything, and a test blocks the two calls that do. But the code is in the binary.
- **Proxy settings.** The GitHub client uses Go's default HTTP client, so it follows the runner's `HTTPS_PROXY` if one is set. The calls still go to `GITHUB_API_URL`, through that proxy.
- **The rest of your workflow.** Other steps in your job (for example `actions/checkout`) are not Gyo and are not covered here.
