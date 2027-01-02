---
type: item
id: anfs-xx79
title: "Upstream (fnox): the Bitwarden session in bw's argv"
kind: idea
state: draft
unit_id: dzgujhsh3o
tags: [toolkit, fleet, security]
name: stapler
created_at: "2026-12-15T19:32:15+08:00"
---

# Upstream (fnox): the Bitwarden session in bw's argv

**Upstream (fnox): the Bitwarden session in bw's argv** (2026-12-15, vsm/05): fnox 1.52's
`bitwarden` provider runs `bw get … --session <key>`, so the session key is in bw's argv
(visible in `ps` to the user's processes) for the call's length, though it also passes it as
`BW_SESSION` in bw's environment, which bw reads by itself. Report to fnox (jdx/fnox): drop
`--session`, keep the environment. Nothing to do on our side; vsm's plugin passes it in the
environment only.
