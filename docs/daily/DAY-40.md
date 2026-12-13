# Day 40 — Two days of work attributed to nobody

**Date:** 2026-12-13 · **Phase:** 9, the v1.1 backlog · **Roles on point:** Developer, PM

## Planned

Continue, and look at why the owner's contribution graph does not show what
he has been doing.

## Delivered

- **The commit identity fixed** — two working days were authored with an
  address that may not be on the GitHub account
- The retrospective's contribution figures **measured rather than
  remembered**, forty days after they were last written
- Day 39's Azure prediction checked, and it did not come true
- `docs/WORKFLOW.md` gains the clone step that prevents a recurrence

## The graph was not lying; it was not being told

Two things decide whether work appears on a contribution graph: the branch
and the author.

**The branch is fine.** GitHub's default branch here is `develop`, which
ADR-007 chose on Day 2, so everything merged counts. Had the default been
`main` — the usual arrangement — forty days of work would have shown as
nothing until a release.

**The author is not.**

```text
238  Jabulile_Dev <149479613+Jabulile1704@users.noreply.github.com>
  4  Jabulile_Dev <jabu.mashibs@icloud.com>
```

The four:

| | |
|:--|:--|
| 2026-11-25 | `docs: show the app, and stop describing one that does not exist` |
| 2026-12-08 | `test(azure): term 3 was a sentence for six weeks…` |
| 2026-12-08 | `fix(deps): nine advisories that arrived while nothing was being built` |
| 2026-12-08 | `docs: record the nine advisories the gate caught mid-day` |

Day 38's README and the whole of Day 39. **A commit whose author address is
not on the account counts as a contribution to nobody** — it is in the log
and nowhere else.

The cause is one missing line. This repository has no local `user.email`,
so it falls back to the global one. The 238 earlier commits had an override
and at some point it went away.

### The fix, and the one not taken

```bash
git config --local user.email "149479613+Jabulile1704@users.noreply.github.com"
```

Done, and written into `docs/WORKFLOW.md` so a fresh clone does not repeat
it.

The four existing commits are **not** being rewritten. That would mean
force-pushing a protected default branch to repair a cosmetic record, and
`enforce_admins` has been on since Day 30 precisely so that is hard. Adding
`jabu.mashibs@icloud.com` to the GitHub account and verifying it credits
them retroactively — the history keeps saying who did the work, and the
account agrees those are the same person.

**And nothing is being backdated.** Today's work lands on today's square.
Filling in the empty ones would be inventing a record of work that did not
happen, in a repository whose retrospective makes a point of saying the
work happened in bursts.

## Which it still does, now with numbers

The retrospective's section on this was written at v1.0.1 and says twelve
days, 19 to 30 October. Forty days stale. Counted today:

| | |
|:--|--:|
| Commits | 242 |
| Days with a commit | 30 |
| Span | 7 Sep – 8 Dec, 93 calendar days |
| Busiest day | 30 October, **29 commits** |
| Days with one commit | 3 |
| Days with ten or more | 8 |

The first commit is 7 September — `Initial commit` — and nothing followed
it for **41 days**. Real work runs 19 October to 8 December: 51 days, with
commits on 29 of them. The longest silence inside that is 12 days.

Eight days carry ten commits or more; three carry one. The original
paragraph's point holds and is sharper with figures: thirty filled squares
out of ninety-three would imply a rhythm that did not exist, which is why
the daily logs are the honest record and the graph is not.

## Day 39 predicted something, and it has not happened

ADR-024's credit was thirty days from 9 November, and Day 39 was written on
the eve of that expiring. Five days past it:

```text
az account show --query state   ->   Enabled
```

Still on. The ADR quotes Microsoft's own warning — *"your account and
services will be disabled"* — and five days after the arithmetic said so,
nothing has been disabled.

Nothing turns on this: the spike deployed no infrastructure, so there is
nothing to lose whenever it does happen. It is recorded because Day 39
treated 9 December as a fact when it was a date computed from a sentence on
a pricing page, and **a date derived from documentation is no more reliable
than the documentation** — which this project already learned on Day 30,
when the OSV docs quoted a release tag that did not exist.

## Open

Unchanged, and all of them need the owner rather than the code.

- **v2.2.0 unpublished.** The service-account key has still never
  downloaded.
- **#77** — the collective reminder, the only open issue.
- **The journal does not sync**, and the rota does.
- **Two real phones.** Still the only test of #75 that counts.
- **`rg-portfolio`**, which ADR-024's withdrawn instruction would have
  deleted.
- **Q5** — nobody fluent has checked the sayings' spelling.
