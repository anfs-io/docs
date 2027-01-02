---
type: item
id: anfs-lfmr
title: "Stale bats on core main: anfsd.bats pins v0.5.0, settings.bats undocumented settings"
kind: bug
state: done
unit_id: 4oxn1ouk65
created_at: "2026-12-16T21:56:52+08:00"
generated: {by: claude-code, at: "2026-12-16T21:56:40+08:00"}
---

# Stale bats on core main: anfsd.bats pins v0.5.0, settings.bats undocumented settings

Found 2026-12-16 working anfs-bfq9, on core main (3b39a7d, before it): `bats packages/anfsd/tests/anfsd.bats`
fails tests 1-6 (download URLs and asserts name v0.5.0; pins.yml pins v0.6.1 since 6cbe5dc), and
`bats packages/anfs/tests/settings.bats` fails 1 (anfs.env does not document ANFS_LOCK_WHY) and 4
(pmm.env: PMM_REMOTE_PATH PMM_REMOTE_PMM PMM_RSYNC PMM_SSH).

## Log

### 2026-12-17

Fixed in core@c737635 (anfs-2uq4): anfsd.bats reads the pinned version from pins.yml; the settings documented (ANFS_LOCK_WHY and ANFS_WORK_TMP as Internal). Both files pass.
