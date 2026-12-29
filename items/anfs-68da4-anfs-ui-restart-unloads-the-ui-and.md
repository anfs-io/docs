---
type: item
id: anfs-68da4
title: "anfs ui restart unloads the ui and cannot load it again from a non-GUI shell"
kind: bug
state: done
created_at: "2026-12-24T16:23:46+08:00"
closed_at: "2026-12-24T16:33:27+08:00"
generated: {by: claude-code, at: "2026-12-24T16:23:46+08:00"}
---

# anfs ui restart unloads the ui and cannot load it again from a non-GUI shell

On 2026-12-24, from a Claude Code session on this Mac (a shell with no GUI session of its own), `anfs ui restart` unloaded io.anfs.ui and then failed to load it: "could not load io.anfs.ui (no GUI session?); it loads at the next login". The ui answered 502 until `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/io.anfs.ui.plist` was run from that same shell, which worked. So the shell could load it; restart's load step is what fails (the domain or method it uses), and a restart that cannot load must not unload first.

Fix with its test: restart loads the way bootstrap gui/<uid> does, or refuses before unloading, and the same check for every service unit core writes (anfs bus restart, anfsd).

## Fixed (kernel 7ed2fd57)

The cause: `anfs_service_load` (and `anfs_timer_load`) booted a loaded agent out and bootstrapped
it 3 times in 2s. bootout returns before the job has exited (the ui finishing its requests, up to
launchd's ExitTimeOut), and launchd refuses the bootstrap until it has; so the restart gave up,
said "no GUI session?", returned 0 and left the ui unloaded. The shell could load it all along.

Now `_anfs_svc_reload` (lib/anfs/service.sh) tries the bootstrap again while `launchctl print`
still finds the old job, for `ANFS_SVC_UNLOAD_WAIT` seconds (30), then 3 tries; an agent that was
loaded and could not be loaded again is exit 1, with launchctl's reason and the
`launchctl bootstrap gui/<uid> <plist>` that loads it (`anfs ui restart`: "could not start the
dashboard"). Not loaded and refused stays the warning, launchctl's reason added. Nothing is
unloaded without the gui domain (print of the label fails first). The same for every unit core
writes on macOS: services (ui, nats, anfsd: `anfs bus restart`), timers (anfs/updates), and
rpc.sh's agent. Linux unchanged (`systemctl --user restart` is one step).

Test: packages/core/tests/service.bats, three macOS tests with launchctl a stub on PATH (a job
4s slow to exit; one launchd never loads again; not loaded and refused); the first failed before
with the report's message and passes after.

## Log

### 2026-12-24

- state: draft → done (claude-code)
