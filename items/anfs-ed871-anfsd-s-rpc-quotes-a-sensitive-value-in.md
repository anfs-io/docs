---
type: item
id: anfs-ed871
title: "anfsd's RPC quotes a --sensitive value in a failed call's error data, unmasked"
kind: bug
state: done
unit_id: toolkit-api
name: turtle
created_at: "2026-12-31T08:17:15+08:00"
closed_at: "2026-12-31T08:38:08+08:00"
generated: {by: claude, at: "2026-12-31T08:17:16+08:00"}
---

# anfsd's RPC quotes a --sensitive value in a failed call's error data, unmasked

## Why

fix-5fb2155f (anfs/kernel 393c7e32, 2026-12-31) masks --sensitive values in every command line and stderr `anfs rpc` returns. anfsd's resident RPC in the runtime repo (go/internal/rpc/wire.go:165, run.go:168) still quotes the command unmasked in a failed call's error data. rws reported the leak (5fb2155f, ctm's console-password-hash).

## What

anfsd masks the same way: the method's declared sensitive options (x-anfs-sensitive in rpc.discover), never by name guessing; data.command, stderr quoting the value, logs and run records; a Go test that fails before and passes after. It ships in the next release (0.53.0).

## Log

### 2026-12-31

- state: draft → done (claude)
- Fixed in runtime 21e8135 (merged, not pushed): anfsd's resident RPC masks a call's command line with its tool's x-anfs-sensitive options (_cli_log_argv's rule) and scrubs those values from its stderr (mask.sh's forms): data.command of a failure, a timeout, a start failure; data.stderr, the message, next, a streaming call's stderr lines (go/internal/rpc/mask.go; mask_test.go fails before, passes after). Ships with 0.53.0; anfsd not rebuilt or restarted here.
