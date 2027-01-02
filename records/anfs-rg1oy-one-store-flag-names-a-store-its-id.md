---
type: item
id: anfs-rg1oy
title: "One --store flag names a store (its id, repository id or label); --repo goes"
kind: task
state: done
unit_id: 1y234rcrkc
needs: person
name: spring
created_at: "2026-12-29T16:49:34+08:00"
closed_at: "2026-12-29T19:18:17+08:00"
generated: {by: claude, at: "2026-12-29T16:49:34+08:00"}
---

# One --store flag names a store (its id, repository id or label); --repo goes

## Goal

One flag names a store (seaside anfs-2ie2u Q5, the person 2026-12-29): `--store <store>` on every tool (wim, dsm, vrm, rsm and the rest), taking any of a store's names: its store id (`.anfs/id`), its wsm repository id (`anfs/docs`), its label. The store engine resolves all three (`REF_BYID`, refs.sh).

## Scope

1. `--repo` goes from every tool that has it, with its help, completions, tests and the RPC methods' params (`repo:` becomes `store:`); no alias.
2. `--space` stays: it names a space, and its store is meant.
3. The SDK (flicker) passes `store:` the store id on every call; the spike's `Store` model holds only it.
4. The skills (dsm, wim, agm), the docs and the glossaries on the one flag.

## Left open

**Needs the person:** spring Q1, the outputs' and the ui's own repo. The flags and params are
done; what still says repo for a store is not a flag: `dsm count` and `wim count` rows' `repo`
(the `--store` as asked; `store` there is the label), the ui's projects' `repo` (a store's wsm
repository id) and its pages' `?repo=` form field. No name was decided for them. Rec: a task of
its own: the count rows say `source_id` (dsm store list's name for a store's repository id,
resolved), the ui's `Project#repo` becomes `Project#source_id` and its form field `store`.

## Log

### 2026-12-29

- state: draft → done (claude)
- Merged kernel 4c1a4e42..79f480f7 and sdk a5369f2: one --store names a store (id, wsm repository id, label); --repo gone where it named one
  Merged: kernel 4c1a4e42..79f480f7 (cli.sh's CLI_OWN_FLAGS and CLI_GIT_REPO_KIND=none; dsm, wim, rsm, vrm, cxm on `--store`; the dsm and wim ui plugins on `store:`, the SDK vendored at sdk@a5369f2; the skills), sdk a5369f2 (the schema and stubs from the job's kernel; the generator reads a list's filters from x-anfs-param). `--store <store>` takes a store's id, its wsm repository id or its label on every command that had `--repo` for a store (dsm's git group too); `dsm store show|path|cd <store>` take any of its names as their argument. On the lists whose rows carry a store (dsm search, list, ref list, store list, git history list; wim list, graph show) `--store` is the store read, not a glob over the rows' store: `dsm search --store X --here` is X's own. `--space` stays; no alias.

  Left alone (not a store): the git group's and the validate family's `--repo <dir>` on every tool (vrm's relay of `validate --at --repo`, rsm's `git history list --repo`), `anfs setup`/install.sh `--repo <url>`, ppm's `--repo` (file claim, git diff), `agm message send --repo` and `agm job` repos, wsm's repositories, the ui's `?repo=` form field and projects' `repo`, the count rows' `repo` (spring Q1), fleet-ui's vendored SDK (12-28, not re-vendored), the quire-orm spike (unmerged; no `repo:` call), the glossaries (no flag in them).

  Tests (each against main's known fails, same set): dsm 19 files, wim 12, rsm 5, vrm 7, cxm 1, core git-api, table, rpc-declared (13, on main), registry (41-43, 52, 75/76, 77/78, 78/79, on main; the new CLI_OWN_FLAGS test ok), tool.bats; rsm run.bats 4 on main. ownership, layering, calls: exit 0. anfs tool validate: dsm and wim fail the rules main fails (help lengths now at or under main's), rsm, vrm, cxm, core pass. Plugins: dsm 41 runs 1 failure, wim 115 runs 1 failure (both on main), agm 15 runs 0 (its RuboCop offense on main). The ui suite: 413 runs, 3 failures 1 error, the same 4 as main. sdk ruby 96 runs 0 failures (RuboCop's 2 offenses on main), model 32 runs 0 failures. ui-kit's suite not run (its bin/test is a podman run outside the brief's exceptions; 2 lines of its rpc_test changed). Not pushed; the live ui needs a restart.
