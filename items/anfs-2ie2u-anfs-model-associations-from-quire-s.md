---
type: item
id: anfs-2ie2u
title: "anfs-model associations from Quire's schema, across stores; then an ORM-over-git gem"
kind: plan
state: draft
unit_id: toolkit-api
name: seaside
refs: [anfs-g4rko, anfs-e1zqi, anfs-7dl17]
created_at: "2026-12-28T20:36:29+08:00"
generated: {by: claude-code, at: "2026-12-28T20:35:08+08:00"}
---

# anfs-model associations from Quire's schema, across stores; then an ORM-over-git gem

The person (2026-12-28): relations between records that "just work", ActiveModel-style, in the
SDK's model gem, references into other stores included. An object-relational mapper over git, in
the person's words: if it goes ahead, it becomes a gem of its own that follows our standards.
Built on quill (anfs-g4rko): ids opaque and resolved in their own store; a store's id at its root;
a reference that leaves its store is a separate field holding a pair (store id, record id);
Quire's schema declares each reference field's target kind; `Dsm-Store:` beside `Dsm-Item:` only
when the commit's repo is outside the store's space. A scope and no code: the work goes into the
items of the Quire chain and of the SDK, and the two new steps below.

```ruby
item = Anfs::Item.find("l3ntf")      # the primary id, in the current store
item.unit                            # belongs_to: a Unit (wim unit show)
item.after_items                     # has_many by its own ids (after:)
item.unblocks                        # the inverse: the items whose after: names it
item.epic.items                      # crag's epic, then its items
item.outside_after.first.resolve     # a pair (store id, id): the other store's item, or unresolved
```

## Spec

### What is there already

- **anfs-model has has_many and preload, by a filter of the target's list.**
  `sdk/model/lib/anfs/model/associations.rb:17-25` (a method that returns a Relation, never an
  attribute that looks free), `:34-45` (preload: one call with the keys as globs; `CannotPreload`
  when the filter takes none). One association is declared, by hand:
  `overrides/space.rb:13` (`has_many :items, ... by: :space`). No `belongs_to`, no has_many by an
  array of ids on the record, no through, nothing across stores; the generator emits none
  (`generator/lib/anfs_sdk_generator/model.rb`: only the schema's methods, `:52-60`).
- **sbfx0's Q3 holds the shape** (`items/anfs-sbfx0-...md:59-60`): not a database; no lazy
  associations that look free; `preload` as one call. Every association below is a method that
  returns a Relation or calls one show.
- **A model needs a list and a show** (`model.rb:70-74`): there is no Unit model, since wim has
  `wim.unit.list` and no show (sbfx0 `:122`), so `item.unit` waits on a `wim unit show`.
- **The store engine already indexes some links.** The kinds register has `links:` (`distro/lib/anfs/kinds.sh:42`):
  items declare `after` only (`packages/wim/package.yml:38`), not `unit`, `refs` or a later `epic`.
  dsm's index keeps them in `record_links(path, field, k, target)`, and the prose and `refs:` ones in
  `links(path, line, via, store, target)` (`dsm/.../index/index.sh:156`, `:171`).
- **The composite key exists as `refs:`.** FORMAT.md 2.11 (`dsm/FORMAT.md:609-645`) makes
  `{store: <store id>, id: <id>}` the canonical reference. The store id is the store's
  `.anfs/id` (this store's is `vl3fvukzbv`, committed in cb48b4a). `refs.sh:12`, `:83-88` maps a store
  id, or a wsm repository id, to its store (`REF_BYID`). 24 items use `refs:` today.
- **`after:` mixes the two today.** wim's `[lint: ref]` takes `<store id>:<id>` in `after:` itself
  (`wim/.../lint.sh:156-173`; a store that is not on this machine is a warning and reads as blocked).
  quill splits these into an outside field. No item in this store has a cross-store `after:`, so the
  split moves no data.
- **How a call is scoped.** A record keeps its scope (`repo`, `space`) for its show and its
  save (`base.rb:73-82`, `querying.rb:19-30`). `--repo` takes a wsm repository id: `wim list --repo
  anfs/technical/docs` works from `/tmp`, but `--repo vl3fvukzbv` fails ("no such wsm repository").
  `dsm.store.list` gives each store's `id`, `source_id` and `space`. The toolkit API has two
  grants, read and write (`runtime/go/cmd/anfsd/rpc.go:55-56`, `sdk/ruby/.../client.rb:81`), and
  nothing per space or organisation. One host's API serves every organisation's stores on it
  (`dsm store list`: anfs, cnfs, rws).
- **What a call costs** (measured on this machine today, wall clock, one run each): `wim show
  <id> --json` 1.35 s, `wim list --json` 0.68 s, `wim list --id a,b --json` 0.79 s, `dsm store list
  --json` 0.14 s. A page of 20 items that reads `after_items` without preload makes 20 shows,
  about 27 s; preloaded, it makes one list. The client's cache (`client.rb:24-33`, `:70-80`) keeps
  reads until a write.
- **Name clashes.** The paging cursor is `after` (`model.rb:35` HOW, `relation.rb:40`), and so is
  the field. `unblocks` and `blocked_by` are already derived attributes holding ids
  (`generated/wim.rb:20`, `:53-56`). An association cannot take those names while the attributes
  keep them (Q4).

### 1. The four layers: where each piece sits

| Layer | What it holds | What it gains | What never moves |
|---|---|---|---|
| Quire (the declaration) | each reference field's target kind and how many it holds (one or many), its inverse's name, and whether it is an outside pair | `x-quire-ref: {kind, inverse, outside}` on the fields of the JSON Schema (`unit`, `after`, `refs`, the outside `after` field; `epic` with crag) | never down: the store engine never learns a target kind or what an inverse means; never a path or the id's grammar (the store engine's, pasture Q13) |
| Tools: wim, dsm's commands (resolution and checks) | `[lint: ref]` over every declared reference field, from Quire's declarations, not only `after:`; a glob filter on the list for each reference and each inverse (`--unit` and `--after_item` exist; `--epic`, `--unblocks` are new); the outside pair resolved, and warned about when its store is not here | lint.sh's after-only check generalised; the commands the SDK calls are each one call | a check of a target's kind stays here; a client never resolves an id from a file |
| The store engine: dsm record, the index, git | the values, and the index of the links | `links:` names every reference field (`package.yml:38`); `record_links` gains a `store` column for pairs; `dsm record resolve` (id to path, in a store) and the store directory (store id to store) stay its own | it reads no Quire (dsm never depends on quire, pasture Q3); it knows "this field holds ids", never their kind. resin's ratchet holds this |
| SDK and client (the generated associations) | `belongs_to`, `has_many` by an array of ids, has_many by an inverse filter, through, the outside pair as a `Reference` | the generator reads Quire's schema (through quire's one read command, hearth padlock Q7) for the relations, and the OpenRPC for the methods; the runtime gains the kinds of association it lacks | it holds no rule: a refusal is the command's (sbfx0); never a file read (pasture Q10); the ui reads associations only through anfs-model (cloud) |

The one duplication is `links:` in wim's package.yml next to Quire's `x-quire-ref`. The store
engine must not read Quire, so the copy stays. hearth's tests hold the two equal (Q1).

### 2. What the SDK generator needs

- **Its inputs.** Quire's schema, through quire's read command, gives the reference fields with
  their kind, inverse and whether they are outside pairs. The kinds register maps a Quire kind to
  its noun and tool (`items`, then `wim`, then `wim.item`), from `kinds.sh` through its RPC
  (`anfs.kind.list`). The OpenRPC stays as it is, for the methods.
- **What it emits, per reference field:**
  - one value, such as `unit`: `belongs_to :unit`, which is the target's `find(value, **scope)`;
  - many values, such as `after`: `has_many :after_items, ids: :after_ids`, which is
    `Target.where(id: ids)` (wim's `--id` takes globs, so preload is one call);
  - the inverse: `has_many :unblocks, by: :after_item`, which is the existing `by:` form;
  - an outside pair: `references :outside_after`, a list of `Reference(store_id, id)`, each with
    `resolve`;
  - through, such as an epic's items through its child epics: `has_many :items, through:
    :children`, composed of two preloads.
- **It refuses at generate time** an association whose target has no list filter to preload it.
  `CannotPreload` then never reaches run time (Q3).
- **How much exists.** `has_many by:` and `preload_into` are in place (about a third of it). Still
  to build:
  - `belongs_to`, has_many by ids, through, and `Reference`, with the store directory behind it;
  - the generator's reading of Quire, and the renaming of attributes (Q4).

  The runtime grows by about 150 lines and the generator by about 100, with their Minitest against
  `Transport::Fake`.

### 3. How a cross-store association resolves

1. `Reference(store_id: "j5ftceiysh", id: ...)`. The model asks the store directory: `dsm.store.list`,
   read once per client and cached, keyed by `id`. That gives the store's `source_id` (its wsm
   repository id) and its `space`.
2. The target's tool is the kind's (`items` is wim's: the kinds register), so the call is
   `wim.item.show(ref: id, repo: source_id)` through the same client, under the read grant.
   Better (Q5): the tools' `--repo` also takes a store id, since the store engine resolves both
   already (`REF_BYID`). The directory step then moves out of the SDK.
3. **The store is not on this machine** (fleet, LGAT's Mac): `resolve` returns the reference
   unresolved (`resolved? false`, the store id and the id kept). A list never raises; `find!`
   raises `Unreachable`, which is not `RecordNotFound`. This is FORMAT 2.11's warning, as the
   model has it.
4. **At fleet.** The store id maps to a host: a store's fleet entry (badger, anfs-gu7u9), or dsmd's
   cache (quill). The model then holds one SDK client per host (tcp over the tailnet, with a token,
   the `url:` form `client.rb` takes already): `Model.client_for(store_id)`. Reads only: a write
   goes to the tool on the store's own host. An association never writes another store.
5. **Across organisations.** On one host it works today, and nothing scopes it: any reader of the
   API reads every organisation's stores. At fleet, the token's scope (the spaces a bus link
   shares, badger's federation) decides what resolves. One that is not shared reads as
   unresolved, never as an error that names it (Q7).

### 4. Costs and risks

- **N+1 over RPC.** A show is more than a second, so an association read for each row of a page is
  the risk. The guards:
  - no association without a preload path (refused at generate time);
  - the ui's pages preload;
  - a call budget in the ui's tests, counted through `Transport::Fake`: a page over its budget
    fails (Q8);
  - the client's cache within a request;
  - dsmd later, which makes a lookup nearly free (quill).
- **Caching.** The cache is a read's until a write through the same client. A change made by
  another process (an agent's `wim update`, a `git pull`) is seen on the next read, as today: stale
  while read again. Nothing new, but an association multiplies what is cached. The cache is keyed by
  method and params, so a preload and a show of the same item are two entries.
- **Consistency with git.** Git stays the authority. A write goes through the tool, one commit,
  with the version check (`StaleObjectError`). An association only reads. `item.after_ids << x;
  item.save` writes the item's own field, never the other end; an inverse is derived, never
  written (Q9). A reference into a store that moved keeps resolving, because a store's id survives
  a move (quill). A store that was deleted reads as unresolved.
- **Two schemas drifting.** Quire's `x-quire-ref` and wim's `links:` (one test), and Quire against
  the OpenRPC's result fields (the generator fails on a declared field the result lacks).

### 5. Prior art

Read on 2026-12-28 from rubygems.org, the projects' repositories and their docs. Nothing combines
these five:

- typed front matter;
- associations;
- references across repositories as a pair;
- git as the authority;
- writes through a tool or an adapter.

| Project | What it is | What it lacks against ours |
|---|---|---|
| gitmodel (Ruby) | ActiveModel over git, a commit per save | dead (0.0.8, 2012); no associations (on its TODO); schemaless; JSON, not front matter |
| relaxo and relaxo-model (Ruby) | a document database on libgit2: typed properties, BelongsTo, HasMany, commits with several writes | not ActiveModel; msgpack or YAML, not Markdown; one repository; relaxo-model's last release was in 2020 |
| frozen_record (Ruby) | queries over static YAML, maintained | read only, no associations, no git |
| active_hash, ActiveYaml (Ruby) | in-memory models from YAML or JSON, with belongs_to and has_many | writes never persist, no through, no types, no git |
| markdown_record (Ruby) | models from JSON inside Markdown, with associations | dormant (2023), read only, no git |
| Astro content collections | Zod-typed collections; `reference()` gives `{collection, id}` | read only, at build time; no git; no reference to another repository |
| Contentlayer, Contentlayer2, Velite, content-collections | typed content layers | read only; Contentlayer's references are unresolved strings, Velite has none, content-collections joins by hand |
| TinaCMS datalayer | front matter indexed from git, a `reference` field, a commit per save | the closest overall, but JavaScript; no through, no other repository, backends fixed, no adapter seam |
| Keystatic, Decap CMS | git-backed CMSs with a relationship field, a commit per save | user interfaces for one repository, not an ORM; Keystatic keeps a bare slug |
| git-bug | typed entities as git objects | not files; across repositories only through bridges |
| Irmin, Dolt, Fossil | a typed git-like store; SQL with git semantics and real foreign keys; tickets in SQLite | records not as files in a repository; Dolt's keys are inside one server |

What to lift: relaxo-model's property types and its commit-scoped writes; Astro's `{collection,
id}` reference as the shape a reader gets; TinaCMS's index of front matter, as dsm's index already
is. Two marks come from memory, not a page read today: TinaCMS's git provider, and Fossil.

### 6. The gem split

- **The gem**, its name to domain-modeling (Q11), with no anfs dependency:
  - `Base`, `Relation`, `Associations` and `Spec`, moved from anfs-model, plus the kinds of
    association above;
  - a generator from a Quire-format schema, Quire's JSON Schema with `x-quire-ref` as an open
    format;
  - the adapter seam;
  - a files adapter, for anyone.

  It depends only on activemodel.
- **The seam** is what `Relation` and `Persistence` call today through `client.call`, made an
  interface:
  - `list(kind, filters:, page:)`, which returns rows, a total and a cursor;
  - `show(kind, id, scope:)`;
  - `create(kind, fields, scope:)`;
  - `update(kind, id, changes, version:, scope:)`, which raises Stale;
  - `remove(kind, id, scope:)`;
  - `verb(kind, name, params)`;
  - `resolve_store(store_id)`, which returns a scope, or nil when the store is not reachable;
  - `capabilities`: which filters take globs, for preload.
- **The files adapter.** Markdown with YAML front matter in a git working tree, at the places a
  schema's kinds declare, with one `git commit` per write. Its checks are the schema's: types,
  enums, required fields, and references that resolve. It never runs wim's computed rules, and
  anfs never loads it (Q12).
- **anfs-model is the gem plus its RPC adapter.** The adapter is today's `client.call`, with the
  scope as `repo`/`space` and the store directory from `dsm.store.list`. With it stay the verbs
  generated from the OpenRPC (`promote`, `verify`), the overrides (`overrides/space.rb`) and the
  `Anfs::` names. The four layers hold: in anfs a client reaches only commands, never files. A
  ratchet test fails if anfs-model, the ui or a plugin requires the files adapter.
- **Its standards.** They are sdk's (sdk AGENTS.md; the store has no gem standard: `dsm doc list
  --type standard` lists only maturity-tiers and roda-apps):
  - Minitest, then RuboCop, from `bundle exec rake`, inheriting sdk's `.rubocop.yml` (Ruby 3.4,
    double quotes, a line of 120);
  - `required_ruby_version >= 3.4` and `rubygems_mfa_required`;
  - generated code checked in and never edited;
  - mise for Ruby;
  - the gems in `vendor/bundle`, installed with `bundle install --local`;
  - publishing through a vrm plugin, never by an agent.

  It is not in lockstep with anfs: an open gem has its own version, and anfs-model pins it (Q11).

### 7. The order of work, against the planned chain

Reasonable now (on this host, one API):

1. **hearth (anfs-vpwr0)**: step 2's JSON Schema gains `x-quire-ref` on `unit`, `after` and `refs`,
   with the outside `after` field's declaration, whose name comes from domain-modeling. Its read
   command gives them out. A test holds wim's `links:` equal to the declared fields. A change to
   hearth's Plan, not a new item.
2. **walnut (anfs-wzp7s), turnip (anfs-s8q3a), bangle, island, sagebrush**: no change.
3. **egret (anfs-ucbxp)**: one line: a store's `quire.yml` may not redeclare a field's target.
4. **zinc (anfs-o3ny7)**: the write boundary carries a pair as a map value, never as text.
5. **optic (anfs-akuyt)**: `links:` names every reference field, and `record_links` gains its
   `store` column; its refs and backlinks read them.
6. **New, after optic: wim's references** (Step A below). It is the one new tools item.
7. **flicker (anfs-ts6zw)**, the SDK rebuilt: unchanged, and it precedes Step B.
8. **New, after flicker: anfs-model's associations** (Step B below), with the adapter seam inside
   anfs-model.
9. **cloud (anfs-7dl17)**: its `after:` gains Step B. The ui's item page uses `item.unit`,
   `after_items` and `unblocks`, preloaded, with the call budget.
10. **crag (anfs-e1zqi)**: `epic:` is declared in Quire as a reference to `epics`, and `parent:`
    on an epic as one to `epics` too. `item.epic`, `epic.items`, `epic.children` and the through
    form are then generated. Q1 a also needs a `wim epic show`, so epics have a model.
11. **The gem's extraction**: after cloud (Q10).

At fleet (badger, anfs-gu7u9; quill's "when"): a client per host by store id, the token's scope
across organisations, dsmd's cache, and `Dsm-Store:` read by the trailers.

**Size: large.** It spans quire, wim, dsm's index, the SDK's runtime and generator, the ui, and a
new gem. Most of it lands as changes to six items that are already planned; the new work is
two items and the extraction.

## Questions

**Needs the person:**

1. Quire declares each reference field in its JSON Schema as `x-quire-ref: {kind, inverse,
   outside}`. hearth's step 2 gains it for `unit`, `after`, `refs` and the outside `after` field,
   and `epic` comes with crag. The store engine still sees only wim's `links:`, and a test holds the
   two equal. Rec: yes.
2. The SDK generator reads two inputs: Quire's schema (through quire's read command) for the
   associations, and the OpenRPC for the methods. Nothing about references is added to the OpenRPC.
   Rec: yes.
3. Associations stay sbfx0's (Q3): a method that returns a Relation or calls one show, never read
   behind an attribute. `preload` serves many rows. The generator refuses an association whose
   target cannot be preloaded in one call. Rec: yes.
4. Names, as Rails has them. The attribute holding the ids takes `_id` or `_ids` (`unit_id`,
   `after_ids`; `unblocks_ids` and `blocked_by_ids` for the derived ones). The association takes
   the plain name (`item.unit`, `item.unblocks`), and `after` becomes `after_items`, because
   `after` is the paging cursor. Saving `unit_id` writes the field `unit`. Rec: yes.
5. The tools' `--repo` also takes a store id (the store engine resolves both already: `REF_BYID`).
   A reference then resolves with one call, the store directory stays out of the SDK, and pigeon's
   rule for the active space gains a line. Rec: yes.
6. A reference into a store that is not on this machine reads as unresolved: `resolved?` false,
   with its store id and id. A list never raises; `find!` raises `Unreachable`, which is not
   `RecordNotFound`. Rec: yes.
7. Across organisations, nothing changes until fleet: on one host, the API reads every
   organisation's stores, as now. At fleet, the token's scope (badger's bus link) decides what
   resolves, and a reference outside it reads as unresolved. Rec: yes.
8. A call budget per ui page, counted in the ui's tests through `Transport::Fake`: a page that
   reads an association for each row without preloading fails its test. Rec: yes.
9. An association never writes the other end. A save writes only the record's own fields, an
   inverse is derived, and a write into another store goes through that store's tool. Rec: yes.
10. Externalize after cloud. The adapter seam is built now inside anfs-model, with the RPC adapter
    its only one; the gem is extracted, with the files adapter, once cloud has proven the
    associations in the ui. This follows trowel's rule: no second backend until a user of it is
    named. Rec: yes.
11. The gem's name goes to domain-modeling, and the gem goes in a repository of its own in
    anfs-io. Its version is its own, not in lockstep with anfs; anfs-model pins it. Rec: yes.
12. The files adapter checks only the schema (types, enums, required fields, references that
    resolve), never wim's computed rules. anfs never loads it, and a ratchet test holds that. Rec:
    yes.
13. quill's split goes into Step A: the cross-store entries leave `after:` for the outside field.
    None exist in this store, so nothing migrates, and the field's name comes from domain-modeling.
    Rec: yes.

**Decided:** (the person, 2026-12-29) Q1: references are declared once, in Quire's schema (`x-quire-ref` on ordinary JSON Schema fields, the `x-` an extension a validator ignores); wim's `package.yml` loses its `links:` (a package is the tool's, Quire describes the data), and the store engine's links are derived from the schema. Its keys are Rails' words wherever Rails has one (the SDK is Ruby on ActiveModel): `class_name`, `inverse_of`, and `external` (not `outside`) for a field that points into other stores.

**Decided:** (the person, 2026-12-29) one word for one thing across the data, the schema, the models, the SDK and the commands: no field named one way on disk and another in the model. Q4's association names follow from that (its word: the question below).

**Decided:** (the person, 2026-12-29) Q4 and Q13: the "after" relation's one word is **blocked by / blocks**, everywhere: the field `blocked_by_ids`, the associations `item.blocked_by` and `item.blocks` (the ones not done yet are a filter, `item.blocked_by.open`, never a field of their own), the command's `--blocked-by`, and the external field `external_blocked_by` (its values `{store_id, record_id}`, `#/$defs/external_ref`). The body marker **Blocked by:**, a free-text wait on something outside, becomes **Waiting on:**. The `x-quire-ref` keys: `class_name`, `inverse_of`, `name` (the association's, only when it is not the field without `_id`/`_ids`; Rails' `as:` is polymorphism) and `external`:

```json
"blocked_by_ids": { "type": "array", "items": { "$ref": "#/$defs/id" }, "uniqueItems": true,
  "x-quire-ref": { "class_name": "item", "name": "blocked_by", "inverse_of": "blocks" } }
```

**Decided:** (the person, 2026-12-29) the schema key is `x-quire-association`, not `x-quire-ref` (Rails' word; `$ref` is JSON Schema's own and means a part of the schema). The namespace stays, as `x-quire-kind` and `x-quire-store` have it: it names who defines the keyword and keeps it apart from other tools' `x-` keys once a schema leaves ours. `Reference`, the value of an external association, goes to the domain-modeling session.

**Decided:** (the person, 2026-12-29) Q5: the SDK has a `Store` model at the top that associations resolve through (`Store.find(id)`, `Store.current`, `store.items`, a `Reference`'s `.store`); it holds only the store's id, never its directory or host. The word is store, never repo, in the model. The command side is the coordinator's to settle (the person deferred): the tools' `--store`, which takes a store's label today, also takes its id (`--store j5ftceiysh`), resolved by the store engine (`REF_BYID`). Amended (the person, 2026-12-29): `--store` is the one flag naming a store, on every tool, and takes any of its names (its store id, its wsm repository id, its label); `--repo` goes from wim, dsm and the rest; `--space` stays (it names a space, whose store is one part). The SDK passes `store:` its id on every call.

**Decided:** (the person, 2026-12-29) Q6: an association into a store not on this machine reads as unresolved (a `Reference`, `resolved?` false, its store id and record id kept); a list never raises; `find!` raises `Unreachable`, not `RecordNotFound`. Q7: across organisations nothing changes until fleet; at fleet the token's scope (badger's bus link) decides what resolves, and one outside it reads as unresolved, never an error that names the store.

**Decided:** (the person, 2026-12-29) Q2, revised by the spike: the models are built from Quire's schema at load (no generated model files), its validations included and run in the model with no call; an app may add a model file that extends a built class (scopes, methods, a form's own validations: only what is added); `quire models dump` writes the built classes out as Ruby, marked generated, for reading, never edited; a rule that must hold lives in the schema or the tool, never only in Ruby (the CLI is the authority). The RPC methods stay generated from the OpenRPC, which gains nothing about associations. The extension file is a bridge: code that grows in it is a sign the schema should express it, and building from the schema on demand stays the one way.

**Decided:** (the person, 2026-12-29) Q3: associations load lazily, as in Rails (a call when used, never a value read behind an attribute); many rows are served by `preload`, one call per association with the ids. Only `preload`: never `eager_load` (no join across calls) nor `includes` (in Rails it switches to a join when the query filters on the association, a promise this cannot keep). The builder refuses an association whose target cannot be fetched in one call by its ids.

**Decided:** (the person, 2026-12-29) Q8: the ui's page tests run under `strict_loading`, Rails' (6.1, 7.0's `strict_loading_mode :n_plus_one_only`), implemented in the models with its names: `Model.strict_loading`, `record.strict_loading!`, the association option, a default, `StrictLoadingViolationError`, `action_on_strict_loading_violation = :log`; plus a call budget per page counted through `Transport::Fake`. Q9: an association never writes the other end: a save writes only the record's own fields, an inverse is derived, and a record in another store is written through that store's tool.

**Decided:** (the person, 2026-12-29) Q10, Q11, Q12 as recommended: the adapter seam built now inside anfs-model with the RPC adapter alone, the gem extracted with the files adapter after cloud; its own repository in anfs-io, its name domain-modeling's, its own version pinned by anfs-model; the files adapter checks the schema only, anfs never loads it, a test holds that.

**Decided:** (the person, 2026-12-29) an association's macro is never declared: it comes from the field's shape (an id: `belongs_to`; an array of ids: has many by ids; their inverses `has_many` and has many by who lists me), and `quire models dump` shows it. A `has_one` key (the inverse of a `belongs_to` when one record at most points at each) is added only when a real case is named.

**Decided:** (the person, 2026-12-29, the domain-modeling session) the value of an external association is a **GlobalID**, the `globalid` gem itself (rails/globalid): `gid://<store_id>/<Kind>/<record_id>`, built from the `{store_id, record_id}` on disk (unchanged), resolved by `GlobalID::Locator` (a locator for the store ids, through the `Store` model); `Reference` is not a word (the consumers' glossary has "reference config"). The error when a store cannot be reached is **`StoreNotReachable`**, beside `RecordNotFound`. The gem's name (the person, 2026-12-29): **quire-record** (an Active Record over Quire's schema, in Fowler's sense; record is the stores' own word; not quire-model, quire-resource: resource is the consumers' catalog word, nor quire-store: store is the data and the `Store` model).

## Plan

Once the questions are answered:

1. The domain-modeling session: the outside field's name (quill's `after_outside` is a stand-in),
   `Reference`, `Unreachable`, and the gem's name.
2. hearth, egret, zinc, optic, cloud and crag, each amended as section 7 says, with a log line on
   each.
3. **Step A** (a task, after optic, unit dsm): wim's `[lint: ref]` over every declared reference
   field; the outside `after` field, split from `after:`; the list filters for each reference and
   inverse (`--epic`, `--unblocks`); `--repo` taking a store id (Q5). Tested with bats.
4. **Step B** (a task, after flicker, unit toolkit-api): in anfs-model, `belongs_to`, has_many by
   ids, through, `Reference` and the store directory; the adapter seam; the generator reading
   Quire. Minitest against `Transport::Fake`; the names of Q4; `bin/generate` regenerated.
5. cloud on them, with the call budget (Q8).
6. After cloud: the gem extracted, with the files adapter and its ratchet (Q10-Q12).
7. At fleet, with badger: a client per host, the token's scope, dsmd's cache, `Dsm-Store:`.

## Log

### 2026-12-30

- Step B (robin, anfs-8a2g5) and the ui's items list and item page (part of cloud, anfs-7dl17) are planned as one merge with dsmd in keel (anfs-klmu0); Step A (cabbage) stays after optic, unchanged; flicker is proposed off the path (keel Q5).

### 2026-12-29

- The spike's scope (the person, 2026-12-29): a vertical slice: dsmd (anfs-sujq3), the models over it, and the ui's items list and item page on the models, measured against today's (14-16 s cold); dill's other pages are built on main after it lands, not in the spike.
- The Rails naming plan filed: acorn (anfs-gzh5w). Front-matter keys become Rails' (unit_id, after_ids, epic_id, created_on, aliases), so the model's attributes keep the keys' names and are Rails' too (Q4's 'saving unit_id writes the field unit' goes); the associations keep item.unit and after_items. The spike's schema, index.rb and sandbox are regenerated and re-seeded in acorn's step 6.

### 2026-12-28

- The spike: sdk branch quire-orm, commit 83f91ae (spikes/quire-orm, not merged: the person reviews it). An ActiveModel ORM derived from its own Quire schema over three adapters (files under four index strategies, the tools, the spike's own anfsd), measured side by side in homes of its own. Its README has the numbers and the 13 questions: keep 2, 3, 5-9, 11, 12; change 1 (as: and a polymorphic refs), 4 (attributes keep the keys' names), 10 (dsmd on the cache design), 13 (refs' mix, dsm's maps as text). Found: dsm list --id 826 ms against --where id= 155 ms; a wim write makes wim's next call cost ~5 s; RPC adds nothing over the command.
- Scoped from quill (anfs-g4rko), pasture (anfs-s38n0), padlock (anfs-60e8g), hearth
  (anfs-vpwr0), crag (anfs-e1zqi), cloud (anfs-7dl17) and the code (sdk/model, the generator, the
  kinds register, dsm's index and refs.sh, the toolkit API's grants). The prior art was read on
  rubygems.org, on GitHub and in the projects' docs. Asked: the ORM-over-git framing and the gem
  split.
