---
type: item
id: anfs-fmeta
title: "cim pcm service kinds: a new definition version (compose, files) plans no change, never recreated"
kind: bug
state: ready
unit: deploy
created: 2026-12-18
generated: {by: claude-code, at: "2026-12-18T01:58:41+08:00"}
---

# cim pcm service kinds: a new definition version (compose, files) plans no change, never recreated

Found on node2 (2026-12-18): after telemetry 0.5.0 (stack 3813e0f: a new Grafana provider and mount), `cim service plan telemetry` said "No changes": the kind compares local.env and cim's own inputs, not the definition. The running containers predated 0.5.0; Grafana saw the new provisioning file (bind-mounted from the source) but not its new mount. Fingerprint the definition too (its version and a hash of compose.yml and the files it mounts) in the services layer's record, and plan `~ pcm up <name>: its definition changed (0.4.1 -> 0.5.0)`. Every pcm-* kind (telemetry, openbao next).
