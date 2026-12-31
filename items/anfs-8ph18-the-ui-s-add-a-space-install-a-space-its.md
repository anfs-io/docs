---
type: item
id: anfs-8ph18
title: "The ui's Add a space: install a space its organisation offers, with no terminal"
kind: task
state: draft
unit_id: ui
name: hamster
created_at: "2026-12-31T08:54:58+08:00"
generated: {by: claude, at: "2026-12-31T08:54:59+08:00"}
---

# The ui's Add a space: install a space its organisation offers, with no terminal

## Why

confetti (anfs-11wbv), the person (2026-12-31): on her own laptop Melissa (marketing, not a terminal person) installs anfs, then joins anfs/marketing, launches a Claude Code agent there (rugby anfs-0pksx) with Remote Control so she talks to it from her phone. The ui can reinstall a space that is installed (space page's Reinstall: `wsm install <space>`), but cannot add one that isn't: she would need the terminal.

## What

The ui's "Add a space": from the organisations' Home (and an organisation's page), the spaces its sources offer that aren't installed here (the CLI's list of them first, `wsm` with a read for it if it lacks one), each with an Add button running `wsm install <org>/<space>` through RPC (a write, the person's click its consent), its progress and its outcome in plain words (cloning can take a minute), then the space's page. Installing a space installs the root space above it (wombat R13). A failure says what to do in plain words (no access to a private repo: ask its owner).
