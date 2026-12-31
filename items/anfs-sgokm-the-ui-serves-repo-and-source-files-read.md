---
type: item
id: anfs-sgokm
title: "The ui serves repo and source files read-only on the tailnet, and a URL for any local path"
kind: task
state: draft
unit_id: ui
name: piston
created_at: "2026-12-31T11:58:53+08:00"
generated: {by: claude, at: "2026-12-31T11:58:54+08:00"}
---

# The ui serves repo and source files read-only on the tailnet, and a URL for any local path

## Why

roteoh/technical (note 0863a146, 2026-12-31): the person reads from a remote Mac, so every link an agent gives must be a tailnet URL. The docs store's files serve at `https://<host>.<tailnet>.ts.net/<org>/<space>/docs/<path>`, but a file in a space's code repos (roteoh/technical's infra: `deployments/workspace.yml`) or in a source (roteoh/extensions: `blueprints/cloud-project/google/main.tf`) has no ui page: agents fall back to local paths the person can't open, or GitHub links that miss unpushed work and need a login for private repos.

## What

The ui serves a repo's files, read-only, on the tailnet as the rest of it:
- `/<org>/<space>/repos/<repo>/<path>`: a file of a space's repository (`wsm repo list`'s name);
- `/<org>/sources/<source>/<path>`: a file of a source (`anfs source ls`);
- a directory lists its entries; Markdown renders; code is shown with line numbers (`#L12` anchors), a raw link beside it.
- **Only git-tracked files** at the working tree's current state (`git ls-files`): never an untracked or ignored file (.env, local.env, credentials), never outside the repo; and a file a secrets check would flag is refused with a note.
- One path helper the ui and agents use (`anfs url <path>`, or `wsm`'s, given a local path, prints its tailnet URL), so an agent turns any local path into a link the person can open.
