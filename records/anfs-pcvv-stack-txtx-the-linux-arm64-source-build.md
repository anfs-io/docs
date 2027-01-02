---
type: item
id: anfs-pcvv
title: "stack/txtx: the linux-arm64 source build fails on the supervisor_ui feature"
kind: bug
state: dropped
unit_id: g3hz3eprph
created_at: "2026-12-16T13:13:39+08:00"
closed_at: "2026-12-29T15:43:25+08:00"
generated: {by: claude-code, at: "2026-12-16T13:13:39+08:00"}
---

# stack/txtx: the linux-arm64 source build fails on the supervisor_ui feature

Reported by solana-spike (2026-12-16; lgat-solana on solana-dev, stack a3a856f): `cargo install`
of txtx-cli panics at crates/txtx-supervisor-ui/build.rs:40:18 (NotFound): the default feature
`supervisor_ui` runs npm in ../../../txtx-supervisor-ui, which is not in the repo. Fix: build with
`--no-default-features --features cli` (runbooks run `--unsupervised`); verify the feature names
against the pinned tag's Cargo.toml. Log: the VM's ~/.local/state/pmm/logs/machine-lgat-solana/provision.log.

**Log:** 2026-12-16: fixed in stack 9e188cb (txtx 0.1.1, `--no-default-features --features cli`); solana-spike's by-hand build with the same flags on linux-arm64 (v0.5.2): ok, 264 s. Not yet pushed.

Closed done by the coordinator (2026-12-24, triage of the ready items): Done: extensions 9e188cb (txtx 0.1.1).

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): done by commits without its trailer (the close note names them)

### 2026-12-24

- state: ready → done (claude-code)
