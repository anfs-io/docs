---
type: item
id: anfs-btd9k
title: "Deferred: organisations as tenants in the ui: sign-in through each organisation's authentik"
kind: idea
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-ky0g6]
tags: [security]
name: tin
created_at: "2026-12-22T13:35:39+08:00"
generated: {by: claude-code, at: "2026-12-22T13:35:31+08:00"}
---

# Deferred: organisations as tenants in the ui: sign-in through each organisation's authentik

The person, 2026-12-22, designing the organisation-first ui (anfs-ky0g6): the organisations are
tenants of the system. A bridge to cross later, if at all.

What was settled on the way:
- URLs carry the organisation (`/<org>/<kind>/<name>`, anfs-ky0g6), so nothing in them changes when
  sign-in comes: a URL never grants access.
- With sign-in, a token says who the person is and which organisations they belong to; every
  request checks membership of the organisation in its path; a person in one organisation never
  sees a switcher, a person in several (a consultant) switches among theirs only.
- The people of an organisation are in its `.anfs`; its authentik (anfs-qalpi, anfs-z9y5's
  `group=` for tenants, anfs-hor0l) is the identity provider the ui signs in through. One authentik
  per organisation, or one with a tenant per organisation: to design.
- The standing rule "one ui, for operators only, never outside-facing" changes only when this is
  taken up, deliberately (anfs-ky0g6's open question 2).
