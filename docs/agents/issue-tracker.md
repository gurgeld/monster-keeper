# Issue tracker: GitHub

Issues and specs for this repo live as GitHub issues in `gurgeld/monster-keeper`. Use `gh api` (REST) for all operations, not `gh issue` / `gh pr`: the porcelain commands do not work in cloud sessions, and `gh api` works everywhere. Inside a clone, `gh api` fills `{owner}` and `{repo}` automatically.

Older work (DAN-27 and the tickets before the switch) stays in Linear as history. Do not migrate it. New work goes to GitHub.

## Conventions

- **Create an issue**: `gh api repos/{owner}/{repo}/issues -f title="..." -f body="..." -f 'labels[]=...'`. For a multi-line body, write it to a file and pass `-F body=@body.md`. The response's `.number` is the issue number; `.id` is the database id.
- **Read an issue**: `gh api repos/{owner}/{repo}/issues/<n> --jq '{number, title, body, state, labels: [.labels[].name]}'`, and its comments with `gh api repos/{owner}/{repo}/issues/<n>/comments --jq '[.[].body]'`.
- **List issues**: `gh api 'repos/{owner}/{repo}/issues?state=open&per_page=100&page=1' --jq '[.[] | select(.pull_request | not) | {number, title, body, labels: [.labels[].name]}]'`. Filter with `&labels=<a>,<b>` and `&state=`. Page with `page=N`; do not trust `--paginate`. The endpoint also returns PRs, so keep the `select(.pull_request | not)`.
- **Make an issue a sub-issue of a parent**: `gh api --method POST repos/{owner}/{repo}/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>` (database id, as in **Blocking** below). Without sub-issues, put `Part of #<parent>` at the top of the child body.
- **Comment on an issue**: `gh api repos/{owner}/{repo}/issues/<n>/comments -f body="..."`
- **Apply a label**: `gh api repos/{owner}/{repo}/issues/<n>/labels -f 'labels[]=<label>'`
- **Remove a label**: `gh api --method DELETE repos/{owner}/{repo}/issues/<n>/labels/<label>`
- **Close**: comment first (above), then `gh api --method PATCH repos/{owner}/{repo}/issues/<n> -f state=closed -f state_reason=completed` (`not_planned` for wontfix).

## Pull requests as a triage surface

**PRs as a request surface: no.** _(Set to `yes` if this repo treats external PRs as feature requests; `/triage` reads this flag.)_

When set to `yes`, PRs run through the same labels and states as issues:

- **Read a PR**: `gh api repos/{owner}/{repo}/pulls/<n>`, its comments with `gh api repos/{owner}/{repo}/issues/<n>/comments`, and the diff with `gh api repos/{owner}/{repo}/pulls/<n> -H 'Accept: application/vnd.github.diff'`.
- **List external PRs for triage**: `gh api 'repos/{owner}/{repo}/pulls?state=open&per_page=100' --jq '.[] | select(.author_association | IN("OWNER","MEMBER","COLLABORATOR") | not) | {number, title, author: .user.login, author_association, labels: [.labels[].name]}'`.
- **Comment / label / close**: the issue endpoints above work on PRs too (same number space); close with `gh api --method PATCH repos/{owner}/{repo}/pulls/<n> -f state=closed`.

GitHub shares one number space across issues and PRs, so a bare `#42` may be either: `gh api repos/{owner}/{repo}/issues/42` has a `pull_request` field when it is a PR.

## When a skill says "publish to the issue tracker"

Create a GitHub issue.

## When a skill says "fetch the relevant ticket"

Read it as in **Read an issue** above.

## Wayfinding operations

Used by `/wayfinder`. The **map** is a single issue with **child** issues as tickets.

- **Map**: a single issue labelled `wayfinder:map`, holding the Notes / Decisions-so-far / Fog body. Create it with `-f 'labels[]=wayfinder:map'`.
- **Child ticket**: an issue linked to the map as a GitHub sub-issue (see **Make an issue a sub-issue of a parent**). Where sub-issues aren't enabled, add the child to a task list in the map body and put `Part of #<map>` at the top of the child body. Labels: `wayfinder:<type>` (`research`/`prototype`/`grilling`/`task`). Once claimed, the ticket is assigned to the driving dev.
- **Blocking**: GitHub's **native issue dependencies**. Add an edge with `gh api --method POST repos/{owner}/{repo}/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`, where `<blocker-db-id>` is the blocker's numeric **database id** (`gh api repos/{owner}/{repo}/issues/<n> --jq .id`, _not_ the `#number` or `node_id`). GitHub reports `issue_dependencies_summary.blocked_by` (open blockers only, the live gate). Where dependencies aren't available, fall back to a `Blocked by: #<n>, #<n>` line at the top of the child body. A ticket is unblocked when every blocker is closed.
- **Frontier query**: list the map's open children (`gh api repos/{owner}/{repo}/issues/<map>/sub_issues`), drop any that is closed, has an open blocker (`issue_dependencies_summary.blocked_by > 0`, or an open issue in the `Blocked by` line) or an assignee; first in map order wins.
- **Claim**: `gh api repos/{owner}/{repo}/issues/<n>/assignees -f "assignees[]=$(gh api user --jq .login)"`, the session's first write.
- **Resolve**: comment the answer, close the issue (see **Close**), then append a context pointer (gist + link) to the map's Decisions-so-far.
