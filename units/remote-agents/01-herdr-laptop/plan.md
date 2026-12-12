---
objective: herdr-core runs on the laptop, declared by stack/herdr, and Claude Code, pi and opencode each run in it as agents with their keys, their herdr integration and their state visible; tmux stays beside it
status: draft 2026-12-12 (asked by the person); ROADMAP order 2, after Bitwarden; no phone, no tailnet (later in this unit)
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

## What it builds

1. **stack/herdr** installs herdr-core (and the desktop app if 2 says so), replacing the TUI's brew
   formula; `herdr`'s and `hc`'s completions with `anfs_complete`; a README saying what runs where.
   If herdr-core runs as a service: a launchd agent on macOS (systemd user unit on Linux), declared
   by the package, started at login.
2. **The integrations**: stack/herdr's install runs `herdr integration install` for each harness
   that is installed (the harness packages' `meta.agent`), after 4 confirms it merges. Removing
   stack/herdr removes them. Note in `units/harnesses.md` (its open question 4) how this went.
3. **Agents with their keys**: per 3, each harness starts in herdr-core with its fnox wrapper (pi,
   opencode) or its login (Claude Code). A small `hc` recipe or herdr config per harness if needed,
   in stack/herdr or the harness's package (whichever herdr's design favours).
4. **A smoke test the person runs**: start one agent of each harness in herdr-core, see its state
   (working, waiting, done) in the UI, send it a prompt, stop it.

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

1. **Decided (the person, 2026-12-12): the desktop app is its own package**, separate from herdr-core
   (e.g. stack/herdr for herdr-core and `hc`, stack/herdr-app for the app, depending on it). The app
   installs from `https://releases.herdr.dev/app/install.sh` or the dmg (no cask known), and "sets
   up herdr-core if you don't have it yet": the app's package must find the core package's
   install, not make a second one.
2. Where per-harness launch config lives: stack/herdr, or each harness's package (closer to the
   harnesses contract)? **To discuss with the person before coding.**
3. Does stack/herdr keep the TUI at all? It is the original terminal app (v0.9.5, Apache 2.0, "keeps
   working", not described as deprecated) with its own server: agents in it don't show in herdr-core,
   the desktop app or the phone ("they don't share agents"). herdr-core has no full terminal UI of its
   own (`hc attach <terminal>` takes over one terminal).
