---
type: item
id: anfs-rq978
title: "glitchtip bind and telemetry alert-webhook call anfsd from PATH, not the build the bus runs"
kind: bug
state: draft
unit_id: operations
name: jasper
created_at: "2026-12-22T22:15:24+08:00"
generated: {by: claude-code, at: "2026-12-22T22:15:23+08:00"}
---

# glitchtip bind and telemetry alert-webhook call anfsd from PATH, not the build the bus runs

Found during anfs-mszto's cutover (2026-12-22). This machine's bus runs a source build
(`~/.local/share/anfsd/dev/anfsd`, `anfs bus status`: "dev"), while `~/.local/bin/anfsd` links the
pinned release (v0.50.0), which has no `hooks` command. Two callers use PATH's:
- `extensions/containers/glitchtip/bind:82` (`anfsd hooks url glitchtip`): `webhook=anfsd` failed
  with "unknown command hooks".
- `extensions/containers/telemetry/alert-webhook:15-16`: "never fails", so it printed nothing and
  `TELEMETRY_ALERTS` went false: `pcm up telemetry` came up with no alert rules, silently.
Worked around by putting the dev build first on PATH for those two commands.

Fix: one way to reach the anfsd the bus runs (the kernel has `anfs_bus_anfsd_bin`, events.sh:864):
expose it as a command (e.g. `anfs bus anfsd -- hooks url grafana`) and use it in both; and
`alert-webhook` reporting why alerts are off on stderr (pcm shows it), not only turning them off.
