---
type: item
id: anfs-54g1f
title: "One path helper in the ui-kit: path(record) from ActiveModel's route key, as Rails has"
kind: task
state: draft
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
  it). It needs the ui on anfs-model's records rather than the SDK's raw results.
- Check (*unsure*): for a namespaced class (`Anfs::Item`) Rails derives `anfs_items`; anfs-model's
  base sets `model_name` without the namespace if it does not already, so Rails and the ui both
  get `items`.
- Paths follow the standard: REST, plural, no tool segment (elk, anfs-m8uj0, Q1).
- Part of the ui milestone, dill (anfs-l3ntf).
