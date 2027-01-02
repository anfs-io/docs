---
type: item
id: anfs-7dl17
title: "The ui on anfs-model's records, not the SDK's raw results; path(record) made final on them"
kind: task
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-j46zc, anfs-ts6zw, anfs-8a2g5]
name: cloud
created_at: "2026-12-28T19:14:23+08:00"
generated: {by: claude-code, at: "2026-12-28T19:14:15+08:00"}
---

# The ui on anfs-model's records, not the SDK's raw results; path(record) made final on them

Filed from padlock (anfs-60e8g) Q4: the move onto anfs-model is an item of its own, after piglet
and flicker, and before nectar's (anfs-54g1f) `path(record)` is final.

## Spec

The anfs ui reads anfs-model's records (the SDK's `sdk/model`: ActiveModel models) in place of the
SDK's raw results. Today it does not use anfs-model at all: no `require "anfs/model"` in
`containers/ui` or any plugin, no activemodel in `containers/ui/Gemfile`, and
`sdk/model/anfs-model.gemspec` depends on activemodel >= 7.1.

- **After piglet** (anfs-j46zc): anfs-model has no models yet for questions or documents, the two
  records the ui shows most.
- **After flicker** (anfs-ts6zw): the SDK rebuilt once after the REST grammar.
- **After seaside's Step B** (anfs-2ie2u, section 7 and its Decided lines of 2026-12-29): the
  models built from Quire's schema at load (no generated model files, Q2), their associations
  lazy with `preload` only (Q3), a `Store` model and `store:` on every call (Q5; spring,
  anfs-rg1oy), an external value a GlobalID and `StoreNotReachable` when its store is not here
  (Q6). The ui's item page reads `item.unit`, `item.blocked_by` and `item.blocks` (the open ones a
  filter, `item.blocked_by.open`), preloaded; it never resolves an id itself.
- **Its page tests run under `strict_loading`** (seaside Q8): Rails' names
  (`Model.strict_loading`, `record.strict_loading!`, `StrictLoadingViolationError`,
  `action_on_strict_loading_violation = :log` outside the tests), plus a call budget per page
  counted through `Transport::Fake`: a page that reads an association a row without preloading
  fails. An extension file of the ui's own may add scopes and a form's validations to a built
  class, never a rule the tool holds.
- **The gem is anfs-model** here; quire-record (seaside Q10, Q11) is extracted from it after this
  item proves the associations in the ui.

- **path(record) made final**: nectar builds it over today's results with `model_name` supplied by
  the helper (padlock Q4); here it reads the records' own `model_name.route_key` and `to_param`,
  and the stand-in goes.
- **The person's steps**: the new gem in the ui's Gemfile is reviewed by the person (the Gemfile's
  rule), and `anfs ui restart`, which installs it (`containers/ui/README.md`), is the person's: the
  job hands both back.
- **Proven** as dill's Plan says (padlock Q5 as amended): the ui's suite in the dev image, a job's
  own ui on its own port.
- Outside dill's (anfs-l3ntf) phases: dill's phase 1 had it, and padlock Q4 made it an item of its
  own, waiting on piglet and flicker.

## Log

### 2026-12-30

- Its items list and item page on the models fold into keel (anfs-klmu0), with robin and dsmd; this item keeps the rest of the pages and path(record) made final; keel proposes its blocked_by_ids as [anfs-j46zc, anfs-klmu0] (flicker and robin out: keel Q5, Q8), not changed here.

### 2026-12-29

- Amended to seaside (anfs-2ie2u, section 7 and its Decided lines of 2026-12-29): after Step B (Waiting on: not filed yet, blocked_by_ids gains it when it is); the item page on item.unit, item.blocked_by and item.blocks, preloaded; models built from the schema at load (Q2), preload only (Q3), Store and store: (Q5, spring), GlobalID and StoreNotReachable (Q6); page tests under strict_loading with a call budget (Q8); quire-record extracted after this (Q10, Q11).

### 2026-12-28

- Filed from padlock (anfs-60e8g) Q4: the ui's move onto anfs-model's records, after piglet (anfs-j46zc) and flicker (anfs-ts6zw), before nectar's (anfs-54g1f) path(record) is final.
