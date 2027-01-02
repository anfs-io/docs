---
type: item
id: anfs-0pksx
title: "The ui's Launch agent: start an agent in a space and talk to it, no terminal"
kind: task
state: draft
unit_id: 8mw2aomzbf
name: rugby
created_at: "2026-12-31T06:53:21+08:00"
generated: {by: claude, at: "2026-12-31T06:53:22+08:00"}
---

# The ui's Launch agent: start an agent in a space and talk to it, no terminal

**Needs the person:** the end-to-end test in the ui (an agent started for real), and Q1-Q2 below (each built as its Rec meanwhile).

## Why

confetti (anfs-11wbv): on Friday 2027-01-01 a first internal person installs anfs and, in the ui, creates her organisation and its space. She is not a terminal person: from there she must start an agent and talk to it without a terminal. The person (2026-12-31): a button on the console, "Launch agent", in a space; the agent runs in the background; she has Claude Code with a subscription; OpenCode with its default model as the fallback if Claude Code's login is a problem.

## What

The CLI exists: `agm session create [claude|opencode] --space <org>/<space>` starts a session in the session host (herdr); `agm session logs`, `send`, `show`, `remove` read and drive it. What's missing is the ui, for a person with no terminal (the space's rule: the command first, its ui on top through RPC, never its own logic).

1. **A space's page: "Launch agent"**, a button opening a dialog: the harness (Claude Code by default; OpenCode; each shown only when installed and ready, `agm harness ls`), then start. It calls `agm.session.create` through RPC (a write, the person's click its consent; its grant added if missing).
2. **The session's page: talk to it.** Its screen (`agm session logs`, refreshed or streamed), a message box (`agm session send`), its status, Stop (`agm session remove`), and "Open in Terminal" for those who want it (`agm session attach` in a Terminal window, macOS). Listed on the space's page and in the rail.
3. **Ready checks before the button works**, each with what to do in plain words: the harness installed (`ppm install anfs/claude`), Claude Code logged in with her subscription (if not: the login, in plain words, or OpenCode), herdr running.
4. Any gap in the CLI or RPC it meets (a read the ui needs, a status, the login check) fixed in the tool first, with tests.

Tested with fakes only on this Mac (no real agent started: dispatch is paused here); the person tests it end to end in the ui.

## Questions

1. **Signing Claude Code in with no terminal.** When Claude Code is installed but signed out, the dialog shows it with a "Sign in to Claude Code" button: it opens a Terminal window running `claude auth login` (agm harness login; the harness's `meta.harness.login`), which takes her to the browser; she comes back and the dialog shows it ready. OpenCode stays offered beside it, ready with no sign-in. The alternative is a key pasted into the ui (a secret through the ui: not built). Rec: yes, the Terminal window.
2. **What she types goes in as her own words.** The session page's message box sends with `agm session send --typed`: the text alone, no peer header (`[agm message from ...]`), so the agent takes it as the person's input. `--typed` is refused from an agent's shell (ANFS_ACTOR, 77), so an agent cannot speak as the person. Rec: yes.

## Log

### 2026-12-31

- The session page's Remote Control line is live: the SDK exported again (sdk 177c077) carries agm session show's remote_control and remote_control_name, vendored into the ui (kernel 68f28e74); agm's ui test reads it through the route with fixtures (Remote Control is on ... mine-marketing; off: nothing). Live after anfs ui restart.
- Built (rugby-remote): Remote Control from agm session create and the ui's Launch agent, named by one rule (anfs/technical: anfs-technical); merged, not pushed
  - CLI (kernel f9b3ae75): `agm session create [HARNESS] --remote-control` puts the harness's `meta.harness.start.remote_control` words after its command (claude: `--remote-control <name> -n <name>`), `{name}` agm's; on by default for the session that takes its space's coordinator (started at the space's root, the space's coordinator harness, no live holder), `--no-remote-control` off, 69 for a harness that declares none. The session carries the label `remote_control=<name>`; `agm session show` gives `remote_control` and `remote_control_name`; `-n` says it (`remote   Remote Control as anfs-technical: it takes anfs/technical's coordinator`). `agm harness check --space S` adds each harness's `remote_control`, `remote_control_default`, the name, title and help.
  - The name, one rule (`_agm_remote_name`, sessions.sh; agm's README and `agm help harnesses`, claude's README): the path lowered, each run of characters not a-z 0-9 one `-`, none at either end: anfs/technical is anfs-technical, anfs/technical/ui anfs-technical-ui. `agm coordinator show --json` gives it (`remote_control_name`); mx (extensions 5b51d78) fills `{name}` from it, never the raw path.
  - claude (extensions b6b7511): `meta.harness.remote_control: {title, help}`, the words the ui shows: "Remote Control (use it from your phone or claude.ai)"; "Needs a Claude subscription sign-in. The first time, Claude asks in the agent's screen to turn it on and to trust this folder: answer it in the message box."
  - ui (kernel c9e031f6): the Launch dialog shows the box under a harness that declares it, ticked when agm would turn it on, its help and "It is called <name> there."; Start passes `--remote-control` or `--no-remote-control` as the box says. The session page's line ("Remote Control is on: open it from your phone or the web as <name>") is built and tested on the view, but stays hidden live until the SDK is rebuilt: its typed `agm.session.show` drops fields it does not know (anfs-ts6zw).
  - Tests: agm.bats 3 new (the name incl. slashes, upper case, dots; create's argv per case with a fake harness h1 declaring claude's words: on at the root, off below it, off when held or another harness coordinates, --remote-control with --model/--continue/--shell, 69, 64; check --space and coordinator show). agm.bats + coordinator.bats + save.bats 69, 1 fail (save.bats restore: `_agm_harness_continue` missing, fails the same on main). mx 16/16, claude agm.bats 7/7, agm plugin 29/29 RuboCop clean, layering/ownership/calls ok. `anfs tool validate agm`: all ok but grammar (as on main); mx: variables `_MX_PPM_JSON` (as on main).
  - Headless check (a preview on fixtures, Claude's words from the package, the writes recorded): the dialog at 1440 and 390, light and dark: box shown and ticked, help and name, no page errors, no sideways scroll; Start unticked recorded `no_remote_control: true`, ticked `remote_control: true`. Screens: remote-control-dialog-*.png. No real claude run.
  - Merged (agm job merge, ff), not pushed; `anfs ui restart` done.
  - To try: `agm session create claude` in a space's root (or the ui's Launch agent, box ticked) starts Claude Code with Remote Control named anfs-technical; the first run asks in its screen to enable it and to trust the folder.
- The person (2026-12-31): a Claude Code session started by agm (and the ui) must be able to have Remote Control on, named after the space, on whenever the session holds its space's coordinator; their trouble: the name with a slash (anfs/technical) works sometimes. Found: claude --remote-control [name] -n <name> at launch (docs: remote-control.md; subscription auth only; first run asks to enable it and to trust the directory, in a terminal; remoteControlAtStartup in user settings turns it on for all); the claude adapter already declares meta.harness.start.remote_control, used only by mx, not by agm session create. The docs say nothing on a name's characters.
- Built: agm's harness check, login, session open and send --typed; the ui's Launch agent and session page; merged, live after anfs ui restart
  - CLI first (kernel 4fc95ac4): `agm harness check` (a read: each harness ready, not-installed, missing, signed-out or no-host, with what to do in plain words and the fix; its adapter's `auth check` asked only when installed); `agm harness login <h>` (a Terminal window running the harness's `meta.harness.login`); `agm session open <s>` (Open in Terminal: a `.command` running `agm session attach`, `open -a Terminal`; a new verb `open`, write); `agm session send --typed` (the text as the person's, refused for an agent). agm.bats 31/31 (4 new tests).
  - extensions 38e6d6f: claude's adapter `auth check` reads `claude auth status --json`'s `loggedIn` only (never the email or org; no credentials file read); `meta.harness.login: [auth, login]`. 1942220: OpenCode's title. claude agm.bats 7/7.
  - ui (kernel 3884b3b9): agm's plugin. A space's page has Agents first: what an agent is, "Launch agent" (a dialog of the ready harnesses, the highest priority first and chosen; a signed-out one's Sign in; the others' fix as "Ask whoever looks after this computer to run: ..."), and the space's agents (read again every 5 s). A session's page `/<space>/sessions/<name>`: status in plain words (Working, Waiting for you, Needs you, Stopped), its screen (agm session logs, every 3 s, kept at its end), a message box (Cmd/Ctrl+Enter), Open in Terminal, Stop (confirmed). Agents in the rail (Work) with the running count, `/admin/sessions` every agent. Every write is agm's command as the ui's job. `sessions resource agm` added to reserved-names; bin/plugin-test now mounts core as the ui's suite does. Also fixed: `agm session show`'s `since` printed the status.
  - Tests: agm plugin 26/26, RuboCop clean; ui organizations_test and plugin_test pass; core, rsm plugins pass; dsm and wim plugins have 1 failure each, the same on main. `anfs tool validate agm`: all ok but `grammar` (events session.input, message.delivered), the same on main.
  - Headless check (a preview on fixtures, off the bus; Playwright's headless shell): space page, dialog, session page, Agents at 1440 and 390, light and dark: no page errors, no sideways scroll; Start and Send each made the one job expected (recorded, nothing ran). Screens in anfs-0pksx-the-ui-s-launch-agent-start-an-agent-in.screens/.
  - Merged (agm job merge, ff), not pushed; `anfs ui restart` done; live: anfs/technical shows Agents and Launch agent; the dialog lists Claude Code (signed in), OpenCode, pi; bosun not installed (opened, Start not clicked).
  - SDK not regenerated: the plugin calls the new methods by name (agm.harness.check, agm.session.open, agm.harness.login, send's typed).
  - To test first: on a space's page, Launch agent, Claude Code, Start; then the session's page: the screen fills, a message sent arrives as typed, Stop.
