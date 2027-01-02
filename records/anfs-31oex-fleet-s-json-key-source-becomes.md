---
type: item
id: anfs-31oex
title: "fleet's --json key source becomes repository, with the SDK's next rebuild and the plugin"
kind: task
state: draft
unit_id: i1bzyccu4i
blocked_by_ids: [anfs-ts6zw]
tags: [fleet]
name: rebel
created_at: "2026-12-30T05:12:41+08:00"
generated: {by: claude, at: "2026-12-30T05:12:41+08:00"}
---

# fleet's --json key source becomes repository, with the SDK's next rebuild and the plugin

badger's change (anfs-gu7u9, kernel 2d32fb55) moved the fleet into an operations space's repository. Its lists and shows kept the `--json` key `source` for the repository's wsm id (`fleet show`, `fleet node list`, `fleet node show`; their text says Repository), because the ui's fleet plugin reads them through the vendored SDK's typed results (`Anfs::SDK::Tools::Fleet::ShowResult` and the rest), which know `source` only, and core AGENTS.md says a `--json` key another tool reads is not renamed under it. The key is now a misnomer: the value is no source.

## Plan

1. With the SDK's next rebuild from kernel main (flicker, anfs-ts6zw; anfs-io/sdk's `bin` regenerates the schema and the stubs), in one kernel job: fleet's key `source` renamed `repository` in the three declarations (`--detail`, `--table`) and `anfs_field` calls; the plugin's views and its test read `repository`; tests `.source` to `.repository`; the README's note on the key removed.
2. The SDK regenerated and vendored into the ui in the same landing (`containers/ui/bin/vendor-sdk`), so `containers/ui/bin/plugin-test packages/fleet/ui` passes at every commit.
3. Tests: `bats packages/fleet/tests </dev/null`, `anfs tool validate packages/fleet`, the plugin's test.
