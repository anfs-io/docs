---
type: item
id: anfs-zxqi
title: "stack/op is stack/1password"
kind: idea
state: draft
unit_id: g3hz3eprph
tags: [toolkit]
name: tassel
created_at: "2026-12-14T14:00:00+08:00"
---

# stack/op is stack/1password

**stack/op is stack/1password** (2026-12-14, the person's decision: a package is named after its
product; core 40cd4af ppm 0.7.1 anfs 0.16.3, stack f51c925 1password 0.6.0). No tool turns a
package name into an identifier or checks it against a pattern; core ppm's `names.bats` covers
a name that starts with a digit. Left: **rjayroach/packages/tailscale** `depends: [op]` and
**rws/stacks/backplane** `stack/op` (outside this change's repos: change both to 1password,
else they fail to resolve); each machine switches with `ppm install -y stack/1password && ppm
remove -y stack/op` (that order keeps the casks). opm's sshd drop-in keeps its name
(`50-ppm-op.conf`) and `PPM_OP_SKIP_SSHD` its own.
