---
type: item
id: anfs-y5g4
title: "Contracts and consumers: what a resource publishes, who uses it (a catalog 'used by')"
kind: plan
state: draft
unit_id: shqle1y94k
needs: person
name: jelly
created_at: "2026-12-17T21:35:14+08:00"
generated: {by: claude-code, at: "2026-12-17T21:35:13+08:00"}
---

# Contracts and consumers: what a resource publishes, who uses it (a catalog 'used by')

The person, 2026-12-17: tools now have consumers across layers and orgs (stack's authentik
`bind` is used by cnfs's `cnfs seed` and soon the cim lab; ctm will call `cim network leg`). Like
GitHub's "Used by" and OpenAPI for a REST app, the catalog should formally track **what a
resource publishes (its contract)** and **who consumes it**. Not in dsm: in the catalog,
beside the resource.

Starting points (to verify in the proposal):
- **Consumers are mostly declared already**, so "used by" is a reverse query over manifests (how
  GitHub does it, from dependency manifests): ppm `depends:`, pcm `depends:`,
  `x-pcm.depends_on`, `requires:`, `plugins:`, pmm `from:`, `installer:`, provisioners, stacks'
  lists, `meta.rpc`, `meta.ui.plugin`. Not declared: callers in code (cnfs's script runs
  `pcm bind authentik ... user=`; ctm calling `cim network leg`).
- **Contracts are undeclared**: hook keys (bind's `slug=`, `user=`), what it exports
  (`PCM_AUTHENTIK_ISSUER`), CLI verbs and `--json` keys (today prose tables in AGENTS.md),
  provisioner/installer verbs and variables, meta keys. cnfs detects authentik's `user=` by
  grepping the hook's header comment: the case for a declared, versioned contract and feature
  check.
- Precedent: wsm's `space.schema.yml` (JSON Schema, one declaration rendered twice); pcm's
  `requires:` ranges (a consumer states what versions it supports); `anfs interaction` (agents/07:
  a contract between layers shaped from real cases).

## Recommendations (claude-code, 2026-12-17)

The research, with what was read, today's edges and examples: [the research](anfs-y5g4-contracts-and-consumers-what-a.research.md).

**Needs the person:** reply with the numbers you change; the rest stand as recommended.

1. **Contract-based, with named features inside.** One contract per resource with its own
   semver (major: a key, value or feature removed or changed; minor: one added), and named
   features each carrying `since:`. A consumer pins the major and names features (`"1"`,
   `[user]`): it reads like a feature check and still says when something breaks. Features alone
   can't say a break; a bare range is opaque.
2. **`contract.yml` beside the manifest**, not a key in it: its version is by hand and the
   pre-push hook must never bump it (it bumps manifests' patch on every change, so `version:` says
   nothing about compatibility); manifests are closed key sets; `provides:` is already taken
   (`x-pcm.provides`, `anfs src list`'s). Its shape is core's `contract.schema.yml` (JSON Schema
   2020-12 in YAML, as `space.schema.yml`), and keys inside it are typed with the same subset wsm
   checks with yq and bash (lift `_schema_rules` into `lib/anfs/schema.sh`). Per kind:
   - container: `hooks: {bind: {in: {k: schema}, out: {KEY: schema}, shapes: {...}}, unbind, upgrade}`;
   - tool: `commands: {"network leg list": {json: ..., exits: ...}}`, the keys **derived** from
     `cli_cmd`'s `--table` (`anfs tool contract <tool>`), the file adding only enums, meanings, exits;
   - provisioner/installer/edge/provider: the host publishes a protocol (`pmm`'s
     `protocols: {provisioner, installer}`), an implementation declares `implements: {pmm/installer: "1"}`;
   - meta keys: the reader publishes the key's schema (core/anfs `rpc`, core/ui `ui.plugin`).
3. **Consumers: a `uses:` key** in package.yml, container.yml, image.yml, by kind, resolved by the
   dependency rule, ranges in `requires:`' syntax (one parser):
   `uses: {containers: {authentik: {contract: "1", features: [client, regex, user]}}}`. Code
   callers (cnfs's script, ctm) declare it in the package that ships the code. `x-pcm.depends_on`
   is already a use (its keys are bind's in keys): pcm derives the features and checks the keys;
   `uses:` there only pins a major. At run time: `anfs contract check containers/authentik
   --range 1 --feature user` (0 / 1 with a line / 69 not in the catalog) and `anfs contract show
   <def> --json`, both reads in `anfs rpc`. cnfs's grep becomes that check, the grep a fallback
   for one release.
4. **`anfs used-by <kind>/<def>`** (and `anfs uses` the other way): a reverse query over every
   manifest of every source on the host (core, stack, cnfs, lgat, rws, ...): `depends:`,
   `x-pcm.depends_on`, `requires:`, `plugins:`, `from:`, `installer:`, provisioner extensions,
   stacks, `meta.*`, `uses:`; each row's STATUS is the check of 3. Files only, cached. Consumers
   on sources not on this host are unknown, and it says so in its footer. A published index
   (GitHub's way: each source's push writes its uses, a registry aggregates) only when outside
   orgs consume anfs's resources: not now. Later `Used by:` in `pcm show`/`ppm show` and the ui.
5. **Held by**: validate (the contract against its schema and its resource: hooks exist, a
   tool's keys equal its `--table`; a consumer's `uses:` and depends_on keys against the resolved
   contract, which would have caught z9y5's unbind loose end); the pre-push hook (a contract
   change without a version change, or a break without a major, is refused; a major prints the
   consumers it leaves behind as a warning, never a block); contract tests later (each feature's
   `example:` run against the stubbed hook).
6. **Prose tables stay for now.** Once tools have contracts (slice e), generate the `--json` keys
   tables between markers in AGENTS.md and check them as `registry.bats` checks `--table`.
   authentik's `bind` header stays as its usage, no longer the machine contract.
7. **Slices**, authentik's bind first:
   - (a) now: `contract.schema.yml`, `lib/anfs/contract.sh`, `anfs contract show|check`,
     container hooks only; `stack/containers/authentik/contract.yml` (client, regex, user, group,
     directory); pcm validate reads it.
   - (b) now, with a: cnfs's `_seed_authentik_users` asks `anfs contract check` (grep fallback);
     `uses:` in cnfs's rails package.yml (ppm learns the key); the cim lab declares its use the
     same way when it lands.
   - (c) soon, when the lab is the second consumer: `anfs used-by` / `anfs uses`.
   - (d) soon: the pre-push contract diff; pcm's consumer-side key check.
   - (e) with anfs-vkl9: tool contracts derived from `cli_cmd`, first `cim network leg` for ctm.
   - (f-h) later: protocols (provisioner, installer, edge, provider), meta schemas, generated
     tables, `Used by:` in show and the ui, contract tests.
   - (i) only with outside consumers: a published cross-host index.

**Decided:** (the person, 2026-12-21) one contract system for tools: the OpenRPC schema derived from
each command's declaration (anfs-73dj6) is the tool contract anfs-y5g4's slice (e) planned. The
rest of anfs-y5g4 (contract.yml for hooks and settings, `uses:`, `anfs used-by`) stays open until
the schema is done. Order (the person): the schema, then the Ruby SDK as soon as possible, then the
ui refactored onto it.
