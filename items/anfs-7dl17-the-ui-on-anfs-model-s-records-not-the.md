---
type: item
id: anfs-7dl17
title: "The ui on anfs-model's records, not the SDK's raw results; path(record) made final on them"
kind: task
state: draft
unit_id: ui
blocked_by_ids: [anfs-j46zc, anfs-ts6zw]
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

### 2026-12-28

- Filed from padlock (anfs-60e8g) Q4: the ui's move onto anfs-model's records, after piglet (anfs-j46zc) and flicker (anfs-ts6zw), before nectar's (anfs-54g1f) path(record) is final.
