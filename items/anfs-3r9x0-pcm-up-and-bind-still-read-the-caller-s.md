---
type: item
id: anfs-3r9x0
title: "pcm up and bind still read the caller's environment"
kind: task
state: draft
repo_names: [kernel]
name: lighthouse
created_at: "2026-12-30T21:40:29+08:00"
generated: {by: claude, at: "2026-12-30T21:40:30+08:00"}
---

# pcm up and bind still read the caller's environment

`pcm up` and `pcm bind` (and so `pcm.container.up` and `pcm.container.bind` through the toolkit API) still read the caller's environment. pcm runs compose and the hooks under varlock, where the environment wins over `.env` and the schema's defaults ("pcm-containers", .env.schema). So whatever the process that called pcm has exported reaches the service's config and its bind hook: a person's shell, an agent's session, or anfsd's environment for an API call.

Turret (anfs-lhj86) settled this for `pcm run`: the caller's environment never reaches a run, and its settings are a declared param (`--setting NAME=VALUE`, one of its `.env.schema`'s variables, with secrets and pcm's own refused). `up` and `bind` were left as they were.

To do: the same rule for `up`, `bind` (and `install`, which starts what it installs). Their runs see `local.env`, pcm's own injected values and what a declared param gives, never an exported variable of the caller's. A variable a person means to set goes in `local.env`, or in a `--setting` where a one-off is wanted. This needs a test in a temp HOME that an exported `<VAR>` declared in the schema does not reach the hook or compose.
