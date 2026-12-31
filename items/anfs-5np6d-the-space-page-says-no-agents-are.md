---
type: item
id: anfs-5np6d
title: "The space page says no agents are running while its coordinator is live"
kind: bug
state: draft
unit_id: ui
name: firefly
created_at: "2026-12-31T13:09:46+08:00"
generated: {by: claude, at: "2026-12-31T13:09:47+08:00"}
---

# The space page says no agents are running while its coordinator is live

## Why

The person (2026-12-31, screenshot): rjayroach/technical's page says "No agents are running here yet" under Launch agent while an agent started ten minutes before is running, the same page saying "Coordinator: claude (live)". The list reads only agm session list (herdr sessions agm started); an agent started in a terminal (plain claude, its start hook registering it as coordinator) is not in it.

## What

The Agents list shows every live agent of the space: herdr sessions, and the agents the start hook knows (the coordinator and other sessions, from agm's own record of them), each with how it was started and whether the ui can talk to it (attach or open only for herdr's); never "no agents" while the coordinator is live. Through the CLI first (agm session list, or the command that lists them), then the ui.
