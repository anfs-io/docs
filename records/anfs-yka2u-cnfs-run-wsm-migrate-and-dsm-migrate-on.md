---
type: item
id: anfs-yka2u
title: "cnfs: run wsm migrate and dsm migrate on its spaces and docs stores (dsm 0.1.0)"
kind: task
state: dropped
unit_id: 1y234rcrkc
name: laser
created_at: "2026-12-20T09:03:54+08:00"
closed_at: "2026-12-29T15:40:04+08:00"
---

# cnfs: run wsm migrate and dsm migrate on its spaces and docs stores (dsm 0.1.0)

The records moved to dsm in core (anfs-hgiui, phase 2a: core/dsm 0.1.0, wsm 0.24.0, `stack/chorus`
0.34.0). A docs store now keeps its own settings in `.anfs/store.yml` beside `.anfs/id`, and its
commits carry `Dsm-Item: <id>`. dsm still reads a store that has not moved yet, but `dsm lint`
reports an error naming `dsm migrate`, and its items' progress is not read
(`-`) until the store is migrated. anfs-dev/docs and rws/docs are migrated; cnfs's are not, and
only cnfs's agents edit cnfs.

## What cnfs runs

On a host with core and stack pulled, and `ppm install core/dsm` done:

1. `wsm migrate` on each of its spaces, from cnfs's source, then commit the space.yml files there.
   It copies `guard.also` to `stores.also` (the repos beyond the space's tree whose commits count
   for its items; dsm reads only that key) and moves anything still in the old shape.
2. In each docs store's clone, `dsm migrate --commit`. It writes `.anfs/store.yml` from
   `chorus.yml`, which keeps only rsm's keys (`report:`) or is removed. It moves the README's
   `chorus-format:` line into store.yml, gives the units' lists dsm's markers and writes
   `.anfs/commits-map.tsv` (the commits whose `Chorus-Item:` names an item, so they keep
   counting). It also fills `stores.also` in the space.yml when step 1 did not.
3. `dsm lint` in each store: no errors. Compare `dsm list --json` progress with what it was
   before (it should match).
4. From then on, commits carry `Dsm-Item: <id>`. A host still on `stack/chorus` 0.33 writes
   `Chorus-Item:`: run `dsm migrate` again once it is updated, so those commits get mapped too.

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): done in cnfs's repos (see the log), where the reconcile cannot see

### 2026-12-25

- state: ready → done (claude-code): done in cnfs: its spaces are marketing and technical, their space.yml by today's blocks (cnfs/anfs 09fe102, wsm migrate; e12449f); technical's docs store migrated (cnfs docs 510f9f4 dsm migrate, a870e6b 2.1, dbe232d 2.6), dsm validate clean; marketing has no docs store
