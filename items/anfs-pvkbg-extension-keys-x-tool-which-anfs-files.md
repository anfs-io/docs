---
type: item
id: anfs-pvkbg
title: "space.yml's top-level keys are resources, each read by one tool (not x-<tool>, not tool names)"
kind: idea
state: draft
unit_id: wsm-spaces
name: ranch
created_at: "2026-12-20T05:41:12+08:00"
generated: {by: claude-code, at: "2026-12-20T05:40:58+08:00"}
---

# space.yml's top-level keys are resources, each read by one tool (not x-<tool>, not tool names)

From anfs-hgiui (2026-12-20): a tool's settings in another tool's file without the owner naming
it. Proposed: compose's rule, a key starting `x-` belongs to the tool it names (`x-chorus`) and the
file's owner skips it (pcm already uses `x-pcm:` in compose files, `core/containers/ui/compose.yml`).

The person: space.yml is content a user manages; package.yml is an internal format for packaging.
Explore before making it a standard across the toolkit. What differs:

- **Who writes it.** space.yml: the person or an operator, by hand, per space. package.yml: a
  package's author, once, shipped with the code.
- **What the extra section is for.** space.yml's: settings for an opt-in tool layered above that
  acts on the space (agm: the guard; anfsd: rules; rsm: reports). package.yml's `meta:` (`ui`, `rpc`, `vsm`):
  the package declaring what it provides to a host tool (a ui plugin, rpc verbs, a backend), read
  by core tools, so a capability declaration more than another tool's settings; a typed key
  (`provides:`) may name it better than `meta:` or `x-`.
- **compose.yml** is user content extended by other tools, the same shape as space.yml: `x-`
  fits it, and is where the rule comes from.

**Decided:** (the person, 2026-12-20) for `space.yml`: its top-level keys are the resources the
space has, each read by the one tool that manages it, not the tool's name and not `x-` (as
compose's `services:`, `networks:`, `volumes:`; pyproject's tables, but by resource). So the file
describes the space, and the format is the contract, not the tool.

| Key | Read by | What |
|---|---|---|
| `id` | the space | its identity |
| `repositories` | wsm | `name` (default: the URL's last part), `url`; no `role:` |
| `links` | wsm | |
| `skills` | psm | |
| `stores` | dsm | which repo is `docs`, which `register` (absent: the parent's) |
| `notices` | dsm | who may demand what (was `policy.notices`) |
| `guard` | agm | `level`, `except` (was `role: reference`), `also` (beyond the tree) |
| `reports` | rsm | anfs-2h75h |
| `rules` | anfsd | dispatch and notifications (`on:`, `wake:` or `notify:`) |
| `approvals` | anfsd | |

- A tool names a repo by its `name` (`<space>/<name>` beyond its space), learnt through `wsm repo
  list --json`, never by reading `repositories:` itself; a name that is not there is that tool's
  validation error. Stable repo ids are anfs-w3tnj (deferred).
- Nothing declares which tool owns a key: each tool reads and validates its own. Possible later,
  only if typos bite: each package names its keys in its package.yml, so a check flags a key no
  installed tool reads and ppm refuses two owners.
- The list is good for now and reviewed as we go; `packages:` (ppm) or `containers:` (pcm) only
  when something needs them.

anfs-dev's, in this shape:

```yaml
id: tkj76y3nfx
repositories:
  - {name: docs,    url: git@github.com:anfs-io/docs}
  - {name: runtime, url: git@github.com:anfs-io/runtime}
  - {name: events,  url: git@github.com:anfs-io/events}
links: [{src: ~/.local/share/anfs/sources}]
skills: [core/anfs-tool, stack/ux-design]
stores: {docs: docs, register: docs}
guard: {level: block, except: [events], also: [anfs-dev/core, anfs-dev/stack]}
reports:
  - {format: tech,    frequency: daily, at: "18:00"}
  - {format: summary, frequency: daily, at: "18:00", include: [events]}
rules:
  - {on: report.filed, wake: maintainer, enabled: false}
```

Open: whether packaging manifests (package.yml's `meta:`) follow a rule of their own; deferred by
the person (2026-12-20).

Superseded (the person, 2026-12-25): space.yml's blocks are keyed by package, not by resource (anfs-98gdy Q1).
