---
type: item
id: anfs-rgori
title: "Resident RPC in anfsd: one server, method table from the OpenRPC schema, persistent connections"
kind: task
state: draft
unit: ui
created: 2026-12-23
refs: [anfs-z1jkv]
generated: {by: claude-code, at: "2026-12-23T07:08:30+08:00"}
---

# Resident RPC in anfsd: one server, method table from the OpenRPC schema, persistent connections

From anfs-z1jkv (what to do, 2): every ui read pays ~450 ms before the tool's own work: a TCP
connection, launchd's new `anfs rpc` (bash) per connection, `<tool> __argv` (a process, to map
the method to argv), the tool, then `yq` re-parsing its output. Approved by the person 2026-12-23
(Claude's explanation: one resident server in anfsd, the method table loaded once, persistent
connections, one process per request, the JSON passed through, the CLI keeping the logic).

## Design

**anfsd serves the toolkit API** (`internal/rpc`; `anfsd run` starts it, `anfsd rpc serve` runs
it alone in the foreground for a trial, as `anfsd hooks serve`). The wire is `anfs rpc`'s,
unchanged: JSON-RPC 2.0, a request per line, the token line first on TCP, the same results and
errors. What changes is who answers a line:

- **The method table** is loaded once, in the background, from the CLI: `anfs __rpctable`
  (plumbing) prints `rpc.discover`'s OpenRPC document (the one the SDK's
  `schema/anfs.openrpc.json` is exported from: core's tools and the declared ones, chorus
  included) with each tool's executable (`anfs_tool_bin`) and the files whose change makes it
  stale (the tools' executables, ppm's tracker, cli.sh and methods.sh). Read again when one of
  those changed (a stat, at most every 5 s, on a request; no timer) and on SIGHUP. The schema
  file itself is not used: it is not vendored in the kernel (only the generated Ruby is) and
  holds core's tools only.
- **A param says how it maps** (methods.sh): each param of `__schema` gets `x-anfs-param` (flag,
  value, filter, list, arg, yes, passthrough) and, for an option, `x-anfs-option` (`--dry-run`,
  `-n`): the server maps params to argv from the declaration, as `__argv` does, never from a
  guess at the name. A compatible addition to the schema (new `x-` members).
- **The fast path**: a well-formed request (an id, `"2.0"`, a method in the table with those
  annotations, params by name, `streaming` absent or a boolean) whose params map cleanly, under a
  grant that allows it (a read; a write under the write grant; a `--grant-write-if` param given at
  all counts as a write), runs **exactly one process**: the tool with `--json` and its argv
  (stdin /dev/null, `ANFS_RPC=1`, a read `ANFS_LOG=off`, its own process group, the
  `ANFS_RPC_TIMEOUT` 60 s kill), and its output becomes the result as `anfs rpc` makes it, without
  `yq`: one JSON value is passed through (compacted only to keep the response on one line); JSON
  Lines an array; nothing from an action `[]`; text a string. Exit N, 77 and 124 are the same
  errors. A streaming call streams its lines as `call.output`.
- **Everything else goes to the CLI**, `anfs rpc --grant <the connection's>` with that one line
  on stdin, its lines relayed: the built-ins (`rpc.discover`, `anfs.version`, `anfs.detach`,
  `anfs.detached`), a method not in the table, a param that does not map, a refusal (a write
  under the read grant, terminal, implode), a malformed request. So every refusal and every
  message is still the CLI's own: the server only runs what `anfs rpc` would run, the way it
  would run it.
- **Connections are persistent and concurrent**: a connection serves requests until it closes,
  each in its own goroutine, its responses written whole lines under a lock, in the order they
  finish; at most `ANFSD_RPC_MAX` (16) runs at once over all connections, the rest wait. A slow
  tool holds no other request.
- **Where it listens**, as today: macOS TCP `127.0.0.1:<$ANFS_STATE_HOME/rpc/port, 47100>` with
  `token.read`/`token.write` (read at each connection); Linux the two unix sockets
  (`rpc.sock` read, `rpc-write.sock` write), passed by systemd (`LISTEN_FDS`, names `rpc-read`,
  `rpc-write`), else bound by anfsd when nothing answers there. `ANFSD_RPC=off` turns it off.
  A port or path in use (the old service) is tried again on the bus's backoff (1, 2, 5, 10, 30 s),
  one log line per change: cutting over is unloading the old service.

**The packaging** (kernel): anfs/anfsd's install writes `$ANFS_STATE_HOME/rpc/resident`, then
lib/anfs/rpc.sh (anfs/anfs's) installs the socket for a resident server: on macOS no launchd
agent of its own (io.anfs.rpc unloaded and deleted; tokens and port kept); on Linux
`anfs-rpc{,-write}.socket` with `Accept=no`, `Service=anfsd.service`, `FileDescriptorName=`,
no `@.service`, and anfsd.service gets `Sockets=` for them (so the sockets outlive an anfsd
restart, and a container's mount of `rpc.sock` stays good). anfs/anfsd's remove deletes the
marker and puts the per-connection service back. Without anfs/anfsd nothing changes.

**`anfs rpc` keeps working** as it is (a pipe: the SDK's `exec:`, scripts, tests), and it is the
server's fallback. It is not made a client of the server.

**The SDK** (Transport::Socket): one connection per transport, opened on the first request and
kept; the token line once per connection; several requests in flight (a reader thread hands each
response to its caller by id, each `call.output` to its request); a dropped connection fails
what was in flight (ConnectionError) and the next request connects again. Works against the old
per-connection service too (it answers one line after another). The ui needs no change beyond the
vendored SDK.

Tests: go test (the table, argv mapping, grants, concurrency, errors, a JSON passed through
unchanged, a slow tool not blocking others, the fallback), the kernel's rpc bats (the
annotations, `__rpctable`, the resident socket units), the SDK's (persistent, concurrent), the
ui's suite in the dev image. Measured per read (`dsm.list`, `wsm.show`) from a trial ui
container, before (the live :47100) and after (a trial `anfsd rpc serve` on another port).
