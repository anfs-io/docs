---
type: item
id: anfs-fmeta
title: "cim pcm service kinds: a new resource version (compose, files) plans no change, never recreated"
kind: bug
state: dropped
unit_id: mgjj62c0y0
created_at: "2026-12-18T01:58:43+08:00"
closed_at: "2026-12-29T15:37:37+08:00"
generated: {by: claude-code, at: "2026-12-18T01:58:41+08:00"}
---

# cim pcm service kinds: a new resource version (compose, files) plans no change, never recreated

Found on node2 (2026-12-18): after telemetry 0.5.0 (stack 3813e0f: a new Grafana provider and mount), `cim service plan telemetry` said "No changes": the kind compares local.env and cim's own inputs, not the definition. The running containers predated 0.5.0; Grafana saw the new provisioning file (bind-mounted from the source) but not its new mount. Fingerprint the definition too (its version and a hash of compose.yml and the files it mounts) in the services layer's record, and plan `~ pcm up <name>: its definition changed (0.4.1 -> 0.5.0)`. Every pcm-* kind (telemetry, openbao next).

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): moved to rws/technical (it owns cim)

### 2026-12-24

- state: ready → done (claude-code)

### 2026-12-18

- stack@80f8638 and stack@d14dbf8 (pcm-openbao too) (cim 0.11.0, on main, not pushed): a shared role, `pcm_definition`, hashes the
  definition on the host (container.yml's version; compose.yml and every file of the definition,
  READMEs aside) against what the last passing apply brought up (the entry's run directory,
  `pcm-definition.json`): `~ pcm up telemetry on <host>: its definition changed (0.4.1 -> 0.5.0)`;
  apply runs pcm up and records it. pcm-telemetry and pcm-openbao use it; another pcm-* kind includes the same
  role (pcm_definition_name, pcm_definition_dir, then tasks_from: record after its up). A site
  with no record yet plans one pcm up. Tests: pcm-telemetry, 5/5. (claude-code)
- node2 proves it: `cim service plan telemetry` shows the pcm up; apply; plan again = no changes.

Closed done by the coordinator (2026-12-24, triage of the ready items): a new version plans no change: Done: extensions 80f8638, d14dbf8 (cim 0.11.0), proven on node2.
