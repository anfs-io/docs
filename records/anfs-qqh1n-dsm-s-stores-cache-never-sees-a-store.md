---
type: item
id: anfs-qqh1n
title: "dsm's stores cache never sees a store that appears after it was built (a space moved or installed)"
kind: bug
state: done
unit_id: 1y234rcrkc
name: buzzard
created_at: "2026-12-27T04:30:54+08:00"
closed_at: "2026-12-27T04:30:54+08:00"
generated: {by: claude-code, at: "2026-12-27T04:19:56+08:00"}
---

# dsm's stores cache never sees a store that appears after it was built (a space moved or installed)

dsm's stores cache (`stores.tsv`, `#dsm stores v2`) built while a space was being moved (04:12, 2026-12-27: `anfs` to `anfs/technical`, then `wsm install`) kept leaving out the moved space's store: `dsm store list` had no anfs store, and `dsm store show --space anfs/technical` said "no space's dsm.stores names it", though its space.yml names `docs` and `docs/.anfs/store.yml` exists.

At build time the space was known (its space.yml in the source) but not installed (no space.yml link in the spaces home) and its docs not listed with a clone, so: no store row, a `#t anfs/technical` row with no directory, and nothing watched where the space's link and the store's clone would appear (its directory already existed, so the watched parent's mtime did not change). The cache stayed fresh until deleted.

Fix: a space not installed has the place of its space.yml link watched (`#a`), and a space's docs store not cloned here has its clone's place watched (`#a`), so the cache is found again once either appears.

## Log

### 2026-12-28

- Alias sardine renamed buzzard (pasture Q13's note, filed as walnut, anfs-wzp7s: an alias is never reused): sardine had been given again to anfs-ftkl4, which keeps it, this item being closed and named nowhere by it.

### 2026-12-27

- state: ready → done (claude-code)
- Fixed (kernel 2a8b8ba0): stores.sh watches a space not installed at <spaces>/<id>/space.yml and an installed space's uncloned store at its clone's .git (#a); reproduced and tested in packages/dsm/tests/stores.bats (3 tests); dsm suite 97/97, ownership, layering, calls pass
