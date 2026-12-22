---
type: item
id: anfs-m1y4f
title: "Policy: what agents may do, at four layers (kernel, machine, organisation, space), with tests"
kind: plan
state: draft
unit: agents
after: [anfs-2l8z9]
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T14:58:25+08:00"}
---

# Policy: what agents may do, at four layers (kernel, machine, organisation, space), with tests

Today anfsd's `Denied` (runtime `go/internal/harness/harness.go`) is hard-coded: the commands a
dispatched agent may not run, handed to each harness as it can deny them (Claude Code's disallowed
tools and its sandbox, OpenCode's permissions; Antigravity and Pi only the footer's words). No
organisation or space can change it. The person, 2026-12-22: secure defaults, then overrides by the
machine, an organisation, a space, in a policy file like Tailscale's.

**Decided:** (the person, 2026-12-22)
1. It is called the policy: the key `policy:`, the same shape at every layer.
2. Layers: kernel's default (the secure baseline); the machine (`~/.config/anfs/machine.yml`, key
   `policy:`): the only layer that may loosen; an organisation (`policy:` in its `organization.yml`)
   and a space (`policy:` in its `space.yml`, owned by anfsd as `post_merge:` is): tighten, or
   loosen only within what the machine allows. Reason: an organisation's and a space's files come
   from cloned repos; if they could loosen, adding an organisation, or one commit to it, could turn
   the safeguards off.
3. YAML read as written (no compile step), checked against a schema, as `space.yml` is.
4. Tests in the policy from the start, as Tailscale's `tests:`: statements such as "an agent in
   lgat/spikes cannot run `git push origin main`", and a change at any layer that breaks one is
   refused.
5. Named groups, so a rule names "the commands that change sources" once.

Sketch (not decided in detail):
```yaml
policy:
  groups:
    source-changes: [anfs source add, anfs source remove, anfs source set, anfs source update,
                     anfs organization add, anfs organization remove, anfs organization set]
  agents:
    deny: [git push, gh, sudo, group:source-changes]
    allow: []          # the machine only: e.g. git push to a branch not the default
  tests:
    - agent: {space: lgat/spikes}
      cannot: [git push origin main, anfs organization add x y]
```

Commands: `anfs policy show [--json]` (the merged view, each value's layer as a comment, as
`anfs organization show`), `anfs policy check` (the schema and the tests). The ui shows a space's
policy: what an agent may and may not do there. Kernel defines the file and the merge; anfsd applies
it to each harness. With the GitHub App, the policy says which jobs get its token.

Until this lands, anfs-2l8z9 adds the source and organisation commands to `Denied`.

**Decided:** it ships with its page in core/docs (the person, 2026-12-22): core/docs has no page on
security at all yet. A Security page, for consumers: how anfs keeps agents in bounds (the policy and
its layers, what each harness can enforce and what it cannot, chorus's guard on default branches,
the toolkit API's read and write grants, secrets through fnox and never in files, the ui on the
tailnet only). Written through the docs skill (the docs audit's).

Scope (the person, 2026-12-22): the kernel side only; enforcing it in each harness is anfs-zu0n9.
Process (the person, 2026-12-22): the building agent makes the detailed recommendations itself and implements them on a branch; then an independent agent audits the branch with the ponytail-audit skill; the person and Claude review the audit before any merge.

## Recommended (Claude, the building agent, 2026-12-22)

Not decided: the building agent's recommendations, built on kernel branch m1y4f as written here, for
the audit and the person to accept or change. The code's statement of them is the header of
`distro/lib/anfs/policy.sh`; the consumers' is `docs/reference/policy.md`.

1. Files. The kernel's default is `distro/lib/anfs/policy.yml` and the schema
   `distro/lib/anfs/policy.schema.yml`, side by side, read from the installed toolkit as the default
   `machine.yml` is. Not beside `space.schema.yml`: that one is wsm's package's, and the kernel must
   read its own schema with no wsm installed. Same form (JSON Schema in YAML, the subset a bash
   reader takes). No environment variable overrides the default's path: an override is a way to
   loosen; tests use a copy of the library instead.
2. The schema: `groups: {<name>: [<command>...]}`, `agents: {deny: [...], allow: [...]}`, `tests:
   [{agent: {space: <org>/<path>}, can: [...], cannot: [...]}]`; every map closed (an unknown key
   refuses the layer). Actors other than agents (the GitHub App's jobs) are a key added later, which
   closed maps leave room for. A space's old-shape `policy:` keys (`guard`, `governs`, `notices`,
   `approvals`) are refused as gone, naming where each went.
3. The validator is a generic library, `distro/lib/anfs/schema.sh` (`anfs_schema_check`), on the same
   subset as wsm's `_schema_check`, plus `additionalProperties` as a schema, `propertyNames`,
   `minItems`. Reason: "read with a schema" should mean the schema file decides, not code beside it.
   wsm's reader and this one should become one (a follow-up, not done here: it touches wsm validate).
4. Matching: a rule is a command's first words, matched word by word (`git push` matches `git push
   origin main`, never `git pushx`). No globs or regexes. Reasons: it is what `Denied` means today in
   every harness that can deny (Claude Code's `Bash(x)` and `Bash(x:*)`, OpenCode's `x` and `x *`), so
   anfs-zu0n9 can translate it without loss; and a test reads the same way the rule does. Before
   matching, the first word loses its directory (`/usr/bin/sudo`) and anfs's tool words become the
   tool (`anfs package install` is `ppm install`): both were holes in today's list.
5. The policy is a deny list: anything no rule matches is allowed (today's model). Tailscale's
   default deny would stop every run today; what tools a run may use stays anfsd's `tools:`.
6. The decision. The ceiling is the kernel and the machine (the machine's matching rule decides,
   else the kernel's, else allow). Above it the space's matching rule decides, else the
   organisation's, else the ceiling; a deny there denies; an allow there counts only if the ceiling
   allows the line too. Within one layer the rule of most words wins, a deny beating an allow of as
   many. Reason: one override rule everywhere, and Decided 2 read literally ("tighten, or loosen only
   within what the machine allows").
7. Deny does not win across layers above the machine: a space may lift its organisation's deny,
   within the ceiling. The alternative, deny-wins above the machine, is stricter and simpler, but an
   organisation-wide deny with one space's exception would then need the deny written into every
   other space. Either is safe (neither can pass the ceiling); the person may prefer deny-wins.
8. The higher layer beats the longer rule: a machine's `allow: [git]` lifts the kernel's `git push`.
   `anfs policy check` notes each kernel rule the machine lifts, and `show` marks it, so a broad
   loosening is never silent.
9. "Loosen" refused: an organisation's or a space's allow whose own command the ceiling denies
   refuses that layer, with the message naming the rule that denies it and the machine's file as
   the only place to loosen. An allow that is only partly past the ceiling is not refused (each line
   is still capped at decision time).
10. Groups: a name is defined once; a layer uses its own and the lower layers' groups, never a
    higher one's; no layer redefines a lower one's group (name a new one); members are commands,
    never groups. Reason: a higher layer redefining a group would change a lower layer's rules,
    which is loosening by the back door.
11. Tests: one that names a space runs against that space's whole policy, wherever it is written
    (the machine holds a space to it); one that names none runs against its own layer and those
    below (the kernel's own test checks the default alone). An organisation's tests name its own
    spaces only, a space's only itself. A test about a space not on the machine is skipped, said.
12. Refused and closed, fail closed: a layer that is not YAML, breaks the schema or one of the rules
    above is refused; while any layer of a space is refused, or a test about the space fails, the
    space's policy is closed and `anfs_policy_allows` denies every command, saying why. That is what
    "a change that breaks a test is refused" means before any hook runs `check`: the broken policy
    never counts. A missing kernel default closes everything.
13. The seam: `anfs_policy_allows <actor> <space> <argv...>`: 0 allow, 1 deny, 64 usage; the
    decision, rule, layer, scope and a sentence in `ANFS_POLICY_*`. `person` is not bound, except
    inside a run (`ANFS_RUN`): there it is an agent whatever it says; any other actor is an agent.
    `anfs policy allows <space> -- <cmd...>` is the same for a program that cannot source the
    library (anfsd is Go).
14. Commands: `anfs policy show [space] [--json]` (the merged view in the file's shape, each value's
    layer a comment; `--json` each rule's layer, scope and expanded commands, the layers and their
    findings, `in_force`), `anfs policy check [space...]` (`LAYER SCOPE CHECK STATUS DETAIL`, exit 1
    on a fail, 69 for a space not here), `anfs policy allows`. All three are `--grant read`, so the
    toolkit API has `anfs.policy.show` for the ui.
15. The default reproduces anfsd's `Denied` exactly, in five groups (`installs`, `source-changes`,
    `report-outcomes`, `host`, `dispatch`) plus `git push`; `policy.bats` holds it equal to a copy of
    the list and, when the runtime checkout is beside the kernel's, to `harness.go` itself. It names
    `anfs bus`, `anfs agent`, `anfs inbox`: command words of anfs's namespace, though anfs/anfsd's
    executables provide them. Later, a package might declare its own commands' default denials (a
    `meta:` key), so the kernel's default names only the kernel's.
16. `policy:` in space.yml: the old shape is cut, not migrated (no space used it): wsm migrate no
    longer rewrites `policy:` and wsm validate no longer warns of it; space.schema.yml's `policy` is
    the new key, `x-anfs-owner: anfsd`, checked by `anfs policy check`. The extensions' chorus guard
    still reads `.policy.guard` (now dead code there).

Known gaps, for anfs-zu0n9 and after: matching is on the words as given, so a command's own alias
(`ppm rm` for `ppm remove`) or a wrapper (`env`, `bash -c`, `xargs`) is not caught by the decision;
a harness can only do as well. `check` is not yet run on `anfs source update` or by a pre-commit
hook; until it is, a closed policy is found by `check` or by the decision. The ui page for a
space's policy reads `anfs.policy.show` later.

Docs: the Security page (`docs/architecture/security.md`) and the policy's reference
(`docs/reference/policy.md`) are plain first drafts: the docs skill (anfs-6j6jt) is not built yet,
so they were not written through it.

## Log

- 2026-12-22 (Claude): built on kernel branch m1y4f (c5048ce the policy, f128556 wsm's `policy:`,
  7035a1f the docs), not merged. `packages/anfs/tests/policy.bats`: 31 tests, all pass (the runtime
  comparison runs when the runtime checkout is beside the kernel's, or ANFS_TEST_RUNTIME, relative).
  `tests/all --changed main`: the failures left are on the base too (tsm's and dsm's summaries,
  psm's floor, ANFS_MACHINE_DEFAULT undocumented, socket's implode, a dvm bus timeout). For the
  ponytail audit next.
