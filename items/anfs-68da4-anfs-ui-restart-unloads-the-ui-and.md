---
type: item
id: anfs-68da4
title: "anfs ui restart unloads the ui and cannot load it again from a non-GUI shell"
kind: bug
state: draft
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T16:23:46+08:00"}
---

# anfs ui restart unloads the ui and cannot load it again from a non-GUI shell

On 2026-12-24, from a Claude Code session on this Mac (a shell with no GUI session of its own), `anfs ui restart` unloaded io.anfs.ui and then failed to load it: "could not load io.anfs.ui (no GUI session?); it loads at the next login". The ui answered 502 until `launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/io.anfs.ui.plist` was run from that same shell, which worked. So the shell could load it; restart's load step is what fails (the domain or method it uses), and a restart that cannot load must not unload first.

Fix with its test: restart loads the way bootstrap gui/<uid> does, or refuses before unloading, and the same check for every service unit core writes (anfs bus restart, anfsd).
