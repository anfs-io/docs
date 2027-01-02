---
type: document
kind: research
created_at: "2026-12-24T12:01:39+08:00"
description: "Of space.yml's 21 live keys 6 name a catalog kind; by tool, with the space's own on top, every key has one owner and a reader sees it"
generated: {by: claude-code, at: "2026-12-24T11:58:42+08:00"}
---

# Research: space.yml by tool: the space's own keys at the top, then one block per package that reads it

For [anfs-98gdy](anfs-98gdy-space-yml-by-tool-the-space-s-own-keys.md).

Read against kernel `398dd63b`, extensions `e99fb4b`, anfs/anfs `cb2cfec`, runtime `d52c5b7`
(2026-12-24). Read only: no space.yml changed.

## 1. The files

13 space.yml files on this Mac, every one in a source's `spaces/` (`wsm ls --all --json`'s
`file`); the seven installed spaces' own `space.yml` are links to them.

| Space | Top-level keys |
|---|---|
| anfs (the root) | id, repositories (10), stores, skills (12), mcp (2), approvals, coordinator, access, agents (maintainer, hooks), rules (2, both off) |
| anfs/marketing | id, repositories (1), agents (hooks only) |
| rws | repositories (3), stores, agents (hooks only); no id |
| roteoh | repositories (3); no id; opens with `---` |
| rjayroach/evals | repositories (8); no id |
| cnfs/appwork | id, repositories, skills (8) |
| cnfs/partitia | id, then a second YAML document: repositories, skills (10) |
| cnfs/apps | id, then a second YAML document: repositories (2) |
| cnfs/cnfs-dev | id, repositories, skills (2: `anfs/chorus`, `anfs/ux-design`) |
| cnfs/orig | id, repositories (2) |
| lgat/spikes | id, repositories (6), skills (1) |
| lgat/next, lgat/orig | id, repositories |

Use, of 13 files: repositories 13, id 10, skills 5, agents 3 (two of them only `agents.hooks`),
stores 2, mcp, approvals, coordinator, access, rules 1 each (anfs). Every other key: 0.
anfs's file is 132 lines, 71 of them comments.

## 2. Every top-level key

The schema is wsm's `~/.local/share/wsm/space.schema.yml` (28 keys: 21 live, 7 old or gone). The
owner is the schema's `x-anfs-owner` or `x-wsm-check`, and the package's `meta.sections` where
one declares it (only four do: wsm `mcp`, psm `skills`, dsm `stores`, agm `agents`). Kind: the
kinds register (`anfs catalog kinds`).

| Key | What | Owner | Read by | A catalog kind? | Files | Example |
|---|---|---|---|---|---|---|
| `id` | the space id | wsm (its own) | wsm, anfsd, the event log | no: a field of the space | 10 | `id: tkj76y3nfx` |
| `repositories` | clones, and sources linked in | wsm (its own) | wsm; dsm and agm through `wsm ls --json` | no | 13 | `- {source: anfs/kernel}` |
| `sections` | defaults for spaces made below | wsm (its own) | wsm new | no | 0 | `{skills: [acme/brand]}` |
| `wsm` | wsm's settings: on_enter, inherit_skills | wsm | wsm | no: already a block named by its tool | 0 | `{on_enter: ask}` |
| `anfs` | anfs acts for sessions: enabled, none | wsm | wsm install | no | 0 | `anfs: none` |
| `coordinator` | whether a session coordinates; harness, wake, window, arm | wsm | wsm install, wsm wait, agm | no (a role) | 1 | `coordinator: claude` |
| `mcp` | MCP servers for the sessions | wsm (meta.sections) | wsm install, to the harness adapters; agm check reports drift | no | 1 | `{name: grafana, command: [...]}` |
| `containers` | pcm's, by name | wsm checks; pcm's choices | wsm ls --json | yes, containers (references) | 0 | `[postgres]` |
| `machines` | pmm's, by name | wsm checks; pmm's choices | wsm ls --json | yes, machines (references) | 0 | `[debian-13]` |
| `skills` | skills installed in the space | psm (meta.sections) | psm, wsm skill install | yes, skills (addresses) | 5 | `- anfs/domain-modeling` |
| `stores` | the docs store and register, by repository name | dsm | dsm; agm's guard discovery | no (its values hold dsm's records) | 2 | `stores: {docs: docs}` |
| `notices` | who may demand what through the register | dsm (schema; the section is pending) | dsm | no | 0 | |
| `agents` | roles (harness, concurrency, budget, run) and `hooks` | schema: anfsd; meta.sections: agm | agm (hooks, guard), anfsd's `internal/space` (roles) | yes, agents, but it holds roles, and `hooks` is no role | 3 | `maintainer: {harness: claude, concurrency: 1, budget_usd: 10}` |
| `approvals` | who answers merge, install, push (a policy) | anfsd | anfsd (top level only), wsm policy ls, wsm validate | no | 1 | `{merge: person, install: person, push: person}` |
| `access` | what dispatched agents may reach | anfsd | anfsd | no | 1 | `{path: ~/.local/share/anfs/sources, mode: read}` |
| `rules` | an event wakes a role or notifies the person | anfsd | anfsd (`agm rules` lists) | no | 1 | `{name: fix-core-report, enabled: false, on: ..., wake: maintainer}` |
| `post_merge` | a source's suite after main moves | anfsd | anfsd | no | 0 (commented out in anfs's) | `{anfs/kernel: [packages/core/tests/all, --slow]}` |
| `dispatcher` | anfsd or none | anfsd | anfsd | no | 0 | |
| `reports` | the reports the space runs | rsm | rsm | yes, reports | 0 | `{name: weekly}` |
| `context` | what cxm gathers | cxm (no meta.sections yet: anfs-g2buy Q7) | cxm | no | 0 | `{schedule: "daily 06:00"}` |
| `people` | the seats | hrm | hrm | yes, people (references) | 0 | `{role: CEO, person: jdoe, owner: true}` |

Old or gone: `links`, `guard`, `policy`, `dispatch` (old: read, a warning), `notify` (not read),
`depends`, `files` (gone: an error); inside `repositories`, `role` (old) and `ref` (gone).

So 6 of the 21 live keys name a catalog kind (skills, agents, containers, machines, reports,
people), and each holds references or settings, not the resources: `agents:` holds roles, not
agent.yml files. Of the 10 keys in use, 2 are kinds. A shape by kind leaves most of the file
outside its rule.

### Found on the way

1. `agents:` has two owners: the schema says anfsd, agm's package.yml declares the section.
   anfsd's Go parser (`runtime/go/internal/space`) reads `access`, `agents`, `rules`,
   `approvals`, `post_merge` from the file itself.
2. `agents.hooks` is "no role" in a map of roles (the schema says so).
3. `mcp` is wsm's section, but `agm check` reports its drift per harness; a reader looks for it
   with the agents.
4. `skills` is psm's, its inheritance a setting of wsm's (`wsm.inherit_skills`).
5. `coordinator` is wsm's, but it is a role, and agents' roles are agm's (anfs-860hm Q6, decided).
6. anfs-pvkbg (decided 2026-12-20: keys by resource, not tool names) is this rule's predecessor;
   its table is out of date (`guard` and `links` at the top are old and gone now).
7. Two files are two YAML documents (cnfs/apps, cnfs/partitia: anfs-jj5e3, not run yet); three
   have no id (rws, roteoh, rjayroach/evals).
8. cnfs/cnfs-dev installs `anfs/chorus`, a skill no anfs source has (and an avoided word).
9. The key paths are written in: wsm, agm (filters `wsm ls --json`'s `sections`), dsm (its own
   reads, D1 to D5 of anfs-860hm not done), psm, anfsd (Go), the ui's space page, the SDK's
   schema, core's `lib/anfs/policies` (`.agents.hooks.before-edit.guard.level`,
   `.approvals.*`), `docs/concepts/space-sections.md`, the skills and AGENTS.md files.

## 3. The options, rewritten

anfs's file with its comments left out (a migrate carries them, 4 below); `...` is the same list
as today.

### (a) The top-level key is the kind; its owner in the schema

What has no kind stays as it is: that is today's file, with `stores:` split into dsm's kinds.

```yaml
id: tkj76y3nfx
repositories: [...]        # no kind
skills: [...]              # kind skills (psm)
docs: docs                 # kind docs (dsm): the store's repository
mcp: [...]                 # no kind
agents:                    # kind agents (agm), though it holds roles
  coordinator: {harness: claude}
  maintainer: {harness: claude, concurrency: 1, budget_usd: 10}
hooks:                     # no kind (agm's)
  before-edit: {guard: {level: block, except: [events]}}
approvals: {merge: person, install: person, push: person}   # no kind (anfsd's)
access: [{path: ~/.local/share/anfs/sources, mode: read}]   # no kind (anfsd's)
rules: [...]               # no kind (anfsd's)
```

rws:

```yaml
repositories:
  - url: git@github.com:rws-io/infra
  - url: git@github.com:rws-io/docs
  - {source: rws, path: anfs}
docs: docs
hooks:
  before-edit: {guard: {level: block}}
```

### (b) The top-level key is the tool; everything under one

```yaml
wsm:
  id: tkj76y3nfx
  repositories: [...]
  mcp: [...]
psm:
  skills: [...]
dsm:
  stores: {docs: docs}
agm:
  agents: {...}
  hooks: {...}
anfsd:
  approvals: {...}
  access: [...]
  rules: [...]
```

rws:

```yaml
wsm:
  repositories:
    - url: git@github.com:rws-io/infra
    - url: git@github.com:rws-io/docs
    - {source: rws, path: anfs}
dsm:
  stores: {docs: docs}
agm:
  hooks:
    before-edit: {guard: {level: block}}
```

### (c) The space's own at the top, then one block per package (recommended)

```yaml
id: tkj76y3nfx
repositories:
  - url: git@github.com:anfs-io/docs
  - ...
  - {source: anfs/kernel}
  - {source: anfs/extensions}
  - {source: anfs, path: anfs}

# psm: the agent skills installed in the space
psm:
  skills:
    - repo: mattpocock/skills
      skills: [grill-with-docs, grilling]
    - anfs/domain-modeling
    - ...

# dsm: the space's docs store, its register, the notices it takes
dsm:
  stores: {docs: docs}

# agm: the agents that work in the space, what their sessions get, the hooks around them
agm:
  agents:
    coordinator: {harness: claude}
    maintainer: {harness: claude, concurrency: 1, budget_usd: 10}
  hooks:
    before-edit:
      guard: {level: block, except: [events]}
  mcp:
    - name: grafana
      command: [bash, -c, 'exec "$(pcm path telemetry)/mcp-grafana"']
    - name: glitchtip
      url: http://localhost:8000/mcp
      headers: [bash, -c, 'exec "$(pcm path glitchtip)/mcp-headers" project=anfs-ui org=anfs']

# anfsd: what an event starts, who approves landing it, what a dispatched run may reach
anfsd:
  approvals: {merge: person, install: person, push: person}
  access: [{path: ~/.local/share/anfs/sources, mode: read}]
  rules: [...]
```

rws:

```yaml
id: <wsm id --new>
repositories:
  - url: git@github.com:rws-io/infra
  - url: git@github.com:rws-io/docs
  - {source: rws, path: anfs}

# dsm: the space's docs store, its register, the notices it takes
dsm:
  stores: {docs: docs}

# agm: the agents that work in the space, what their sessions get, the hooks around them
agm:
  hooks:
    before-edit:
      guard: {level: block}
```

Inside a block the keys are the tool's own words: its kind's collection where it has one
(`skills`, `agents`), else the setting's name (`stores`, `hooks`, `mcp`, `rules`). Forcing every
second-level key to a kind (`dsm: {docs: docs}`) fails the same way (a) does: `hooks`, `mcp`,
`approvals` have none.

A variant not taken: the block named by anfs's door word (`skill:`, `agent:`, `space:`), readable
and kept by anfs-gptfs (`anfs package` stays, `anfs ppm` goes). dsm, anfsd, cxm and telemetry have
no door, and `agent:` would hold hooks and mcp.

### Where every live key goes in (c)

| Today | (c) |
|---|---|
| `id`, `repositories`, `sections` | the top (wsm's: the space is wsm's kind); `sections:` keyed by block |
| `wsm`, `anfs` | `wsm: {on_enter, anfs}` |
| `coordinator` | `agm.agents.coordinator: {harness, wake, window, arm}` |
| `mcp` | `agm.mcp` |
| `agents.<role>` | `agm.agents.<role>` |
| `agents.hooks` | `agm.hooks` |
| `skills`, `wsm.inherit_skills` | `psm: {skills, inherit}` |
| `stores`, `notices` | `dsm: {stores, notices}` |
| `containers` | `pcm: {containers}` |
| `machines` | `pmm: {machines}` |
| `approvals`, `access`, `rules`, `post_merge`, `dispatcher` | `anfsd: {approvals, access, rules, post_merge, dispatcher}` |
| `reports` | `rsm: {reports}` |
| `context` | `cxm: {context}` |
| `people` | `hrm: {people}` |

## 4. Weighed

| | (a) by kind | (b) by tool, all | (c) the space's own, then by package |
|---|---|---|---|
| A person reading | the keys read as English, but nothing says who reads one; 8 of 10 used keys are no kind | who reads what is plain; the space's identity is buried in `wsm:` | the space first (id, what is cloned), then a block per tool, each with its one-line comment |
| An agent | must look the owner up in the schema | the block names the tool to call | the same as (b); `id` where every tool expects it |
| The sections contract | a key-to-tool map in package.yml (today's), two packages on one key refused by a check | the key is the package: unique by construction | the same as (b) |
| `wsm validate space` | wsm validates every key or hands it on by the map | wsm hands every block on, its own included | wsm checks the top and `wsm:`, hands each block to its package (`<pkg> section validate`); a block whose package is not installed here: a warning, kept |
| Inheritance | each key's rule, wherever it sits | each block's owner mounts its cascade at its block, as agm does at `agents.hooks` today | the same as (b); the top's keys are the space's own and are not inherited |
| A renamed tool | nothing moves; a kind moving between tools (roles between agm and anfsd) changes owner silently | the block key moves | the block key moves: a package rename's stub (anfs-mku3m) says it, `wsm migrate` follows. anfs-gptfs renames commands, no tool |
| Keys no tool's | `repositories`, `id` fine; `hooks`, `mcp`, `approvals`, `rules` have no kind | none: all are wsm's | none: the top is wsm's kind, the space |
| Comments, order | as today | one level deeper everywhere | one level deeper below the top; the order is fixed by wsm (4 below) |
| Change | small: the file stays as it is | every key moves | every key but `id`, `repositories` moves |

(c) because it holds the person's rule without exception: every block is named by the package
that reads it, and the only keys outside a block are the space's own facts, the two every file
has (id 10 of 13, repositories 13 of 13), which a person looks for first.

## 5. The keys waiting for it

- `notices:` (anfs-860hm Q6, decided: dsm's declared section) lands as `dsm.notices`.
- `observe:` (anfs-xakrh, proposed): its owners were to be the glitchtip and telemetry packages;
  GlitchTip is a container only (extensions `containers/glitchtip`), telemetry a package
  (`packages/telemetry`), so in (c) it is one `telemetry:` block (`errors:` through GlitchTip,
  `alerts:` through Grafana, each naming its service), with no new term.
- The coordinator's harness: `agm.agents.coordinator.harness`. anfs-6g8un (decided 2026-12-25):
  a space names its coordinator harness or inherits its parent's, a root that names none the
  machine's setting, none anywhere no coordinator; `wsm validate space` fails one not installed
  or unable to coordinate; the key's and the setting's names were left to this review. In (c) the
  machine's setting is agm's too. wsm ls's HARNESS column stays the coordinator lease holder's
  kind (what runs); the wanted value is read from agm's block.
- anfsd's rules: `anfsd.rules`; `dispatch:` (old) and `notify:` (not read: a notification is a
  rule) are refused. Both rules are off (anfs-3x19l), and `post_merge` too: the block may shrink
  to `approvals` and `access` as anfs-3x19l's steps land.

## 6. The migration

`wsm migrate` (anfs-hgiui's command, which already rewrites the old shape) gains the step:

- `wsm migrate -n <prefix>` prints each file's plan (a diff); `wsm migrate <prefix>` writes it in
  its source, one YAML document a file (cnfs/apps and cnfs/partitia folded: anfs-jj5e3), an id
  for each file without one (`wsm id --new`'s), blocks in the fixed order with their one-line
  comments, every comment of the person's moved with its key. anfs-jj5e3's "tidy what yq
  reflowed" by hand is the failure to avoid: anfs's file (71 comment lines) is the test.
- The person runs it per source: anfs, cnfs, lgat, rws, roteoh, rjayroach; commits are theirs.
- The schema refuses every old top-level key (`skills`, `stores`, `agents`, `mcp`,
  `coordinator`, `approvals`, `access`, `rules`, ...) with `next: wsm migrate <space>`; the old
  shape's reading (`x-wsm-check: old`: `role`, `policy`, `dispatch`, `guard`) is deleted in the
  same release. Nothing in production: no compatibility.
- In one release, before the person runs it: core's `sections.sh` by block and the policies'
  paths; each contributor (wsm, psm, dsm, agm, then cxm, rsm, hrm, telemetry) its block's schema
  and functions; anfsd (runtime) the new paths, or better its reads through `wsm ls --json`'s
  `sections` (anfs-860hm Q5: commands only); the ui's space page and the forms (anfs-18cb); the
  SDK regenerated; the docs (`space-sections.md`, the glossaries' `space`, the skills).
