---
type: item
id: anfs-fys2
title: "`profile:` is `size:`, `pmm run --profile` is `--size`, `machines/profiles.yml` is…"
kind: task
state: done
unit_id: vyc5p2ov6a
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# `profile:` is `size:`, `pmm run --profile` is `--size`, `machines/profiles.yml` is…

**Done** (core 3fc21a7, pmm 0.7.0; stack 2f0d62b; the person's decision 2026-12-15: rename the
size key; `../units/machines.md`): `profile:` is `size:`, `pmm run --profile` is `--size`,
`machines/profiles.yml` is `machines/sizes.yml` (a source's and `$PMM_MACHINES_HOME`'s),
`machine.profile` in an image is `machine.size`; the old names are validate errors naming the
new (a run machine's record from before 0.7 keeps `profile:`, still read). `profiles:` stays
free for Compose's meaning, not built. The person's `~/scratch/vm-mac/pmm.yml` (`profile:
medium`) must be edited by hand to `size: medium`. Was:
~~**Compose's `profiles:` in pmm.yml: the person's question**~~ (2026-12-15, machines/07): pmm.yml
takes Compose's machine keys but not `profiles:` (Compose's: a service started only when its
profile is asked for), which would clash with pmm's `profile:` (a size: small, medium...) and
`pmm run --profile`. Keep it out, or take it under another name (`x-` or a renamed size key)?
Deferred; nothing reads it today (an unknown key, a validate error).

