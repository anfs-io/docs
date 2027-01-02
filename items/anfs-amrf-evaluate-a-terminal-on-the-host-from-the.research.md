---
type: document
kind: research
created_at: "2026-12-17T15:08:02+08:00"
---

# anfs-amrf research: a terminal on the host from the web UI

For [anfs-amrf](anfs-amrf-evaluate-a-terminal-on-the-host-from-the.md). Read 2026-12-17: core
AGENTS.md ("The toolkit API", "The listener"), core/containers/ui (README "Plugins", app.rb's
`may_act?`), stack/herdr's README and `hc --help` (0.1.x on mbp2), anfs-n9lr and its review,
anfs-4ojg, anfs-ceeb, anfs-m2a6's flows. Web: Tailscale kb/1312 (serve), kb/1193 (Tailscale SSH),
ttyd's README. Unsure points are marked **unsure**.

## What exists today

- **The ui reaches the host only through `anfs rpc`**: argv, never a shell string; `run[0]` only a
  toolkit tool or a tool its own package declares (`meta.rpc`, explicit read and write verbs);
  stdin `/dev/null`; a 60 s timeout; read or write grant from `container.yml` (`toolkit: write`
  for core/ui). A command that needs a terminal (a confirm without `yes`, sudo) answers
  `{"exit":77,"needs":"terminal","command":[...]}` and the ui says "run this in a terminal". That
  77 is the one place the ui already admits it lacks a terminal.
- **Remote writes**: the ui acts only for loopback callers (`may_act?`), unless
  `ANFS_UI_REMOTE_ACTIONS=1`; behind `tailscale serve` on the same Mac every caller looks like
  loopback, so the phone can write today (anfs-4ojg, parked).
- **Plugins run in the ui's process** (Roda routes, `read`, `action`): every installed plugin is
  inside whatever trust the ui has.
- **Agent sessions**: herdr-core (`hc`, stack/herdr) keeps terminals alive and has `ls`, `get`,
  `read` (screen and history), `attach`, `send`, `keys`, `events`, `connect` (JSON over stdio,
  `ssh box hc connect`). Its README: whoever reaches its socket runs commands as you; remote access
  is ssh's. The Herdr desktop app (stack/herdr-app) and herdr-tui exist; herdr mobile is "later".
  tmux is installed too (stack/tmux).
- **Claude Code Remote Control** already carries the person's phone (and other Macs) into Claude
  sessions, through Anthropic's relay (anfs-m2a6 flows, anfs-aq89).
- **ssh over the tailnet** (anfs-n9lr decided 2): Linux hosts may run Tailscale SSH; the Macs run
  the Mac App Store Tailscale, which cannot be a Tailscale SSH server (kb/1193: only Linux and the
  open-source macOS `tailscaled`), so Macs use Remote Login with keys (n9lr recommendation 3, a key
  restricted to `anfs connect`). Tailscale SSH's **check mode** re-authenticates with the identity
  provider every `checkPeriod` (default 12 h, down to `always`) and works with SSH session
  recording.
- **`tailscale serve` identity**: adds `Tailscale-User-Login`, `-Name`, `-Profile-Pic`; strips them
  when the client sends them; never sets them for traffic from tagged devices or Funnel (kb/1312).

## Options

| | What | Isolation | Effort | Verdict |
|---|---|---|---|---|
| a | A host listener like rpc (launchd/systemd socket) speaking WebSocket, spawning a login shell or `tmux attach`/`hc attach` on a PTY; xterm.js page | outside the container; its own auth | medium-high: a PTY bridge in bash is not realistic, so a new binary or a small Ruby/Go daemon; two OSes | possible, all the risk below |
| b | ttyd (C, libwebsockets, maintained; brew and Debian packages) as a host service, a stack package | the same as a, less code of ours | low-medium: a package, a unit file, the serve route | the realistic shape if built |
| b' | wetty (Node, over ssh), gotty (original unmaintained; a fork lives) | | | no: wetty is Node (the ui's "No Node"), gotty's state |
| c | through the container: a `pty` verb in `anfs rpc`, or the ui proxying a WebSocket to a host shell | broken by design | | **no**: it makes the ui (Puma, every gem, every plugin in its process) a host shell; rpc's "argv only, no shell, explicit verbs" exists to refuse exactly this |
| d1 | ssh from the device over the tailnet (a phone ssh client; Tailscale SSH on Linux with check mode; Remote Login on Macs), then `tmux attach` / `hc attach` | ssh's: keys, host keys, Tailscale ACLs | none to little: documentation and a key | **already there**; the baseline any browser terminal must beat |
| d2 | Claude Code Remote Control | Anthropic's relay | none | already there for Claude sessions; not a shell |
| d3 | a **read-only** view of agent terminals in the ui: stack/herdr declares `meta.rpc: {tool: hc, read: [ls, get, read]}` and ships a ui plugin listing terminals and showing `hc read` (polled, or `hc events`) | inside the toolkit API's model: argv, read grant, declared verbs | small: a plugin and a meta line | **the useful part, cheap**; no writes (`send`/`keys` into a shell terminal is a shell) |

### Notes on a and b

- **The browser must not reach it through the container.** If the ui proxies the WebSocket and
  holds the credential, a compromised ui is a shell. The route is `tailscale serve` straight to
  the host listener (its own path or port), the ui only links to it.
- **macOS loopback is shared with the container** (AGENTS: "a container included, it sees
  127.0.0.1"; that is why rpc has tokens there). A ttyd on `127.0.0.1` trusting
  `Tailscale-User-Login` (`ttyd --auth-header`) is spoofable by the container, or any local
  process, by sending the header directly. It needs a unix socket that only the person and
  `tailscaled` reach (`ttyd -i <path>`; serve's `unix:` target exists in tailscaled's code,
  **unsure** in the official docs and on the App Store build), or a secret on top of the header.
- **Tagged devices carry no identity header**: per anfs-ceeb, servers get owner tags, so a browser
  on a tagged box would be refused (fine: owners use their own devices).

## Security, honestly

- **A terminal is the account's full power on the host**: every secret fnox and the dev vault
  unlock, every source's push rights, `sudo` where the account has it, the bus's `anfs` user. It is
  more than the ui's write grant, which is "the toolkit's verbs, argv only".
- **Auth**: the ui's write rule (loopback, or `ANFS_UI_REMOTE_ACTIONS`) is not enough; neither is
  being on the tailnet. Minimum: the serve identity header from an un-spoofable path, an owners
  allowlist (`ANFS_TERM_OWNERS`, per anfs-ceeb's owners, not "anyone on the tailnet"), and a
  re-auth per session (a passkey/WebAuthn step on the page, or Tailscale's check-mode-like
  period). Per-device: Tailscale ACLs can limit which of the person's devices reach the port
  (`grants` with a device posture or a named node), **unsure** how fine that goes without tags.
- **Cross-site WebSocket hijacking**: browsers send cookies on a WebSocket from any origin; the
  server must check `Origin` (`ttyd -O`) and use a one-time token in the URL issued after re-auth.
- **Audit**: every session start and end as a bus event (`term.session` with who, device, host);
  recording the stream (asciinema cast) is possible but stores secrets typed and printed: off by
  default, or to the host only, never to the bus's JetStream.
- **Limits**: idle timeout (minutes), one client per session (`ttyd -m 1` / `--once`), started on
  demand and stopped after (socket activation), writable only on purpose (ttyd is read-only
  without `-W`).
- **Agents never**: no `anfs rpc` verb reaches it, it is not a declared tool, its unit is not in
  any container's mounts, and an agent's sandbox has no way to the listener. An agent on the host
  already has a shell, so the rule is about *remote* agents and the ui: no agent may obtain the
  terminal's token or socket. Stated in the package README and core AGENTS.
- **Compared with what the toolkit API refuses**: rpc refuses shell strings, `eval`, `anfs rpc`
  itself and `implode`, and treats an unknown verb as a write. A terminal undoes every one of
  those refusals. Building it is a deliberate second door, not an extension of the first.

## Usefulness

| Task from the device | Forms / toolkit API | ssh app (d1) | browser terminal |
|---|---|---|---|
| see what an agent is doing | no (today) | `hc read`, `tmux attach` | yes |
| answer an agent, steer it | no | yes | yes |
| a command that answered 77 (sudo, a confirm) | no | yes | yes |
| fix a broken thing the toolkit has no verb for | no | yes | yes |
| on a borrowed computer, no ssh client | | no | yes (the only real gain) |
| typing on a phone | taps | ssh apps have key bars, mosh, reconnect | xterm.js on iOS Safari: weak keyboard, no Esc/Ctrl row by default, drops on backgrounding |

On a laptop the person has a real terminal and ssh; a browser one adds nothing. On the phone an
ssh app over the tailnet does it better. What the ui genuinely lacks is (1) **seeing** agent
sessions next to the items that wait on the person (d3), and (2) a way through the 77 answer:
show the command, copy it, and an `ssh://` link to the host for the ssh app.

## Recommendation

**Don't build a browser shell now; build the read-only session view; document the ssh path.**

1. **d3, now-ish (small)**: stack/herdr declares `meta.rpc` reads `hc ls`, `get`, `read`, and ships
   a ui plugin "Sessions": the host's terminals, their state (working, blocked, done, idle, from
   OSC 7501), a screen view; a link from an item to the session working on it when labelled.
   Writes (`send`, `keys`) not declared. Note: `hc read` shows whatever the terminal showed
   (secrets included), now to any tailnet reader of the ui: tied to anfs-4ojg's answer.
2. **d1, documentation**: the phone's way to a shell is an ssh app over the tailnet, Tailscale SSH
   with check mode on Linux, Remote Login with a person key on Macs (separate from the
   `anfs connect` key of anfs-n9lr), then `hc attach` or tmux. The ui's 77 message gains a copy
   button and an `ssh://<host>` link.
3. **If a browser terminal is still wanted later** (the borrowed-computer case): option b, a stack
   package (`stack/webterm`, ttyd) with an optional ui plugin that only links to it; served by
   `tailscale serve` on its own path, never through the container; unix socket; owners
   allowlist on the identity header; per-session re-auth and one-time token; Origin check; one
   client; idle timeout; session events on the bus; off by default, Linux hosts first.

Risks of building it: a stolen unlocked phone becomes a root-adjacent shell on every host it can
reach; a spoofed identity header on macOS loopback; plugins or the container ever gaining a path
to it; a second auth system to maintain beside Tailscale's and ssh's.

## Sources

- core AGENTS.md "The toolkit API", "The listener"; core/containers/ui/README.md "Plugins";
  stack/packages/herdr/README.md; `hc --help`.
- Tailscale Serve: https://tailscale.com/kb/1312/serve
- Tailscale SSH: https://tailscale.com/kb/1193/tailscale-ssh
- serve `unix:` targets (code, not docs): https://github.com/tailscale/tailscale/issues/8035
- ttyd: https://github.com/tsl0922/ttyd
