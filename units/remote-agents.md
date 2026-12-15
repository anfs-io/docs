---
objective: From the phone, the person sees and drives the coding agents running on their Macs and Linux hosts (herdr mobile), safely, with every host set up by anfs
status: decided 2026-12-12 with the person; split (the person, 2026-12-12): herdr on the laptop with the three harnesses comes early (ROADMAP order 2); the phone part after vsm and tsm are settled
---

# remote-agents

The person, 2026-12-12: set up Tailscale "as an enabler to getting herdr mobile working from my
phone to connect to the laptops". The laptops are Macs. Linux hosts will run herdr too. The phone
already has a tailnet, but the person starts from scratch (`units/tsm.md`, decision 5). The move
from tmux is to **herdr-core** (`notes/herdr-eval.md`).

## How herdr mobile works (herdr.dev, read 2026-12-12)

- The app (iPhone, iPad, Android; free; no herdr account or server between) talks **over SSH to
  herdr-core** on each machine. Agents in the old herdr TUI don't appear in it.
- It shows each agent's state (working, waiting, done, idle). The person can type into an agent's
  terminal, paste, send Esc, attach screenshots and dictate.
- It offers hosts from the SSH config and Tailscale devices. "Tailscale or any VPN gets you there,
  and Tailscale SSH works without setting up a key."
- Not documented: laptop sleep, how the app authenticates to herdr-core beyond SSH, whether
  herdr-core must run as a service.

Sources: https://herdr.dev/mobile/, https://herdr.dev/core/, https://flaviocopes.com/herdr-phone/

## What each host needs

1. **On the tailnet,** with the phone: `units/tsm.md`.
2. **SSH reachable over it:** Remote Login on a Mac (the person's user only, keys only), and
   Tailscale SSH on Linux (tsm, decision 4).
3. **herdr-core installed, with agents running in it.** stack/herdr installs the herdr formula today
   (0.9.5, the TUI as far as known). It needs herdr-core (`hc`), from its installer or the desktop
   app, declared the anfs way.
4. **Awake.** A sleeping Mac is off the tailnet. On power, no system sleep (the display may sleep),
   set by a package (`pmset`), not by hand. Closing the lid sleeps unless in clamshell mode, so say
   so.

## Security

The phone gets the person's keyboard in every agent's terminal, with the person's credentials and
code. So:
- **One SSH key per phone, revocable** (stack/ssh's `ssh-key`) on the Macs. On Linux, Tailscale
  SSH's identity is the tailnet login.
- **Agents keep their approval prompts on.** Approving from a small screen is the expected use, not
  bypassing it.
- **Later, the tailnet policy narrows SSH** to the phone and the person's laptops, once tsm can
  write or check the policy (`units/tsm.md`, open question 2).
- herdr-core's local socket has no auth. Remote access is SSH's. This answers part of
  `notes/herdr-eval.md`'s question on its security model.

## Decisions (with the person, 2026-12-12)

1. Hosts: the Macs and the Linux herdr hosts. The phone: the person's.
2. herdr-core, not the TUI.
3. Tailscale through tsm. SSH per platform (tsm, decision 4).

## Plans

1. `01-herdr-laptop` (built 2026-12-12; the person's smoke test next) — herdr-core on the laptop via stack/herdr, with Claude
   Code, pi and opencode running in it (keys, integrations, state). ROADMAP order 2. No phone.
2. `02-tailnet-ui` (deferred 2026-12-14: design decided, seven questions open in its plan) — one view of every anfs host from the phone over the
   tailnet, no dashboard on a LAN; herdr's model, and anfs joining herdr or riding on `hc connect`.

The phone part (tailnet, SSH per platform, keep-awake, the end-to-end check) is planned after vsm and
tsm are settled; the old list follows for then.


To write after tsm/01. Likely:
1. herdr-core in stack/herdr (install, update, how it runs: on demand or as a launchd/systemd
   service), and what the tmux-to-herdr migration means for stack/tmux.
2. Remote Login and the phone's key on a Mac. Keep-awake on power (`pmset`).
3. The end-to-end check: from a fresh tailnet, the phone sees an agent on a Mac and on a Linux host.
   `tsm doctor` and herdr's own checks cover each step.
4. Later: the tailnet policy, narrowing SSH.

- `03-one-bus` (built 2026-12-15, approved by the person; log.md): two Macs, one bus; a report
  filed on one notifies the other. M8's thin first slice, ahead of the rest of chorus.
  - Built: NATS leaf nodes as a star (the hub sources each leaf's `ANFS`), `host` on every
    event (spec 1.3.0), `chorus notify`, and `anfs report show --host`.
  - Tested: two nats-servers on this Mac.
  - Waiting on the person: the live test on the two Macs, and anfsd v0.5.0's release (the plan,
    "Needs the person").
