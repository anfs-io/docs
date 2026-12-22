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
