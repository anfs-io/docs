---
type: item
id: anfs-sbfx0
title: "anfs-model: generated ActiveModel models over the SDK, apps keep only routes and permissions"
kind: plan
state: done
unit_id: toolkit-api
name: milestone
created_at: "2026-12-27T00:05:38+08:00"
closed_at: "2026-12-27T05:42:29+08:00"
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


## Plan

Written by the coordinator's agent, 2026-12-27, from the schema the sdk holds (anfs 0.52.0-dev.1,
core's tools) and the code as it is on main.

### The inventory

**The rule (Q2).** A noun (a tool's command group, or the tool itself for stm) with `list` and
`show` is a model. Its key is the show's one argument (`x-anfs-arg`), the row field of the same
name, else `id` when the argument is `ref` or `id`. `list` is `where`/`all`, `show` `find`, `create`
`create`, `update` `save` (the changed fields only), `remove` `destroy`. Every other verb is an
instance method when it takes the key (`item.promote`, `machine.up`), else a class method. A list
param that is a row field is a filter (globs); the others (`space`, `repo`, `up`, `at`, `spec`,
`sort`, `limit`, ...) are options; a model found through a `space:` or `repo:` keeps it (its
scope) for its show, its save and its destroy.

**Fit by the rule** (key in brackets): agm guard [space], harness [harness], hook [space], job
[job], message [id], session [session]; anfs event [event], kind [kind], organization
[organization], service [service], source [source], ui collection [collection], ui plugin
[package]; cxm context [space]; dsm notice [id], record [id], store [store]; fleet node [node];
pcm container [container]; pmm image [image], machine [machine], network [network]; ppm package
[package]; psm skill [skill]; wim item [id]; wsm event [event], skill [skill], space [space]; and
each tool's `git history` [commit], read only.

**Fit with an override** (what the grammar cannot say): wsm repo (show's argument is
`spec-or-repository`: the key is `repository`); stm (its noun is implied: `Stm::Stack`, key
`stack`); wsm space's tree (`Space.where(organization:)` is `wsm.space.list(spec: "<org>/")`;
`space.children` the spaces one segment under its path, from the path, never the `parent`
column); dsm record's version is its `blob` (its `version` is the store's).

**Do not fit** (no model; the SDK's methods as they are): each tool's `config` (a setting's
show is a string, its update takes no key: settings, not records); anfs catalog and dsm record
question (a key of two arguments: `kind resource`, `id question`); nouns with a list and no show:
dsm doc and decision, wim unit, feature and decision, pcm and pmm snapshot, anfs notify
subscription and callback, agm skip, interaction, mcp and dispatch route, psm agent, ppm category,
dependency and software, cxm record, tsm serve, dsm git branch; nouns with no list: tsm node, pcm
machine, agm section, dsm section, psm section, wsm section, wsm id, wsm file, ppm file. A unit
(wim unit list, no show) is the first to want one: a `wim unit show` makes it a model at the
next generate.

**Names.** Each model is `Anfs::Model::<Tool>::<Noun>` (`Anfs::Model::Wsm::Space`; a group of
two words is one name: `Anfs::Model::Anfs::UiPlugin`), and a noun only one tool has is also
`Anfs::<Noun>` (`Anfs::Space`, `Anfs::Item`), unless the ui-kit or the ui has that name already
(Catalog, Kind, Plugin, Store: those stay namespaced; the ui-kit's tests hold it so).

**Generated, checked in**, as the stubs are: `bin/generate` renders `model/lib/anfs/model/generated/`
from the schema (a template per model); the overrides are hand-written in
`model/lib/anfs/model/overrides/`, loaded after. The drift test holds the generated files to the
schema.

### Not a database (Q3)

`where` returns a Relation: filters merged, nothing sent until it is read (`to_a`, `each`,
`first`, `count`), then one list call; a key that is neither a filter nor an option of the
list's command raises `Anfs::Model::UnknownFilter` (naming the command's). `limit`, `offset`,
`after` and `order` are the command's (`--limit`, `--sort`): a page comes back with its `total`
and `next_cursor`. No association is read behind an attribute: a relation is a method that says
it calls (`space.children`, `space.items`), and `preload(:items)` reads it for every row in one
list call when the target's filter takes globs; one that cannot be one call raises.

### Versions and stale edits (Q4)

- **Convention (core, AGENTS.md "The toolkit API"):** a record's `show` and `list` rows carry
  `version`, an opaque string that changes when the record does (for a file in git: its blob);
  the command that changes it takes `--if <version>` and, when the record is no longer at that
  version, changes nothing and exits **75** ("changed since it was read"), the exit wim and dsm
  already use for it.
- **dsm's store layer** has it: `dsm record show|list` give `blob`, `dsm record update --if
  <blob>` exits 75. Kept as it is (its `version` is the store's, which wim's cache reads).
- **wim:** `wim show` and `wim list --json` gain `version` (the item's blob, which wim already
  reads); `wim update --if <version>` refuses with 75 when the item's blob is another (before any
  write), then hands dsm `--if` as now.
- **wsm:** `wsm space show` and `wsm space list --json` gain `version` (its space.yml's blob in its
  source). wsm has no `space update` yet, so nothing takes `--if` there; the first command that
  rewrites a space.yml for a caller takes it.
- **The SDK:** exit 75 is `Anfs::SDK::Stale` (a `CallFailed`). **The model** sends `if: version`
  on save when its update command takes `if` and the record has a version, and raises
  `Anfs::Model::StaleObjectError` on `Stale`; `reload` reads it again.

### Field errors (Q5)

- **The shape (core's cli.sh):** `cli_field_err [--exit N] <field> <code> <message>`: a usage
  error (64; `--exit` another: 1, 73) that names the field it is about and a code, one word
  (`invalid`, `required`, `taken`, `unknown`, `too_long`). On a terminal it reads as
  `cli_usage_err` does; under `--json` (every call through the API) stderr's last line is one
  JSON object, `{"error":"<message>","field":"<field>","code":"<code>"}`, so the API's error
  message (the last stderr line, both servers) carries it with no change to either server.
- **The SDK** reads a RemoteError's message that is such an object: `message` is its error,
  `field` and `field_code` its other two (and the same keys in `data`, should a server lift them
  there later).
- **The model:** a save or create refused with a field (`CallFailed#field`) is
  `errors.add(field, code, message:)` and `false` (`save!` raises `Anfs::Model::RecordInvalid`);
  any other error raises as the SDK's.
- **wim and wsm adopt it first:** wim's update, create and log create (each value's check, an
  unknown field, a taken alias: `taken`, exit 73); wsm's space create (the name: `invalid`,
  `reserved`, `taken`). The other tools as they are touched.

### The cache's move (Q6)

- `Anfs::SDK::Cache` (`ruby/lib/anfs/sdk/cache.rb`): the ui-kit's ReadCache as it is, kept
  `ttl` seconds, served stale up to `stale_ttl` while one thread reads it again, one read for
  concurrent askers, `clear` (a read begun before it is not kept), its clock injectable.
- **The client:** `Anfs.client(cache: Anfs::SDK::Cache.new)` shares one cache; `client.cached`
  is the same client whose read-grant calls go through it (key: method and params); every write
  through the client, streaming or not, clears it when it returns. A read again that fails with
  the tool's error forgets the value; one that cannot reach the API keeps it served (the ui-kit's
  policy, unchanged).
- **The ui-kit:** `Anfs::RPC` builds its client with the cache; `rpc.cached` and a plugin's `read`
  go through `client.cached`; `ReadCache` keeps only what is not a read (a plugin's counts,
  `cached(key, ttl)`) as an `SDK::Cache`. The models read through the client they are given
  (`Anfs::Model.client`): the ui gives them `rpc.client.cached`, IRB an uncached one.

### The ui (step 6)

`organization_routes.rb`: an organisation's spaces are `Anfs::Space.where(organization:)` and a
space's sub-spaces `space.children` (the `org.owns?` filter over the polled rows and the children
regex go); `space?` is `Anfs::Space.exists?`. A plugin's read or write of an item (wim's
state and priority actions) is the model's request (`item.save_request`, a job's as now). The
ui's bundle gains activemodel (its dev image is built again: the person's).

Q9. Asked (answered below): the build found this part wrong (2026-12-27). An organisation's pages read
the poller's snapshot (`store.rows("spaces")`: one `wsm space list` for every page, pushed live
through the hub), not a call per page; a model read there would trade the poll for a read per
request. wim's actions are already the SDK's typed calls (`wim.item.update(id:, assignment:,
repo:)`), generated from the schema, so there is no drift to remove. Moving either onto the models
costs the ui activemodel (a dev image rebuild) for nothing it lacks. Built instead: the SDK and
the ui-kit vendored again into ui and fleet-ui (the kit's reads through the client's cache). Rec:
keep the ui on its poller and the SDK's calls; the models are for IRB, partitia and the
components (Q7), and the ui adopts them where a page reads or writes one record outside the poll.

**Decided:** (the person, 2026-12-27) Q9 b: the ui keeps its poller's snapshot and builds models from its rows
(a constructor from snapshot rows), using the models' scoping (`organization`, `children`, `ancestors`)
in place of its own (`org.owns?`, the children regex); the live push stays. Done with the components item
(Q7), when the ui starts rendering models and activemodel enters its image.

### Commits, in order (each `Dsm-Item: anfs-sbfx0`)

1. docs: this plan.
2. kernel `milestone`: cli.sh's field error, and the convention in core's AGENTS.md; wim's
   `version` and `--if`, its field errors; wsm's `version`, its field errors; their bats and
   help.
3. sdk `milestone`: the SDK's `Stale`, field errors on RemoteError, `SDK::Cache` and the client's
   `cached`; then anfs-model (generator, templates, runtime, generated models, overrides, tests);
   then the ui-kit on the SDK's cache.
4. kernel `milestone`: the ui and fleet-ui vendor the SDK, ui-kit and anfs-model again; the ui's
   routes and wim's plugin on the models; the ui's Gemfile.
5. The cnfs patch for partitia (handed back, tier 3).

**Landing (the person's, `merge: person`):** the kernel's commit 2 first, installed; then the
sdk's schema exported again from that anfs and generated (wim.item.update's `if`, the
`version` fields: a commit on the sdk branch then), the sdk landed; then the kernel's ui commit
(4), the ui rebuilt (`pcm build ui && pcm up ui`); the cnfs patch last.

## Log

### 2026-12-27

- state: draft → done (claude-code)
- Done: cnfs applied it (partitia ab03099, testbed c6d067c, cnfs-1ngm; engine 33/0, console 52/0, not pushed). The gaps anfs-console filled are their own item.
- Q12 go (the person, 2026-12-27): cnfs/technical merges partitia's anfs-model branch (the person's local Gemfile edits discarded; the same line is on the branch) and moves anfs-console onto it (cnfs-1ngm).
- Q11 go (the person, 2026-12-27): the refreshed cnfs patch (/private/tmp/claude-501/s/890545998482/scratchpad/milestone/cnfs-v2.patch, against partitia 6a77147) sent to cnfs/technical's coordinator to apply and test.
- Landed: kernel main a1aeb5a5, sdk main 47c8605 (milestone ff-merged; the branches and worktrees removed)
  - kernel@0418b854 cli.sh cli_field_err; @02d50485 wim version and --if; @97a2b930 wsm version; @c60eb10d and @a1aeb5a5 the SDK and ui-kit vendored again (sdk@47c8605).
  - sdk@0d2b475 Stale, field errors, the cache; @769f367 anfs-model; @be89c58 ui-kit through the client's cache; @511f238, @7194714 and @47c8605 the schema, stubs and models again (the models' version and if: now wim's and wsm's).
  - Checked: wim, wsm list/manage/reserved and core verbs.bats green; ui and fleet-ui suites as main (the ui's 3 known fails); the ui restarted, /anfs/technical/items 200; Anfs::Item.where(space: "anfs/technical", state: "draft").count under the read grant (404).
  - Still to do: the cnfs patch, partitia-anfs onto anfs-model (refreshed against partitia's main: the coordinator's scratchpad, milestone/cnfs-v2.patch); not pushed.
