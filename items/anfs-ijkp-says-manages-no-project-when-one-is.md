---
type: item
id: anfs-ijkp
title: "`ppm install stack/chorus` says \"manages no project\" when one is declared"
kind: idea
state: done
unit: chorus
created: 2026-12-11
closed: 2026-12-20
---

# `ppm install stack/chorus` says "manages no project" when one is declared

**`ppm install stack/chorus` says "manages no project" when one is declared** (2026-12-11):
`install.sh`'s message is unconditional; it should say so only when `chorus project list` is
empty.

## Log

### 2026-12-20

- state: draft → done (claude-code)
