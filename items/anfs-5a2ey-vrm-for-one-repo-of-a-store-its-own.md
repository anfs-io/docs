---
type: item
id: anfs-5a2ey
title: "vrm for one repo of a store: its own checks, its own items in the notes, version outside the repo"
kind: bug
state: draft
unit_id: workflow
name: outpost
created_at: "2026-12-31T12:03:05+08:00"
generated: {by: claude, at: "2026-12-31T12:03:06+08:00"}
---

# vrm for one repo of a store: its own checks, its own items in the notes, version outside the repo

## Why

rws/technical, releasing rws-io/terraform-provider-rws with vrm (rws-94cq), three reports (2026-12-31):
1. **03d3544e**: the gate runs none of a repo's own checks (a Go repo's tests and lint count for nothing); the freeze reads the last CI run on main and only notes it when there is none. Wanted: a `check:` command per part, or the gate reading CI, with "no run found" able to stop it.
2. **0baf7c20**: a release's notes and reconcile can't be limited to its own repo's items (an entry's `repos:` narrows the commits only): one repo's reconcile is blocked by unrelated items, and the notes list the whole store's closed items, **private titles included**, so they can't be published in a public repo.
3. **aa9345e9**: the freeze doesn't raise `version:` in a release.yml kept outside its parts' repos (rws's is in rws/extensions; the part is the provider's repo).

## What

Each with a test. 2 first: a release's items are those whose commits (Dsm-Item trailers) touch its parts' repos, or that name them (`repos:`), never the whole store's; notes that would publish an item not tagged public, or of a private store, are refused at the gate. 1: a part's `check:` command run by the gate, and CI's state read with "no run found" a failure the release.yml can set. 3: the freeze writes `version:` wherever the release.yml lives.
