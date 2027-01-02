---
type: item
id: anfs-3v24d
title: "package.yml's meta validated: one owner and schema per key, a package's own data in meta.package"
kind: plan
state: ready
unit_id: 6uto690puj
name: heather
created_at: "2026-12-24T15:07:07+08:00"
generated: {by: claude-code, at: "2026-12-24T15:07:06+08:00"}
---

# package.yml's meta validated: one owner and schema per key, a package's own data in meta.package

**Decided:** (the person, 2026-12-25) `meta` is package.yml's extension point, validated like space.yml's blocks (anfs-98gdy, kernel 2064d9f2: one core mechanism composing per-owner schemas, for both manifests).

Found 2026-12-25: only package.yml has `meta` (no stack.yml, image.yml, compose.yml, blueprint.yml, agent.yml or space.yml does); 96 packages use about 25 keys (agent, fnox, skills, rpc, anfs, kinds, scripts, renamed, firstmate, ui, solana, harness, txtx, session_host, layer, vsm, section, schedule, fbox, sh, install, git, dsm, actor); `ppm validate package` checks only `meta.anfs.min` and `meta.layer`, so a typo passes.

The design:
1. Each `meta.<key>` a tool reads has exactly one owner tool, registered in core's kinds register with its schema (e.g. rpc, kinds, git: core; section: wsm; harness, session_host: agm; skills: psm; ui: the ui); two tools claiming one key is a fail. Keys stay flat (not `meta.tool.<key>`).
2. A package's own data goes under `meta.package` (reserved: no tool may own it), with a schema the package ships; the name is not needed, the data is in its own file (`anfs/git` vs core's `meta.git` was the collision found).
3. `ppm validate package` composes the owners' schemas through the same core library as space.yml; an unknown key fails, naming the owners' keys.
4. Readers of another tool's key stay as now: through `ppm ls --meta`, never the file (anfs-860hm).
5. Every package fixed to pass: private keys (firstmate, solana, txtx, fbox, ...) moved under `meta.package`; `meta.agent` and `meta.actor` already move into `meta.harness` (anfs-wro23 Q2).

After the role retirement (it touches `meta.agent`).

## Log

### 2026-12-24

- state: draft → ready (claude-code)
