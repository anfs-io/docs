---
type: item
id: anfs-jba9g
title: "Guided user onboarding: a first conversation that sets up a non-technical user's work"
kind: idea
state: draft
unit_id: 4s0uotm6r0
tags: [opening-night]
name: narwhal
created_at: "2026-12-27T11:40:05+08:00"
generated: {by: claude-code, at: "2026-12-27T11:39:56+08:00"}
---

# Guided user onboarding: a first conversation that sets up a non-technical user's work

The person (2026-12-27): onboarding the end user, not the machine. The most basic user: at home,
no fleet, anfs installed, the phone app (the PWA), Claude and its app. A first-time user does not
know where to start, and the personal user is largely non-technical and needs a lot of
hand-holding: meet them where they are.

## The idea

- **A guided walkthrough as a conversation**, asked the way the coordinator asks the person: one
  question at a time, a recommendation each, plain words. "What is your business called? Tell me a
  little about it. Who are your customers?" Each answer is written as it is settled: the
  organisation and its first space, its document store, the first words of its glossary (the
  domain-modeling skill's "Seeding an organisation's glossaries"), its first items.
- **At least two ways in**: the conversation, for a home user starting from nothing; and a trove
  of documents uploaded and read (an organisation like LGAT, with its plans, decks and notes), the
  agent proposing what it found as questions to confirm. Fleet's users are the formal case.
- **Harness-neutral** (pocket, anfs-mhofg Q8): the questions are anfs's (asks on items, answered by
  alias), so the walk works from the Claude app, another harness's app, the ui's Waiting page or a
  Shortcut by voice.
- **Not the machine's setup**: ember (anfs-5993, the ui's wizard over setup's commands) and the
  setup unit (any manifest's commands, `-i` asks for what each needs) are getting anfs onto the
  machine; this is getting the user's own work into anfs, and starts where they end.

## To design

Where the walk lives (a skill the coordinator follows, its questions from a template per kind of
user); what the first session leaves behind (a space, a store, a glossary, a handful of items, a
"what next"); how a non-technical user sees progress (the ui's Home); how documents are taken in
(where uploaded, what is read, what is kept); the hand-holding after day one (a weekly check-in,
suggestions).
