---
type: item
id: anfs-bl0i
title: "OpenCode and Pi: the same guard and brief in two more harnesses"
kind: plan
state: done
unit: chorus
alias: [chorus/02]
created: 2026-12-11
v1_status: "merged"
---

# Plan 02 — OpenCode and Pi: the same guard and brief in two more harnesses

Written 2026-12-11 against stack main `6a08c54` (chorus 0.1.1), after 01 was merged and checked in
real Claude Code sessions (`01-guard/log.md`). The unit's decision 6: the rules stay in `chorus`;
each harness gets a thin adapter that only translates its events into `chorus check` and
`chorus brief`, installed only where the harness is.

## Context — read these files first

- `docs/units/chorus.md` (decisions 1, 6, 7, 9); `docs/units/chorus/01-guard/plan.md` and `anfs-bl0i-harnesses.log.md`
  (above all the deviations: warn is no `allow`, the brief also for the directory holding a
  source or a governed repo, `check --json` always an object, the cheap path in the adapter)
- stack `packages/chorus/`: `home/.local/bin/chorus` (`check --json`'s fields, `brief`,
  `hooks status|install|remove`, `skip new` refusing `CHORUS_AGENT`), `home/.local/lib/chorus/claude/`
  (`hook`, `settings`: the model for what an adapter does), `install.sh`, `tests/`, `README.md`
- stack `packages/opencode/`, `packages/pi/`: `meta.agent` (`opencode`, `pi`), how each is installed
  (mise)
- **Pi** (installed: `~/.local/share/mise/installs/pi/latest/pi/`, `@earendil-works/pi-coding-agent`
  1.4.0): `docs/extensions.md` (loading from `~/.pi/agent/extensions/`, the lifecycle,
  `before_agent_start`, `tool_call` returning `{block, reason}`, a `tool_call` handler failure
  blocks), `docs/settings.md`, `examples/extensions/protected-paths.ts` (`write`/`edit`,
  `event.input.path`), `claude-rules.ts` (adding to the system prompt), `bash-spawn-hook.ts` (the
  environment a bash call gets)
- **OpenCode** (binary 1.18.32 in `~/.local/share/mise/installs/opencode/latest/opencode`; plugin
  types `@opencode-ai/plugin` 1.14.20 in `~/.config/opencode/node_modules/@opencode-ai/plugin/dist/index.d.ts`):
  `PluginInput` (`directory`, `worktree`), `tool.execute.before` (`input.tool`, `output.args`),
  `shell.env` (`output.env`), `experimental.chat.system.transform` (`output.system`). Check
  OpenCode's plugin documentation of the day (https://opencode.ai/docs/plugins/) for: where a
  global plugin is loaded from, how a `tool.execute.before` handler blocks (throwing), the edit
  tools' names and their path argument. Name what you checked, and the date, in the log.

## The adapters

Both do the same three things as the Claude Code adapter:

| | Claude Code (01) | OpenCode | Pi |
| --- | --- | --- | --- |
| The brief, at the start | SessionStart stdout | `experimental.chat.system.transform`: push `chorus brief` of the session's directory onto `output.system` (once per session, cached by `sessionID`) | `before_agent_start`: the brief added for the run's directory, without replacing the whole system prompt (the docs prefer prompt sections or a returned `message` to `systemPrompt`) |
| Every edit, checked | PreToolUse deny | `tool.execute.before` for the edit tools: block (throw) with the reason and the brief | `tool_call` for `write`, `edit` (and any other edit tool the docs name): `{block: true, reason}` with the reason and the brief |
| An agent's skip refused | `CHORUS_AGENT` in `CLAUDE_ENV_FILE` | `shell.env`: `CHORUS_AGENT=opencode` | the bash tool's environment: `CHORUS_AGENT=pi` (`bash-spawn-hook.ts`'s way) |

Rules for both:

- **No rule in the adapter.** It runs `chorus --json check -- <absolute path>` and `chorus brief --
  <dir>` (the path resolved against the session's directory when relative) and acts on
  `verdict`: `block` blocks; `warn` lets it through and tells the agent (whatever the harness
  offers: a notice, an added message; say which in the log); `allowed` with a skip, the same;
  `not governed`, nothing.
- **Cheap outside projects**, as the Claude adapter: no `chorus` process for a path outside git or
  when `~/.config/chorus/projects/` (honouring `XDG_CONFIG_HOME`) has no project file.
- **Fail open, loudly.** `chorus` missing or failing is not a block: the edit goes through and the
  agent is told chorus could not check (Pi blocks on a handler exception: catch inside the
  handler). A harness that removes chorus must not stop every edit.
- **One file each, no npm dependencies** beyond what the harness itself provides (types only; Pi
  loads TypeScript through jiti, OpenCode through Bun). Node's `child_process.execFileSync` (or
  Bun's equivalent where OpenCode needs it) with a timeout of 5 s, argument arrays, never a shell
  string.

## Where they live, and installing them

- Shipped in the package: `~/.local/lib/chorus/opencode/chorus.ts` (or `.js`, as OpenCode's global
  loading wants it), `~/.local/lib/chorus/pi/chorus.ts`, through the package's existing link
  `.local/lib/chorus/`.
- `chorus hooks install` puts **one link** per harness into the harness's own global place (Pi:
  `~/.pi/agent/extensions/chorus.ts`; OpenCode: its global plugin directory under
  `~/.config/opencode/`), only where that harness's package is installed (`meta.agent`), as
  for Claude Code. It never writes a harness's config file; it refuses (and `status` says
  `refused`) when something not ours is at that path. `remove` takes out only our link.
- `chorus hooks status` lists all three: `claude-code`, `opencode`, `pi`, each `ok`, `missing`,
  `outdated`, `refused` or `not installed` (the harness's package is not).
- `install.sh`'s `post_install` and `post_remove` already run `hooks install|remove`: unchanged,
  unless the new harnesses need more.
- Installing a harness after chorus does not wire it: the brief of `chorus hooks status` and the
  README say `chorus hooks install` (as for Claude Code; BACKLOG keeps the general question).

## Out of scope

- A pointer in each harness's user instructions (the unit listed it for 02): the brief at session
  start does that job in all three; not built. The unit says so.
- Bash commands that change files (`sed -i`, `git commit`) are not checked in any harness: plan 03.
- Fixing this Mac's harness installs (below) is the person's, or the orchestrator's after merge.

## This Mac (for the verification, not for the job)

`stack/opencode` is not installed; `~/.config/mise/conf.d/opencode.toml` is a dangling link into
the pre-anfs ppm tree, so the `opencode` shim fails ("No version is set"); the binary itself runs.
`stack/pi` is installed but outdated (0.1.1). After the merge: `ppm install -f stack/opencode` and
`ppm install stack/pi`, then `ppm install stack/chorus`.

## Files

| File | What |
| --- | --- |
| `packages/chorus/home/.local/lib/chorus/opencode/chorus.{ts,js}` | the OpenCode plugin |
| `packages/chorus/home/.local/lib/chorus/pi/chorus.ts` | the Pi extension |
| `packages/chorus/home/.local/bin/chorus` | `hooks` for three harnesses |
| `packages/chorus/tests/{opencode,pi,hooks}.bats` | below |
| `packages/chorus/README.md`, `package.yml` | the adapters; version 0.2.0 |
| `docs/units/chorus.md` | the pointer dropped from 02 (one line) |

## Test Spec

Temp `HOME` with every `XDG_*` inside it (the suite's helper already does this; anything run by
hand too: this shell exports the real `XDG_CONFIG_HOME`).

- `opencode.bats`, `pi.bats`: each adapter loaded by a small node script (`node
  --experimental-strip-types`, Node 26 here; Bun is not installed) that imports it with a fake API
  object, registers its handlers, and calls them with recorded events: a governed path on main
  (blocked, the reason and brief in it), on a branch (through), a warn project, a live skip,
  outside git (no `chorus` process: a `chorus` stub on PATH that records calls proves it), a
  relative path, `chorus` missing (through, the agent told), the brief at start (in a project,
  outside), the bash environment carrying `CHORUS_AGENT`. If an adapter cannot be loaded this way
  (OpenCode's Bun-only APIs), say so in the log and test what can be.
- `hooks.bats`: install, status, remove for each harness: installed or not, our link, a foreign
  file in the way (`refused`), remove leaving a foreign file alone.
- The whole chorus suite and obsidian's still pass.

## Verification

- `bats packages/chorus/tests </dev/null` in the job.
- After the merge, on this Mac, with the harnesses installed as above: `opencode run` and `pi -p`
  (or each harness's non-interactive mode) from `~/Downloads`, asked to write a file in core's
  live checkout: blocked, with the brief; started in `~/spaces/anfs-dev`, the brief in the agent's
  context; the same write in a worktree of core on a branch goes through; `chorus skip` asked of
  the agent is refused (77).
