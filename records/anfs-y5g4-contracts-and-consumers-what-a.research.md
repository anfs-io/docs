---
type: document
kind: research
created_at: "2026-12-17T21:39:53+08:00"
---

# anfs-y5g4 research: contracts and consumers (2026-12-17)

The research behind [anfs-y5g4](anfs-y5g4-contracts-and-consumers-what-a.md). Read on this host
only, no web: core's AGENTS.md (Records, pcm, pmm's images, provisioners and installer kinds,
package.yml's `meta:`, the toolkit API, "Lists and --json", "Source Precedence", Interaction
candidates), wsm's `space.schema.yml`, stack's AGENTS.md (its `--json` keys table),
`stack/containers/authentik/{bind,container.yml,compose.yml}` (0.7.0), the cnfs source's
`packages/rails/home/.local/bin/cnfs` (`_seed_authentik_users`, `_svc_authentik`, `_svc_pcm`),
anfs-dev's AGENTS.md (the git hooks), items anfs-vkl9, anfs-4wig, anfs-nrjj, anfs-z9y5,
anfs-vg36, anfs-8om8.

## 1. What is there today

### 1.1 Consumers: mostly declared already

Every edge below is in a file, resolved by the dependency rule ("Source Precedence" 3: a
dependency resolves in the dependent's own source or a lower one), so "used by" is a reverse
query over what the catalog already reads.

| Consumer declares | Where | What it uses | Read by |
| --- | --- | --- | --- |
| `depends:` | package.yml | packages | ppm (`meta_depends`), `by: dep:` |
| `depends:` | container.yml | packages on the host | pcm (`container:<id>` claims) |
| `x-pcm.depends_on: {svc: {k: v}}` | compose.yml | a service **and its bind hook's keys** | pcm `bind_dep` |
| `requires: {postgres: "17-18"}` | container.yml | a service's versions (image tags) | pcm `check_requires`, `upgrade` |
| `plugins: ui.plugin` | container.yml | packages declaring a meta path | pcm (`ppm list --meta`) |
| `x-pcm.ingress` / `x-pcm.provides: proxy\|edge` | compose.yml | the proxy, edges | pcm |
| `from: <image>` | image.yml | a parent image | pmm |
| `installer: <kind>` | image.yml | an installer kind (stowed by a package) | pmm `install.sh` |
| `provision/NN-x.<ext>` | image dir | the provisioner `<ext>` | pmm |
| stacks' lists, `stacks:` | stack.yml | any definition | anfs (`from:` in its record) |
| `meta: {rpc: ...}`, `meta: {ui: {plugin}}`, `meta.vsm.backend`, `meta.fnox.wrap`, `meta.agent` | package.yml | a reader's protocol (core/anfs, core/ui, vsm, fnox, psm) | `ppm list --meta <path>` |

Not declared anywhere: **callers in code**. cnfs's script runs `pcm bind authentik --as
cnfs/<slug> slug= redirect= redirect_regex= host=` (`_svc_authentik`) and `... slug= user=`
(`_seed`), and reads `ISSUER`, `CLIENT_ID` from stdout. ctm will run `cim network leg add|rm|list
--json` (anfs-vkl9). The ui runs whatever `meta.rpc` allows. None of these is in a manifest.

Records (`by:`) are the run-time half: who asked for an installed thing. They answer "who
installed it here", not "who depends on its interface"; a contract's consumer need not install
anything (cnfs binds a service someone else started).

### 1.2 Contracts: undeclared, written as prose or comments

- **A container's hooks.** authentik's `bind` header (60 lines of comments) is its contract: in
  keys `slug` (required, a DNS label), `redirect` (repeatable, comma list), `redirect_regex`
  (repeatable, never split), `name`, `client_type` (`public` only), `host`, `user` (repeatable,
  comma list), `password`, `group` (repeatable); two call shapes (a client bind, a
  directory-only bind); out keys `ISSUER`, `CLIENT_ID`, `CLIENT_TYPE` (none in directory-only),
  exported as `PCM_AUTHENTIK_<KEY>`. The parser is the `case` at the top: an unknown key exits 1.
  `unbind` rejects unknown keys too (anfs-z9y5's loose end: a depends_on map with `user:` would
  fail `pcm remove`'s unbind) — the kind of mismatch a declared contract catches at validate.
- **The feature check that exists** is cnfs's `_seed_authentik_users`: `pcm path authentik`,
  then `grep -qE '^#[[:space:]]+user=' bind`. It works because z9y5 kept a header line shaped for
  the grep. A reworded comment breaks a consumer in another org, silently (it falls back to
  "skipped").
- **A tool's verbs and `--json` keys.** stack's AGENTS.md table (`cim device list` → `device`,
  `status` with its values, `next`, ...) and core's "Lists and --json" table. Half of it is
  already machine-declared: every list's columns are `cli_cmd ... --table "DEVICE:device
  STATUS:status TAGS:tags[] :serial"` (`registry.bats` checks each list declares one). The value
  sets (`status`: `discovered|defined|...`) and meanings are prose only.
- **Provisioner and installer kinds.** pmm's AGENTS.md tables: verbs (`check`, `fingerprint`,
  `run`), the `ANFS_IMAGE_*` / `ANFS_INSTALL_*` variables. Here the contract is the *host's*
  (pmm publishes a protocol; `sh`, `anfs`, stack's `truenas` implement it). Same shape: pcm's
  edges (`$PCM_CONFIG_HOME/edges/<provider>`), pdm's providers (anfs-nrjj's table), vsm's
  backends.
- **Meta keys.** `meta.rpc`'s shape is defined in core's prose ("The toolkit API"); `meta.ui.plugin`
  in core/ui's README; `meta.vsm.backend`, `meta.fnox.wrap` in stack. The reader owns the key;
  nothing checks a declarer's value but the reader at run time.
- **Versions.** Every definition has `version:`, but the pre-push hook bumps its patch on any
  change (anfs-dev's AGENTS.md), so it moves with a README typo and says nothing about
  compatibility. `requires:` ranges compare *image tags*, not interfaces.

### 1.3 Precedent in the tree

- **wsm's `space.schema.yml`**: JSON Schema (2020-12) in YAML; wsm validates with yq and bash
  only, over a declared subset (`type`, `enum`, `pattern`, `properties`,
  `additionalProperties: false`, `required`, `items`, `oneOf` by type); the rest is for the forms.
  One declaration, read by the validator, the terminal's form and the ui's. `x-wsm-check`,
  `x-anfs-owner`, `deprecated` extend it.
- **`requires:`**: a consumer states the range it supports; the provider's change is refused when
  a dependent excludes it (`pcm upgrade`'s `blocked`). The same move, one level up.
- **`ppm list --meta <path>`**: the existing "who provides X to tool Y" query.
- **anfs-nrjj's provider contract**: a verb table written as the plan's design, then code.
- **`anfs interaction`** (agents/07): candidates for contracts *between layers and agents*,
  shaped from real cases. This item is the definition-level counterpart: a contract between a
  definition and its callers. Real cases now: authentik's bind (cnfs, the cim lab, ctm's console
  through its `groups` claim: anfs-vg36), `cim network leg` (ctm: anfs-vkl9, anfs-4wig).

### 1.4 Name collisions to avoid

- `provides:` is taken: `x-pcm.provides: proxy|edge` (traefik, cloudflared) and `anfs src list`'s
  `provides` (kinds a source holds). A contract key named `provides:` would mean a third thing.
- Manifests are closed key sets: ppm refuses an unknown package.yml key ("put metadata under
  meta:"), pcm's container.yml likewise. A new consumer key is a deliberate addition to each
  tool's reader, not something to sneak under `meta:` (meta is "for other packages to read"; this
  one core reads).

## 2. Contract-based or feature-based

| | Contract (one versioned API per definition) | Features only (named flags) | Both: a contract with named features |
| --- | --- | --- | --- |
| Says a break | yes: a major | no: a feature can silently change meaning | yes |
| Consumer writes | a range (`1.2-1`) — opaque | `features: [user]` — reads well | `"1"` + `[user]` |
| Detects an old provider | yes | yes (feature absent) | yes |
| Cost to provider | one number to keep honest | a list to keep | a number + a list, the list carries `since:` |
| Precedent | `requires:`, semver | GitHub/OpenAPI capabilities, the grep | OpenAPI `info.version` + operations |

Recommendation: **one contract per definition, its own semver, with named features inside it**;
each feature records `since:` (the contract version that added it). A consumer pins the major and
names the features it needs. A feature check is "the major matches and the feature is listed",
so a consumer rarely writes a minor. Removing or changing a feature, an in key or an out key is a
major; adding one is a minor; a fix to wording or examples is a patch.

## 3. The file and format

`contract.yml` beside the manifest (`containers/authentik/contract.yml`,
`packages/cim/contract.yml`), not a key in container.yml/package.yml:

- it has its own version, by hand; the pre-push hook bumps the manifest's patch and must never
  touch this one (anfs-dev's `META_KINDS` hook reads manifests only);
- it is long (authentik's would be ~60 lines) and gets diffed on its own at push;
- `provides:` is taken (1.4); a separate file leaves the manifests' closed key sets alone.

Format: YAML. Its shape is declared by core's `contract.schema.yml` (JSON Schema 2020-12, in
`packages/anfs/home/.local/share/anfs/`, as wsm's is), and **inside it, keys and values are
typed with the same JSON Schema subset wsm reads** (`type`, `enum`, `pattern`, `required`,
`items`), so one bash+yq checker (lift `_schema_rules` from wsm into `lib/anfs/schema.sh`) serves
`space.yml`, `contract.yml` and a contract's in keys. `x-anfs-*` extensions as wsm's.

### 3.1 A container (authentik)

```yaml
# containers/authentik/contract.yml
contract: 1.1.0                 # this file's semver; never bumped by the hooks
summary: OIDC clients and seeded users for a dependent
hooks:
  bind:
    in:                         # k=v arguments (x-pcm.depends_on map, pcm bind's args)
      slug:     {type: string, pattern: "^[a-z0-9-]+$", required: true}
      redirect: {type: array, items: {type: string}, x-anfs-split: ",", x-anfs-repeat: true}
      redirect_regex: {type: array, items: {type: string}, x-anfs-repeat: true, x-anfs-feature: regex}
      name:     {type: string}
      client_type: {type: string, enum: [public]}
      host:     {type: string}
      user:     {type: array, items: {type: string}, x-anfs-split: ",", x-anfs-repeat: true, x-anfs-feature: user}
      password: {type: string, x-anfs-sensitive: true, x-anfs-feature: user}
      group:    {type: array, items: {type: string}, x-anfs-repeat: true, x-anfs-feature: group}
    out:                        # KEY=VALUE lines → PCM_AUTHENTIK_<KEY>
      ISSUER:      {type: string, description: "http://<host>:<port>/application/o/<slug>/"}
      CLIENT_ID:   {type: string}
      CLIENT_TYPE: {type: string, enum: [public]}
    shapes:                     # the valid calls; validate matches a caller's keys against one
      client:    {requires: [slug], any_of: [redirect, redirect_regex], out: [ISSUER, CLIENT_ID, CLIENT_TYPE]}
      directory: {requires: [slug], any_of: [user, group], none_of: [redirect, redirect_regex], out: []}
  unbind:
    in: {slug: {type: string, required: true}}
features:
  client:    {since: 1.0.0, summary: an OAuth2/OIDC public client per slug}
  regex:     {since: 1.0.0, summary: redirect_regex (every tenant subdomain)}
  user:      {since: 1.1.0, summary: seed users (never deleted); sub_mode user_email}
  group:     {since: 1.1.0, summary: groups, users added; the groups claim in profile}
  directory: {since: 1.1.0, summary: a bind with users and no redirect}
```

(`contract: 1.1.0` with `user`/`group` at 1.1.0 is a choice for the first write; starting the
whole thing at 1.0.0 is as good, since no consumer pins a version yet.)

### 3.2 A tool (cim)

```yaml
# packages/cim/contract.yml
contract: 1.0.0
commands:
  network leg list:
    json: {type: array, items: {properties: {router: {}, leg: {}, subnet: {}, vnet: {}}}}
    x-anfs-from-cli: true       # the keys come from cli_cmd's --table; this adds meaning/enums
  network leg add:
    args: [router, name, subnet]
    options: {vnet: {type: string}}
    exits: {0: added or already there, 1: refused, 64: usage}
features:
  legs: {since: 1.0.0}
```

The keys part should be **generated** from the tool's `cli_cmd` registry (`--table` already
declares every list's keys; `<tool> help` knows the verbs and options): `anfs tool contract
<tool>` prints the derived skeleton; `contract.yml` adds only what code doesn't say (value
enums, meanings, exits) and the version. A hand-maintained copy of the keys would drift exactly
as the prose tables can.

### 3.3 Provisioners, installers, edges, providers: the host publishes a protocol

pmm publishes `protocols: {provisioner: {...}, installer: {...}}` in `packages/pmm/contract.yml`:
verbs, the variables each gets, exits. An implementation (`stack/pmm-installers`' `truenas`)
declares `implements: {pmm/installer: "1"}` in its own contract.yml. Same for pcm's
`edge`, pdm's `provider` (anfs-nrjj, when written), vsm's `backend`. The protocol's version is the
host's contract version.

### 3.4 Meta keys: the reader publishes the key's schema

The package that reads a meta path declares its shape: core/anfs `meta: {rpc: <schema>}`, core/ui
`meta: {ui.plugin: <schema>}`, vsm `meta: {vsm.backend: ...}`, fnox `meta: {fnox.wrap: ...}`. Then
`ppm validate` (or the pre-commit hook) checks a declarer's `meta.rpc` against core/anfs's schema,
and `ppm list --meta rpc` is already that key's "used by".

## 4. Consumers declare what they use

### 4.1 In a manifest: `uses:`

A new key in package.yml, container.yml and image.yml (each tool's reader learns it; stack.yml
doesn't need it), keyed by kind as a stack's lists are, a name resolved by the dependency rule:

```yaml
# cnfs: packages/rails/package.yml
uses:
  containers:
    authentik: {contract: "1", features: [client, regex, user]}
# ctm: packages/ctm/package.yml
uses:
  packages:
    cim: {contract: "1", features: [legs]}
```

- `contract:` is a range in `requires:`' syntax (`"1"`, `"1.1-"`, `"1-2"`), parsed by the same
  code (`check_requires` → `lib/anfs/range.sh`), not a second (npm) grammar.
- `x-pcm.depends_on` **is already a use**: its map's keys are bind's in keys, so pcm derives the
  features (`redirect_regex:` → `regex`) and checks the keys against the shape with no `uses:`.
  A container writes `uses:` only to pin a major.
- A code caller (cnfs's script, ctm) writes `uses:` in the package that ships the code. That is a
  claim the code keeps; the run-time check (4.2) is what makes it true.

### 4.2 At run time: ask, don't grep

```
anfs contract show <kind>/<def> [--json]        # the resolved contract: version, features, hooks/commands
anfs contract check <kind>/<def> [--range R] [--feature F]...
    # 0: satisfied; 1: not (one line: "authentik's contract 1.0.0 has no feature user (since 1.1.0)");
    # 69: the definition is not in the catalog
```

cnfs's `_seed_authentik_users` becomes `anfs contract check containers/authentik --range 1
--feature user 2>/dev/null`, with the grep kept as a fallback for one release (an authentik older
than its contract.yml has none: `check` says `no contract` and exits 1, which cnfs treats as
today's "skipped"). Both are reads: add `contract show|check` to `anfs rpc`'s read verbs, so the
ui and a container (`toolkit: read`) can ask too. A per-tool alias (`pcm contract authentik`) is
not worth having: the catalog is anfs's, and so is the contract.

## 5. "Used by"

`anfs used-by <kind>/<def> [--json]`: one reverse query over every manifest of every source on
the host (system.yml and user.yml lists: core, stack, cnfs, lgat, rws, rjayroach, anfs-dev),
collecting the edges of 1.1 plus `uses:`:

```
$ anfs used-by containers/authentik          # illustrative: only cnfs's row exists today
CONSUMER              KIND       VIA               CONTRACT  FEATURES           STATUS
cnfs/rails            packages   uses              1         client,regex,user  ok
<a lab service>       containers x-pcm.depends_on  -         client,user,group  ok
7 sources searched (core stack cnfs lgat rws rjayroach anfs-dev); consumers elsewhere are not known here
```

- STATUS is the check of 4.2 against the definition as resolved here (`ok`, `unmet: no feature
  user`, `range: wants 2, is 1.1.0`). `--json` keys: `consumer`, `kind`, `source`, `via`,
  `contract`, `features`, `status`, `note`.
- The forward query is the same index read the other way: `anfs uses <kind>/<def>` (what this
  definition uses). Later, `pcm show`/`ppm show` print a `Used by:` line from it, and the ui a
  "Used by" panel through `anfs rpc`.
- Built from files only (yq over manifests; no tool runs), cached as the list cache is
  (`~/.cache/anfs/...`, invalidated by the sources' HEADs).
- **Sources not on this host** are not known, and the output says so (the footer). That is honest
  and enough while every consumer of anfs's definitions is the person's own sources. A
  published index (each source's pre-push writes `uses.json`; a registry, e.g. the anfs-io site,
  aggregates them: GitHub's "Used by" is exactly that, built from dependency manifests on
  push) is worth it only when outside orgs consume anfs's definitions. Not now. A provider never
  lists its consumers in its own files: it would invert the dependency rule.

## 6. Holding it

1. **validate**: the definition's tool checks its `contract.yml` against `contract.schema.yml`,
   and against the definition where it can without running anything: a container's declared
   hooks exist and are executable, a tool's `commands:` keys equal `cli_cmd`'s `--table` keys
   (`anfs tool check` gains a row). A consumer's validate checks its `uses:` and its
   `x-pcm.depends_on` keys against the resolved contract (a key not in `in`: error; a shape that
   matches none: error; a feature the contract lacks: error). This would have flagged z9y5's
   unbind loose end.
2. **The contract's tests**: features carry an `example:` call and the out keys it prints;
   `anfs contract test <def>` runs them against the hook with its stubs (authentik's
   `tests/bind.bats` already stubs podman), so "the header says `user=`" becomes "bind with
   `user=` exits 0 and prints the declared keys". Later; the hand-written bats suffices now.
3. **pre-push** (anfs-dev's hook): when `contract.yml` changed in the pushed range, compare it
   with the remote's: a removed or changed `in`/`out` key, enum value or feature without a major
   bump is refused ("contract break without a major: bump `contract:` to 2.0.0"); any contract
   change without a version change is refused. When the major moves, run `anfs used-by` and
   print the consumers whose range excludes it: a warning (they live in other repos and move
   after), never a block. Cheap: a yq diff of two files.

## 7. The prose tables

Keep them for now. Generate them later, once tool contracts exist (slice e): `anfs contract doc
<def>` renders a keys table, written between markers in AGENTS.md (`<!-- contract:cim -->`) and
checked by a test as `registry.bats` checks `--table`. The authentik `bind` header stays (it is
the human usage for someone reading the hook) but stops being the machine contract; a check that
every `in` key appears in it is optional.

## 8. Slices

| # | Slice | Now/later | Size |
| --- | --- | --- | --- |
| a | `contract.schema.yml` + `lib/anfs/contract.sh` (the schema subset lifted from wsm), `anfs contract show|check`, container hooks only; authentik's `contract.yml`; pcm validate reads it | now | S-M |
| b | cnfs: `_seed_authentik_users` → `anfs contract check` (grep fallback one release); `uses:` in cnfs's rails package.yml (ppm learns the key); the cim lab's authentik use declared the same way when it lands | now, with a | S |
| c | `anfs used-by` / `anfs uses` over the host's sources (all edges of 1.1 + `uses:`) | soon: when a second consumer exists (the lab) | M |
| d | pre-push contract diff; consumer-side validate of `x-pcm.depends_on` keys | soon | S |
| e | tool contracts derived from `cli_cmd` (`anfs tool contract`), first `cim network leg` for ctm (anfs-vkl9) | with vkl9 | M |
| f | protocols: pmm's provisioner/installer, pcm's edge, pdm's provider; `implements:` | later | M |
| g | meta keys' schemas (rpc, ui.plugin, vsm.backend, fnox.wrap) checked at ppm validate | later | S |
| h | generated docs tables; `Used by:` in tools' show and the ui; contract tests | later | M |
| i | a published index across hosts/orgs | only when outside consumers exist | L |
