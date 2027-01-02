---
type: item
id: anfs-c55mm
title: "tmuxinator back (anfs/tmuxinator); one tmux session of coordinators across the spaces"
kind: plan
state: ready
unit_id: 65cb1y2n5d
name: basalt
created_at: "2026-12-27T02:17:14+08:00"
generated: {by: claude-code, at: "2026-12-27T02:13:05+08:00"}
---

# tmuxinator back (anfs/tmuxinator); one tmux session of coordinators across the spaces

The person wants tmuxinator back (2026-12-27), then one tmuxinator project that brings up one tmux
session with a coordinator in some or all of this host's spaces: a window per space, started in
its directory, the spaces picked by a list or `all`.

## What was removed, and why

- **anfs/extensions** `b27fe72` (2026-01-27, "break out rails and tools from ruby"): its
  `packages/tmuxinator` (install.sh: `gem install tmuxinator`, depends `tmux chorus`; an rbenv
  wrapper `tmuxinator.sh`; a `project.rb` helper on the `repo` CLI) was folded into chorus. The gem
  install went with chorus's install.sh in `16454db` (2026-09-15).
- **The organisations' project packages**, 2026-12-22: rjayroach `fc9e054` (anfs-25m4x, "tmuxinator
  is gone from the environment: its package removed (tmux stays)"), roteoh `05a3c4c` and rws
  `7fd1052` (anfs-z4sd7, "no longer part of the environment"). Each was a `package.yml` (0.1.0, no
  install) and ERB projects requiring `chorus/tmuxinator`, gone with chorus; rws's named `pcs` and
  `pim`, which no source has. oh-my-zsh's `tmuxinator` plugin went the same day (`87f46ca`).
- Why: tmuxinator only came through chorus, which is retired; nothing installed it any more and
  the projects could not render. No decision against tmuxinator itself is recorded.

## Restored: anfs/tmuxinator 0.1.0 (extensions `17b3978`, `800dc3a`)

From `b27fe72^`, brought up to today's: a framework package (anfs-k0ski), `depends: [tmux, ruby]`,
`meta.layer: common`; tmuxinator declared in `.config/mise/conf.d/tmuxinator.toml`
(`"gem:tmuxinator" = "latest"`), so ppm installs and upgrades it with the other mise tools and no
hook installs software. It ships no projects: tmuxinator is third-party, so they stay where it
reads them, `~/.config/tmuxinator/<organisation>/<project>.yml`, a content package's. Not brought
back: the rbenv wrapper, the chorus-era `project.rb`, the organisations' chorus-bound projects.
Installed here with `ppm install -y anfs/tmuxinator` (tmuxinator 3.4.3; anfs/tmux upgraded 0.5.0
to 0.5.1 as its dependency).

## Assessment

**What exists.**

- tmuxinator renders a project's ERB at every start, with `key=value` settings from the command
  line (`@settings`), and finds projects in subfolders (`tmuxinator start anfs/spaces`). So a
  project can be generated on the fly from live state, with nothing written to keep in step.
- `wsm ls --space SPACES --json` (a comma list, an organisation's, `all`) gives each space's
  `state`, `dir`, its coordinator lease (`lease_summary`: `live, 11s ago`) and `harness`. It is the
  list the project needs, in wsm's own grammar. `wsm cd` is a shell function only, no use here.
- The claude adapter claims a free coordinator lease for any Claude Code started at a space's root
  (its SessionStart hook, the verified `claude` process): a window that runs the harness in the
  space's directory becomes its coordinator with nothing else to do. A session where one is live
  becomes an ordinary agent session, never a second coordinator. `ANFS_COORDINATOR=off` (one
  session's environment) starts one that does not claim; `wsm.anfs: none` turns anfs off in a space.
- `agm session show <space> --json` names the space's coordinator harness (the cascade), and its
  package's `meta.harness.command` the command to run.
- agm's session host is herdr-core alone since 2026-12-23 (anfs-1msga, `734e916`: tmux's
  `agm.d/tmux` session host went). Agents started in tmux hold the lease and listen, but are not the
  session host's: `agm session ls`, `attach`, `send` and `wait` do not reach them. herdr's `claude`
  template (`hc run claude`) is the host's way to start one in a space; the herdr-tui unit is
  herdr's own TUI, optional and untried, with no items.
- Layering: core (wsm, agm) never names an extension or a harness, so neither can write a
  tmuxinator project or run `claude`; the generator belongs to an extension package.

**Proven in a scratch folder** (not shipped): an ERB project of 15 lines that runs
`wsm ls --space <%= @settings["spaces"] || "all" %> --json`, keeps the installed spaces, leaves out
those with a live coordinator and writes one window per space with its `dir` as root.
`tmuxinator debug anfs/spaces spaces=all`, behind a fake tmux, gave five windows (lgat/next,
lgat/orig, lgat/spikes, cnfs/marketing, anfs/marketing) and skipped anfs, cnfs/technical and
rws/technical, whose coordinators were live.

**What could be built.** One project, shipped by anfs/tmuxinator as
`~/.config/tmuxinator/anfs/spaces.yml`, started as `tmuxinator start anfs/spaces spaces=all` (or
`spaces=anfs,lgat/next`): a window per space, the space's coordinator harness in its directory.

## Recommendations

Q1 to Q5, replaced by the design below.

1. **Where it lives (Q1).** The project is ERB in anfs/tmuxinator, generated at each start from
   `wsm ls --json`, not a wsm or agm command writing a file: core cannot name tmuxinator, and a
   file written once goes stale as spaces come and go. Rec: yes.
2. **Which spaces (Q2).** `spaces=` takes wsm's `--space` grammar unchanged (a list, an
   organisation's, `all`); none given, wsm's own default (the active space and its child spaces;
   outside an organisation, all). Only installed spaces get a window. Rec: yes.
3. **A space whose coordinator is live (Q3).** (a) no window; (b) a window with a shell in its
   directory and no agent, so the layout is the same each time. Rec: b.
4. **What a window runs (Q4).** The space's coordinator harness as agm names it (`agm session
   show --json`, its package's `meta.harness.command`), never a fixed `claude`; a space whose
   coordinator harness is none, or where anfs is `none`, gets a shell. Rec: yes.
5. **The session host (Q5).** These agents are tmux's, not agm's session host's (herdr-core): agm
   sees their lease, not their terminal. (a) accept it, and say so in the README: tmuxinator is
   the person's terminal layout, agm unchanged; (b) each window runs `agm session create`, which
   starts the agent on herdr and leaves the tmux window empty; (c) tmux as a session host again,
   reversing anfs-1msga. Rec: a.

Extra panes (logs, the ui) are left to a person's own project (a content package's ERB); none in
the first cut.

## The design (decided)

The person, 2026-12-27, replacing Q1-5 above: a tool `mx` for coordinator sessions in tmux, driving
tmux directly (no tmuxinator).

Asked (answered below):
1. The package: `anfs/tmuxinator` renamed `anfs/mx`, the tool `mx`, depending on tmux only; the
   tmuxinator gem goes. Rec: yes.
2. The grammar: `mx session list|show|create|remove|attach`. Rec: yes.
3. Choosing spaces: a space argument with completion from wsm's spaces (`lgat/` an organisation's
   every space, `lgat/next` one), `--name <name>` that space in every organisation, `--root` each
   organisation's top space; mx asks wsm (`wsm ls --space ... --json`), never reads machine.yml.
   Rec: yes.
4. The layout: one tmux session per organisation, a window per space named by its path. Rec: yes.
5. New by default, `--continue` resumes, each through the harness's declared flags. Rec: yes.
6. Remote Control always on, named by the space, through the harness's declaration (the claude
   package declares `--remote-control {name}` and `--continue`); mx names no harness. Rec: yes.
7. A space whose coordinator is live gets no second one: `create` reports it live and where;
   `list` merges tmux's windows with agm's coordinators (space, tmux session and window, live or
   not, harness, Remote Control name). Rec: yes.
8. Options for the harness: everything after `--` passed through unchanged; `MX_HARNESS_ARGS` in
   `~/.config/anfs/tools/mx/mx.env` the default (`mx session create lgat/ --
   --dangerously-skip-permissions`). Rec: yes.

**Decided:** (the person, 2026-12-27) Q1-8 yes (y all); the earlier Q1-5 are replaced by these.

## Log

### 2026-12-27

- built the design (Q1-8): anfs/tmuxinator renamed anfs/mx 0.2.0 (gem and mise toml gone; depends tmux, agm, wsm: calls.sh holds a package to what it calls; layer agents-extensions), the tool mx, noun session: list, show, create (-n, --continue, --name, --root, -- passthrough, MX_HARNESS_ARGS), remove (asks, -y, 77), attach. Windows carry @mx_space/@mx_harness/@mx_remote; the command is typed into the window's shell (send-keys -l, %q-quoted); a live coordinator is found in its tmux pane by its pid's ancestry. claude 0.11.0 declares meta.harness.start (--remote-control {name} -n {name}; --continue); mx reads it through ppm list --meta harness --json. Commits: extensions e2fc6fb (claude), cb46f37 (mx), deba7d4 (harness lookup fix, found in the live -n), dbd4146 (--name completion); kernel a7fb939d (layering.sh: mx is an ordinary word, Tailwind's mx-auto, else the ui views fail it). ff-merged, not pushed. Tests: mx.bats 15/15 (fake tmux, wsm, agm, ppm, ps); a real-tmux run on tmux -L mx-test-1 in a temp HOME (windows, cwd, options, the typed argv, idempotence, remove), server killed; anfs tool validate mx 0 fails; ppm validate package ok; calls.sh, ownership.sh, layering.sh (+ layering.bats) clean; claude bats 99/104, the 5 fails (hook.bats 1-4, guard.bats 27) the same on main. ppm remove anfs/tmuxinator (its toml unlinked; the gem stays in mise's installs), ppm install anfs/mx; live: mx session list (anfs, cnfs/technical, rws/technical live in tmux session 3) and create -n for lgat/, --name technical, --root, lgat/next --continue: no session created. anfs/claude installed is 0.10.0 (outdated): mx reads the source's declaration, so no upgrade is needed for it. Left open for the person's first live run.

- 2026-12-27 (claude-code): found the removals (above); restored anfs/tmuxinator in extensions
  (`17b3978`, test fix `800dc3a`), ff-merged to main, not pushed; `ppm validate package
  anfs/tmuxinator` ok (layer common, no cycle); `ppm validate installed` ok; its bats 4/4 in a temp
  HOME (the project cases behind a fake tmux); `tests/ownership.sh` and `tests/calls.sh` on it
  clean. Installed with `ppm install -y anfs/tmuxinator`. The prototype ran only `tmuxinator
  debug` (no tmux server reached, no agent started).
- 2026-12-27 (claude-code), seen in passing: `agm session show anfs` run inside the space anfs
  reads `anfs` as `anfs/anfs` (relative to the active space), while `wsm ls --space anfs` reads it
  as the space anfs.
