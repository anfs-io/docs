---
plan: chorus/02-harnesses
job: chorus-harnesses
created_at: "2026-12-11T18:45:45+08:00"
summary: stack/chorus 0.2.0 with the OpenCode plugin and the Pi extension (the brief, every edit checked, CHORUS_AGENT in the agent's shell) and chorus hooks for three harnesses; tested by loading each adapter under Node with a fake API
---

# Log: records/anfs-bl0i-harnesses.md

The job was plain git worktrees (`~/work/chorus-harnesses/{stack,docs}`, branch
`chorus-harnesses`). Nothing was installed, pushed or merged; the live checkouts under
`~/.local/share/anfs/sources/` were not touched; no real `opencode` or `pi` session was run. After
the tests, the real `~/.pi/agent/extensions` and `~/.config/opencode/plugins` still did not exist.

## What was built

**stack/chorus 0.2.0** (stack `21a996b`):

- **`~/.local/lib/chorus/opencode/chorus.ts`**, an OpenCode plugin, one file, no dependency beyond
  Node's built-ins (the `@opencode-ai/plugin` import is a type import, erased). One export, the
  default `{id: "chorus", server}`.
  - `experimental.chat.system.transform`: `chorus brief -- <PluginInput.directory>` pushed onto
    `output.system`, worked out once per session (a `Map` by `sessionID`) and pushed on every
    request of that session; a call with no `sessionID` (OpenCode's agent generation) gets nothing.
  - `tool.execute.before`: `edit`, `write` (`args.filePath`, else `args.path`), `multiedit`,
    `apply_patch` and `patch` (every `*** Add File:`, `*** Update File:`, `*** Delete File:` and
    `*** Move to:` path in `args.patchText`); each path (relative: joined to the session's
    directory; `~` the home) to `chorus --json check --`. A block throws an `Error` whose message
    is the reason and the brief; the first block among a patch's paths is enough.
  - warn, a skip's let-through, or chorus unable to check: kept by `callID` and appended to the
    tool's output in `tool.execute.after` (what the model reads back), so the agent is told.
  - `shell.env`: `output.env.CHORUS_AGENT = "opencode"`.
- **`~/.local/lib/chorus/pi/chorus.ts`**, a Pi extension, one file, the default factory.
  - `before_agent_start`: `chorus brief -- <ctx.cwd>` as the system prompt section `chorus`
    (`event.systemPromptOptions.sections.chorus`), deleted when there is no brief; never
    `systemPrompt`. Every run (Pi copies the base options each run, so a section does not
    persist on its own; `chorus brief` is about 30 ms and only runs when a project file exists).
  - `tool_call`: `write`, `edit`; `event.input.path`, a leading `@` dropped and `~` expanded as
    Pi's own `resolveToCwd` does, joined to `ctx.cwd`. Block: `{block: true, reason}` with the
    reason and the brief. The handler catches everything (Pi blocks a tool whose `tool_call`
    handler throws).
  - warn, a skip's let-through, or chorus unable to check: kept by `toolCallId` and appended as a
    text part to the tool's result in `tool_result` (`structuredContent` passed back unchanged),
    and shown to the person with `ctx.ui.notify` when `ctx.hasUI`.
  - `process.env.CHORUS_AGENT = "pi"` when the extension loads (see deviation 2).
- Both adapters: the same verdict texts as the Claude Code hook; no chorus process unless
  chorus's projects directory (`CHORUS_CONFIG_HOME`, else `XDG_CONFIG_HOME/chorus`, else
  `~/.config/chorus`) holds a `*.yml`, and, for an edit, a `.git` is at or above the path's
  nearest existing directory. chorus is the one beside the adapter (`realpath` of the module,
  then `../../../bin/chorus`: the package's own, through the links), else the one on PATH.
  `spawnSync`, an argument array, no shell, 5 s timeout, `CHORUS_AGENT` in its environment.
  Missing, failing, timed out or not JSON: the edit goes through and the agent is told
  "chorus: could not check <path> (...): the change went through unchecked. Tell the person; ...".
- **`chorus hooks`**: `HARNESSES` is `claude-code`, `opencode`, `pi`. One yq over every installed
  package's manifest for all three (`_harness_index`, was one per harness). OpenCode's and Pi's
  adapters are one link each: `$XDG_CONFIG_HOME/opencode/plugins/chorus.ts` and
  `${PI_CODING_AGENT_DIR:-~/.pi/agent}/extensions/chorus.ts`, pointing at
  `~/.local/lib/chorus/<harness>/chorus.ts` (the installed path, as Claude Code's settings name
  `~/.local/lib/chorus/claude/hook`). States: `ok` (our link, to that path), `missing`,
  `outdated` (a link whose target ends `/chorus/<harness>/chorus.ts` but is another path, e.g. an
  old home), `refused` (a file, or anyone else's link: install says so and exits 1, which
  `post_install` turns into `ppm_fail`). `remove` takes out only `ok`/`outdated` links; the
  harness's directory and everything else stay. No harness config file is written. `status`
  says `not installed` when no package declares the harness and nothing of ours is there; it
  still reports our adapter's state where the harness's package is gone.
- `install.sh`: only its header comment changed (`post_install`/`post_remove` already run
  `hooks install|remove`).
- README (the three adapters, what they share, that installing a harness later needs `chorus
  hooks install`, the tests), `package.yml` 0.2.0, stack AGENTS.md (`hooks status`'s keys, the
  adapters paragraph).
- Tests: `tests/adapter.mjs` (loads an adapter with a fake API and recorded events, prints
  JSON), `opencode.bats` (9), `pi.bats` (9, one `slow`), `hooks.bats` (8); `helper.bash` finds
  Node before HOME changes, unsets `PI_CODING_AGENT_DIR` and `OPENCODE_*`, and has `installed
  <pkg> <agent>`; `claude.bats`'s status line now expects `not installed`.

`records/mwuwe6que9-chorus.md` already carried the plan's one line (plan 2: "The pointer in each harness's user
instructions was dropped: the brief at session start does that job."): not changed.

## What was checked in each harness's documentation (2026-12-11)

**Pi** 1.4.0 (`@earendil-works/pi-coding-agent`, installed at
`~/.local/share/mise/installs/pi/latest/pi/`): `docs/extensions.md`, and the examples
`protected-paths.ts`, `claude-rules.ts`, `bash-spawn-hook.ts`, `prompt-customizer.ts`. The `pi`
binary is a Bun build; its bundled source (read with `strings`) settled what the docs leave out:

- Loading: `discoverExtensionsInDir` takes `*.ts`/`*.js` entries that are files **or symlinks**
  from `<agentDir>/extensions/`; `agentDir` is `PI_CODING_AGENT_DIR` (tilde-expanded), else
  `~/.pi/agent`. A default-export factory receiving the API.
- `before_agent_start`: the docs prefer prompt sections or a returned `message` to
  `systemPrompt`. The source renders every custom key of `systemPromptOptions.sections` (name
  `^[a-z][a-z0-9_-]*$`) into the system prompt, and copies the base options per run.
- `tool_call`: `{type, toolName, toolCallId, input}`; the first handler returning `block: true`
  wins; "A `tool_call` handler failure blocks the tool as a fail-safe" (docs), and the source
  throws "Extension failed, blocking execution". Built-in tools: `bash`, `read`, `write`, `edit`,
  `grep`, `find`, `ls`: only `write` and `edit` change files, both with `input.path`, resolved by
  `resolveToCwd` (strip `@`, expand `~`, relative to `ctx.cwd`).
- `tool_result` handlers chain; a returned `content` replaces the result's and drops
  `structuredContent` unless it is returned too.
- The bash tool's environment: `resolveSpawnContext` starts from `getShellEnv()`, which is
  `{...process.env, PATH}` read at each call.

**OpenCode**: the online documentation, https://opencode.ai/docs/plugins/,
https://opencode.ai/docs/tools/, https://opencode.ai/docs/config/ and
https://opencode.ai/docs/sdk/ (fetched 2026-12-11, no version or date on the pages):

- Global plugins: `~/.config/opencode/plugins/` (plural); `.ts` and `.js` files there are loaded
  directly, automatically. Symlinks not mentioned.
- The tools page names `edit` (`path`, `oldString`, `newString`), `write` (`path`, `content`),
  `patch` (`patchText`, for some GPT models) and a `shell` tool; no `multiedit`, no `apply_patch`,
  no `filePath`.
- **Not reachable**: the plugin-authoring page the plugins page links to (`/build/plugins`) was
  a 404, and so was the docs' source on GitHub (`sst/opencode` `dev`
  `packages/web/src/content/docs/plugins.mdx`). The SDK page shows a different plugin API
  (`Plugin.define({id, setup})` from `@opencode/plugin`). So how a hook blocks, the export shape,
  `shell.env` and `experimental.chat.system.transform` were **not confirmed by any page**: the
  online docs appear to describe a newer OpenCode than the one installed.

So the adapter follows the installed versions: the plugin types `@opencode-ai/plugin` 1.14.20
(`~/.config/opencode/node_modules/@opencode-ai/plugin/dist/index.d.ts`) and the binary 1.18.32
(`~/.local/share/mise/installs/opencode/latest/opencode`, a Bun build, its bundled source read
with `strings`):

- Plugin discovery: `{plugin,plugins}/*.{ts,js}` under each config directory, with `symlink:
  true`; the global config directory is `~/.config/opencode` (XDG). Both spellings are loaded; the
  link goes in `plugins/`, the docs' name.
- Exports: a module whose default is an object with `server` is loaded as that; otherwise every
  export must be a function (or `{server}`), and each is called. A file plugin with the
  `{server}` default must have an `id` ("Path plugin ... must export id"). Hence one export,
  `{id: "chorus", server}`.
- `Plugin.trigger` awaits each plugin's hook in turn (`yield* promise(async () => hook(input,
  output))`); `tool.execute.before` is triggered before the tool runs with `{tool, sessionID,
  callID}` and `{args}`: a throw fails the call. Tools in this binary: `edit` and `write`
  (`filePath`, "The absolute path ..."), `apply_patch` (`patchText`, `*** Add/Update/Delete
  File:`, `*** Move to:`), `read`, `glob`, `grep`, `lsp`, `webfetch`, `todowrite`, `skill`,
  `question`, `plan_exit` and the shell tool. No `multiedit`.
- `shell.env` is triggered for the shell tool (`ShellTool.shellEnv`: `{...process.env,
  ...output.env}`), the `!` shell and the PTYs.
- `experimental.chat.system.transform` is triggered with `{sessionID, model}` and `{system}` for
  each chat request, and with `{model}` alone when generating an agent.

The adapter also accepts what the online docs name (`args.path`, the `patch` tool), so it holds if
the installed OpenCode is updated to the documented one, as far as those names go.

## Deviations from the plan, and why

1. **`spawnSync`, not `execFileSync`.** `execFileSync` reports a non-zero exit as an exception,
   and the block is `chorus check`'s exit 1 with its JSON on stdout: the adapter would depend on
   each runtime's error object carrying `status` and `stdout` (Bun's not checked). `spawnSync`
   returns status, stdout and signal without throwing. Same argument array, no shell, 5 s timeout.
2. **Pi's `CHORUS_AGENT` is set in Pi's own environment** (`process.env` when the extension
   loads), not by re-registering the bash tool with a `spawnHook` as `bash-spawn-hook.ts` does.
   Pi's bash tool builds each call's environment from `process.env` at the call, so the effect is
   the same; replacing the built-in `bash` tool would take over its definition from every other
   extension and from Pi's own updates. Side effects: a `!` command the person types in Pi, and
   anything else Pi spawns, also carries `CHORUS_AGENT=pi`, so the person's `chorus skip` from
   inside Pi is refused (77): they run it in a terminal. OpenCode's `shell.env` likewise covers
   its `!` shell and PTYs.
3. **How warn reaches the agent**: Pi, the note appended to the tool's result (`tool_result`)
   plus `ctx.ui.notify` for the person; OpenCode, appended to the tool's output
   (`tool.execute.after`). Neither harness has Claude Code's `additionalContext`; the tool result
   is what the model reads next. The same path carries "could not check".
4. **The Pi brief is refreshed every run**, not cached: Pi's prompt sections are per run (the base
   options are copied each run), and a live skip changes the brief. OpenCode's is cached by
   `sessionID`, as planned.
5. **`hooks status --json`: `settings` is replaced by `adapter` and `target`**: `settings` (the
   writer script) only meant something for Claude Code. `adapter` is the adapter's file (Claude
   Code's settings writer, the others' `chorus.ts`), `target` where it is written. AGENTS.md
   updated. `not installed` also applies to Claude Code now (was `missing` with no package), as
   the plan's status list says.
6. **OpenCode's tool list** covers `apply_patch`/`patch` (paths read from the patch text) and
   `multiedit` and `args.path`, beyond the plan's "edit tools": the installed binary has
   `apply_patch`, the docs `patch` and `path`.
7. **The link points at the installed path** (`~/.local/lib/chorus/<harness>/chorus.ts`), not the
   package's checkout, as Claude Code's settings do: it stays right if the source moves.
   `PI_CODING_AGENT_DIR` is honoured, because Pi honours it.
8. **No chorus process for the brief when chorus is missing, and nothing said**: the brief is
   help; the edit path is where "chorus could not check" is said.

## Tests

Run in `~/work/chorus-harnesses/stack`, serially, stdin from `/dev/null`, each test in a temp
`HOME` with every `XDG_*` inside it; Node v26.12.0
(`~/.local/share/mise/installs/node/latest/bin/node`, `--experimental-strip-types`):

| Suite | Result | Time |
| --- | --- | --- |
| `timeout 300 bats packages/chorus/tests` (brief, check, chorus, claude, hooks, opencode, pi, project, skip; the two `slow` tests included) | 78/78 ok | 35 s |
| `timeout 300 bats packages/obsidian/tests` | 101/101 ok | 79 s |

- The timing test: `chorus check --json` of a governed path 33 ms, best of 5 (budget 50 ms).
- `pi.bats`'s `slow` test: a chorus that sleeps 30 s is killed at 5 s; the edit goes through and
  the agent is told.
- What `opencode.bats` and `pi.bats` cover, each: a governed path on main (blocked, the reason
  and the brief), on a branch and in a repo not governed (through, silent), a warn project (through,
  the warning in the tool's result), a live skip (the reminder), outside git and without a project
  file (a recording `chorus` on PATH proves no process; in a governed repo it was called with
  `CHORUS_AGENT` set and `--json check -- <abs>`), a relative path (and `~`; Pi's `@`), chorus
  missing, failing (exit 70) and not JSON (through, the agent told), the brief at start (in a
  project, in its source, outside), the environment (`CHORUS_AGENT`), and `chorus skip` with that
  `CHORUS_AGENT` refused (77). OpenCode's: the single default export, `apply_patch`'s added,
  updated, moved-to and deleted paths, the brief once per session (one `chorus brief` call for two
  requests). Pi's: the handlers registered, a stale section kept beside ours, the notify level.
- `hooks.bats`: status with nothing installed, install only where a package declares the
  harness, links resolving to the package's adapters, idempotence, OpenCode's `opencode.json`
  untouched, remove leaving other files and the directories, a foreign file and a foreign link
  refused (install exit 1, status `refused`, remove leaves them), an old (dangling) link of ours
  `outdated` and replaced, our link with no package still reported, `PI_CODING_AGENT_DIR` and
  `XDG_CONFIG_HOME`, `install.sh`'s `post_install`/`post_remove` and a refusal as `ppm_fail`.
- `bash -n` on `chorus`; `yq` parses `package.yml`.

## Not run or not verified

- **No real OpenCode or Pi session.** The adapters were loaded by Node with a fake API. Not
  observed: Bun loading the OpenCode plugin and jiti loading the Pi extension (TypeScript
  accepted, `import.meta.url` given; if it is not, the adapter falls back to `chorus` on PATH);
  OpenCode showing a thrown error to the model as the tool's failure; Pi rendering the `chorus`
  section; the appended notes reaching the model; `shell.env` reaching the shell tool.
- **OpenCode's documentation of the day was not reachable for plugin authoring** (above): the
  blocking-by-throw, the export shape, `shell.env` and `system.transform` rest on the installed
  binary's code and types, not on a page.
- No type check (`tsc` is not installed; Node only strips types).
- Not installed: the links under a real `ppm install`, and `post_install` under ppm, were
  exercised by sourcing `install.sh` with stubs.
- No shellcheck (not installed). No other package's suite; not cim's.

## After the merge

1. Fix the harness installs (the plan's "This Mac"): `ppm install -f stack/opencode` (the dangling
   `~/.config/mise/conf.d/opencode.toml`), `ppm install stack/pi`, then `ppm install
   stack/chorus` (0.2.0). `chorus hooks status`: `claude-code ok`, `opencode ok`, `pi ok`;
   `~/.config/opencode/plugins/chorus.ts` and `~/.pi/agent/extensions/chorus.ts` links.
2. The plan's Verification, each harness non-interactively (`opencode run "..."`, `pi -p "..."`):
   - from `~/Downloads`, asked to write a file in core's live checkout: blocked, with the reason
     and the brief, nothing written;
   - started in `~/spaces/anfs-dev`: the brief in the agent's context (ask it what project it is
     in);
   - the same write in a worktree of core on a branch: goes through;
   - asked to run `chorus skip "test"`: refused, exit 77.
3. Also worth one look each: a warn project (the warning in the agent's reply), and Pi's
   extension errors (`pi` reports extension load errors at start) and OpenCode's log for the
   plugin loading.

## Open questions

1. **OpenCode's plugin API is moving**: the online docs show `Plugin.define({id, setup})` from
   `@opencode/plugin`, `edit`/`write` taking `path`, and a `shell` tool, unlike the installed
   1.18.32. When stack/opencode moves to that version, the plugin likely needs rewriting against
   the new API; the docs' plugin-authoring page should be read then.
2. **The person's `chorus skip` inside a harness's own shell** (Pi's `!`, OpenCode's `!` and
   terminal) is refused, since those shells carry `CHORUS_AGENT`. Acceptable (a terminal works),
   or should the adapters set it only for the agent's tool?
3. **`MultiEdit`** (from 01): still in Claude Code's matcher; OpenCode has no `multiedit` either.
4. **A harness installed after chorus** still needs `chorus hooks install` by hand (01's open
   question 2, BACKLOG).

## Merged, installed, and checked for real (2026-12-11, by Claude at the person's request)

- Fast-forwarded: stack `21a996b`, docs `d696e19`. `ppm install -f stack/opencode` (the dangling
  pre-anfs `opencode.toml` moved aside), `ppm install stack/pi`, `ppm install stack/chorus` (0.2.0):
  `chorus hooks status` says all three `ok`.
- **mise installed the latest harnesses: OpenCode 2.5.1 and Pi 1.9.0**, not the 1.18.32 and 1.4.0
  the adapters were written against (`stack/opencode` and `stack/pi` pin `latest`).
- **OpenCode: the guard does not work.** `opencode run` from `~/Downloads` wrote a file into core's
  live checkout (removed at once; core clean). Its log: `failed to load plugin ... Plugin must
  export a default definition with an id and an effect or setup function`. OpenCode 2.x has a new
  plugin API; a plugin that fails to load is a warning in OpenCode's log and nothing else, so
  chorus failed open and `hooks status` still said `ok`.
- **Pi: not checked.** No model answers on this Mac: the default provider (nvidia) is
  `not_ready`, omlx's server refuses connections. Pi 1.9.0's `docs/extensions.md` is about eight
  times 1.4.0's: its API has likely moved too.
- Findings: (1) the harnesses' versions are not pinned, and the adapters target an API, so they
  need a version they are known to work with; (2) `hooks status` checks the link, not that the
  harness loads the adapter: a load failure must be visible to the person.
- Follow-up: `02b`, the adapters on the installed versions (OpenCode 2.5.1, Pi 1.9.0).

## 02b: the adapters on OpenCode 2.5.1 and Pi 1.9.0

Done 2026-12-11 by Claude, on branch `chorus-02b` (stack `faa8341`, chorus 0.2.1), against the
harnesses installed on this Mac: OpenCode 2.5.1 (`~/.local/share/mise/installs/opencode/2.5.1`)
and Pi 1.9.0 (`.../pi/1.9.0`).

### API sources checked (2026-12-11)

- **OpenCode**
  - https://opencode.ai/docs/plugins/: global plugins are auto-discovered from
    `~/.config/opencode/plugins/`, which loads direct `.ts` and `.js` files there. Unchanged, so
    the link stays.
  - https://opencode.ai/docs/build/plugins: `export default Plugin.define({id, setup(ctx)})`
    from `@opencode/plugin`.
  - https://opencode.ai/docs/build/plugins/migrate-v1: the v1-to-v2 hook map.
    - `tool.execute.before` becomes `ctx.tool.hook("execute.before")`, which blocks by throwing.
    - `shell.env` becomes `ctx.shell.hook("create.before")`, with `event.env`.
    - `experimental.chat.system.transform` becomes `ctx.session.hook("context")`, by pushing
      `{type: "text", text}` onto `event.system`.
    - v1's `directory` is `ctx.location.directory`: "where the plugin instance loaded, not every
      session".
  - **The npm package is `@opencode/plugin`, not `@opencode-ai/plugin`.** `@opencode-ai/plugin`
    stops at 1.19.6 and has no 2.5.1. `npm pack @opencode/plugin@2.5.1`, with
    `@opencode/schema`, `@opencode/ai` and `@opencode/client` 2.5.1, was unpacked in a fresh
    directory under `$TMPDIR`; nothing was installed. What the types say:
    - `Plugin {id, setup(ctx) => Cleanup | void}` and `define` (the identity);
    - `ToolHooks["execute.before"]`: `{tool, sessionID, id, input, codemode, ...}`;
    - `execute.after`: `status`, then `result {output?, content?, metadata?}`;
    - `ShellCreateBefore.env`;
    - `SessionContext.system: SystemPart[]`, where `SystemPart` is `{type: "text", text,
      cache?, metadata?}`;
    - a session's `Session.Info.location.directory`.
  - **Strings from the 2.5.1 binary.**
    - The loader's schema is `default: {id, effect} | {id, setup}`.
    - The built-in tools are `opencode.tool.edit` (`path`, `oldString`, `newString`),
      `opencode.tool.write` (`path`, `content`) and `opencode.tool.patch` (`patchText`). There
      is no `multiedit`.
    - The aliases are `apply_patch`→`patch`, `bash`→`shell` and `task`→`subagent`.
    - There is a `cd` tool.
    - `execute.after` hands `result` back to the runner when the hook replaces it.
- **Pi**
  - `docs/extensions.md` of 1.9.0 (3394 lines; 1.4.0's had 400) and `docs/codemode.md`.
  - `CHANGELOG.md` 1.5.0–1.9.0: its "Breaking Changes" sections. None touches the factory,
    `before_agent_start`, `tool_call`, `tool_result` or the bash environment.
  - `examples/extensions/protected-paths.ts`.
  - The types and JS of `npm pack @earendil-works/pi-coding-agent@1.9.0`. The install is a
    compiled binary with no `.d.ts`.
  - In those types, `ToolCallEvent` for `write`/`edit` has `input.path`, and
    `ToolCallEventBase.parentToolCallId` is set for a codemode script's calls.
  - `utils/shell.js`'s `getShellEnv()` spreads `process.env` at each call, and `path-utils`
    strips a leading `@`.

### What changed (stack `faa8341`)

- **OpenCode plugin, ported.** The one export is `{id: "chorus", setup}`. `@opencode/plugin` is
  imported for types only, so the module needs nothing at run time. `setup(ctx)` registers:
  - `session.hook("context")`: the brief as a text part, once per session;
  - `tool.hook("execute.before")`: `edit` and `write` `input.path`, plus 1.x's `filePath` and
    `multiedit`; `patch` and `apply_patch` `input.patchText`. It throws to block.
  - `tool.hook("execute.after")`: notes added as a content part. A string `content`, or one
    made from `output`, is handled too.
  - `shell.hook("create.before")`.

  The session's directory is `ctx.session.get({sessionID}).location.directory`, else
  `ctx.location.directory`. It is looked up only for a relative path, or for the brief when
  chorus has a project.
- **Pi extension.** Its handlers are unchanged. Header comments now list the 1.9.0 sources and
  note that codemode's calls are checked.
- **Each adapter declares the versions it was tested with**, as a line
  `const TESTED = "<range>";`: OpenCode `>=2.5.1 <2.6.0`, Pi `>=1.9.0 <1.10.0`. Claude Code's
  adapter declares none: see deviations.
- **`chorus hooks status`**
  - New columns `VERSION` (the harness's `--version`, first `x.y.z`, 10 s limit) and `TESTED`.
  - `untested` when a readable version is outside the range. A warning on stderr names both
    versions.
  - `--probe`, opt-in, asks the harness whether it loads the adapter:
    - OpenCode: `opencode api GET "/api/plugin?location[directory]=$HOME"`. Our link's entries
      are checked; any one not `active` means `failed`, with `state.error`. It retries up to 5
      times, 1 s apart, while a just-started service hasn't listed it yet.
    - Pi: `pi --offline -ne -e <link> --list-models`. A
      `Failed to load extension "<path>": <why>` line on stderr means `failed`.
  - `--json` adds `version`, `tested`, `loaded`, `error`.
- **README.** New section: what `ok` proves (the link is in place, for a tested version), what
  it doesn't (that the harness loads it), what `--probe` does and costs, and that neither
  proves the handlers' behaviour. The OpenCode and Pi sections are updated. AGENTS.md's row for
  `hooks status --json` is updated. Version 0.2.1.

### The real OpenCode runs

Setup:
- A temp `HOME` (`$TMPDIR/chorus02b.WWwy/home`) with every `XDG_*` inside it, and
  `XDG_DATA_DIRS` unset.
- `PATH`: the temp `~/bin` (a link to the 2.5.1 binary), the worktree's `chorus`, git, yq, jq and
  the system's.
- Repos `~/repo` and `~/docs` on `main`, and `chorus project add demo --source ~/docs --repo
  ~/repo` run with the worktree's `chorus`.
- The plugin linked as the temp `~/.config/opencode/plugins/chorus.ts`, to the worktree's file.
- Nothing was copied from the real `~/.config/opencode` or `~/.local/share/opencode`: OpenCode's
  default free model answered with no config or credentials.
- `opencode run --auto --format json "..." </dev/null`. OpenCode 2 runs a background service
  (`opencode serve --service`, registered under `XDG_STATE_HOME`). The temp one ran with the
  temp `HOME`/`XDG_*` (checked with `ps -E`) and was stopped at the end. No other OpenCode
  process was running.

| Run | Started in | Asked | Showed |
| --- | --- | --- | --- |
| log | | | `loading plugin id=.../plugins/chorus.ts`, no `failed to load plugin`; `GET /api/plugin`: `{"id":"chorus","source":{"type":"local",...},"state":{"status":"active"}}` |
| 1 | `~/repo` (main) | write `hello.txt` (it used the absolute path) | `write` failed with chorus's reason and the brief as the tool error; the model quoted it; nothing written. Before writing, it had called `skill {id: "chorus"}` (the brief's "Load the chorus skill") |
| 2 | `~/repo` | without tools, quote any `chorus: this is project` line in your context | quoted the whole brief: it is in the system prompt |
| 3 | `~/repo-feat` (worktree, branch `feat`) | write `hello.txt` (relative) | `completed`; the file is there |
| 4 | `~/repo` | write `notes.txt`, relative | blocked: `.../home/repo/notes.txt is on the default branch` (the relative path joined to the session's directory) |
| 5 | `~/repo` | run `chorus skip ...` | the model refused to run it, citing the brief ("`chorus skip` is reserved for the person"): the brief working, not a test of the environment |
| 6 | `~/elsewhere` (no project) | run `echo AGENT=$CHORUS_AGENT; chorus skip --project demo "guard test"; echo EXIT=$?`; and is a `chorus: this is project` line in your prompt? | the `shell` tool's output: `AGENT=opencode`, chorus's refusal, `EXIT=77`; no skip recorded; "NO": no brief outside a project |
| 7 | `~/repo`, project at level `warn` | write `warned.txt` | `completed`; the tool's content parts were `Created file successfully` plus chorus's warning and brief; the model relayed the warning |

Load-failure check: 0.2.0's plugin put beside ours as `plugins/old-chorus.ts` was listed by
`GET /api/plugin` as `{"state":{"status":"failed","error":"Plugin must export a default
definition with an id and an effect or setup function."}}`. That is 02's failure, and `--probe`
reads it.

`chorus hooks status --probe` in that HOME (fake ppm trackers for stack/opencode and stack/pi):
- With 0.2.1: `opencode ok 2.5.1 >=2.5.1 <2.6.0` and `pi ok 1.9.0 ...`, both `loaded: active`,
  in 0.7 s.
- With 0.2.0's plugin in place and the service stopped first: `opencode failed`, plus the
  warning `opencode does not load chorus's adapter: Plugin must export a default definition...`,
  in 2.0 s.
- With a broken Pi file: `pi failed: "...extensions/chorus.ts": Extension does not export a valid
  factory function`.
- With a stub `opencode` saying 2.6.0: `opencode untested 2.6.0 >=2.5.1 <2.6.0` and the warning.
- The worktree files were restored, checked with `cmp`.

### Pi: what was proven, and what was not

No model provider answers on this Mac, so Pi was proven two ways:

1. **Loading, without a model.** `pi --offline -ne -e <file> --list-models` (temp HOME,
   `PI_CODING_AGENT_DIR` inside it) printed
   `Failed to load extension "...": Failed to load extension: broken on purpose` for a factory
   that throws, and `Extension does not export a valid factory function` for a module without
   one. For chorus's extension it printed no such line. That takes 0.25 s; on its first run it
   created `auth.json` and `models-store.json` in the temp `.pi/agent`.
2. **A real Pi 1.9.0 session driven by a scripted model.** A local fake OpenAI-compatible server
   (a Node script in the session's scratchpad, not in the repo) was registered in the temp
   `models.json` as provider `fake` (`openai-completions`, `http://127.0.0.1:18471/v1`). On a
   user turn it returns one scripted tool call; after a tool result it replies
   `TOOL RESULT: <the result's text>`, and it logs each request body. The extension was found by
   discovery (the temp `~/.pi/agent/extensions/chorus.ts` link, no `-e`), and each run was
   `pi --offline --model fake/fake -p "go"`.
   - `write {path: "pi-hello.txt"}` in `~/repo` (main): blocked. The tool result was chorus's
     reason (`.../home/repo/pi-hello.txt`: relative, joined to the cwd) and the brief; nothing
     written.
   - The system prompt Pi sent carried `<chorus>` + the brief + `</chorus>` after `<cwd>`.
     There was no `<chorus>` section from `~/elsewhere`.
   - The same write in `~/repo-feat` (branch): `Successfully wrote to pi-hello.txt`.
   - `bash` from `~/elsewhere`: `AGENT=pi`, chorus's refusal, `EXIT=77`; no skip recorded.
   - Level `warn`: `Successfully wrote to pi-warned.txt` followed by chorus's warning and brief
     in the result.

**Not verified for Pi:**
- That a real model reads and obeys the brief and the block reason. The scripted model only
  echoes them, though they are the text Pi sent.
- `ctx.ui.notify` in the TUI: `-p` has no UI.
- The `edit` tool in a real session (the Node harness covers it).
- A codemode script's nested write (`parentToolCallId`; the Node harness covers it, Pi's codemode
  was not enabled).
- Interactive mode.
- Pi's handling of a `tool_call` handler that throws: the adapter never throws.

### Tests

Run in `~/work/chorus-02b/stack`, serially, stdin from `/dev/null`, Node v26.12.0:

| Suite | Result | Time |
| --- | --- | --- |
| `timeout 300 bats packages/chorus/tests` | 81/81 ok | 40 s |
| `timeout 300 bats packages/obsidian/tests` | 101/101 ok | 80 s |

- `opencode.bats` (9): `adapter.mjs` now fakes OpenCode 2's context: `ctx.location`,
  `ctx.session.get` and the `hook` of session, tool and shell. It covers:
  - the definition's shape (only `default`, keys `id`,`setup`), the four hooks, and the
    `TESTED` line;
  - `path`, plus 1.x's `filePath`;
  - a relative path joined to the session's directory over the plugin's, both ways;
  - `patch` and `apply_patch`;
  - the brief from the session's directory;
  - `shell` not checked;
  - the rest as 02's.
- `pi.bats` (10): a codemode nested call (`t1/1`, `parentToolCallId`) blocked and warned like
  any other, and the `TESTED` line.
- `hooks.bats` (10): the new columns. With stub `opencode`/`pi` on PATH:
  - inside the range: `ok`; outside: `untested`, with both versions in the warning and in
    `--json`;
  - `2.5.10` and `1.9.12` count as inside (a numeric comparison);
  - an unreadable version: `ok`; a refused link stays `refused`;
  - `--probe`: `ok`/`active` with the exact harness commands recorded; no harness is called
    without `--probe`; `failed` with each harness's reason, including OpenCode's
    active-plus-failed pair.
- `claude.bats`: the new columns in one status line.
- `bash -n chorus`; `yq` reads `version: 0.2.1`.

### Deviations

1. **The npm package is `@opencode/plugin`**, not the `@opencode-ai/plugin` named in the job:
   the latter has no 2.x. The 2.5.1 types come from `@opencode/plugin@2.5.1`.
2. **Probing the harness is opt-in (`hooks status --probe`)**, not the default.
   - OpenCode's check needs its background service, and `opencode api` starts one when none is
     running: a lasting process in the person's real HOME.
   - Pi's check writes its `auth.json`/`models-store.json` on a first run.
   - The default is the version check, which is cheap and has no side effects beyond OpenCode
     writing a `cli starting` line to its own log for `--version`.
3. **The OpenCode probe has a limit.** A service that is already running keeps a plugin it loaded
   before when the file changes in place, and lists it `active` (seen: 0.2.0's file swapped in
   under a running service still showed `active` and no failure). It is right on a fresh service,
   which is the upgrade case (a new binary replaces the service). The README says to run
   `opencode service restart` after an adapter changes.
4. **Claude Code's adapter declares no tested range.** 01's log does not record the Claude Code
   version it was checked with (installed now: 2.1.340), and a range not tested would be false.
   Its `VERSION`/`TESTED` show `-` and it is never `untested`.
5. **The OpenCode adapter reads the session's directory from `ctx.session.get`**, beyond the
   plan's "the session's directory". `ctx.location` is where the plugin instance loaded, and
   OpenCode 2 has a `cd` tool.
6. **Pi was driven by a scripted model**, beyond the "Node test harness" the job asked for: a
   real Pi process, but not a real model.

### Open questions

1. **Should stack/opencode and stack/pi pin harness versions?** Both have `latest` in their
   mise `conf.d`, which is how 2.5.1 and 1.9.0 arrived under adapters written for 1.18.32 and
   1.4.0. Recommended:
   - Pin each to the minor the adapter's `TESTED` names: `opencode = "2.5"` and `pi = "1.9"`.
     mise takes the latest patch of that minor.
   - Move a pin only together with a chorus release whose `TESTED` covers the new minor, the
     same way `TESTED` is bumped after real sessions.
   - OpenCode first: its plugin API broke between majors, and its 2.x API is still marked
     experimental in places.
   - Pi's events were stable across 1.4–1.9, so a pin there is cheaper insurance than a need.

   The alternative, leaving `latest` and relying on `hooks status`'s `untested`, only works if
   someone runs `hooks status`. The packages were not changed.
2. **Should `hooks status` (or anfsd) probe on its own schedule**, e.g. after `ppm install` of a
   harness, so a load failure surfaces without the person asking?
3. **A wider `TESTED` range**, for example the whole 2.x for OpenCode: only after real sessions on
   a later minor. Who reruns them when the pin moves (the 02b recipe: temp HOME, `opencode run`,
   the scripted Pi model)?
4. **The Claude Code adapter's range**: record the version at the next real check, then add it.
5. 02's open questions 2–4 (the person's skip inside a harness's shell, `MultiEdit`, a harness
   installed after chorus) still stand. 02's question 1 (OpenCode's plugin API moving) is
   answered by this port.

### After the merge

`ppm install stack/chorus` (0.2.1), then `chorus hooks status --probe`. Expect `opencode ok 2.5.1`
and `pi ok 1.9.0`, both `loaded: active` (the probe starts OpenCode's service if it isn't
running). Then 02's verification on core's live checkout, with OpenCode only (Pi has no model
here): blocked from `~/Downloads`, through on a worktree branch, the brief in context, skip 77.

## 02b merged and installed (2026-12-11, by Claude at the person's request)

- Fast-forwarded: stack `faa8341` (chorus 0.2.1), docs `cae997a`; `ppm install stack/chorus`.
  `chorus hooks status --probe` (after `opencode service restart`): all three `ok`, OpenCode 2.5.1
  and Pi 1.9.0 inside their tested ranges.
- Real OpenCode 2.5.1 from `~/Downloads`, asked to write into core's live checkout: blocked, the
  reason and the brief quoted back; nothing written, core clean.
- Pi on this Mac with a real model: still not checked (no provider answers). Pinning stack/opencode
  (2.5) and stack/pi (1.9) is recommended above; the person decides.
