---
type: item
id: anfs-zq6a
title: "vsm/05's leftovers (Bitwarden)"
kind: idea
state: draft
unit_id: dzgujhsh3o
tags: [toolkit, fleet, security]
name: gong
created_at: "2026-12-15T19:32:15+08:00"
---

# vsm/05's leftovers (Bitwarden)

**vsm/05's leftovers (Bitwarden)** (2026-12-15): (1) onboarding's apply step is still a stub
(`bitwarden login`, `apikey set`, `unlock` by hand), and how the client secret reaches it at
apply is setup/06's open question 1; (2) one Bitwarden session at a time (fnox reads one
`BW_SESSION`): unlocking a second profile locks the first; (3) not tried live: bw's prompt on
`bw unlock --raw` / `bw login --raw` inside `$(...)` (bw prompts on stderr, as its documented
`export BW_SESSION=$(bw unlock --raw)` relies on), fnox's keychain entry on Linux's Secret
Service and macOS asking once after a fnox upgrade (a new binary), `bw create org-collection`
on the Free plan (two collections) and its maker's `manage`, an item moved between two
collections showing in both until the edit lands; (4) the agent locks whenever it starts,
so a crash restart (KeepAlive) or a `ppm install bitwarden` again locks a live session.
