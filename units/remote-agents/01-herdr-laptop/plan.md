---
objective: herdr-core runs on the laptop, declared by stack/herdr, and Claude Code, pi and opencode each run in it as agents with their keys, their herdr integration and their state visible; tmux stays beside it
status: ready 2026-12-12 (decided with the person); ROADMAP order 2, started before Bitwarden; facts first, then report before building; no phone, no tailnet
---

# Plan 01: herdr on the laptop, with the three harnesses

The unit: `units/remote-agents.md` (herdr-core, not the TUI; the phone comes after vsm and tsm are
settled). The research: `notes/herdr-eval.md`. The harnesses' drop-in contract is
`units/harnesses.md`; this plan doesn't wait for it, but must not fight it (its open question 4).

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
   - **stack/herdr-app**, the desktop app, its own package depending on stack/herdr. No cask exists:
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

## After the facts (with the person, 2026-12-12; `log.md`)

- **Decision 2 dropped**: `herdr integration install` is the TUI's; its hooks act only under
  `HERDR_*` and do nothing under herdr-core, which reads each agent's state from the agent itself
  (OSC 7501; pi tested). No callback, nothing written to the harnesses' config. The callback moves
  to the optional `units/herdr-tui.md`.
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
   `units/harnesses.md` (its open question 4) how this went.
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

1. `ppm install herdr` (from your terminal, if it needs sudo or the app).
2. Open the UI; start Claude Code, pi (Anthropic and NVIDIA) and opencode as agents; each shows its
   state and answers a prompt.
3. `~/.claude/settings.json` still has stack/claude's and chorus's hooks; chorus still blocks an
   edit on a default branch from an agent inside herdr.
4. tmux and `trs`/`trw` still work.

## Open questions

- Linux: whether a remote Linux host needs herdr-core installed, or the Mac's core sets it up over
  SSH (herdr-core's `docs/machines.md` was a 404 on 2026-12-12). For the phone/Linux part later.
