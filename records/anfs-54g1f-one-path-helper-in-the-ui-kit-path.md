---
type: item
id: anfs-54g1f
title: "One path helper in the ui-kit: path(record) from ActiveModel's route key, as Rails has"
kind: task
state: done
unit_id: 8mw2aomzbf
name: nectar
created_at: "2026-12-28T17:44:53+08:00"
closed_at: "2026-12-28T20:21:39+08:00"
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

- state: ready → done (claude-code)
- Done (job nectar-paths, merged ff-only; kernel 2c0fffca..9749bb72, sdk d5409ec..07c367a). sdk 07c367a: the ui-kit's Anfs::RecordPaths, one loop over the kinds register: each kind's <noun>_path(id, **query) and Roda's path(record) for the SDK's typed results of its noun (ListResult, ShowResult), /<kind>/<id> (the kind's plural name, no tool segment) placed by place_path; a record's id its to_param, else id, its noun's field, name, path; model_name(record) as Rails's, a model's route_key when it has one (anfs-model's move is anfs-7dl17's). A name the app already has is left (the plugins'). kernel 9749bb72: App.record_paths! at boot (config.ru, before freeze; the tests over the fake register); agm's harness and job and fleet's node path declarations removed (the loop's give the same links); agm's views still link harness_path(name), job_path(name): their rows are AgmUi's own Data, not the SDK's results, so path(row) waits on anfs-model. Kept: wim's item, unit, answers and dsm's doc, notice, responses, which carry a record to its store's space (repo:); when the ui reads anfs-model's records, each carrying its scope, path(record) can place by the record's own space and they go (anfs-7dl17). docs 874d171: the Roda apps standard's 'URLs' says it. Tests: containers/ui/test/record_paths_test.rb (5 runs, 38 assertions); the ui's suite in the dev image 404 runs, 3 failures, 1 error, the same as main's (app_test 578, 757, help_contents 58, kinds StatusMeaning); plugin-test agm 15/15 (RuboCop: jobs_test.rb:60's line length, as main), fleet 4/4, wim 1 failure and dsm 1 failure as main (dimple Q1; anfs-27ucm); tests/ownership.sh, layering.sh, calls.sh 0. Headless (Playwright's headless shell, trial ui on 9295, bus nats://127.0.0.1:9): Harnesses, a harness, Jobs, a job, Nodes, Items, an item, Docs, Register at 1440x900 and 390x844, light and dark: 0 errors, 0 4xx; 60 record links each 200; every link identical to main's trial's (but the store's own new standard). Timings (Q17; cold, warm median): item page main 17.6/10.4 s, 23/8 ms, branch 11.0/10.2 s, 8.5/8.6 ms; document page main 10.9/10.8 s, 20.7/20.7 ms, branch 10.7/11.2 s, 19.7/19.9 ms: within 25%. Undo (Q16): git -C kernel revert 9749bb72 and git -C sdk revert 07c367a (then vendor the ui-kit again). The live ui needs a restart to run it (the coordinator's). Not done: fleet-ui keeps its vendored ui-kit (it runs no loop).
- Plan (job nectar-paths: kernel, sdk; padlock Q4, Q16, Q17): 1. ui-kit (sdk ui-kit/lib/anfs/record_paths.rb): Anfs::RecordPaths, one loop over the kinds register: for each kind a Roda named path <noun>_path(param, **query) = place_path('/<kind>/<param>'), its route key the kind's name (plural, REST, no tool segment: items, register, harnesses), and Roda's path(record) for today's results: each SDK result class of the kind's noun (Anfs::SDK::Tools::<Tool>::<Noun>::*Result), its param to_param, else id, else the field named for its noun (job, harness, package), else name, else path; a record with model_name (anfs-model, cloud anfs-7dl17) by its route_key. A name a plugin already declares is left to it (one that carries a record to another store's space: wim's item and unit, dsm's doc and notice, repo:). 2. kernel: the ui-kit vendored; the ui's app.rb runs the loop over the register (Anfs::Register.kinds, read once at boot), the tests over the fake register (test_helper; the plugin apps inherit it); agm's harness and job declarations go (the loop's), its views link path(harness), path(job); the testing fake's register gets agm's harnesses and jobs. 3. docs: the Roda apps standard's 'URLs: the path plugin' points to it. Tests: containers/ui/test/record_paths_test.rb (named paths placed in Admin, an organisation and a space; path(row) of a typed result; a plugin's own name kept; no tool segment), the ui's suite in the dev image, bin/plugin-test for agm, wim and dsm; headless: the agm Harnesses and Jobs pages and an item page on a trial ui of the branch, their links; timings Q17 (item and document pages, cold and warm, main then branch). Undo (Q16): git revert of the merge's commits on kernel and sdk main. Done when: the loop gives every kind's path and path(row), agm's two declarations are gone with its pages' links unchanged, tests as main, timings within 25%; the store carry (wim's and dsm's repo:) is the person's to decide, written on the item.
- state: draft → ready (claude-code): padlock (anfs-60e8g) Q4: dill's phase 1, now, over today's results
- padlock (anfs-60e8g) applied: built over today's results until the anfs-model move, filed as cloud (anfs-7dl17), which makes path(record) final (Q4); now, in dill's phase 1; proven as dill's Plan says (Q5 amended).
