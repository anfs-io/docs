---
objective: Optional. If the person tries herdr's TUI (stack/herdr-tui), its agent integrations follow the installed harnesses automatically, as skills do
status: idea 2026-12-12 (the person); optional, not scheduled
---

# herdr-tui

From remote-agents/01 (2026-12-12): today's stack/herdr (the TUI's brew formula) is renamed
stack/herdr-tui, kept to try some day. The TUI is herdr's original terminal app with its own server;
its agents don't show in herdr-core, the desktop app or the phone.

## The integrations callback (moved here from remote-agents/01, decision 2)

`herdr integration install <agent>` is the TUI's: it writes hooks into each harness (Claude Code: a
`SessionStart` entry in `~/.claude/settings.json` and `~/.claude/hooks/herdr-agent-state.sh`;
OpenCode: plugins and `tui.jsonc`/`cli.json` entries; Pi: an extension), which act only under the
TUI (`HERDR_ENV`, `HERDR_SOCKET_PATH`, `HERDR_PANE_ID`).

- stack/herdr-tui registers a ppm callback (`anfs_callback_register ppm`, as psm/wsm sync skills and
  stack/fnox keeps its wraps file) and, on any install or remove, runs `herdr integration
  install|uninstall <agent>` for the installed packages declaring `meta.agent` (our ids mapped to
  herdr's names), and for every installed harness on its own install. Harness packages stay
  herdr-agnostic.
- Checked in remote-agents/01's facts (`units/remote-agents/01-herdr-laptop/log.md`, fact 4): the
  Claude install appends one `SessionStart` entry and keeps stack/claude's and chorus's hooks;
  reinstalling is byte-identical; uninstall restores everything but opencode's `cli.json` (left `{}`).
- Interplay with the harnesses drop-in contract: `units/harnesses.md`, open question 4.

## Plans

None. One small plan if the person wants the TUI.
