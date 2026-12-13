# Workflow — branches, commits, pull requests

## Branching model

A trimmed Git Flow. Two long-lived branches, everything else short-lived.

```
main       ──●────────────────────────●──────────────●──   tagged releases only
              ╲                      ╱              ╱
develop    ────●──●──●──●──●──●──●──●──────●──●──●─●───    always green
                ╲ ╱    ╲ ╱    ╲ ╱           ╲ ╱
feature/*        ●      ●      ●             ●             one story each
```

| Branch | Cut from | Merges into | Lives for |
|:--|:--|:--|:--|
| `main` | — | — | forever; every commit is a release |
| `develop` | `main` | `main` via a release branch | forever; integration, **and the default branch** |
| `feature/<id>-<slug>` | `develop` | `develop` | one story |
| `fix/<id>-<slug>` | `develop` | `develop` | one defect |
| `chore/<slug>` | `develop` | `develop` | tooling, docs, CI |
| `release/vX.Y.Z` | `develop` | `main` **and** `develop` | one release |
| `hotfix/vX.Y.Z` | `main` | `main` **and** `develop` | one emergency |

The story ID goes in the branch name: `feature/R1.1-whose-week-is-it`.

**Nothing is committed directly to `main` or `develop`.** Both are protected and
take changes only through a pull request with a passing build.

## Commits

[Conventional Commits](https://www.conventionalcommits.org), because the
changelog is generated from them and because the type is the fastest way to see
what a commit was trying to do.

```
<type>(<scope>): <subject>

<body: why, not what — the diff already says what>

Refs: #<issue>
```

Types: `feat`, `fix`, `docs`, `test`, `refactor`, `perf`, `build`, `ci`, `chore`.

- Subject in the imperative, under 72 characters, no trailing full stop.
- One logical change per commit. If the body needs the word "and", it is probably two commits.
- A commit that only passes CI because of an unrelated change does not belong in the same commit.

## Who the commits are from

A fresh clone takes `user.email` from your global git config, and if that is
not an address GitHub knows, **the commit does not count as a contribution
at all** — it shows in the log and nowhere else.

That happened here. 238 commits are authored
`149479613+Jabulile1704@users.noreply.github.com`; four are authored
`jabu.mashibs@icloud.com`, because at some point the repository stopped
having a local override and fell back to the global one. Those four are the
Day 38 README and all three of Day 39 — two working days that may be
attributed to nobody.

So, after cloning:

```bash
git config --local user.email "149479613+Jabulile1704@users.noreply.github.com"
```

The already-made commits do not need rewriting, and rewriting them would
mean force-pushing a protected default branch to repair a cosmetic record.
Adding `jabu.mashibs@icloud.com` to the GitHub account and verifying it
credits them retroactively, which is the cheaper and more honest fix:
the history says who did the work, and the account says those are the same
person.

## Pull requests

Every PR must:

1. Target `develop` (or `main`, only from a `release/*` or `hotfix/*` branch).
2. Name the story or defect it closes, so the board moves itself.
3. Pass CI — analyse, test, build.
4. Carry a `role:*` label saying which hat the work was done under.
5. Describe how it was verified. "It builds" is not verification.

PRs are **rebase-merged** into `develop` and the feature branch is deleted on
merge. Squash and merge commits are disabled at the repository level, so the
convention cannot be forgotten.

Rebasing keeps every commit, with its own message and author date, on the
default branch. That matters for two reasons: the commit bodies in this
repository explain *why* and squashing was discarding them, and the
contribution record should show the work that actually happened. See
[ADR-007](adr/ADR-007-develop-is-default-and-prs-rebase.md).

### Review

A one-person project still gets a review, performed with a different hat on
from the one that wrote the code: the QA role reviews a `role:dev` PR against
the story's acceptance criteria, the DBA role reviews anything touching the data
model or rules, and DevOps reviews anything in `.github/`. The review is written
into the PR as a comment, not left implicit.

## Definition of Done

A story is done when all of these are true:

- [ ] Every acceptance criterion has a passing automated test, or a QA note on the issue saying why it cannot be automated and how it was checked instead
- [ ] `flutter analyze` is clean — no new warnings, none suppressed without a comment saying why
- [ ] New logic has unit tests; new screens have at least one widget test
- [ ] Docs updated if behaviour or data shape changed
- [ ] The PR is merged into `develop` and the branch deleted
- [ ] The board card is in **Done** and the issue is closed by the merge, not by hand

## Versioning

[Semantic Versioning](https://semver.org), as `MAJOR.MINOR.PATCH+BUILD`. The
version lives in `pubspec.yaml` and is bumped **on the release branch, never
on a feature branch** — two features merged in either order would otherwise
each claim a version.

A release is a tag on `main`, and the tag is the decision to ship: nothing
publishes without one, and tagging always publishes. Afterwards the release
commit is **cherry-picked** back to `develop`, never merged — ADR-015, which
explains what the merge broke.

The full process, the rules for each part of the version, and why builds are
not signed for distribution are in **[RELEASING.md](RELEASING.md)** and
ADR-013.

## A note on issue closing

**GitHub closes these itself.** It auto-closes a linked issue when the pull
request merges into the **default** branch, and `develop` *is* the default
branch here (ADR-007). So `Closes #n` in a PR body works exactly as it does
on any other repository.

That was not always true, and this section said the opposite for eight days.
On Day 2 the default branch was `main`, the keyword genuinely did nothing for
PRs into `develop`, and `close-linked-issues.yml` was written to fill the gap
(#19, #28). ADR-007 then made `develop` the default on Day 7 — to fix the
contribution graph — and silently made the workflow redundant. Nobody
noticed until Day 16, when the timeline showed every issue being closed by
GitHub one second *before* the workflow ran.

**The workflow stays, as a backstop rather than as the mechanism.** It now
reports "already closed — nothing to do" on every run, which is free, and it
would still do its job if the default branch ever moved back. What it must
not do is make anybody believe GitHub is not handling this.

The rule is unchanged: **close issues by merging, never by hand.**

### Linking the issue is a check, not a courtesy

A pull request labelled `type:story` or `type:defect` must say `Closes #n`
(or `Fixes`/`Resolves`) **in its body**. PR hygiene fails without it.

Two things make this stricter than it looks:

- Naming the issue in prose — "From #19:" above the acceptance criteria — does
  not count. `close-linked-issues.yml` reads the keyword, not the number.
- Putting the keyword in the merge commit message does not count either. The
  workflow reads the pull request body, and GitHub itself ignores the keyword
  entirely for pull requests into a non-default branch.

This rule exists because exactly that happened on Day 2: #19 shipped in #26 and
stayed open, and the log nearly recorded a closure that had not occurred.
