---
type: item
id: anfs-0iq1y
title: "The gates: fast static checks at commit, the whole at release; versions bumped at release only"
kind: plan
state: draft
needs: person
unit: toolkit-api
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T08:51:44+08:00"}
---

# The gates: fast static checks at commit, the whole at release; versions bumped at release only

**Decided:** (the person, 2026-12-25)

1. The principle: pre-commit and commit-msg are fast, static checks of what is being committed (a
   second or so): manifests, layering, ownership, a valid trailer block (refused, not warned). The
   release checks the whole: the full suite, performance (anfs-vez6n), versions, the hooks' path.
2. Versions are bumped at the release only. The pre-push bump (`vrm bump --pre-push`, core's
   `anfs.bump patch`) dates from before there were releases, when every commit on a development
   machine was a change to its packages: it goes, and the freeze sets the versions.
3. The release gate checks each part's repo has a working core.hooksPath (with the stale-path
   fix, anfs-46eb9's follow-up: the hooks ran nowhere after core moved).

The person's proposal, agreed by Claude (2026-12-25): every tool gets a `git` group from core's
cli.sh, as it gets `--json`: `<tool> git ls` (its own kind's history: rows of commit, date,
author, subject, trailers and files, through table.sh's filters, `--json`, `--limit`; a tool adds
its own columns, such as ppm's version at each commit; scoped to the files its `meta.kinds[]`
declares, so a tool reads git only for its own records) and `<tool> git check <hook>` (what that
tool checks at pre-commit, commit-msg or pre-push; empty for most). The hook runner then only runs
`<tool> git check <hook>` for each installed tool, with no paths and no linked hook pieces. rsm
reads versions through `ppm git ls`; dsm's `log` and `commits` fold into `dsm git ls`.

**Needs the person:** the names: `<tool> git ls` and `<tool> git check <hook>` (Claude: yes;
`ls` as every list, `check` as `anfs tool check`)?
