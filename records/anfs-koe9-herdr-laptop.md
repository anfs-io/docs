---
type: item
id: anfs-koe9
title: "herdr on the laptop, with the three harnesses"
kind: plan
state: done
unit_id: orf2d5ge60
created_at: "2026-12-12T22:08:44+08:00"
objective: "herdr-core runs on the laptop, declared by stack/herdr, and Claude Code, pi and opencode each run in it as agents with their keys, their herdr integration and their state visible; tmux stays beside it"
---

# Plan 01: herdr on the laptop, with the three harnesses

The unit: `records/orf2d5ge60-remote-agents.md` (herdr-core, not the TUI; the phone comes after vsm and tsm are
settled). The research: `records/sn52t8b51p-herdr-eval.md`. The harnesses' drop-in contract is
`records/cwsm3qeznf-harnesses.md`; this plan doesn't wait for it, but must not fight it (its open question 4).

## Today

- stack/herdr 0.1.4: `brew: [herdr]`, the herdr TUI (0.9.5 as far as known), not installed here. The
  TUI runs its own server; its agents don't show in the phone app.
- herdr-core (`hc`) installs by its own script (no brew). It "draws nothing": a UI is the Herdr
  desktop app on top of it, or `hc` (run, attach to watch).
- The harnesses: stack/claude, stack/pi, stack/opencode are installed. pi and opencode get their
  keys from fnox's wrappers (shell functions, `meta.fnox.wrap`); opencode's background service is
  started under the wrapper (secrets/03). Claude Code runs on its own login.
- stack/tmux stays (the person uses `trs`/`trw`).

## Facts to check first (no guessing)

1. herdr-core's install: the script's URL and what it writes (binary, launchd/systemd service or
   on demand); whether mise or a release binary can install it instead (anfs rule: declared, never by
   hand: `install.sh` with the vendor script, as stack/tailscale does on Linux, if nothing else).
2. The UI on the laptop: the Herdr desktop app (a cask?) on herdr-core, or `hc` alone? Does the
   app bring its own herdr-core or use the one installed?
3. **How herdr-core starts an agent**: through the person's interactive shell or by exec. The fnox
   wrappers are shell functions, so an exec'd `pi` gets no keys. If it execs, the agent's command
   must be `zsh -ic pi`-like, or herdr's agent config must name a shell; find herdr's way.
4. `herdr integration install claude|opencode|pi` on herdr-core: what each writes (the eval lists
   files), and whether Claude Code's edit of `~/.claude/settings.json` keeps stack/claude's and
   chorus's entries (the eval's open question 2). Test on a copy in a temp HOME first.
5. herdr-core's security model (`docs/security.md`): who can reach its socket (the eval: no auth
   documented). On the laptop only the person's user should.

## Decisions (with the person, 2026-12-12)

1. **Packages:**
   - today's stack/herdr (the TUI's brew formula) is renamed **stack/herdr-tui**, kept to try some
     day (not installed here, so nothing moves on the machine);
   - **stack/herdr** is herdr-core and `hc`, on macOS and Linux (x86_64, arm64; static Linux builds);
   - **stack/herdr-app**, the desktop app, its own package depending on stack/herdr (0.2.0, the person 2026-12-12: it runs the vendor installer when the app is missing and removes the app with the package). No cask exists:
     it installs nothing and its install says where to get it (`https://herdr.dev/download/`, or
     `curl -fsSL https://releases.herdr.dev/app/install.sh | sh`), and that the app must use the
     herdr-core stack/herdr installed (check: "sets up herdr-core if you don't have it yet").
2. **Integrations by a ppm callback in stack/herdr, keyed on `meta.agent`** (as psm/wsm sync skills,
   and stack/fnox keeps its wraps file). stack/herdr registers `herdr_ppm_changed`; on any install or
   remove it runs `herdr integration install|uninstall <agent>` for the installed packages declaring
   `meta.agent` (mapping our ids, `claude-code`, `pi`, `opencode`, to herdr's agent names), and on its
   own install for every installed harness. Harness packages stay herdr-agnostic. A harness declares
   `meta.herdr` only if it needs something herdr can't do itself (none known).
3. **Launching agents** (option C): a general rule in stack/herdr, agents start through the person's
   shell so the fnox wrappers apply, if fact 3 says that isn't already so; no per-harness config
   unless needed.

## After the facts (with the person, 2026-12-12; `anfs-koe9-herdr-laptop.log.md`)

- **Decision 2 dropped**: `herdr integration install` is the TUI's; its hooks act only under
  `HERDR_*` and do nothing under herdr-core, which reads each agent's state from the agent itself
  (OSC 7501; pi tested). No callback, nothing written to the harnesses' config. The callback moves
  to the optional `records/o4o7nbggje-herdr-tui.md`.
- **No service**: herdr-core starts on demand (launchd job / `systemd-run --user`). stack/herdr runs
  the vendor script from `install.sh` with `HC_VERSION` pinned (no mise entry exists); removal undoes
  what the script wrote (stop the core after asking; `~/.local/bin/{hc,herdr-core}`,
  `~/.local/share/herdr-core`; state kept unless asked).
- **The version pin is a minimum (a), and the app notifies (b)**: stack/herdr installs at least the
  pinned version; stack/herdr-app merges `"updates": "notify"` into the app's own
  `~/.config/herdr-app/settings.json` (one key, never the whole file).
- **The launch rule, for the command line only**: the app's agent menu and panes already start
  through the person's interactive shell. stack/herdr adds a helper (`hca <agent> [args]` =
  `hc run -- "$SHELL" -lic '<agent> …'`) and documents `command: zsh -lic <agent>` for templates.
- **The app** installs into `~/Applications/Herdr.app` (Apple silicon) and reuses stack/herdr's core.

## What it builds

1. **The rename**: stack/herdr → stack/herdr-tui (package, README, any references in stack and the
   docs).
2. **stack/herdr**: herdr-core declared (fact 1: mise or the vendor script in `install.sh`, never by
   hand), `hc` completions with `anfs_complete`; if herdr-core runs as a service, a launchd agent
   (macOS) / systemd user unit (Linux) declared and started at login; a README saying what runs
   where and how Linux hosts join (`hc machine add`, later).
3. **The callback** (decision 2), after fact 4 confirms herdr's edit of `~/.claude/settings.json`
   keeps other owners' entries; removing stack/herdr removes the integrations. Note in
   `records/cwsm3qeznf-harnesses.md` (its open question 4) how this went.
4. **stack/herdr-app** (decision 1).
5. **The launch rule** (decision 3), only if fact 3 needs it.
6. **A smoke test the person runs**: one agent of each harness in herdr-core, its state in the app,
   a prompt answered, stopped.

## Tests

stack/herdr's suite (new): install.sh with a stubbed installer and `herdr`/`hc` (what gets run, the
integration list from installed harnesses, removal), in a temp HOME. The settings merge check (4)
as a test against a copy of a settings.json with other owners' entries. Only
`timeout 300 bats packages/herdr/tests </dev/null` (and claude's if touched). Nothing starts the
person's real herdr-core.

## Verification (the person)

From your own terminal, not an agent's: installing and starting things are yours.

1. **Install.** `ppm install herdr herdr-app`.
   - `hc --version` says at least 0.1.23.
   - `ls -l ~/.local/bin/hc ~/.local/bin/herdr-core` shows two links into
     `~/.local/share/herdr-core/current/`.
   - `~/.config/herdr-app/settings.json` has `"updates": "notify"`.
   - Open a new shell so `hca` and the `hc` completion load (`hc <Tab>`).
2. **The app.** Install it with the line ppm printed (`curl -fsSL
   https://releases.herdr.dev/app/install.sh | sh`, into `~/Applications/Herdr.app`), then open it.
   - It doesn't offer to install a core: it uses `~/.local/bin/herdr-core`.
   - Settings → Updates shows Notify.
3. **An agent from the app has its keys.** From the app's agent menu, start pi with the Anthropic
   model and send a prompt; it answers. Then pi with the NVIDIA model, then opencode.
4. **`hca pi` has its keys.** In a terminal: `hca --bg --name p1 pi`, `hc attach p1`, a prompt, it
   answers, `ctrl+\` to detach.
   - For contrast, `hc run --bg --name p2 pi` should fail on its first prompt, with no key, unless pi has a login of its own.
   - `hc kill p1 p2`.
5. **State shows.** Start Claude Code and opencode (the app, or `hca`). For each, while it works
   and when it waits:
   - its row in the app's sidebar says working, then blocked or done;
   - `hc ls` agrees.

   pi's was tested; Claude Code's and opencode's are only expected from their binaries (log,
   fact 4).
6. **Kept panes come back: do they have keys?** With a pi pane open in the app (kept), run
   `hc server stop`, then `hc server start`, and reopen the pane. Note in the log:
   - whether pi came back in its session (OSC 7577);
   - whether it still answers a prompt, which needs its keys.

   If it has no keys, a resumed pi doesn't go through your shell; that is a follow-up, not a
   blocker.
7. **Nothing else changed.** `~/.claude/settings.json` still has stack/claude's and chorus's hooks
   (nothing herdr's is in it). Inside a herdr agent, chorus still blocks an edit on a default
   branch. tmux and `trs`/`trw` still work.
8. **Removal, when you want to try it.** `ppm remove herdr-app`, then `ppm remove herdr`:
   - it asks before stopping a running core;
   - `~/.local/state/herdr-core` stays.

   Then `ppm install herdr herdr-app` again.

## Open questions

- Linux: whether a remote Linux host needs herdr-core installed, or the Mac's core sets it up over
  SSH (herdr-core's `docs/machines.md` was a 404 on 2026-12-12). For the phone/Linux part later.
