---
type: item
id: anfs-aami
title: "chorus: drop project import and the 0.10 projects/ warning"
kind: plan
state: done
unit_id: mwuwe6que9
created_at: "2026-12-16T08:47:30+08:00"
closed_at: "2026-12-16T08:47:32+08:00"
generated: {by: claude-code, at: "2026-12-16T08:47:30+08:00"}
---

# chorus: drop project import and the 0.10 projects/ warning

## Spec

**Decided:** (the person, 2026-12-16) chorus 0.10's `~/.config/chorus/projects/<name>.yml` convention is gone: every project is its docs repo's `chorus.yml`. Nothing is left to import (anfs's file held what anfs-dev/docs's chorus.yml already says), so `chorus project import`, the warning every command printed about such a file, the install note, and their docs and test go. This Mac's file is deleted; Sapphire's checked by sapphire-main.

## Log

### 2026-12-16

- state: ready → done (claude-code)

- 2026-12-16: chorus 0.16.0; all 21 bats files pass.
