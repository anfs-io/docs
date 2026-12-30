---
type: item
id: anfs-zud2s
title: "Git over https as an organisation's GitHub App: a credential helper minting installation tokens"
kind: plan
state: draft
unit_id: secrets
tags: [security, fleet]
name: mesa
created_at: "2026-12-30T14:50:11+08:00"
generated: {by: claude, at: "2026-12-30T14:50:12+08:00"}
---

# Git over https as an organisation's GitHub App: a credential helper minting installation tokens

## Why

starling (anfs-bjxsp) decided that automation never acts as the person: one GitHub App per
organisation (`<org>-anfs`, Contents read and write, Metadata read, installed on all its
repositories), and that automation pulls and pushes over https with a git credential helper
handing git the app's token (its Q3, 2026-12-22). coast (anfs-s4i38) and yoga (anfs-0mi2s) are
the first consumers: rws's nodes (node3, BP1) cannot pull rws's private repos without a person's
GitHub key. The apps wait for sardine (anfs-ftkl4; starling, the person, 2026-12-30): each key is
made straight into its organisation's own store, never 1Password. This item is the helper.
