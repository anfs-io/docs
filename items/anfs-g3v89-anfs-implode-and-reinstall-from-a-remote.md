---
type: item
id: anfs-g3v89
title: "anfs implode and reinstall from a remote agent, without losing the agent doing it"
kind: plan
state: draft
unit: setup
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T19:28:06+08:00"}
---

# anfs implode and reinstall from a remote agent, without losing the agent doing it

The person, 2026-12-22: the other hosts get a clean install (anfs-3q9b4), but `anfs implode` removes the agent harness too (anfs/claude and its links, the shell setup it runs in), so a remote session (Remote Control) cannot implode its own host and carry on. Hosts reached only through their agent: node2 (throwaway), then sg-main (the backplane, an RPi 500, remote in the US).

Options to weigh (not decided):
1. Implode keeps what the running agent needs: `anfs implode --keep-harness` (or a claim the harness holds, so implode leaves it, as ppm leaves what someone still asks for); then a fresh install adopts it.
2. A handover: the agent starts a detached job (tmux or a systemd user unit) that implodes, installs fresh from get.anfs.io / the tap, reinstalls the harness and restarts the session; the agent reconnects in the new install.
3. A bootstrap harness outside anfs (Claude Code from its own installer) used only for the reinstall.
What must survive: the harness's binary and login, its Remote Control registration, the session's working folder, ssh access, the tailnet. Proven with a dry run (`-n`) that lists what implode would take and keeps.

4. (the person, 2026-12-22) Drive it from outside: the tailnet stays up, and an agent on another machine connects over ssh, runs `anfs implode`, installs fresh and verifies, then the host's own session is restarted. The person's lean: likely the easiest.
