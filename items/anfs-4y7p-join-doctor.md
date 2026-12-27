---
type: item
id: anfs-4y7p
title: "tsm/01: join, doctor, device ls"
kind: plan
state: draft
unit: tsm
tags: [fleet]
alias: [teal, tsm/01]
created: 2026-12-12
objective: "On a Mac or a Linux dev host, `tsm join` puts the host on the person's tailnet with SSH the platform's way, `tsm doctor` says whether the phone can reach it and why not, and `tsm device ls` shows the tailnet"
v1_status: "draft 2026-12-12; reviewed with the person 2026-12-12 and deferred: the tsm/tailscale simplification is looked at after Bitwarden, herdr, cli 03-05 and onboarding (setup/06), which will shape it"
---

# tsm/01: join, doctor, device ls

The unit: `units/tsm.md` (decisions 1–6). This plan replaces today's tsm (stack/tailscale 0.1.7)
with the newcomer's onboarding for dev hosts. `setup`, the guided first run on a new tailnet, is
02 and builds on this.

## Before it starts

- **secrets and vsm are both done** (the person, 2026-12-12). A Tailscale key, if decision Q1 keeps
  one, is an item in the person's dev vault (`vsm item add`), reaching tsm through
  `meta.fnox.wrap: {tsm: [TS_AUTHKEY]}`. Nothing in this plan builds secrets glue of its own.
- **Its open questions (below) are settled with the person.**
- **Facts checked, not assumed:** whether the standard macOS Tailscale app can run Tailscale's SSH
  server (decision 4 assumes not), and the exact `tailscale status --json` fields used.

## What it builds (stack/tailscale, 0.2.0)

1. **`tsm join`**
   - Install check: the CLI is there (macOS: inside the app bundle, as today; Linux: the vendor
     installer, as today). If not, it says how (Q3), never installs by itself with sudo.
   - Already joined to the right tailnet: nothing to do, says so, runs `doctor`.
   - Logs in the person's way (decision 3): `tailscale up` (or `login`) with the browser on a Mac;
     on a headless Linux host, the login URL printed, and as a QR code in the terminal (`--qr`), to
     open on the laptop or phone.
   - Names the host: `--hostname`, else the machine's short name; a fresh image's `localhost` is
     refused with a reason.
   - SSH per platform (decision 4):
     - **macOS:** Remote Login. It checks `systemsetup -getremotelogin` (or `launchctl` for sshd)
       and, if off, says exactly where to turn it on (System Settings → General → Sharing → Remote
       Login, "Only these users": the person). It checks `PasswordAuthentication no` in sshd's
       effective config (`sshd -T`, needing sudo: says so rather than asking). Changing system
       settings stays the person's, said plainly.
     - **Linux:** `tailscale set --ssh`, explained: no keys, identity is the tailnet login, needs
       the default policy's SSH rule (a new tailnet has `autogroup:member` → own devices, `check`).
   - Headless Linux: says to turn off key expiry for this host, with the console page
     (Machines → the host → Disable key expiry), and why (180 days, then it drops off).
   - Plans and confirms before changing anything; `-n`, `-y`.
2. **`tsm doctor`**: one row per check, `CHECK STATUS DETAIL` (core's list rules), each `fail` with
   its fix:
   - the CLI and daemon (macOS: the app running; Linux: `tailscaled` active);
   - logged in, and to which tailnet;
   - MagicDNS on (the host's name resolves to its 100.x address);
   - other devices visible, and whether a phone (iOS/Android) is among them;
   - SSH reachable on the tailnet address: Remote Login on, or Tailscale SSH on;
   - key expiry (warn when it is on for a headless host);
   - macOS: sleep on power (`pmset -g`), warn with the fix (remote-agents owns setting it).
   Exit 1 on any `fail`. `--json`.
3. **`tsm device ls`**: from `tailscale status --json`, no API: `device`, `status` (online, offline,
   idle), `os`, `owner`, `ssh`, `address`; this host marked. `--json`.
4. **`tsm status`**: this host, briefly (kept, simplified).
5. **What goes** (decision 2): `set`, `show`, `prereqs` and its ack cache, the `config.yml` and its
   example, OAuth client handling, tags, routing and exit-node flags, `TSM_AUTOJOIN`, the
   `fnox exec` re-exec. `TSM_AUTHKEY_MODE` goes unless Q1 keeps the key.
6. **README**: rewritten for a newcomer. "Where Tailscale configures what" (from the unit), the
   join and doctor walk-through, the platform differences. The good Tailscale notes on routing and
   ssh sessions move to a short "if you later advertise routes" section.

## Tests

`packages/tailscale/tests`, offline: `tailscale`, `systemsetup`, `pmset` and `uname` stubbed; a
temp HOME with every `XDG_*` inside. Fixtures of `tailscale status --json` for: not logged in, a
Mac with a phone and a Linux host, a host with expiry on. Run only this suite, `timeout 300`.

## Review (with the person, 2026-12-12): proposed changes

Deferred with the plan: onboarding's interactive refactor (setup/06) will decide how a tailnet is
set up and a host added, and the easy-to-use balance (an auth key vs a browser or app login) is
open. Recorded here for then.

1. **`doctor` folds into `status`, in cim's shape** (STATUS per check, a summary line, NEXT, then
   the one next thing; `units/cli.md` 04). tsm would be the second tool in that shape.
2. **A first-host path in `join`**: when no tailnet is logged in, it says how to sign up (the login
   to keep) and gives the reset checklist (decision 5); `setup` (02) keeps only the phone walkthrough
   and MagicDNS polish.
3. **`tailscale status --json` covers more than assumed**: per device OS, online, key expiry, and
   whether it runs Tailscale SSH (its ssh host keys). The phone, SSH and expiry checks need no API.
4. **`tsm leave`**: log out and remove the host, `join`'s reverse (onboarding's offboarding).
5. **No per-host file**: `tailscale set --hostname` persists in Tailscale's own state.
6. **To verify first:** whether the standalone macOS app can be a Tailscale SSH server. If it can,
   Macs need no Remote Login or keys, which simplifies remote-agents a lot.

## Open questions (to settle with the person when this starts; the recommendations are from the 2026-12-12 review)

1. **Unattended join on a Linux host** (set up over ssh with no browser handy): keep an auth key
   from the dev vault (vsm item, fnox wrap) as an option, or the login link and QR only? A key
   expires within 90 days; an OAuth client makes tagged nodes, which decision 3 doesn't want.
   - Recommended: drop it, login link and QR only (unattended hosts are Ansible's). **Still open:**
     the person weighs ease of use (a key in the dev vault, `meta.fnox.wrap: {tsm: [TS_AUTHKEY]}`)
     against a browser or app login.
2. **The Tailscale API** (turning off key expiry, renaming, later the policy) needs an API access
   token or OAuth client in the dev vault. Worth it for a newcomer's tool, or console links only?
   - Recommended: console links only; revisit with remote-agents' narrowing of SSH in the policy.
3. **macOS install:** the `tailscale-app` cask's pkg installer needs sudo, so `ppm install` from a
   script or agent fails (seen 2026-12-12). Install it from the person's terminal and say so, or
   the Mac App Store version (`mas`), which is sandboxed and differs (no CLI in the same place;
   Tailscale SSH server in neither)?
   - Recommended: the cask from the person's terminal (`ppm install tailscale`, it asks for the
     password); tsm says so when the app is missing.
4. **The phone:** is it only `setup`'s instructions (install the app, sign in with the same login),
   or does `doctor` look for it and say when it's missing (as planned above)?
   - Recommended: `status` looks; no phone is a `warn` with the fix, not a `fail`.
5. **Remote Login's settings:** check and explain only (as planned), or offer to run the `sudo`
   commands (`systemsetup -setremotelogin on`, an sshd drop-in for keys only) after asking?
   - Recommended: explain and open the Sharing pane (`open` with its settings URL);
     `systemsetup -setremotelogin` needs Full Disk Access for the terminal and often fails. Keys only
     (sshd's `PasswordAuthentication no`): checked, and the one sudo command offered after asking.
6. **Where the host's own choices live** (its name, whether it is headless): flags only, or a
   small per-host file in the person's source (`hosts.yml` keyed by hostname), which the old
   single `config.yml` got wrong?
   - Recommended: flags only (change 5).
