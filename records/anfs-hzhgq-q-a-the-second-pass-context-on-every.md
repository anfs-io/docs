---
type: item
id: anfs-hzhgq
title: "Q&A, the second pass: context on every question, discuss wakes the asker, a UX rethink"
kind: plan
state: draft
unit_id: 1y234rcrkc
name: inkwell
created_at: "2026-12-19T13:35:10+08:00"
generated: {by: claude-code, at: "2026-12-19T13:35:09+08:00"}
---

# Q&A, the second pass: context on every question, discuss wakes the asker, a UX rethink

From the person's first real use of anfs-nvjor (2026-12-19, its Q1 to Q3):

1. **Context on every question.** Q1 ("Should `chorus notify` raise an OS notification on
   `question.asked` by default (`CHORUS_NOTIFY_EVENTS`)?") drew "I don't understand the context of
   the question". A question needs a `context:` (or `help:`) the panel shows with it: what it is
   about, why it is asked, what each answer leads to, in the person's terms, no internal names. The
   dsm skill says how to write one; lint warns on a question without it.
2. **Discuss wakes the asker at once.** `dsm wait` waits for every open question by default, so a
   Discuss (or a note asking for context) on one question waited behind the others and nobody was
   told. Discuss, and an answer with a note, end the wait with that question whatever `--answered`
   says; the asker replies in the item or the conversation.
3. **The UX needs real design** (the person, Q3: "this UX needs a lot more thought put into it
   than I originally anticipated"). Before more building: how the panel reads beside a long
   document, how a round reads once answered, how an agent's reply to a note shows, the inbox's
   place (Q2, still open). Pictures first (the design unit's workflow), then slices.

Added (the person, 2026-12-19, from anfs-ha6fp Q7): promote an answer to a decision. `dsm answer ... --decide` (and a "This is a decision" tick in the answer panel) also writes the answer as the unit's next `D<n>` (or an ADR), dated, by the person, linked both ways with the question, so `dsm decision`, orient and search see it.

Added (the person, 2026-12-20, on anfs-nvjor Q2): **a chat on the question, not only a form.**
Most questions are not "small, medium or large for a pizza": the person consults the agent before
answering, and the answer panel was too limiting next to a real conversation. So a question (or a
whole round) opens a chat beside it, with the item, the question and its context loaded; the chat
can end in an answer written back to the sidecar (`dsm answer`, `--decide` when it is a
decision). The form stays for the simple cases. This makes anfs-d7ph7 (a chat in the ui) a
dependency rather than a deferred idea.

Open, not decided:

1. Who is on the other end (anfs-b5z1z proposes the space's coordinator): a fresh model call from the ui (anfs-d7ph7's ruby_llm, core), or the
   agent that asked, resumed in its own session (harness-specific, so a stack adapter behind a
   core contract, per the layering rule)?
2. Does a chat's transcript stay with the item (beside the `.qa.yml`), or only its outcome?
3. Is this the redesign's first slice, ahead of the pictures in point 3, or one of them?
