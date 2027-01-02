---
type: document
kind: release
id: lhk2mal9p6
title: anfs 0.51.0
created_at: "2026-12-23T23:28:31+08:00"
generated:
  by: vrm
  at: "2026-12-23T23:28:31+08:00"
description: 'anfs 0.51.0: 3 parts tagged v0.51.0; the gate passed, 4 blocking, 9 minor'
item_ids:
  - anfs-0bw53
  - anfs-0hny
  - anfs-1whd
  - anfs-25m4x
  - anfs-29jki
  - anfs-2bqah
  - anfs-2l8z9
  - anfs-3corl
  - anfs-4uh9n
  - anfs-5pzvj
  - anfs-7lsd
  - anfs-7ojcd
  - anfs-anre3
  - anfs-avjd
  - anfs-cgaui
  - anfs-d0ple
  - anfs-gnla6
  - anfs-jk1v0
  - anfs-l2q6l
  - anfs-l2ulj
  - anfs-lpqdz
  - anfs-lwwy7
  - anfs-m1y4f
  - anfs-mtsyn
  - anfs-nqfrx
  - anfs-qn379
  - anfs-t0r8s
  - anfs-t7toz
  - anfs-tfja3
  - anfs-vbp1v
  - anfs-vib02
  - anfs-z4sd7
release: anfs
version: 0.51.0
tag: v0.51.0
resource: /Users/robertroach/.local/share/anfs/sources/anfs/kernel/releases/anfs/release.yml
window:
  from:
    at: "2026-12-20T21:08:49+08:00"
    version: 0.50.0
    commits:
      events: 05742eee4f748740fb9369b2ea3ea164a8a96003
      runtime: dd45a96678c5ef33321b5c2450ec91827e91d670
      core: 2cfcc502e391e7d4972f0e566b91b209e18636ff
  to:
    at: "2026-12-23T21:27:00+08:00"
    commits:
      events: 2522e7154c22efa5294eea11493e8e8e089d62c4
      runtime: 3ff39f6e9228853d11b0ae41bd12d45277fea856
      core: 8fb44a72dc7174ce19423000b6ee87bdaca471e3
parts:
  - part: events
    repo: anfs-io/events
    branch: main
    from: 05742eee4f748740fb9369b2ea3ea164a8a96003
    cut: 2522e7154c22efa5294eea11493e8e8e089d62c4
    tag: v0.51.0
    commit: 2522e7154c22efa5294eea11493e8e8e089d62c4
  - part: runtime
    repo: anfs-io/runtime
    branch: main
    from: dd45a96678c5ef33321b5c2450ec91827e91d670
    cut: 2c2da14ceb0b4030a7ab9d0ea9f56dc610099e9d
    tag: v0.51.0
    commit: 3ff39f6e9228853d11b0ae41bd12d45277fea856
  - part: core
    repo: anfs-io/system
    branch: main
    from: 2cfcc502e391e7d4972f0e566b91b209e18636ff
    cut: bd085024d58ef2c43b26494e1a4a31f8928876d9
    tag: v0.51.0
    commit: 8fb44a72dc7174ce19423000b6ee87bdaca471e3
gate:
  passed: true
  waits: none
  outcome: passed
  blocking: 4
  minor: 9
  findings:
    - check: claim
      severity: blocking
      subject: anfs-anre3
      detail: 'done in the window, and no commit names it (Dsm-Item: anfs-anre3) beyond its own record'
      fix: reopen it, or attach its commits (the trailer)
    - check: claim
      severity: blocking
      subject: anfs-gnla6
      detail: 'done in the window, and no commit names it (Dsm-Item: anfs-gnla6) beyond its own record'
      fix: reopen it, or attach its commits (the trailer)
    - check: claim
      severity: blocking
      subject: anfs-t0r8s
      detail: 'done in the window, and no commit names it (Dsm-Item: anfs-t0r8s) beyond its own record'
      fix: reopen it, or attach its commits (the trailer)
    - check: claim
      severity: blocking
      subject: anfs-z4sd7
      detail: 'done in the window, and no commit names it (Dsm-Item: anfs-z4sd7) beyond its own record'
      fix: reopen it, or attach its commits (the trailer)
    - check: untrailered
      severity: minor
      subject: anfs
      detail: '2 commits with no Dsm-Item: trailer: 88791e8 7493714'
      fix: attach each to its item, or create the item it was for
    - check: untrailered
      severity: minor
      subject: docs
      detail: '9 commits with no Dsm-Item: trailer: 0d1a608 9213d18 c15b283 fb776b9 cfee2d0 05584d2 90894bb 0e5b251 5fc5400'
      fix: attach each to its item, or create the item it was for
    - check: untrailered
      severity: minor
      subject: extensions
      detail: '4 commits with no Dsm-Item: trailer: bec110e 18a9b12 1342270 6b3c1a4'
      fix: attach each to its item, or create the item it was for
    - check: untrailered
      severity: minor
      subject: kernel
      detail: '8 commits with no Dsm-Item: trailer: bf43288b 2de628fb e2eaefd7 50c6a11f f093f60a 20c78235 d90c17ff 899dfe89'
      fix: attach each to its item, or create the item it was for
    - check: undocumented
      severity: minor
      subject: anfs-1whd
      detail: shipped (extensions e9f9cc5) with no change to any document
      fix: check the docs that describe it, and update them or say why not
    - check: undocumented
      severity: minor
      subject: anfs-2bqah
      detail: shipped (extensions 48bbe28) with no change to any document
      fix: check the docs that describe it, and update them or say why not
    - check: undocumented
      severity: minor
      subject: anfs-4uh9n
      detail: shipped (extensions 48bbe28) with no change to any document
      fix: check the docs that describe it, and update them or say why not
    - check: undocumented
      severity: minor
      subject: anfs-avjd
      detail: shipped (kernel b629e7b5) with no change to any document
      fix: check the docs that describe it, and update them or say why not
    - check: undocumented
      severity: minor
      subject: anfs-lwwy7
      detail: shipped (kernel 6130788c, kernel 6fbde024, kernel 6aaee9e3, kernel 0ccfd287, extensions 61426bf, extensions d38f5eb, extensions a0984bd, extensions 0351f46) with no change to any document
      fix: check the docs that describe it, and update them or say why not
  notes: records/anfs-86cxh-release-notes-2026-12-23.md
artifacts:
  runtime:
    anfsd-v0.51.0-darwin-amd64.tar.gz: 2236211ddc11ef88dabdac297525f377bcf6bcf04b93a99569e03815c8670141
    anfsd-v0.51.0-darwin-arm64.tar.gz: 51bf0ab9253ce93659992fb300c5be57a8e3d400a9244b43245c6ab5953a7877
    anfsd-v0.51.0-linux-amd64.tar.gz: 47d73b250697c8946f9b68635eba101aff159bf935f9a219816cd78a020f98aa
    anfsd-v0.51.0-linux-arm64.tar.gz: 7f8d4f0aa0078ac4e45932dbfde2b354dd21601958e2928e85e9d7cffd3d679f
steps:
  - stage: freeze
    part: events
    step: versions
    outcome: none
    detail: 'nothing to set: every resource is 0.51.0'
    at: "2026-12-23T21:28:38+08:00"
  - stage: freeze
    part: events
    step: tag
    outcome: ok
    detail: v0.51.0 on 2522e7154c22
    at: "2026-12-23T21:28:38+08:00"
  - stage: freeze
    part: events
    step: push
    outcome: ok
    detail: main and v0.51.0 to origin
    at: "2026-12-23T21:28:41+08:00"
  - stage: freeze
    part: runtime
    step: versions
    outcome: none
    detail: 'nothing to set: every resource is 0.51.0'
    at: "2026-12-23T21:28:41+08:00"
  - stage: freeze
    part: runtime
    step: tag
    outcome: ok
    detail: v0.51.0 on 2c2da14ceb0b
    at: "2026-12-23T21:28:41+08:00"
  - stage: freeze
    part: runtime
    step: push
    outcome: ok
    detail: main and v0.51.0 to origin
    at: "2026-12-23T21:28:44+08:00"
  - stage: freeze
    part: runtime
    step: artifacts
    outcome: ok
    detail: 4 artifacts of v0.51.0
    at: "2026-12-23T23:27:03+08:00"
  - stage: freeze
    part: core
    step: versions
    outcome: ok
    detail: 39 resources set to 0.51.0
    at: "2026-12-23T23:27:04+08:00"
  - stage: freeze
    part: core
    step: pins
    outcome: ok
    detail: anfsd v0.51.0
    at: "2026-12-23T23:27:04+08:00"
  - stage: freeze
    part: core
    step: notes
    outcome: ok
    detail: docs/releases/0-51.md
    at: "2026-12-23T23:27:05+08:00"
  - stage: freeze
    part: core
    step: tag
    outcome: ok
    detail: v0.51.0 on 8fb44a72dc71
    at: "2026-12-23T23:27:05+08:00"
  - stage: freeze
    part: core
    step: push
    outcome: ok
    detail: main and v0.51.0 to origin
    at: "2026-12-23T23:27:08+08:00"
  - stage: freeze
    part: core
    step: formula
    outcome: ok
    detail: 'anfs-io/homebrew-tap Formula/anfs-core.rb, Formula/anfs.rb, Formula/fleet.rb: https://github.com/anfs-io/system/archive/refs/tags/v0.51.0.tar.gz, sha256 88b2e9dccdfa, pushed to origin main'
    at: "2026-12-23T23:27:16+08:00"
frozen_at: "2026-12-23T23:27:16+08:00"
recorded_at: "2026-12-23T23:28:31+08:00"
---

# anfs 0.51.0

Frozen 2026-12-23T23:27:16+08:00: events, runtime, core, each tagged `v0.51.0`. The gate (rsm's reconcile of the window, `gate.waits: none`) passed with 4 blocking and 9 minor findings.

## Parts

| Part | Repo | From | Tagged |
| --- | --- | --- | --- |
| events | anfs-io/events | 05742eee4f74 | 2522e7154c22 |
| runtime | anfs-io/runtime | dd45a96678c5 | 3ff39f6e9228 |
| core | anfs-io/system | 2cfcc502e391 | 8fb44a72dc71 |

## Steps

| Stage | Part | Step | Outcome | Detail |
| --- | --- | --- | --- | --- |
| freeze | events | versions | none | nothing to set: every resource is 0.51.0 |
| freeze | events | tag | ok | v0.51.0 on 2522e7154c22 |
| freeze | events | push | ok | main and v0.51.0 to origin |
| freeze | runtime | versions | none | nothing to set: every resource is 0.51.0 |
| freeze | runtime | tag | ok | v0.51.0 on 2c2da14ceb0b |
| freeze | runtime | push | ok | main and v0.51.0 to origin |
| freeze | runtime | artifacts | ok | 4 artifacts of v0.51.0 |
| freeze | core | versions | ok | 39 resources set to 0.51.0 |
| freeze | core | pins | ok | anfsd v0.51.0 |
| freeze | core | notes | ok | docs/releases/0-51.md |
| freeze | core | tag | ok | v0.51.0 on 8fb44a72dc71 |
| freeze | core | push | ok | main and v0.51.0 to origin |
| freeze | core | formula | ok | anfs-io/homebrew-tap Formula/anfs-core.rb, Formula/anfs.rb, Formula/fleet.rb: https://github.com/anfs-io/system/archive/refs/tags/v0.51.0.tar.gz, sha256 88b2e9dccdfa, pushed to origin main |

## Notes

The release notes: [anfs-86cxh-release-notes-2026-12-23.md](anfs-86cxh-release-notes-2026-12-23.md).
