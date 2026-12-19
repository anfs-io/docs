---
type: item
id: anfs-d7ph7
title: "A chat in the anfs ui on ruby_llm: a step toward parity with a terminal agent harness"
kind: idea
state: draft
unit: ui
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T13:02:37+08:00"}
---

# A chat in the anfs ui on ruby_llm: a step toward parity with a terminal agent harness

The person (2026-12-19): a chatbot inside the anfs ui on ruby_llm (crmne/ruby_llm), related to
the Q&A work (anfs-nvjor), as the precursor to a ui on parity with Claude Code in the terminal.

Research first (an attachment `.research.md`): what ruby_llm offers (providers, streaming, tools,
MCP, structured output; its Rails parts versus plain Ruby for Roda); how a chat fits the ui
(Turbo Streams or SSE, the CSP, sessions and where the conversation is kept: git versus the
index, per anfs-adru2's rule); tools as the toolkit API's reads and chorus commands, with the
levels a space allows; how it relates to chorus (a ui chat is one more harness: its sessions and
events on the bus, the Chorus-Item trailer on what it changes); what "parity with a terminal
harness" would need (files, shell, permissions, subagents) and whether to wrap an existing harness
(the Claude Agent SDK, a headless Claude Code) instead of growing our own; secrets for API keys
via fnox; a proposed slice order.
