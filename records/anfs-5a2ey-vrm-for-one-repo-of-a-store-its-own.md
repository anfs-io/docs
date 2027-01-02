---
type: item
id: anfs-5a2ey
title: "vrm for one repo of a store: its own checks, its own items in the notes, version outside the repo"
kind: bug
state: draft
unit_id: cqcsqv8hpd
name: outpost
created_at: "2026-12-31T12:03:05+08:00"
generated: {by: claude, at: "2026-12-31T12:03:06+08:00"}
needs: person
---

# vrm for one repo of a store: its own checks, its own items in the notes, version outside the repo

## Why

rws/technical, releasing rws-io/terraform-provider-rws with vrm (rws-94cq), three reports (2026-12-31):
1. **03d3544e**: the gate runs none of a repo's own checks (a Go repo's tests and lint count for nothing); the freeze reads the last CI run on main and only notes it when there is none. Wanted: a `check:` command per part, or the gate reading CI, with "no run found" able to stop it.
2. **0baf7c20**: a release's notes and reconcile can't be limited to its own repo's items (an entry's `repos:` narrows the commits only): one repo's reconcile is blocked by unrelated items, and the notes list the whole store's closed items, **private titles included**, so they can't be published in a public repo.
3. **aa9345e9**: the freeze doesn't raise `version:` in a release.yml kept outside its parts' repos (rws's is in rws/extensions; the part is the provider's repo).

## What

Each with a test. 2 first: a release's items are those whose commits (Dsm-Item trailers) touch its parts' repos, or that name them (`repos:`), never the whole store's; notes that would publish an item not tagged public, or of a private store, are refused at the gate. 1: a part's `check:` command run by the gate, and CI's state read with "no run found" a failure the release.yml can set. 3: the freeze writes `version:` wherever the release.yml lives.

## Done

Landed on anfs/kernel main in e43f36f6 (not pushed):
1. 0baf7c20: the gate passes rsm the parts' checkouts (`rsm fact list|report run --repos`); narrowed, the items are those whose commits touch those repos or whose `repo_names` name one, the rest in no fact. Published notes hold only items tagged `public` (`notes.items: public`, the default; `all` for a public store's): anything else is a gate fail. anfs's own release says `items: all`.
2. 03d3544e: a part's `check:` runs in its checkout at the cut's commit as a gate row; `ci: required` makes no CI run at the cut a failure of the freeze's ci step.
3. aa9345e9: freeze's `resource` step sets `version:` in a release.yml no part holds, committed in its own repo, never pushed.

**Needs the person:** Q1-Q4 on where "public" lives and what a release's notes and reconcile leave out. Rec: yes to all (as built).

## Log

### 2026-12-31

- e43f36f6 on anfs/kernel main: rsm --repos narrows a release's items to its parts' repos (0baf7c20), notes.items public|all, parts' check: and ci: required (03d3544e), freeze's resource step sets version: outside the parts (aa9345e9); Q1-Q4 for the person
