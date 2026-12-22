---
type: item
id: anfs-1msga
title: "An agents command: every harness and what each gets (instructions, skills, MCP, hooks)"
kind: idea
state: draft
tags: [christmas-2026]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T04:22:25+08:00"}
---

# An agents command: every harness and what each gets (instructions, skills, MCP, hooks)

The person (2026-12-23), a blind spot: MCP is agent-neutral, and there is no agents command.
What is agent-related is spread out: a space's `mcp:` (wsm reads it and hands it to each harness's
adapter; extensions' claude package is Claude Code's adapter, writing .mcp.json), skills (psm,
for every harness), instructions (rjayroach/agents: AGENTS.md linked per harness), hooks
(anfs-hook), the harness abstraction (anfsd, runtime). Nothing answers in one place which
harnesses are installed, what each gets, and whether they agree.

Proposed (Claude, not decided): a neutral `agents` tool in the kernel, with an adapter per harness
(Claude Code, OpenCode, Codex, Pi, ...) plugged in by its package: `agents ls` (the harnesses and
their adapters), `agents show <harness>` (its instructions, skills, MCP servers, hooks, per space),
`agents check` (drift: a space's declarations against what each harness has). It would own the
agent sections of space.yml (mcp:, and how skills reach each harness) as a contributor when `wsm
new` asks each tool for its section (the space-sections contract). CLI first, then a ui page.
Related: anfs-xt1ee (wsm new by directory), anfs-zu0n9 (harness enforcement), anfs-g5i69
(OpenShell: runs in a box), anfs-rlvxb (which MCP servers a dispatched run gets).

The person (2026-12-23), more: a huge gap. The agents package (rjayroach/agents) was the first
thing that messaged between tools (a new skill installed: install it across harnesses; a new
harness: install every skill), and has had no attention since. anfs needs an agents command, and
a catalog kind for agents (what it stores to be worked out: perhaps which harnesses are available
in an organisation or space). Creating a space (e.g. marketing) it would ask which agents run in
it. Every space should have a coordinator, started automatically, listening on the bus (events,
GlitchTip, Grafana) and handling things, instead of the person starting a session by hand.

Claude's proposal (not decided):
- Two catalog kinds. Harnesses: software (Claude Code, OpenCode, Codex, Pi), installed by
  packages, each with an adapter (instructions, skills, MCP, hooks). Agents: roles (coordinator,
  operations, a marketing writer, a reviewer), a definition each: role and instructions, harness
  and model, skills and MCP servers, the events that wake it, its grants or levels, where it runs
  (the host, or a box: anfs-g5i69). Organisations ship their own definitions.
- A space declares its agents in space.yml (`agents:`; the coordinator by the organisation's
  policy).
- `agents ls` (definitions, scoped by directory), `agents harness ls`, `agents sync` (the agents
  package's first behaviour, done properly), `agents check` (drift), `agents up|down|status
  <space>` (a space's long-running agents), `agents attach <space>/coordinator` (the person joins
  the running session).
- Coordinators started by anfsd and kept running: the role, its lease, its wake events (`wsm
  wait`) and anfsd's supervision exist; starting a space's declared agents does not.
- `wsm new -i`: the agents contributor asks which agents run (the organisation's default, from
  the catalog).
Open: "harness" and "agent" as the names; a budget per agent or space (always-on agents spend
tokens idle); whether auto-start waits for OpenShell (dispatch is paused on this Mac until the
sandbox lands) or starts on the host first.

**Decided:** (the person, 2026-12-23)
1. "Harness" (the software) and "agent" (a role run on a harness) are the names.
2. A budget per agent or space is supported, optional (not required to be set).
3. Auto-starting agents does not wait for OpenShell; OpenShell stays a separate piece of work (anfs-g5i69).
