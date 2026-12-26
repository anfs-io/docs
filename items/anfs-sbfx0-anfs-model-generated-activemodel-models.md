---
type: item
id: anfs-sbfx0
title: "anfs-model: generated ActiveModel models over the SDK, apps keep only routes and permissions"
kind: plan
state: draft
unit: toolkit-api
alias: [milestone]
created: 2026-12-27
generated: {by: claude-code, at: "2026-12-27T00:05:30+08:00"}
---

# anfs-model: generated ActiveModel models over the SDK, apps keep only routes and permissions

anfs ships the whole Ruby stack an app needs on top of the toolkit API: the generated client (anfs-sdk,
as today), generated ActiveModel models over it, and later shared Phlex components. Each app keeps
only routing, permissions and controllers: anfs's Roda ui, and partitia, whose anfs engine shrinks to
a thin Rails adapter. Agreed with the person in conversation, 2026-12-27.

## The shape

| Layer | Owner | What |
|---|---|---|
| Routes, permissions, controllers | each app: anfs's ui (Roda), partitia (Rails) | the app's own |
| Components (later, its own item) | anfs (anfs-ui-kit's views, split from its Roda plugin) | Phlex parts both apps render |
| Models | anfs (new gem, `anfs-model`) | ActiveModel over the SDK, generated: `where`, `find`, `create`, `save`, `destroy`, `errors`, relations |
| Client | anfs (`anfs-sdk`, generated) | one method per command, typed results, transports |
| Commands | each tool | the authority: what is valid, what is written |
| Store | dsm's store layer (`store: dsm`) | the adapter: files and one git commit per write |

The models hold no logic of their own: a command refuses what is invalid and the model shows it as
`errors`. The goal, in IRB:

```ruby
require "anfs/model"
Anfs::Space.where(organization: "anfs")     # wsm.space.list(spec: "anfs/")
Anfs::Space.find("anfs").children           # the tree from the path, not the parent column
Anfs::Item.where(space: "anfs", state: "draft")
item.state = "done"; item.save              # wim.item.update, the changed fields only; false + errors on a refusal
```

## Why

- One definition of each record for the ui, partitia, IRB and scripts; the ui's own filtering
  (`org.owns?`, the children regex in `containers/ui/organization_routes.rb`) goes.
- Generated: a new command is a model method at the next generate; no work per tool.
- cnfs stops churning on anfs renames (the wim split needed a 21-file cnfs patch).
- Editing in both apps (coming) needs `save`, field errors and a stale-edit check: none exist.

## Questions (the agent proceeds on each Rec; the person may overturn)

1. **The gem:** `anfs-model`, in the sdk repo beside `ruby/` and `ui-kit/`, depending on anfs-sdk
   and activemodel (a loose requirement, for partitia's Rails). Rec: yes.
2. **Generated** from the schema's grammar: a noun with `list` and `show` is a model (`list` is
   `where`/`all`, `show` `find`, `create`, `update` `save`, `remove` `destroy`); other verbs are
   instance or class methods; hand-written overrides only for what the grammar can't say (a key
   that isn't `id`, the space tree). Rec: yes.
3. **Not a database:** a minimal Relation that raises on a filter the command lacks; no lazy
   associations that look free; explicit `preload` as one call. Rec: yes.
4. **Stale edits:** a result carries its version (the record's file blob hash, or its commit); the
   tool's `update` takes the version read and refuses on a mismatch (its own error code); the model
   raises a stale-object error. dsm's store layer and wim first, the convention in core. Rec: yes.
5. **Field errors:** core's cli.sh gains a JSON error shape with `field` and `code`, so a model can
   `errors.add(field, ...)`; tools adopt it as they are touched, wim and wsm first. Rec: yes.
6. **The cache below the models:** the ui-kit's read cache (stale while read again) moves into the
   SDK's client, so every consumer shares one policy. Rec: yes.
7. **Components:** their own item, after the models settle. Rec: yes.
8. **partitia:** its anfs engine becomes a thin Rails adapter (config, errors to HTTP statuses,
   `Rails.event`, spans) over anfs-model; its five models go. A cnfs patch, handed back (tier 3).
   Rec: yes.

## Steps

1. Plan: the inventory of nouns that fit the grammar and those that don't, the version and error
   conventions, the cache's move; written into this item.
2. anfs-model, generated, with its tests (the SDK's fake transport), for every core noun.
3. Versions and the stale-edit check in dsm's store layer, wim and wsm.
4. Field errors in cli.sh; wim and wsm adopt them.
5. The cache into the SDK's client; the ui-kit reads through it.
6. The ui's plugins and routes on the models, where they read or write records (the drift removed).
7. The cnfs patch for partitia (handed back).

**Blocked by:** nothing.
