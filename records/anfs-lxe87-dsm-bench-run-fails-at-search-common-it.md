---
type: item
id: anfs-lxe87
title: "dsm bench/run fails at search.common: it names items_fts, schema 18 has records_fts"
kind: bug
state: draft
unit_id: 1y234rcrkc
name: linden
created_at: "2026-12-29T22:57:34+08:00"
generated: {by: claude, at: "2026-12-29T22:57:35+08:00"}
---

# dsm bench/run fails at search.common: it names items_fts, schema 18 has records_fts

dsm's bench/run fails on main at search.common: its SQL names items_fts, which the index's schema 18 no longer has (records_fts). Found by lifeboat's baseline (anfs-sujq3, 2026-12-29), which used bench/scale without it. Fix the bench's SQL with a test that runs bench/run's search set on a small store.
