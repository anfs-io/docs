---
type: item
id: anfs-d7ph7
title: "Deferred: a chat in the anfs ui on ruby_llm: a step toward parity with a harness in a terminal"
kind: idea
state: draft
unit_id: 8mw2aomzbf
name: yacht
created_at: "2026-12-19T13:02:37+08:00"
generated: {by: claude-code, at: "2026-12-19T13:02:37+08:00"}
---

# Deferred: a chat in the anfs ui on ruby_llm: a step toward parity with a harness in a terminal

The person (2026-12-19): a chatbot inside the anfs ui on ruby_llm (crmne/ruby_llm), related to
the Q&A work (anfs-nvjor), as the precursor to a ui on parity with Claude Code in the terminal.

Research first (an attachment `.research.md`): what ruby_llm offers (providers, streaming, tools,
MCP, structured output; its Rails parts versus plain Ruby for Roda); how a chat fits the ui
(Turbo Streams or SSE, the CSP, sessions and where the conversation is kept: git versus the
index, per anfs-adru2's rule); tools as the toolkit API's reads and dsm commands, with the
levels a space allows; how it relates to agm (a ui chat is one more harness: its sessions and
events on the bus, the Dsm-Item trailer on what it changes); what "parity with a terminal
harness" would need (files, shell, permissions, subagents) and whether to wrap an existing harness
(the Claude Agent SDK, a headless Claude Code) instead of growing our own; secrets for API keys
via fnox; a proposed slice order.

Researched 2026-12-19: [the research](anfs-d7ph7-a-chat-in-the-anfs-ui-on-ruby-llm-a-step.research.md)
(recommendations in its section 4, slices in section 5).

## Questions for the person

1. Two backends behind one chat page (a ruby_llm assistant over the toolkit, and Claude Code
   headless through anfsd for parity), rather than growing ruby_llm into a harness: agreed?
2. Conversations kept as session state in the ui's state dir (not git, not the index), promoted to
   git only through tools (item, attachment, answer): agreed, or should a transcript be a dsm
   `session` attachment by default?
3. Auth for the model: an API key from fnox (the safe default for an open toolkit), or your
   Claude Code login (ruby_llm's `claude_code` ACP provider, or `claude -p` without `--bare`) for
   your own use only?
4. Default provider and model for the assistant (Anthropic, or a local model through omlx/Ollama
   for reads)?
5. The chat in core's ui or as its own package's ui plugin (the gem goes in the ui's Gemfile
   either way)?
6. Which level-1 writes the chat may make without asking, per space (dsm new item, attach,
   answer), and where the space's levels are declared (space.yml?)?
7. Gate the chat on anfs-3u87v's Tailscale viewer (slice 2 waits for it), or ship read-only first
   without it?

Deferred by the person (2026-12-19): too many open questions for now; the research and its questions stand.
