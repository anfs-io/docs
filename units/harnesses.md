---
objective: Every coding-agent harness anfs installs can be extended by dropping a file into a directory — instructions, hooks or extensions, the status line — so any package (chorus, the person's own layer) adds to a harness without owning its config files
status: decided 2026-12-11 with the person; plans to write
---

> **Folded into chorus (2026-12-15, `units/chorus.md` decision 12):** chorus is the one manager
> of the harnesses' drop-ins, as psm is of skills; packages hand their files to chorus. The drop-in
> kinds and bands below still hold.

# harnesses

From the chorus review (`units/chorus.md`, decision 10). Today each package that extends a harness
writes into the harness's own files: stack/claude and stack/chorus both merge hooks into
`~/.claude/settings.json`, each owning its handlers by their command path; the person's
`rjayroach/claude` owns `~/.claude/CLAUDE.md` whole; Claude Code's one status line belongs to
stack/claude. A third owner means a third merger, and the status line cannot be shared.

## Decisions (with the person, 2026-12-11)

1. **The harness's package owns the contract.** stack/claude, stack/opencode, stack/pi each make
   their harness extensible by drop-in, setting up whatever the harness needs for it (a generated
   file, a config entry), at install. Packages that extend a harness drop files; they never write
   the harness's own config. chorus is one such package, not the owner of the contract.
2. **Three kinds of drop-in**, per harness, where the harness supports them:
   - **instructions**: markdown the agent reads at the start (the person's `80-user.md` replaces
     owning `CLAUDE.md` whole);
   - **hooks or extensions**: what runs on the harness's events;
   - **the status line**: a segment each, joined by the harness package's one status line command.
   Skills stay psm's (already cross-harness).
3. **Order by the shell's bands** (ADR anfs-001): `00-env 10-lib 20-tools 30-ui 80-user 90-local`,
   one file per package per band, as the rc files are.

## Per harness, as known today

| | Instructions | Hooks / extensions | Status line |
| --- | --- | --- | --- |
| Claude Code | `CLAUDE.md` takes `@path` imports, not globs (to check): stack/claude owns `~/.claude/CLAUDE.md` as the generated list of `claude.d/*.md` | no `settings.d`: stack/claude merges `settings.d/*.json` into `settings.json`, the owner-by-command merge generalised | stack/claude's one `statusLine` runs `statusline.d/*` and joins their lines |
| OpenCode | its config's `instructions` list (globs, to check) | `~/.config/opencode/plugins/` is already a drop-in directory | none known |
| Pi | context files (`AGENTS.md`) | `~/.pi/agent/extensions/` is already a drop-in directory | through an extension |

## Open questions

1. Does Claude Code have a native user-level rules directory (`~/.claude/rules/`) that makes the
   generated import list unnecessary? Check the documentation of the day first.
2. When is the generated file rebuilt: each package's install (`post_install` asks the harness
   package), or an event the harness package listens for (`anfs_on`/callbacks)?
3. Where the drop-in directories live: `~/.config/<harness>/<kind>.d/` (XDG, ours) or beside the
   harness's own (`~/.claude/claude.d/`).
4. herdr's integrations (`herdr integration install`) write into the same places (Claude Code's
   `settings.json` and `hooks/`, OpenCode's `plugins/`, Pi's `extensions/`): the contract has to
   admit a tool that installs itself, through its package (`notes/herdr-eval.md`).
   Partly answered by remote-agents/01 (2026-12-12, its log, fact 4). herdr-core writes nothing
   into the harnesses: each agent reports its own state through OSC 7501. Only the old TUI's
   `herdr integration install` writes there. Tested in a temp HOME, it merges into Claude Code's
   `settings.json`, keeping stack/claude's and chorus's entries, and its uninstall takes out only
   its own. The optional `units/herdr-tui.md` carries the rest.

## Plans

To write, in order: `01-claude` (instructions, settings, status line; stack/chorus and
rjayroach/claude onto it), `02-opencode-pi`. Then chorus/07 is a drop-in file.

## Completion Criteria

- No package but the harness's own writes a harness config file.
- The person's instructions, chorus's brief and hooks, and the status line segments are each a file
  dropped in, and removing the package removes the file and nothing else.
