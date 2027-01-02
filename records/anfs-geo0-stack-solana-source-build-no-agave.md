---
type: item
id: anfs-geo0
title: "stack/solana source build: no agave-install config.yml, so agave-install list fails"
kind: bug
state: dropped
unit_id: g3hz3eprph
created_at: "2026-12-16T08:50:05+08:00"
closed_at: "2026-12-29T15:43:01+08:00"
generated: {by: claude-code, at: "2026-12-16T08:50:05+08:00"}
---

# stack/solana source build: no agave-install config.yml, so agave-install list fails

## Spec

Found by sapphire-main's Solana proof (2026-12-16): on linux-arm64 stack/solana builds Agave from source into agave-install's layout but never runs `agave-install init`, so `~/.config/solana/install/config.yml` is missing and `agave-install list` fails (`Unable to load ... config.yml`); `init <version>` switching and `update` would too.

Fix (solana 0.2.2): after linking active_release the source build writes the config as `init` writes it (format from a real one: devnet RPC, a zero update-manifest key, `explicit_release: !Semver <pin>`, releases_dir, active_release_dir); an existing file keeps its other settings, only the release and directories set. Checked with a real agave-install 4.x on macOS against a generated file: `list` shows `4.1.2 (current)`, `info` resolves. Test in tests/install.bats.

Closed done by the coordinator (2026-12-24, triage of the ready items): no agave-install config.yml: Done: extensions a3a856f (solana 0.2.2).

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): done by commits without its trailer (the close note names them)

### 2026-12-24

- state: ready → done (claude-code)
