---
type: item
id: anfs-pzce
title: "Out of support or out of date: pcm validate warns on pinned versions, then every kind"
kind: plan
state: ready
unit: pcm
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T22:05:42+08:00"}
---

# Out of support or out of date: pcm validate warns on pinned versions, then every kind

The person, 2026-12-17: authentik's pin (2026.5.3) turned out unsupported with critical
advisories open (anfs-g0fl); postgres before it. We need to be told when our software is out of
date or out of support, not find out by accident.

- **Two questions, two sources.** *Out of date*: a newer tag exists; `pcm outdated` already asks
  the registry (anfs-hsf3). *Out of support*: the release line is past its end of life; a
  registry can't say. endoflife.date's API (product cycles with `eol`, `support`, `latest`)
  covers postgres, valkey/redis, grafana, traefik, gitlab, Proxmox VE, TrueNAS, Debian, Fedora;
  authentik to check (else its own policy: the latest two minors). A definition maps itself where
  the name differs (container.yml `lifecycle: {product: <id>}`, or anfs-y5g4's contract file).
- **validate stays offline and fast**: `pcm outdated` (network) writes what it learned into
  STATE (`$PCM_STATE_HOME/outdated.json`, dated); `pcm validate` reads it and warns
  (`authentik: 2026.5.3 is out of support since <date> (pcm upgrade authentik)`, `out of date
  (2026.11.1)`); a stale result is noted, never fetched. A warning never fails validate; a pin can
  be deliberate (`lifecycle: {hold: "<reason>"}`).
- **Then every kind**, one row shape: ppm's pinned binaries (core/nats, core/anfsd), pmm's ISO and
  cloud-image releases (`iso catalog update` finds newer ones already) and their images, Proxmox
  and TrueNAS on a cim site. `anfs outdated` collects them across tools, as `anfs status` does
  drift.
- **Seen without asking**: the ui's Containers page and anfsd's daily digest show what is out of
  support.

Slices: (1) pcm: the endoflife lookup in `pcm outdated` (a `support` column, `--json`), the STATE
cache, validate's warning, authentik and postgres mapped; (2) authentik bumped to a supported line
with the 2026.11 Base URL setting (anfs-g0fl's recommendation 2); (3) ppm and pmm rows; (4) `anfs
outdated`, the ui and the digest.
