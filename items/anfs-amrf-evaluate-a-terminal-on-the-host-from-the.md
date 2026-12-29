---
type: item
id: anfs-amrf
title: "Evaluate: a terminal on the host from the web UI"
kind: plan
state: draft
unit_id: toolkit-api
needs: person
name: giraffe
created_at: "2026-12-17T15:05:30+08:00"
generated: {by: claude-code, at: "2026-12-17T15:05:29+08:00"}
---

# Evaluate: a terminal on the host from the web UI

## Spec

The person, 2026-12-17: "Could the web UI expose a terminal on the host?" An evaluation before it goes on the backlog.

## Plan

The evaluation, with sources and what is unsure:
[the research](anfs-amrf-evaluate-a-terminal-on-the-host-from-the.research.md).

**Options.** (a) a host listener like rpc's, a WebSocket to a PTY; (b) ttyd as a host service in a
stack package; (c) through the container: **no**, it makes the ui (Puma, its gems, every plugin in
its process) a host shell, undoing everything `anfs rpc` refuses (shell strings, undeclared
verbs); (d) not a terminal: ssh from the device over the tailnet (exists), Remote Control (exists,
Claude only), or a **read-only view of herdr's terminals** through the toolkit API (`hc ls`,
`get`, `read` declared as reads in stack/herdr's `meta.rpc`, a ui plugin).

**Security.** A terminal is the account's full power on the host, far beyond the ui's write
grant. If built: never through the container; `tailscale serve` straight to it; on macOS a unix
socket, not loopback TCP (the container shares the Mac's loopback, so a header-trusting listener
there is spoofable); an owners allowlist on `Tailscale-User-Login` (absent for tagged devices);
re-auth per session and a one-time token; Origin check (cross-site WebSocket hijacking); one
client, idle timeout; session start and end as bus events, no stream recording to the bus; no
rpc verb, mount or token ever reaches an agent.

**Usefulness.** On a laptop: nothing over a real terminal. On the phone: an ssh app over the
tailnet (key bar, reconnect) beats xterm.js in iOS Safari. The real gaps are seeing agent
sessions in the ui, and the `exit 77, needs a terminal` answer, which gives the person only the
command. The one thing only a browser terminal does: a shell from a borrowed computer.

**Recommendation: don't build a browser shell now.** Instead:

1. Build the read-only Sessions view: stack/herdr's `meta.rpc` reads `ls`, `get`, `read`, and a ui
   plugin (terminals, their agent state, the screen). No `send` or `keys`: typing into a terminal
   is a shell.
2. Document the phone's shell: an ssh app over the tailnet; Tailscale SSH in check mode on Linux
   hosts; Remote Login with a person key on the Macs (the App Store Tailscale cannot serve
   Tailscale SSH), then `hc attach` or tmux. The ui's 77 message gets a copy button and an
   `ssh://<host>` link.
3. Later, only for the borrowed-computer case: option (b) as `stack/webterm` (ttyd), off by
   default, Linux hosts first, with every control above; its ui plugin only links to it.

**Needs the person:**

1. Which tasks made you ask: watching agents, steering them, or fixing the host? From the phone,
   or from a computer without your ssh keys? (Recommendation: the first two are covered by
   1 and 2 above.)
2. Accept "no browser shell now; the read-only Sessions view plus the ssh path"? (Recommended.)
3. Should the Sessions view be readable from the tailnet, given screens can show secrets? It
   follows anfs-4ojg's answer (recommended: the same rule as writes, the person's own devices only).
4. For the Macs: enable Remote Login with a key for the phone, separate from anfs-n9lr's
   `anfs connect` key? (Recommended, or install the open-source `tailscaled` for check mode.)
5. Write "agents never get a terminal" into core AGENTS.md's toolkit API section now, so the
   refusal is a rule and not an omission? (Recommended.)
