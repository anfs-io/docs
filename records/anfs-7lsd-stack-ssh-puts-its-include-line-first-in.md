---
type: item
id: anfs-7lsd
title: "stack/ssh appends its Include line to ~/.ssh/config; it must come first"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-17T16:50:04+08:00"
closed_at: "2026-12-22T06:00:21+08:00"
generated: {by: claude-code, at: "2026-12-17T16:49:50+08:00"}
---

# stack/ssh appends its Include line to ~/.ssh/config; it must come first

## Spec

From the ponytail audit, anfs-gvlp (anfs-gvlp-run-the-ponytail-audit-skill-on-core.audit-stack.md, finding stack 1; filed by the person's go, 2026-12-17). Priority P1. Read the finding in that attachment first.

## Why (from the finding)

The line `Include config.d/*.conf` is how cim's `05-cim.conf`, pmm's `05-pmm.conf` and
1password's `99-op.conf` are read. Appended, it lands inside a config's last `Host` block, so ssh
reads config.d only for that host and the others silently do nothing; and ssh keeps the first
value it reads, so earlier `Host *` lines beat config.d. Fix: prepend the line when it is missing;
`tests/include.bats` asserts it is first (today it asserts the broken case). Removal already takes
it wherever it is.

## Log

### 2026-12-22

- state: ready → done (claude-code): stack 229c4c7 (ssh 0.3.3): Include prepended; include.bats 8/8 (its core path had moved: the tests were skipping)
