---
type: item
id: anfs-ernu
title: "get.anfs.io live: the installer Worker deployed, a released version by default"
kind: plan
state: ready
unit_id: iqcl717dw4
blocked_by_ids: [anfs-yctw]
created_at: "2026-12-16T08:21:48+08:00"
generated: {by: claude-code, at: "2026-12-16T08:21:48+08:00"}
needs: person
tags: [opening-night]
name: vector
---

# get.anfs.io live: the installer Worker deployed, a released version by default

## Spec

Deploy infra/cloudflare/workers/get (`fnox exec -- wrangler deploy`; wrangler owns the custom domain's record and certificate, tofu never manages them).

Before it goes live:
- **Default ref.** Today a bare `curl -fsSL https://get.anfs.io | bash` serves `install.sh` from `main` of anfs-io/system. Recommended: the newest release tag by default (the Worker asks GitHub's latest release, cached), `main` only when named (`get.anfs.io/main`); a tag or branch by path as now. Needs releases to exist (tags on core); until then `main`.
- **Telemetry.** Each hit records ref, client, country and network (Analytics Engine `anfs_get`): say so wherever the install line is published (the site's install section, core's README), with what is kept and for how long; see anfs-glhg.
- Tests: `wrangler dev`, then `curl -fsSL localhost:8787 | head`, a bad ref (400), a missing tag (404).

**Needs the person:** the default ref (recommended: latest release, main opt-in).

Done when `curl -fsSL https://get.anfs.io | bash -s -- --help` works from a fresh machine and the hits query in infra's README returns the test hits.
