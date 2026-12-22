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
