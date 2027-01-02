---
type: document
kind: research
created_at: "2026-12-24T13:28:31+08:00"
description: "herdr-core has no plugins (labels, documents, events only); the Herdr app has JS mods; labels on agm's sessions and an anfs mod fit, and the app's home joins anfs-97sld's list"
generated: {by: claude-code, at: "2026-12-24T13:27:51+08:00"}
---

# Research: Plugins in herdr: the server, the app, the old line, FirstMate's, and what anfs could use

For [anfs-t1eky](anfs-t1eky-runs-on-any-harness-anfsd-runs-declared.md).

Read 2026-12-24, nothing installed or run: clones of herdrdev/herdr-core (master `b7a5ad1`,
2026-12-23; CHANGELOG to 0.1.23, `schema/hc.openrpc.json` and `released.openrpc.json`, README,
docs/), herdrdev/herdr-app (`3178841`, 2026-12-21; CHANGELOG to 0.1.21, docs/mods.md, labels.md,
security.md, `defaults/AGENTS.md`, the mod guide the app writes into its home, `api/herdr.d.ts`),
herdrdev/herdr (the TUI, `fc0f99a`, 2026-12-05; CHANGELOG to 0.9.5, its plugins page in
docs/next) and kunchenguid/firstmate (`ed7ea46a`, 2026-12-17, its whole history searched); GitHub's
API (the `herdr-plugin` topic, FirstMate-related repositories, three of their READMEs); our side:
this item and its first research, anfs-todoh and its research, anfs-97sld, extensions'
`packages/herdr`, `herdr-app`, `herdr-tui`, agm's herdr session host.

## 1. herdr-core has no plugin system; the app has mods

**herdr-core (the server, 0.1.10 2026-10-23 to 0.1.23 2026-12-01): none.** No plugin, extension,
hook or loadable code in the schema, the docs or the changelog. Its OpenRPC methods are
`terminal.*`, `machine.*`, `file.*`, `doc.get|set`, `events.subscribe`, `templates.list`,
`server.*`, and on master (unreleased, omitted from help) `network.*`, `stream.open|check`,
`machine.access|block` (iroh relays, invites, port forwarding). What it offers a program beside it
is being a client:

- **Labels**: free-form `key=value` on a terminal, "never interpreted" (`terminal.label`, `run
  --label`), carried in every `events.subscribe` snapshot and `labels` event.
- **Documents**: `doc.get` / `doc.set {name, value, version, on}`, an opaque JSON value of at most
  1 MiB per name, written only if the version still matches, persisted, each write a `doc` event
  (`hc events --doc <name>`, a `*` prefix, 0.1.22). The app keeps each machine's spaces, tabs and
  splits in the core's `herdr-app` document.
- **Events**: `events.subscribe` (live only, no history).
- **Templates**: `~/.config/herdr-core/templates/<name>.md` (a command, a description, a first
  message): data, not code. anfs/herdr already ships `claude.md`.
- **Status from the program**: OSC 7501 (idle, working, done, blocked with a kind, error).

Status: the API is "preview, protocol generation 1" and "only grows" within a generation (this
item's first research).

**The Herdr app (herdr-app, the desktop client of herdr-core, 0.1.4 2026-10-23 to 0.1.21
2026-12-08): layouts and mods.** "Nothing in the default interface is special": its spaces
sidebar, agents list, tab bar, menus, dialogs and notifications are themselves shipped mods.

- **A mod** is `~/.config/herdr-app/mods/<name>/`: `main.js` (a view), `link.js` (a terminal link
  handler), `mod.json` (`place`: left, right, top, bottom or none, `size`, `focusable`, `palette`
  entries, `link_handlers`). JavaScript on an embedded engine (QuickJS, herdr-shell) describing
  native GPUI elements (gpui-kit): no HTML, DOM, Node or `setTimeout`. Saving a file reloads it;
  `herdr-app check <dir>` loads and renders it once.
- **Where it shows**: docked in a layout, as a pane beside terminals (`pane.split {direction, mod,
  props}`, `tab.new {mod, props}`, saved with its tab), as an overlay (dialog, popup, or a window
  that can hold a layout with live terminal blocks).
- **The API** (the `herdr` module, `herdr.d.ts` rewritten each start for that version): live data
  (`spaces()`, `agents()` with status, space, tab, pinned and `since`, `terminals()` every core
  terminal with its labels and parent, `focused()`, `panes()`, `terminalRows()`); `run(command,
  args)`, every app command (`agent.focus`, `tab.new {argv}`, `space.rename`, `terminal.pin`,
  `terminal.keep`...); `notify` (in app) and `systemNotify` (Notification Center) with
  `nextSystemNotificationClick()`; `setBadge` (the Dock icon); `exec(cmd, args, {cwd, on,
  timeout})` in the person's real environment, here or on a connected machine; `hc(args)`;
  `fetch`; files (read anywhere, write under the app home, `watchFolder`); `shared()` /
  `setShared()` between mods; `localStorage`; `nextCommand()` for keys and palette commands;
  `setAgentOrder()` for agent navigation.
- **Also**: a control socket in the app home (`herdr-app do <command>`), so agents can drive the
  window; sharing is a folder copied in (a RECIPE.md convention; "paste herdr.dev/mods/<owner>/<repo>
  to your Herdr agent"); no install command, no manifest version check.
- **Shared state across clients** (docs/labels.md): `herdr.space=<id>` and `herdr.tab=<id>` (a
  terminal carrying them shows up in that space and tab, even one started outside the app; an
  unknown id makes a new one), `herdr.seen=<turn>` (done versus idle, the same on every client),
  `herdr.pinned=1`; "bigger or app-wide state belongs in documents".
- **Trust**: "A mod is trusted JavaScript ... It can run programs with your environment, fetch URLs
  and read files", on connected machines too; no permission prompt; layouts can load mods; the
  file API's write limit "is not a security boundary".
- **Status**: no stability promise is written; "the type files here are the truth" per version;
  `api/released/herdr.d.ts` is a released snapshot beside the working one (*unsure* whether it is
  held to herdr-core's "only grows"). The mod API grows in nearly every release (the changelog's
  "For mod authors" lines). The app's telemetry is on by default (Settings, Privacy;
  `"telemetry": false`, `DO_NOT_TRACK=1`); anfs/herdr-app does not turn it off.

## 2. The old line's plugins, and what carried over

**herdr (the TUI, 0.9.5, 2026-10-14, its own server on `~/.config/herdr/herdr.sock`, not on
herdr-core): plugin v1** (since 0.7, docs still under "preview"). A directory with
`herdr-plugin.toml` (`id`, `name`, `version`, `min_herdr_version`, `platforms`):

- `[[build]]` (run at install), `[[startup]]` (one-shot after the server is ready, again on live
  handoff), `[[actions]]` (by context; bindable to keys as `plugin_action`), `[[events]]` (a
  command per event, e.g. `worktree.created`, with `HERDR_PLUGIN_EVENT_JSON`), `[[panes]]` (a
  terminal program as overlay, popup, split, tab or zoomed pane), `[[link_handlers]]` (a regex on a
  clicked URL to an action).
- The API is the whole herdr CLI and socket (`HERDR_BIN_PATH`, `HERDR_SOCKET_PATH`, the context in
  `HERDR_PLUGIN_CONTEXT_JSON`), a config and a state directory each; "no separate plugin SDK or
  restricted command set". No sandbox. No native non-terminal UI and no runtime registration in v1.
- `herdr plugin install owner/repo[/subdir]` (git clone, preview, build), `update`, `link`, a
  marketplace indexing GitHub's `herdr-plugin` topic (about 2,400 repositories by GitHub's search
  of the topic: boards, phone relays, usage meters, diff review, notifications).

**Carried over: not to herdr-core; to the app partly, in another shape.** A TUI plugin does not
load in the app (and the TUI's agents are invisible to herdr-core). Panes became mod panes (native,
not a terminal program; a program in a pane is `tab.new {argv}` or `hc run` with the `herdr.*`
labels); link handlers became `link.js`; actions and keys became palette entries, `<mod>.<command>`
and keys.json; startup hooks became a mod's `init()` (only while the window runs). Declared event
hooks have no counterpart: a mod reacts to its live data, or a program of its own subscribes with
`hc events`. Install and update by command did not carry over.

## 3. FirstMate's herdr "plugin"

FirstMate's own repository ships no herdr plugin and no app mod: no `herdr-plugin.toml` or
`mod.json` in its whole history. What it ships for herdr is **a backend** (`bin/backends/herdr.sh`,
`hc.sh`, docs/herdr-backend.md, hc-backend.md) driving the TUI's socket: presentation spaces (a
workspace and tabs per task, a journal for recovery), project groups (`agent.view.set`, a
display-only sidebar sort, `herdr-agent-view.py`), workers reporting OSC 7501, agents registering
themselves (`pane.report_agent`); and for hc, opt-in per-project spaces (`herdr.space` /
`herdr.tab` labels, `d718b408`). Its one "plugin" is a Claude Code mod (Calm, `.claude/mods`).

The herdr plugins for FirstMate are the community's (*unsure* which the person meant):

- **Captain's Deck** (deimantasnork, a TUI plugin, id `herdr-firstmate-flow`, 82 stars): a read-only
  kanban of FirstMate's flow in its own workspace or an overlay, and a decision dialog ("Captain's
  Call": the options, the recommended one, a free note, "Queue answer").
- **Firstmate for Herdr** (FlitCatz, an app layout and four mods): a task board across homes,
  a popup of the questions waiting on the captain, read-only files and Markdown viewers, a tab bar
  with PR and board buttons; it runs FirstMate's scripts and `hc`, and writes to the home's inbox.
- **Firstmate Bearings** (chrisggraham, an app sidebar mod): waiting on you, in flight, PRs,
  secondmates; Done, Defer, Drop, Stop, Start now through `bin/fm-inbox.sh note`.

The pattern in all three: the view reads the orchestrator's own state and acts only through its
own commands, never through herdr. That is the shape anfs's rule already asks of a ui ("the
command, then its ui").

## 4. What anfs could use, for watching and stepping into runs

Each against the decided design (agm pairs the harness adapter with a session host; the session
host stays harness-blind; herdr is how runs are watched, never needed to run them; stepping in is
resuming, question 3).

| # | Idea | Cost | Fits |
| --- | --- | --- | --- |
| 1 | **agm's sessions in the app's spaces**: agm's herdr session host adds `herdr.space=<id>` and `herdr.tab=<id>` (a space per anfs space, a tab per job, the run's or the agent's terminal in it; stable ids agm derives, the names from `space.rename`/`tab.rename` or the worktree's folder). Today the app hides them (anfs-todoh recommendation 7) | small: labels at `start`, one test; the ids mapping in the host | yes: labels only, the host stays harness-blind; a pane per job for free |
| 2 | **An anfs mod** (a sidebar and a pane): agm's sessions by space and job, the run's state from the bus (`run.*`, budget used, the summary), approvals waiting as messages with Approve and Deny, "step in" (a tab running `agm attach <job>`, i.e. resume), dsm item ids as links. It calls only anfs's commands through `exec` (agm, anfs, dsm, with `--json`), never its own logic, as the anfs ui's plugins call the CLI | medium: a GPUI/JS mod and its tests (`herdr-app check`, headless only partly), shipped by a package into `~/.config/herdr-app/mods/anfs` (shown in the plan, undone by remove); the CLI verbs first where missing (an approvals list and answer, a run's state) | yes: a client like the anfs ui, outside agm's pairing; needs no change to the session-host contract |
| 3 | **Attention**: in that mod, `systemNotify` when a run is blocked or an approval waits (a click is `agent.focus`), `setBadge` with the count waiting on the person | small, inside 2 | yes |
| 4 | **The run's state on the terminal for every client**: agm's session watch writes a few labels back (`anfs.job`, `anfs.run.state`, `anfs.waiting=approval`), so the app, phone clients on herdr-core (Heeler says it supports Herdr Core) and `hc ls` show them without a mod | small: agm already bridges hc's events to the bus; this is the other direction, at human speed | partly: a view only, never authority (below); keeps herdr a view of the bus, not a second record |
| 5 | **Link handler**: `link.js` for `anfs-xxxxx` ids and the ui's item URLs in terminal text, opening the item (a Markdown pane or the anfs ui) | small | yes |
| 6 | A TUI plugin (`herdr-plugin.toml`) | medium | no: herdr-tui is optional and untried, its own server, its agents invisible to herdr-core and the app |
| 7 | A herdr-core document (`doc.set anfs.runs`) as the runs' board | small | no: unauthenticated, at most 1 MiB, live; the bus is the record and the mod reads it directly |

Recommended: 1 now (it is anfs-todoh's 7, and every later idea needs agm's sessions in the
app's spaces), then 2 with 3 and 5 as one package after anfs-t1eky's runs go through the session
host, the CLI verbs first.

## Concerns, and anfs-97sld

- **The app's home is code execution.** A mod reloads on save and runs as the person, with `exec`
  and `hc`; layouts load mods; the app's control socket lives in the same home. A run that can
  write `~/.config/herdr-app/` (or the TUI's `~/.config/herdr/` plugins, or herdr-core's
  templates) escapes its sandbox at the next reload, with no `HC_*` needed. So anfs-97sld's list
  grows: beside no `HC_*`, the core's socket and state, `hc` in `Never`, the run's protected
  writes and secrets take `~/.config/herdr-app/` (its socket and mods), `~/.config/herdr/` and
  `~/.config/herdr-core/templates/`. This holds whether or not anfs ships a mod.
- **Labels and documents carry no authority.** Anything running as the person, a run that reaches
  the socket included, can write them. An approval is answered through anfs's own command (its
  grants), never by a label or a document; idea 4 is display only.
- **Our mod is the person's code at the person's reach**: it sees every terminal and can type into
  any; keep it read-mostly, its actions only anfs's commands.
- **API churn**: the mod API changes nearly every release and the app updates itself; the mod pins
  a minimum app version in its package and `herdr-app check` runs in its test.
- **Telemetry** in the app is on by default; anfs/herdr-app could set `"telemetry": false` (the
  person's call; a separate item).
