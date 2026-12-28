---
type: item
id: anfs-54g1f
title: "One path helper in the ui-kit: path(record) from ActiveModel's route key, as Rails has"
kind: task
state: ready
unit: ui
alias: [nectar]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T17:44:44+08:00"}
---

# One path helper in the ui-kit: path(record) from ActiveModel's route key, as Rails has

## Spec

The person (2026-12-28): a Rails-like path helper, a record in and its RESTful path out. Rails
already has it for anfs's records: anfs-model (the SDK's `sdk/model`) makes every record an
ActiveModel model (`ActiveModel::API`, `to_param`), so in a Rails app such as Partitia,
`link_to item.title, item`, `polymorphic_path(item)` and `url_for(item)` work from
`model_name.route_key` and `to_param`, given `resources :items`.

- The Roda ui gains the same: one generic `path(record)` in the ui-kit, from the record's
  `model_name.route_key` and `to_param`, placed in the request's space (`place_path`), so no
  plugin declares a path per kind (the Roda apps standard's "URLs: the path plugin" then points to
  it).
- **Over today's results until the anfs-model move** (padlock Q4): the ui does not use anfs-model
  yet, so `path(record)` is built now over the SDK's results as they are, their `model_name`
  (route key and param, from the result's kind and id) supplied by the helper; the move onto
  anfs-model's records is cloud (anfs-7dl17), after piglet and flicker, and makes `path(record)`
  final on the records' own `model_name` and `to_param`.
- Check (*unsure*): for a namespaced class (`Anfs::Item`) Rails derives `anfs_items`; anfs-model's
  base sets `model_name` without the namespace if it does not already, so Rails and the ui both
  get `items`.
- Paths follow the standard: REST, plural, no tool segment (elk, anfs-m8uj0, Q1).
- **Proven** as dill's Plan says (padlock Q5 as amended).
- Part of the ui milestone, dill (anfs-l3ntf), its phase 1; started now, beside the rename job
  (padlock Q4).

## Log

### 2026-12-28

- state: draft → ready (claude-code): padlock (anfs-60e8g) Q4: dill's phase 1, now, over today's results
- padlock (anfs-60e8g) applied: built over today's results until the anfs-model move, filed as cloud (anfs-7dl17), which makes path(record) final (Q4); now, in dill's phase 1; proven as dill's Plan says (Q5 amended).
