---
type: item
id: anfs-98gdy
title: "space.yml by tool: the space's own keys at the top, then one block per package that reads it"
kind: plan
unit_id: 5lzols7sd3
created_at: "2026-12-24T12:01:39+08:00"
closed_at: "2026-12-24T14:59:17+08:00"
generated: {by: claude-code, at: "2026-12-24T11:58:39+08:00"}
state: done
---

# space.yml by tool: the space's own keys at the top, then one block per package that reads it

The person (2026-12-25): when a tool puts a declaration in space.yml, the top-level key should
say which tool; `repositories` is no resource kind, and there may be others; mostly machines and
agents read it, but a person sometimes does, and gobbledygook makes them close the file. A
review of the format and a proposal. No code changed.

The inventory, every key's owner and use, the three options with anfs's and rws's files rewritten
in each, the weighing and the migration: [the research](anfs-98gdy-space-yml-by-tool-the-space-s-own-keys.research.md).

## What was found

- 13 space.yml files on this Mac. In use: `repositories` 13, `id` 10, `skills` 5, `agents` 3,
  `stores` 2, `mcp`, `approvals`, `coordinator`, `access`, `rules` 1 each (anfs's); the other 11
  live keys of the schema's 21: none.
- 6 of the 21 live keys name a catalog kind (skills, agents, containers, machines, reports,
  people), and they hold references or settings, not the resources; of the 10 in use, 2 are
  kinds. A shape by kind leaves most of the file outside its rule.
- `agents:` has two owners (the schema: anfsd; agm's package.yml: agm), and its `hooks` is no
  role; `mcp` is wsm's though `agm check` reports it; `skills` is psm's, its inheritance wsm's;
  `coordinator` is wsm's though it is a role (agents' roles are agm's, anfs-860hm Q6).
- Two files are two YAML documents (anfs-jj5e3), three have no id, cnfs/cnfs-dev installs
  `anfs/chorus`, which no source has.

## The proposal

The space's own facts at the top, `id` and `repositories` (and `sections:`, the defaults for the
spaces made below), wsm's because the space is wsm's kind; then one block for each package that
reads a part, named by the package, each with a one-line comment:

```yaml
id: tkj76y3nfx
repositories: [...]

# psm: the agent skills installed in the space
psm:
  skills: [...]

# dsm: the space's docs store, its register, the notices it takes
dsm:
  stores: {docs: docs}

# agm: the agents that work in the space, what their sessions get, the hooks around them
agm:
  agents:
    coordinator: {harness: claude}
    maintainer: {harness: claude, concurrency: 1, budget_usd: 10}
  hooks:
    before-edit: {guard: {level: block, except: [events]}}
  mcp: [...]

# anfsd: what an event starts, who approves landing it, what a dispatched run may reach
anfsd:
  approvals: {merge: person, install: person, push: person}
  access: [{path: ~/.local/share/anfs/sources, mode: read}]
  rules: [...]
```

Why this one: every block says the tool that reads it, without exception, and the only keys
outside a block are the two a person looks for first and every file has. Inside a block the keys
are the tool's own words (`skills`, `agents` where a kind is one; `stores`, `hooks`, `mcp`,
`rules` where none is), so nothing has to pretend to be a kind.

Asked (answered below):

1. Q1: The shape: `id`, `repositories` and `sections:` at the top, then one block per package
   that reads a part, keyed by the package (`wsm:`, `psm:`, `dsm:`, `agm:`, `anfsd:`, ...), its
   keys the tool's own words? Recommended: yes. A yes supersedes anfs-pvkbg's decision
   (2026-12-20: keys by resource, not tool names), which is marked so; the rest of this list
   follows from it.
2. Q2: `parent` is never written in space.yml: the directory says it, `wsm ls --json` gives it
   (built, anfs-860hm)? Recommended: yes; a written parent could disagree with the tree.
3. Q3: A block's key is the package's name, not the command's or the anfs door's word, so a
   package with no command (telemetry) can own one, and a rename is a package rename whose stub
   (anfs-mku3m) `wsm migrate` follows? Recommended: yes. anfs-gptfs renames commands, no tool.
4. Q4: The sections contract by block: a package declares its block (`meta.section`, its
   schema's path), `section_default|questions|value|validate` lose the key, each package ships
   its block's schema, wsm's schema keeps the top and `wsm:`, `wsm validate space` hands each
   block to its package (a block whose package is not installed here: a warning, kept), and the
   forms (anfs-18cb) compose the schemas? Recommended: yes. This is anfs-g2buy Q7's contract
   (proposed) in the new shape; today four packages declare a section by key (built).
5. Q5: agm's block holds what agents' sessions get: `agents` (roles, the coordinator one of them:
   `coordinator: {harness, wake, window, arm}`), `hooks` (out of `agents:`, where it was no role)
   and `mcp` (from wsm's; `wsm install` asks agm for it)? Recommended: yes. The coordinator
   follows anfs-860hm Q6 (decided: roles are agm's); moving `mcp` is new.
6. Q6: psm's block holds `skills` and its inheritance (`inherit`, today `wsm.inherit_skills`);
   wsm's block keeps `on_enter` and `anfs`? Recommended: yes.
7. Q7: anfsd's block holds `approvals`, `access`, `rules`, `post_merge`, `dispatcher`; the
   schema's owner of the agents is agm, and anfsd reads the roles through `wsm ls --json`'s
   `sections`, not the file (anfs-860hm Q5, decided: commands only)? Recommended: yes.
8. Q8: The keys waiting land once, in their blocks: `dsm.notices` (anfs-860hm Q6 decided the
   section; this sets only where), the coordinator's harness as `agm.agents.coordinator.harness`
   (anfs-6g8un decided it is named or inherited, the machine's setting under the root's, and left
   its key's name to this review: a yes names it, and the machine's setting becomes agm's; wsm
   ls's HARNESS column stays the lease holder's, what runs), anfsd's rules as `anfsd.rules`
   (`dispatch:` and `notify:` refused), and anfs-xakrh's `observe:` as one `telemetry:` block,
   the telemetry package's, wiring GlitchTip too (its container has no package)? Recommended:
   yes. A yes answers anfs-xakrh Q2 (no new term) and Q3 (one owner) this way; that item is
   still proposed.
9. Q9: `wsm new` and `wsm migrate` write the blocks in one order (the top; `wsm`; what the space
   has: psm, dsm, pcm, pmm; who works in it: agm, anfsd; what watches and reports: telemetry,
   rsm, cxm, hrm), each with its package's one-line comment, and the person's comments move with
   their keys; `wsm validate` never enforces the order? Recommended: yes.
10. Q10: The migration: `wsm migrate` (built for the old shape) gains the step, `-n` shows each
    file's diff, and the person runs it per source (anfs, cnfs, lgat, rws, roteoh, rjayroach),
    one YAML document a file (anfs-jj5e3 folds in), with nothing to tidy by hand; the schema
    refuses every old top-level key with `next: wsm migrate <space>`, and the old shape's
    reading (`role`, `policy`, `dispatch`, `guard`) is deleted in the same release, the readers
    (wsm, agm, dsm, psm, anfsd, the ui, the SDK, the policies file, the docs) changed first?
    Recommended: yes; nothing in production, no compatibility.
11. Q11: The same migrate gives an id to the three files without one (rws, roteoh,
    rjayroach/evals), and drops cnfs/cnfs-dev's `anfs/chorus` (no source has it) after saying
    so? Recommended: yes.

**Decided:** (the person, 2026-12-25) all eleven as recommended. Q1 supersedes anfs-pvkbg's decision of 2026-12-20 (keys by resource): blocks keyed by package. Q5 moves `mcp` from wsm's keys to agm's block. Q8 names the coordinator's harness `agm.agents.coordinator.harness` (the machine's setting becomes agm's) and answers anfs-xakrh's Q2 and Q3: no `observe:` term, one `telemetry:` block, the telemetry package's, wiring GlitchTip too. The migration is `wsm migrate`, run by the person per source, with `-n` showing each file's diff.

**Decided:** (the person, 2026-12-25) Claude runs `wsm migrate` on every space.yml when the format lands (the person delegates it; `-n` first, each diff shown in the report).

## Log

### 2026-12-24

- state: ready → done (claude-code)
- landed: space.yml by package, every space migrated (claude-code)
  Landed (no push):
  - kernel 2064d9f2: every package's block schema (section.schema.yml), wsm's schema composes them, `wsm validate space` hands each block to its package. `wsm migrate` gains the block step: comments move with their keys, ids are added, one YAML document a file, chorus is dropped. Also: `agm mcp list` and `agm __mcp_servers`, `wsm role` deleted, the old shape refused with `next: wsm migrate`. de2b29cb: the sections cache reads ppm's meta.section as a plain path; the test stubs were JSON-encoded, which is why it was missed.
  - runtime a7e90a2: anfsd reads `anfsd:` and `agm.agents`; `dispatch:` and `notify:` are refused. extensions 7b69113: claude reads `agm.hooks`, `agm.agents`, `wsm.anfs` and `agm.mcp`. anfs/anfs bc9976f: AGENTS.md.
  - Migrated, each file in its own source (branch, ff): anfs 95e6bd7 and 8a98245 (marketing); cnfs 09fe102 (apps, appwork, cnfs-dev, partitia); rws 02c138a; lgat ee18c9a (spikes); roteoh 65f5eea; rjayroach 6f057ef (evals).

  Simplification: a block is checked by wsm's own schema engine, with the package's schema composed in, not by `<tool> section --validate`. agm alone has a check of its own, `agm __section_check`.

  Debts: wsm still reads `agm.agents.coordinator` (anfs-6g8un) and `psm.skills`/inherit (anfs-un9dt), and the ownership check does not flag them. The SDK's schema is not regenerated (anfs-ts6zw), nor the ui's vendored SDK. "block" is a new glossary word, for the person to settle (domain-modeling). anfsd needs a rebuild and restart for the runtime change.
