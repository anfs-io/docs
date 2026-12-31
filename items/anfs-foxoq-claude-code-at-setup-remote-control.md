---
type: item
id: anfs-foxoq
title: "Claude Code at setup: Remote Control asked once, anfs's folders trusted by default"
kind: task
state: draft
unit_id: setup
name: treetop
created_at: "2026-12-31T09:03:16+08:00"
generated: {by: claude, at: "2026-12-31T09:03:17+08:00"}
---

# Claude Code at setup: Remote Control asked once, anfs's folders trusted by default

## Why

The person (2026-12-31), for confetti (anfs-11wbv, Melissa's install on Friday): a Claude Code agent's first run asks "Enable Remote Control? (y/n)" and "Trust this folder?" in its screen; a non-terminal person should meet neither.
- **`anfs setup` asks once whether to enable Remote Control** (use your agents from your phone), in plain words.
- **anfs's folders are trusted by default, not a question**: every organisation's and space's directory (and jobs' worktrees) written into Claude Code's config where it keeps trust.

## What

1. Find, from Claude Code's docs (code.claude.com), where trust and the Remote Control enablement are kept (user settings `remoteControlAtStartup`; the trust state per project, and whether a parent's trust covers its children) and write them by declaration: the anfs/claude package (its install and `agm apply`), shown in the plan and undone by its remove (every change to the machine is a package's).
2. `anfs setup`: the Remote Control question (and its answer in `--answers`); the adapter turns it on per session as rugby-remote builds.
3. New organisations and spaces (wsm install, create) get trusted as they appear.
4. Tests in a temp HOME only; on this Mac the person applies it (their live config).

## Log

### 2026-12-31

- Q1 (a changed setting announced) moved to its own item anfs-rdviw, deferred by the person (2026-12-31): callback locally, event fleet-wide, thought through later. treetop itself unchanged: setup asks, harness packages apply at install and agm apply.
