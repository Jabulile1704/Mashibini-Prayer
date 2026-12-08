# Day 39 — The instruction with a date on it pointed at the wrong thing

**Date:** 2026-12-08 · **Phase:** 9, the v1.1 backlog · **Roles on point:** Developer, DevOps

## Planned

Nothing scheduled. One thing in the repository had a clock on it, and the
clock runs out tomorrow.

## Delivered

- **ADR-024's term 3 tested for the first time**, six weeks after it was
  written as a sentence
- `test/architecture/azure_is_disposable_test.dart`, 4 cases, broken on
  purpose both ways
- **ADR-024's "delete the resource group" instruction withdrawn**, because
  it now names something it was never about
- A twelfth entry in the retrospective
- 888 tests, up from 884

## The clock

ADR-024 is dated 9 November and the Azure credit it was hedging against
runs thirty days. That is tomorrow.

The ADR had already decided what to do, which is the kind of foresight this
project keeps congratulating itself on:

> **When the credit lapses**, the expected action is to delete the resource
> group and remove the Function URL from the config. The app should need no
> code change for that, and if it does, term 3 was not honoured.

Two checkable claims. Both were checked.

## Term 3 holds, and nothing had ever asked

The ADR wrote its own test down:

> The suite runs with no `RemoteFiles` at all, and every feature passes. If
> a test ever needs Azure to be present, term 3 has been broken.

Six weeks, and nothing ran it. So it ran today, the honest way — by
deleting `azure_files.dart`, `remote_files.dart` and their suite outright:

```text
flutter analyze   No issues found!
flutter test      873 tests passed
```

873 of 884, the eleven missing being the suite for the thing deleted. **Term
3 was honoured the whole time.** That is the good answer, and until somebody
checked it was indistinguishable from the bad one.

### Making it standing, and what it cannot be

A suite cannot delete its own files, so the honest test is not expressible
as a test. What is expressible is the **condition that would make the
deletion fail**: a mention of Azure anywhere in `lib/` outside the seam, or
in any test but the seam's own.

A fourth case asserts the seam still exists, because without it the other
three pass by having nothing to find — which is the oldest mistake in this
repository and has its own section below the fold of the retrospective.

Broken on purpose both ways: a mention added to `main.dart` turned two red,
and removing a seam file turned the fourth red.

**When the real test cannot be automated, automate its precondition and say
in the file that that is what you did.**

## And the instruction would have deleted the wrong thing

`az resource list`:

```text
Name                    ResourceGroup    Type
jm-mashibini-portfolio  rg-portfolio     Microsoft.Web/staticSites
```

One resource group. One resource. **No Function App, no Storage Account.**

Two things follow. The smaller one: the SAS Function was never deployed,
which confirms Day 30's account of the authorisation bug as wrong code
rather than an exposure — now read off the live subscription rather than
recalled.

The larger one: `rg-portfolio` holds a static web app that has nothing to do
with this spike. **Following this ADR's own instruction, on the date it
specified, would have destroyed something it was never written about.**

### Which is Day 31 with the safety off

Day 31 found correct analysis sitting in prose with nothing able to act on
it, and the cost was that nothing happened. This is the same shape as an
*instruction with a date*, and the cost of acting on it is a deletion
nobody wanted.

| | The decision | What acting on it does |
|:--|:--|:--|
| Day 31 | drop the field when sync arrives | nothing — nobody read it |
| Day 39 | delete the resource group when the credit lapses | **deletes a resource it was not about** |

The generalisation is narrower than "documents go stale": **a decision that
names a thing rather than a property will, in time, name a different
thing.** "The resource group" was unambiguous when there was one and it was
the spike's. The words did not change. The world did.

So the instruction is withdrawn rather than corrected. There is nothing of
this spike to delete, lapsing costs nothing, and whether a portfolio site
should exist is a separate decision about a separate thing — and the
owner's, not this ADR's.

**Nothing was deleted today.** Reading the subscription is free; deleting
somebody's site because a six-week-old document said to is not the sort of
thing to do on a schedule.

## And the gate went off while I was writing about gates

The pull request for all of the above added a test file and three
documents. The CVE gate turned it red.

| Package | Advisories | Worst | Where |
|:--|--:|--:|:--|
| `websocket-driver` 0.7.5 | 8 | **9.1** | `test/rules`, via the Firebase harness |
| `fast-xml-parser` 5.12.0 | 1 | 5.3 | `azure/sas-function`, via `@azure/storage-blob` |

All nine published upstream in the fortnight since anything last ran. Both
packages are transitive with no direct upgrade, so both are pinned with
`overrides` — the same move `@grpc/grpc-js` needed on Day 30, and the same
honest description: a dependency pins a version with a published hole and
we are refusing to run it.

The timing is the point. **Nothing in this repository changed. Nobody
deployed anything. For two weeks it was carrying a 9.1**, and the only
reason that is a line in a daily log rather than a thing nobody knows is a
job added on Day 30 to answer a question the owner asked once.

It is also the first time the CVE gate has failed on something that was not
put there by the commit under test, which is what N9 was actually for.

Forcing a transport library from 0.7 to 0.8 under a test harness is exactly
the kind of override that breaks what it protects, so that claim was not
made from the lockfile: CI's `Security rules` job ran the twenty-eight
emulator tests against the new resolution and passed.

## What happens to the Azure code

It stays. It is disposable by test rather than by assertion now, it costs
one file in `lib/` and eleven tests, and `authz.ts` carries #133's
authorisation fix whether or not anything ever runs it. Removing it is a
tidy-up, not a deadline.

## Open

- **`rg-portfolio`.** Not mine to delete, and not what ADR-024 meant. The
  owner's call whether it stays.
- **v2.2.0 unpublished**, unchanged in two weeks. Still one service-account
  key, which has never downloaded.
- **#77** — the collective reminder, still the only open issue.
- **The journal does not sync**, and the rota does.
- **Two real phones.** Still the only test of #75 that counts.
- **Q5** — nobody fluent has checked the sayings' spelling.
