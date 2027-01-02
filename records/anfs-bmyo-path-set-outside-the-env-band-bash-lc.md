---
type: item
id: anfs-bmyo
title: "PATH set outside the env band: bash -lc has no solana, cargo-build-sbf or local gems"
kind: bug
state: dropped
unit_id: g3hz3eprph
created_at: "2026-12-16T08:42:56+08:00"
closed_at: "2026-12-29T15:42:37+08:00"
generated: {by: claude-code, at: "2026-12-16T08:42:56+08:00"}
---

# PATH set outside the env band: bash -lc has no solana, cargo-build-sbf or local gems

## Spec

Found by sapphire-main's Solana proof (2026-12-16, a fresh VM, anfs-xvox): `pmm exec sol -- bash -lc 'solana --version'` is 127. stack/bash 0.3.0's `~/.bashrc` loads only the `00-env` band in a non-interactive shell (the agents' shells, `bash -lc`), and stack/solana put its PATH (`active_release/bin`, `~/.avm/bin`) in `20-tools/solana.sh`; `anchor` then resolved to cargo's, not avm's proxy. stack/ruby had the same for its local gems' bin and RUBYLIB.

Fix: the environment of each moves to `00-env/<pkg>.sh` (as stack/go's), the helpers stay in 20-tools; solana 0.2.1, ruby 0.2.1. A package that sets PATH or an environment variable a tool needs puts it in 00-env: no other package does it in a later band now.

Closed done by the coordinator (2026-12-24, triage of the ready items): Done: extensions 97a19c0 (solana 0.2.1, ruby 0.2.1).

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): done by commits without its trailer (the close note names them)

### 2026-12-24

- state: ready → done (claude-code)
